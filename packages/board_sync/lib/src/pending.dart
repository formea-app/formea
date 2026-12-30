library;

import 'package:board_core/board_core.dart';

final class PendingTx {
  PendingTx({
    required this.txId,
    required List<Op> ops,
    required List<Op> inverse,
    this.label = '',
    Set<NodeId> also = const {},
  }) : ops = List.unmodifiable(ops),
       inverse = List.unmodifiable(inverse),
       also = Set.unmodifiable(also);

  factory PendingTx.fromJson(Json json) {
    final txId = json['tx'];
    final ops = json['ops'];
    final inverse = json['inverse'];
    final label = json['label'];
    final also = json['also'];
    if (txId is! String || ops is! List || inverse is! List) {
      throw FormatException('Not a pending transaction', json);
    }
    return PendingTx(
      txId: txId,
      ops: _ops(ops),
      inverse: _ops(inverse),
      label: label is String ? label : '',
      also: {
        if (also is List)
          for (final id in also)
            if (id is String) NodeId(id),
      },
    );
  }

  final String txId;

  final List<Op> ops;

  List<Op> inverse;

  final String label;

  final Set<NodeId> also;

  bool sent = false;

  Json toJson() => {
    'tx': txId,
    'label': label,
    'ops': [for (final op in ops) op.toJson()],
    'inverse': [for (final op in inverse) op.toJson()],
    if (also.isNotEmpty) 'also': [for (final id in also) id.value],
  };

  static List<Op> _ops(List<Object?> raw) => [
    for (final op in raw)
      if (op is Map<String, Object?>)
        Op.fromJson(op)
      else
        throw FormatException('Not an op', op),
  ];
}

final class SyncQueueState {
  SyncQueueState({required this.lastSeq, required Iterable<PendingTx> pending})
    : pending = List.unmodifiable(pending);

  factory SyncQueueState.fromJson(Json json) {
    final lastSeq = json['seq'];
    final pending = json['pending'];
    if (lastSeq is! int || pending is! List) {
      throw FormatException('Not a sync queue', json);
    }
    return SyncQueueState(
      lastSeq: lastSeq,
      pending: [
        for (final p in pending)
          if (p is Map<String, Object?>)
            PendingTx.fromJson(p)
          else
            throw FormatException('Not a pending transaction', p),
      ],
    );
  }

  final int lastSeq;

  final List<PendingTx> pending;

  Json toJson() => {
    'seq': lastSeq,
    'pending': [for (final p in pending) p.toJson()],
  };
}

final class Draft {
  final Map<NodeId, Map<String, Object?>> _base = {};
  final Map<NodeId, Map<String, Object?>> _latest = {};

  bool get isEmpty => _latest.isEmpty;

  Iterable<NodeId> get ids => _latest.keys;

  bool get reparents => _latest.values.any((p) => p.containsKey(K.parent));

  void absorb(ChangeSet changes) {
    for (final MapEntry(key: id, value: change) in changes.updated.entries) {
      final base = _base[id] ??= {};
      final latest = _latest[id] ??= {};
      for (final key in change.keys) {
        base.putIfAbsent(key, () => change.before.props[key]);
        latest[key] = change.after.props[key];
      }
    }
  }

  void release(ChangeSet changes) {
    for (final id in changes.deleted.keys) {
      _base.remove(id);
      _latest.remove(id);
    }
    for (final MapEntry(key: id, value: change) in changes.updated.entries) {
      final latest = _latest[id];
      if (latest == null) continue;
      change.keys.forEach(latest.remove);
      change.keys.forEach(_base[id]!.remove);
      if (latest.isEmpty) {
        _latest.remove(id);
        _base.remove(id);
      }
    }
  }

  List<Op> baseOps() => [
    for (final MapEntry(key: id, value: patch) in _base.entries)
      if (patch.isNotEmpty) UpdateOp(id, patch),
  ];

  List<Op> latestOps({List<Op> covered = const []}) {
    final gone = <NodeId>{};
    final set = <NodeId, Set<String>>{};
    for (final op in covered) {
      switch (op) {
        case UpdateOp():
          (set[op.id] ??= {}).addAll(op.patch.keys);
        case CreateOp() || DeleteOp():
          gone.add(op.id);
      }
    }
    final out = <Op>[];
    for (final MapEntry(key: id, value: patch) in _latest.entries) {
      if (gone.contains(id)) continue;
      final skip = set[id];
      final rest = {
        for (final e in patch.entries)
          if (skip == null || !skip.contains(e.key)) e.key: e.value,
      };
      if (rest.isNotEmpty) out.add(UpdateOp(id, rest));
    }
    return out;
  }

  void rebase(Document document) {
    for (final id in _latest.keys.toList()) {
      final node = document.node(id);
      if (node == null) {
        _latest.remove(id);
        _base.remove(id);
        continue;
      }
      _base[id] = {for (final key in _latest[id]!.keys) key: node.props[key]};
    }
  }
}
