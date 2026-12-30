library;

import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart' show withoutReplaced;
import 'package:board_sync/board_sync.dart';

const int serverBatchBytes = 65536;

const int maxBatchBytes = 60000;

int jsonbBytes(Object? value) {
  final compact = utf8.encode(jsonEncode(value)).length;
  return compact + _jsonbSpaces(value);
}

int _jsonbSpaces(Object? v) {
  if (v is Map) {
    var n = v.isEmpty ? 0 : 2 * v.length - 1;
    for (final x in v.values) {
      n += _jsonbSpaces(x);
    }
    return n;
  }
  if (v is List) {
    var n = v.isEmpty ? 0 : v.length - 1;
    for (final x in v) {
      n += _jsonbSpaces(x);
    }
    return n;
  }
  return 0;
}

List<List<Op>> uploadBatches(Document document, {int limit = maxBatchBytes}) {
  final blankRoot = Document.blank().root.props;
  final root = document.root.props;
  final leaving = {for (final n in withoutReplaced(document.allNodes)) n.id: n};
  final ops = <Op>[
    UpdateOp(NodeId.root, {
      for (final k in blankRoot.keys)
        if (!root.has(k)) k: null,
      for (final k in root.keys)
        if (k != K.parent && k != K.order) k: root[k],
    }),
  ];
  void create(NodeId id) =>
      ops.add(CreateOp(id, leaving[id]!.kind, leaving[id]!.props));
  final seen = <NodeId>{NodeId.root};
  void visit(NodeId parent) {
    for (final n in document.childrenOf(parent)) {
      if (!seen.add(n.id)) continue;
      create(n.id);
      visit(n.id);
    }
  }

  visit(NodeId.root);
  for (final n in document.allNodes) {
    if (seen.add(n.id)) create(n.id);
  }
  return chunkOps(ops, limit: limit);
}

List<List<Op>> chunkOps(List<Op> ops, {int limit = maxBatchBytes}) {
  final out = <List<Op>>[];
  var run = <Op>[];
  var size = 2;
  for (final op in ops) {
    final own = jsonbBytes(op.toJson());
    if (run.isNotEmpty && size + 2 + own > limit) {
      out.add(run);
      run = <Op>[];
      size = 2;
    }
    size += (run.isEmpty ? 0 : 2) + own;
    run.add(op);
  }
  if (run.isNotEmpty) out.add(run);
  return out;
}

const NodeId placeholderPage = NodeId('cloud-replay-page');

const NodeId placeholderLayer = NodeId('cloud-replay-layer');

Document replayBoard(Iterable<RemoteBatch> batches, {IdGenerator? ids}) {
  final doc = Document.blank(ids: _FixedIds());
  for (final b in batches) {
    doc.apply(Transaction(b.ops, origin: TxOrigin.remote));
  }
  final hasOwnPage = doc.pages.any((p) => p.id != placeholderPage);
  final nodes = [
    for (final n in doc.allNodes)
      if (!(hasOwnPage &&
          (n.id == placeholderPage || n.id == placeholderLayer)))
        n,
  ];
  return Document.fromNodes(nodes, ids: ids);
}

final class _FixedIds implements IdGenerator {
  int _n = 0;

  @override
  NodeId next() => switch (_n++) {
    0 => placeholderPage,
    1 => placeholderLayer,
    _ => RandomIdGenerator().next(),
  };
}

final RegExp _assetPattern = RegExp(r'^[0-9a-f]{64}$');

Set<String> assetIdsIn(Iterable<Op> ops) {
  final out = <String>{};
  void walk(Object? v) {
    switch (v) {
      case final String s when _assetPattern.hasMatch(s):
        out.add(s);
      case final Map<String, Object?> m:
        m.values.forEach(walk);
      case final List<Object?> l:
        l.forEach(walk);
    }
  }

  for (final op in ops) {
    switch (op) {
      case CreateOp(:final props):
        walk(props.toJson());
      case UpdateOp(:final patch):
        walk(patch);
      case DeleteOp():
    }
  }
  return out;
}
