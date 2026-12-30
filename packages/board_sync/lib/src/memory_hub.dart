library;

import 'dart:async';

import 'package:board_core/board_core.dart';

import 'sync_transport.dart';
import 'sync_types.dart';

final class MemorySyncHub {
  MemorySyncHub({Iterable<Node>? nodes, IdGenerator? ids})
    : document = nodes == null
          ? Document.blank(ids: ids)
          : Document.fromNodes(nodes, ids: ids);

  final Document document;

  String? Function(String clientId, List<Op> ops)? validate;

  final List<RemoteBatch> _log = [];
  final Map<String, RemoteBatch> _byTx = {};
  final List<MemorySyncTransport> _links = [];
  int _firstKept = 1;

  int get seq => _log.isEmpty ? _firstKept - 1 : _log.last.seq;

  List<RemoteBatch> get log => List.unmodifiable(_log);

  MemorySyncTransport connect(String clientId) {
    final link = MemorySyncTransport._(this, clientId);
    _links.add(link);
    return link;
  }

  void truncateLog(int seq) {
    _log.removeWhere((b) => b.seq <= seq);
    if (seq + 1 > _firstKept) _firstKept = seq + 1;
  }

  SyncSnapshot _snapshot() =>
      SyncSnapshot(nodes: document.allNodes.toList(), seq: seq);

  List<RemoteBatch> _since(int from) {
    if (from + 1 < _firstKept) throw const SyncLogTruncated();
    return [
      for (final b in _log)
        if (b.seq > from) b,
    ];
  }

  void _commit(String clientId, String txId, List<Op> ops) {
    if (_byTx.containsKey(txId)) return;
    final reason = validate?.call(clientId, ops);
    if (reason != null) throw SyncRejected(reason);
    document.apply(Transaction(ops, origin: TxOrigin.remote));
    final batch = RemoteBatch.fromJson(
      RemoteBatch(
        seq: seq + 1,
        clientId: clientId,
        txId: txId,
        ops: ops,
      ).toJson(),
    );
    _log.add(batch);
    _byTx[txId] = batch;
    for (final link in _links.toList()) {
      link._announce(batch);
    }
  }
}

final class MemorySyncTransport implements SyncTransport {
  MemorySyncTransport._(this._hub, this.clientId);

  final MemorySyncHub _hub;

  final String clientId;

  final StreamController<RemoteBatch> _remote =
      StreamController<RemoteBatch>.broadcast(sync: true);
  final StreamController<SyncConnection> _connection =
      StreamController<SyncConnection>.broadcast(sync: true);
  final List<RemoteBatch> _inbox = [];
  final List<_HeldPush> _held = [];
  bool _online = true;
  bool _closed = false;

  bool autoDeliver = true;

  bool holdPushes = false;

  int get inbox => _inbox.length;

  int get heldPushes => _held.length;

  @override
  SyncConnection get state =>
      _online ? SyncConnection.online : SyncConnection.offline;

  @override
  Stream<SyncConnection> get connection => _connection.stream;

  @override
  Stream<RemoteBatch> get remote => _remote.stream;

  set online(bool value) {
    if (_closed || value == _online) return;
    _online = value;
    if (!value) {
      _inbox.clear();
      final held = _held.toList();
      _held.clear();
      for (final h in held) {
        h.done.completeError(const SyncUnavailable());
      }
    }
    _connection.add(state);
  }

  void deliver([int? count]) {
    var left = count ?? _inbox.length;
    while (left-- > 0 && _inbox.isNotEmpty) {
      _remote.add(_inbox.removeAt(0));
    }
  }

  void deliverAt(int index) => _remote.add(_inbox.removeAt(index));

  void dropNext() => _inbox.removeAt(0);

  void releasePushes({int? count, bool loseAnswer = false}) {
    var left = count ?? _held.length;
    while (left-- > 0 && _held.isNotEmpty) {
      final h = _held.removeAt(0);
      try {
        _hub._commit(clientId, h.txId, h.ops);
      } on SyncRejected catch (e) {
        h.done.completeError(e);
        continue;
      }
      if (loseAnswer) {
        h.done.completeError(const SyncUnavailable('answer lost'));
      } else {
        h.done.complete();
      }
    }
  }

  @override
  Future<SyncSnapshot> snapshot() async {
    _requireOnline();
    return _hub._snapshot();
  }

  @override
  Future<List<RemoteBatch>> since(int seq) async {
    _requireOnline();
    return _hub._since(seq);
  }

  @override
  Future<void> push(String txId, List<Op> ops) {
    if (!_online || _closed) {
      return Future<void>.error(const SyncUnavailable());
    }
    if (holdPushes) {
      final held = _HeldPush(txId, List.unmodifiable(ops));
      _held.add(held);
      return held.done.future;
    }
    try {
      _hub._commit(clientId, txId, ops);
    } on SyncRejected catch (e) {
      return Future<void>.error(e);
    }
    return Future<void>.value();
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _hub._links.remove(this);
    await _remote.close();
    await _connection.close();
  }

  void _announce(RemoteBatch batch) {
    if (!_online || _closed) return;
    if (autoDeliver && _inbox.isEmpty) {
      _remote.add(batch);
    } else {
      _inbox.add(batch);
    }
  }

  void _requireOnline() {
    if (!_online || _closed) throw const SyncUnavailable();
  }
}

final class _HeldPush {
  _HeldPush(this.txId, this.ops);

  final String txId;
  final List<Op> ops;
  final Completer<void> done = Completer<void>();
}
