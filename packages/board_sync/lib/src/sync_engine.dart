library;

import 'dart:async';

import 'package:board_core/board_core.dart';

import 'outgoing.dart';
import 'pending.dart';
import 'sync_transport.dart';
import 'sync_types.dart';

final class SyncStatus {
  const SyncStatus({
    required this.connection,
    required this.pending,
    required this.lastSeq,
    required this.stale,
  });

  final SyncConnection connection;

  final int pending;

  final int lastSeq;

  final bool stale;

  bool get isSynced =>
      connection == SyncConnection.online && pending == 0 && !stale;
}

final class SyncRejection {
  const SyncRejection({required this.label, required this.reason});

  final String label;

  final String reason;
}

final class SyncEngine {
  SyncEngine({
    required this.document,
    required this.transport,
    required this.clientId,
    int lastSeq = 0,
    SyncQueueState? resume,
    String Function()? newTxId,
    this.filter,
  }) : _lastSeq = resume?.lastSeq ?? lastSeq,
       _newTxId = newTxId ?? _randomTxIds() {
    if (resume != null) _pending.addAll(resume.pending);
  }

  static Future<SyncEngine> join({
    required SyncTransport transport,
    required String clientId,
    IdGenerator? ids,
    String Function()? newTxId,
  }) async {
    final snapshot = await transport.snapshot();
    return SyncEngine(
      document: Document.fromNodes(snapshot.nodes, ids: ids),
      transport: transport,
      clientId: clientId,
      lastSeq: snapshot.seq,
      newTxId: newTxId,
    )..start();
  }

  final Document document;

  final SyncTransport transport;

  final String clientId;

  final OutgoingFilter? filter;

  final String Function() _newTxId;
  final List<PendingTx> _pending = [];
  final Map<String, Draft> _drafts = {};
  final Map<int, RemoteBatch> _ahead = {};
  final Emitter<SyncStatus> _changes = Emitter<SyncStatus>();
  final Emitter<SyncRejection> _rejections = Emitter<SyncRejection>();

  int _lastSeq;
  bool _started = false;
  bool _disposed = false;
  bool _stale = false;
  bool _pushing = false;
  bool _catchingUp = false;
  bool _applying = false;
  void Function()? _unlisten;
  StreamSubscription<RemoteBatch>? _remoteSub;
  StreamSubscription<SyncConnection>? _connectionSub;

  int get lastSeq => _lastSeq;

  List<PendingTx> get pending => List.unmodifiable(_pending);

  SyncStatus get status => SyncStatus(
    connection: transport.state,
    pending: _pending.length,
    lastSeq: _lastSeq,
    stale: _stale,
  );

  Emitter<SyncStatus> get changes => _changes;

  Emitter<SyncRejection> get rejections => _rejections;

  SyncQueueState get queueState =>
      SyncQueueState(lastSeq: _lastSeq, pending: _pending);

  void start() {
    if (_started || _disposed) return;
    _started = true;
    _unlisten = document.changes.listen(_onDocumentChange);
    _remoteSub = transport.remote.listen(_receive);
    _connectionSub = transport.connection.listen(_onConnection);
    if (transport.state == SyncConnection.online) unawaited(_catchUp());
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _unlisten?.call();
    await _remoteSub?.cancel();
    await _connectionSub?.cancel();
    _changes.dispose();
    _rejections.dispose();
  }

  Future<void> retry() => _catchUp();

  void _onDocumentChange(DocumentChange change) {
    if (_applying) return;
    final tx = change.transaction;
    if (tx.origin == TxOrigin.remote || tx.origin == TxOrigin.load) return;
    if (change.changes.isEmpty) return;

    final key = tx.mergeKey ?? '';
    if (tx.interim && tx.ops.every((op) => op is UpdateOp)) {
      (_drafts[key] ??= Draft()).absorb(change.changes);
      return;
    }

    final draft = tx.mergeKey == null ? null : _drafts.remove(key);
    for (final other in _drafts.values) {
      other.release(change.changes);
    }
    _drafts.removeWhere((_, d) => d.isEmpty);
    final ops = [...?draft?.latestOps(covered: tx.ops), ...tx.ops];
    final besides = filter?.besides(document, ops) ?? const [];
    _pending.add(
      PendingTx(
        txId: _newTxId(),
        ops: ops,
        inverse: [...change.changes.inverse, ...?draft?.baseOps()],
        label: tx.label,
        also: besides.firstOrNull ?? const {},
      ),
    );
    besides.skip(1).forEach(_queueAlso);
    _notify();
    scheduleMicrotask(_pump);
  }

  void _queueAlso(Set<NodeId> nodes) => _pending.add(
    PendingTx(txId: _newTxId(), ops: const [], inverse: const [], also: nodes),
  );

  void _confirmed(RemoteBatch batch) {
    final again = filter?.confirmed(document, batch.ops) ?? const [];
    if (again.isEmpty) return;
    again.forEach(_queueAlso);
    scheduleMicrotask(_pump);
  }

  void _pump() {
    if (_disposed || _pushing || _catchingUp || _stale) return;
    if (transport.state != SyncConnection.online) return;
    PendingTx? next;
    for (final p in _pending) {
      if (!p.sent) {
        next = p;
        break;
      }
    }
    if (next == null) return;
    final tx = next;
    _pushing = true;
    tx.sent = true;
    transport
        .push(tx.txId, filter?.outgoing(document, tx.ops, tx.also) ?? tx.ops)
        .then(
          (_) {
            _pushing = false;
            _pump();
          },
          onError: (Object error) {
            _pushing = false;
            if (_disposed) return;
            if (error is SyncRejected) {
              _reject(tx, error.reason);
              _pump();
            } else {
              tx.sent = false;
            }
          },
        );
  }

  void _reject(PendingTx tx, String reason) {
    if (!_pending.contains(tx)) return;
    _rebuild(() => _pending.remove(tx));
    _rejections.emit(SyncRejection(label: tx.label, reason: reason));
    _notify();
  }

  void _onConnection(SyncConnection state) {
    if (_disposed) return;
    if (state == SyncConnection.online) {
      unawaited(_catchUp());
    } else {
      for (final p in _pending) {
        p.sent = false;
      }
    }
    _notify();
  }

  Future<void> _catchUp() async {
    if (_disposed || _catchingUp || _stale) return;
    _catchingUp = true;
    try {
      final missed = await transport.since(_lastSeq);
      if (_disposed) return;
      missed.forEach(_receive);
    } on SyncLogTruncated {
      _stale = true;
      _notify();
    } on SyncUnavailable {
    } finally {
      _catchingUp = false;
    }
    _pump();
  }

  void _receive(RemoteBatch batch) {
    if (_disposed || _stale) return;
    if (document.isApplying) {
      scheduleMicrotask(() => _receive(batch));
      return;
    }
    if (batch.seq <= _lastSeq) return;
    if (batch.seq > _lastSeq + 1) {
      _ahead[batch.seq] = batch;
      unawaited(_catchUp());
      return;
    }
    RemoteBatch? next = batch;
    while (next != null) {
      _integrate(next);
      _lastSeq = next.seq;
      next = _ahead.remove(_lastSeq + 1);
    }
    _ahead.removeWhere((seq, _) => seq <= _lastSeq);
    _notify();
  }

  void _integrate(RemoteBatch batch) {
    final own = batch.clientId == clientId
        ? _pending.indexWhere((p) => p.txId == batch.txId)
        : -1;
    if (own == 0) {
      _pending.removeAt(0);
      _confirmed(batch);
      return;
    }
    if (own > 0) {
      _rebuild(() {
        _pending.removeAt(own);
        _apply(batch.ops);
      });
      _confirmed(batch);
      return;
    }
    if ((_pending.isEmpty && _drafts.isEmpty) || _commutes(batch.ops)) {
      _apply(batch.ops);
      return;
    }
    _rebuild(() => _apply(batch.ops));
  }

  bool _commutes(List<Op> ops) {
    final mine = <NodeId>{};
    for (final p in _pending) {
      for (final op in p.ops) {
        if (op is DeleteOp || _reparents(op)) return false;
        mine.add(op.id);
      }
      for (final op in p.inverse) {
        if (_reparents(op)) return false;
        mine.add(op.id);
      }
    }
    for (final d in _drafts.values) {
      if (d.reparents) return false;
      mine.addAll(d.ids);
    }
    return ops.every(
      (op) => op is! DeleteOp && !_reparents(op) && !mine.contains(op.id),
    );
  }

  static bool _reparents(Op op) =>
      op is UpdateOp && op.patch.containsKey(K.parent);

  void _rebuild(void Function() body) {
    final drafts = _drafts.values.toList();
    for (final d in drafts.reversed) {
      _apply(d.baseOps());
    }
    for (final p in _pending.reversed) {
      _apply(p.inverse);
    }
    body();
    for (final p in _pending) {
      p.inverse = _apply(p.ops).inverse;
    }
    for (final d in drafts) {
      d.rebase(document);
      _apply(d.latestOps());
    }
    _drafts.removeWhere((_, d) => d.isEmpty);
  }

  ChangeSet _apply(List<Op> ops) {
    if (ops.isEmpty) return ChangeSet.empty;
    _applying = true;
    try {
      return document.apply(Transaction(ops, origin: TxOrigin.remote));
    } finally {
      _applying = false;
    }
  }

  void _notify() {
    if (_disposed) return;
    _changes.emit(status);
  }

  static String Function() _randomTxIds() {
    final ids = RandomIdGenerator();
    return () => ids.next().value;
  }
}
