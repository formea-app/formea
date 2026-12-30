library;

import 'package:board_core/board_core.dart';

import 'contents.dart';
import 'tree.dart';

List<Op> deleteOps(Document doc, SceneGeometry scene, Iterable<NodeId> ids) {
  final roots = topLevelOf(doc, ids);
  final doomed = <NodeId>{};
  for (final r in roots) {
    for (final n in doc.descendantsOf(r, includeSelf: true)) {
      doomed.add(n.id);
    }
  }
  return [..._freeEnds(doc, scene, doomed), for (final r in roots) DeleteOp(r)];
}

List<Op> _freeEnds(Document doc, SceneGeometry scene, Set<NodeId> doomed) {
  final ops = <Op>[];
  final freed = <NodeId>{};
  for (final id in doomed) {
    for (final c in doc.connectorsAttachedTo(id)) {
      if (doomed.contains(c.id) || !freed.add(c.id)) continue;
      Endpoint end(Endpoint e, bool start) =>
          e is BoundEndpoint && doomed.contains(e.node)
          ? FreeEndpoint(
              doc.isAttached(c.id)
                  ? scene.endpointPosition(c.id, start: start)
                  : e.fallback,
            )
          : e;
      ops.add(
        UpdateOp(c.id, {
          K.from: end(c.from, true).toJson(),
          K.to: end(c.to, false).toJson(),
        }),
      );
    }
  }
  return ops;
}

List<Op> groupOps(Document doc, List<NodeId> ids, NodeId groupId) {
  final members = topLevelOf(doc, ids)..sort((a, b) => compareZ(doc, a, b));
  if (members.length < 2) return const [];
  final top = doc.node(members.last)!;
  final parent = top.parent!;
  final siblings = doc.childrenOf(parent);
  final i = siblings.indexWhere((n) => n.id == top.id);
  final next = i + 1 < siblings.length ? siblings[i + 1].order : null;
  final order = _between(top.order, next);
  final keys = FractionalIndex.nBetween(null, null, members.length);
  return [
    CreateOp(
      groupId,
      NodeKind.group,
      Props(GroupNode.createProps(parent: parent, order: order)),
    ),
    for (var k = 0; k < members.length; k++)
      UpdateOp(members[k], {K.parent: groupId.value, K.order: keys[k]}),
  ];
}

List<Op> ungroupOps(Document doc, SceneGeometry scene, NodeId groupId) {
  final g = doc.node(groupId);
  if (g == null || !comesApart(doc, scene, groupId) || g.parent == null) {
    return const [];
  }
  final parent = g.parent!;
  final children = doc.childrenOf(groupId);
  final siblings = doc.childrenOf(parent);
  final i = siblings.indexWhere((n) => n.id == groupId);
  final prev = i > 0 ? siblings[i - 1].order : null;
  final next = i + 1 < siblings.length ? siblings[i + 1].order : null;
  final ops = <Op>[];
  if (children.isNotEmpty) {
    final List<String> keys;
    if ((prev == null || next == null || prev.compareTo(next) < 0) &&
        (prev == null || FractionalIndex.isValid(prev)) &&
        (next == null || FractionalIndex.isValid(next))) {
      keys = FractionalIndex.nBetween(prev, next, children.length);
    } else {
      keys = FractionalIndex.nBetween(prev, null, children.length);
    }
    for (var k = 0; k < children.length; k++) {
      ops.add(
        UpdateOp(children[k].id, {K.parent: parent.value, K.order: keys[k]}),
      );
    }
  }
  ops
    ..addAll(_freeEnds(doc, scene, {groupId}))
    ..add(DeleteOp(groupId));
  return ops;
}

bool comesApart(Document doc, SceneGeometry scene, NodeId id) {
  final n = doc.node(id);
  return n is GroupNode ||
      isContainerNode(scene, n) && doc.childrenOf(id).isNotEmpty;
}

enum ZMove { forward, front, backward, back }

List<Op> zOrderOps(Document doc, Iterable<NodeId> ids, ZMove move) {
  final ops = <Op>[];
  for (final entry in byParent(doc, topLevelOf(doc, ids)).entries) {
    final selected = entry.value.toSet();
    final seq = [for (final n in doc.childrenOf(entry.key)) n.id];
    final before = List<NodeId>.of(seq);
    switch (move) {
      case ZMove.front:
        seq
          ..removeWhere(selected.contains)
          ..addAll(before.where(selected.contains));
      case ZMove.back:
        seq
          ..removeWhere(selected.contains)
          ..insertAll(0, before.where(selected.contains));
      case ZMove.forward:
        for (var i = seq.length - 2; i >= 0; i--) {
          if (selected.contains(seq[i]) && !selected.contains(seq[i + 1])) {
            final t = seq[i];
            seq[i] = seq[i + 1];
            seq[i + 1] = t;
          }
        }
      case ZMove.backward:
        for (var i = 1; i < seq.length; i++) {
          if (selected.contains(seq[i]) && !selected.contains(seq[i - 1])) {
            final t = seq[i];
            seq[i] = seq[i - 1];
            seq[i - 1] = t;
          }
        }
    }
    var same = true;
    for (var i = 0; i < seq.length; i++) {
      if (seq[i] != before[i]) same = false;
    }
    if (same) continue;
    final keys = orderKeysFor(doc, seq, selected);
    for (final e in keys.entries) {
      ops.add(UpdateOp(e.key, {K.order: e.value}));
    }
  }
  return ops;
}

bool canMoveZ(Document doc, Iterable<NodeId> ids, ZMove move) =>
    zOrderOps(doc, ids, move).isNotEmpty;

String _between(String a, String? b) {
  if (!FractionalIndex.isValid(a)) return FractionalIndex.between(null, b);
  if (b != null && (a.compareTo(b) >= 0 || !FractionalIndex.isValid(b))) {
    return FractionalIndex.between(a, null);
  }
  return FractionalIndex.between(a, b);
}
