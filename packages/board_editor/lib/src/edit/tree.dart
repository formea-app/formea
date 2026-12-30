library;

import 'package:board_core/board_core.dart';

List<NodeId> topLevelOf(Document doc, Iterable<NodeId> ids) {
  final set = ids.toSet();
  final out = <NodeId>[];
  for (final id in ids) {
    if (!doc.contains(id)) continue;
    if (doc.ancestorsOf(id).any((a) => set.contains(a.id))) continue;
    if (!out.contains(id)) out.add(id);
  }
  return out;
}

bool isContentNode(Node n) => switch (n) {
  ShapeNode() ||
  ConnectorNode() ||
  InkNode() ||
  ImageNode() ||
  GroupNode() => true,
  UnknownNode() => true,
  _ => false,
};

int compareZ(Document doc, NodeId a, NodeId b) {
  try {
    return doc.compareZ(a, b);
  } on ArgumentError {
    return 0;
  }
}

bool isBindable(Node n) => n is ShapeNode || n is ImageNode;

NodeId? layerOf(Document doc, NodeId id) {
  final n = doc.node(id);
  if (n is LayerNode) return id;
  for (final a in doc.ancestorsOf(id)) {
    if (a is LayerNode) return a.id;
  }
  return null;
}

Map<NodeId, String> orderKeysFor(
  Document doc,
  List<NodeId> sequence,
  Set<NodeId> moved,
) {
  String orderOf(NodeId id) => doc.node(id)?.order ?? '';
  final out = <NodeId, String>{};
  var i = 0;
  String? lastKept;
  while (i < sequence.length) {
    final id = sequence[i];
    if (!moved.contains(id)) {
      lastKept = orderOf(id);
      i++;
      continue;
    }
    var j = i;
    while (j < sequence.length && moved.contains(sequence[j])) {
      j++;
    }
    final hi = j < sequence.length ? orderOf(sequence[j]) : null;
    final lo = lastKept;
    final valid =
        (lo == null || FractionalIndex.isValid(lo)) &&
        (hi == null || FractionalIndex.isValid(hi)) &&
        (lo == null || hi == null || lo.compareTo(hi) < 0);
    if (!valid) return _renumber(sequence);
    final keys = FractionalIndex.nBetween(lo, hi, j - i);
    for (var k = i; k < j; k++) {
      out[sequence[k]] = keys[k - i];
    }
    i = j;
  }
  return out;
}

Map<NodeId, String> _renumber(List<NodeId> sequence) {
  final keys = FractionalIndex.nBetween(null, null, sequence.length);
  return {for (var i = 0; i < sequence.length; i++) sequence[i]: keys[i]};
}

Map<NodeId, List<NodeId>> byParent(Document doc, Iterable<NodeId> ids) {
  final out = <NodeId, List<NodeId>>{};
  for (final id in ids) {
    final p = doc.node(id)?.parent;
    if (p == null) continue;
    (out[p] ??= []).add(id);
  }
  return out;
}
