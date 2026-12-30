library;

import 'package:board_core/board_core.dart';

import 'messages.dart';
import 'tree.dart';

const double _insideSlack = 2;

bool isContainerNode(SceneGeometry scene, Node? n) =>
    n is ShapeNode && scene.shapes.resolve(n.shape).isContainer;

bool holdsNodes(SceneGeometry scene, Node? n) =>
    isContainerNode(scene, n) || _carried(scene, n).isNotEmpty;

int deletedWithContents(SceneGeometry scene, Iterable<NodeId> ids) {
  final doc = scene.document;
  final roots = topLevelOf(doc, ids);
  if (!roots.any(
    (r) => isContainerNode(scene, doc.node(r)) && doc.childrenOf(r).isNotEmpty,
  )) {
    return 0;
  }
  return {
    for (final r in roots)
      for (final n in doc.descendantsOf(r, includeSelf: true))
        if (n is! GroupNode) n.id,
  }.length;
}

Set<String> _carried(SceneGeometry scene, Node? n) =>
    n is ShapeNode ? scene.shapes.resolve(n.shape).carries : const {};

NodeId? containerAt(
  Document doc,
  SceneGeometry scene, {
  required NodeId page,
  required NodeId scope,
  required Rect2 box,
  String? shape,
  Set<NodeId> exclude = const {},
}) {
  final at = box.center;
  final area = box.width * box.height;
  NodeId? best;
  var bestArea = double.infinity;
  for (final id in scene.nodesInRect(page, Rect2.fromCenter(at, .01, .01))) {
    final n = doc.node(id);
    if (n is! ShapeNode) continue;
    if (!isContainerNode(scene, n) && !_carries(scene, n, shape, box)) {
      continue;
    }
    if (exclude.contains(id) || doc.isLocked(id)) continue;
    final own = n.w * n.h;
    if (own <= area || own > bestArea) continue;
    if (scopeOf(doc, id) != scope || !_holdsPoint(n, at, 0)) continue;
    best = id;
    bestArea = own;
  }
  return best;
}

bool _carries(SceneGeometry scene, ShapeNode n, String? shape, Rect2 box) {
  if (!_carried(scene, n).contains(shape)) return false;
  final line = timelineOf(scene, n);
  return line != null &&
      (box.center.x - line.center.x).abs() <= box.width / 2 &&
      box.center.y >= line.top &&
      box.center.y <= line.bottom;
}

NodeId? scopeOf(Document doc, NodeId id) {
  for (final a in doc.ancestorsOf(id)) {
    if (a is LayerNode || a is GroupNode) return a.id;
  }
  return null;
}

List<NodeId> looseContents(
  Document doc,
  SceneGeometry scene,
  Iterable<NodeId> ids,
) {
  final moving = <NodeId>{
    for (final id in ids)
      for (final n in doc.descendantsOf(id, includeSelf: true)) n.id,
  };
  final containers = [
    for (final id in moving)
      if (holdsNodes(scene, doc.node(id))) doc.node(id)! as ShapeNode,
  ];
  final found = <NodeId>{};
  final lines = <NodeId>{};
  for (final box in containers) {
    final page = doc.pageOf(box.id)?.id;
    final scope = scopeOf(doc, box.id);
    if (page == null || scope == null) continue;
    final around = {for (final a in doc.ancestorsOf(box.id)) a.id};
    for (final hit in scene.nodesInRect(page, scene.frameOf(box.id))) {
      final id = _unitOf(doc, hit, scope);
      if (moving.contains(id) || found.contains(id)) continue;
      final n = doc.node(id);
      if (n == null || !around.contains(n.parent) || around.contains(id)) {
        continue;
      }
      if (doc.isLocked(id)) continue;
      final frame = scene.frameOf(id);
      if (isContainerNode(scene, box)
          ? !_holdsRect(box, frame)
          : n is! ShapeNode || !_carries(scene, box, n.shape, frame)) {
        continue;
      }
      (n is ConnectorNode ? lines : found).add(id);
    }
  }
  if (found.isEmpty && lines.isEmpty) return const [];
  for (final id in found) {
    for (final n in doc.descendantsOf(id, includeSelf: true)) {
      moving.add(n.id);
    }
  }
  for (final id in lines) {
    final c = doc.node(id)! as ConnectorNode;
    final ends = [c.from, c.to];
    if (ends.every((e) => e is BoundEndpoint)) continue;
    if (ends.any((e) => e is BoundEndpoint && !moving.contains(e.node))) {
      continue;
    }
    found.add(id);
  }
  return found.toList()..sort((a, b) => compareZ(doc, a, b));
}

NodeId? containerOfLine(
  Document doc,
  SceneGeometry scene,
  Endpoint from,
  Endpoint to, {
  required NodeId page,
  required NodeId scope,
  Map<NodeId, NodeId> parents = const {},
}) {
  if (from is! BoundEndpoint && to is! BoundEndpoint) {
    final box = Rect2.fromPoints([from.fallback, to.fallback]);
    return containerAt(doc, scene, page: page, scope: scope, box: box);
  }
  List<NodeId> around(Endpoint e) {
    final out = <NodeId>[];
    if (e is! BoundEndpoint) return out;
    var id = parents[e.node] ?? doc.node(e.node)?.parent;
    while (id != null && id != scope) {
      if (isContainerNode(scene, doc.node(id))) out.add(id);
      id = parents[id] ?? doc.node(id)?.parent;
    }
    return id == null ? const [] : out;
  }

  bool holds(NodeId box, Endpoint e, List<NodeId> own) => e is BoundEndpoint
      ? own.contains(box)
      : _holdsPoint(doc.node(box)! as ShapeNode, e.fallback, 0);

  final a = around(from), b = around(to);
  for (final id in from is BoundEndpoint ? a : b) {
    if (holds(id, from, a) && holds(id, to, b)) return id;
  }
  return null;
}

NodeId? homeOf(Document doc, SceneGeometry scene, NodeId id) {
  final n = doc.node(id);
  final page = doc.pageOf(id)?.id;
  final scope = scopeOf(doc, id);
  if (n == null || page == null || scope == null) return null;
  if (n is ConnectorNode || !_hasOwnPlace(doc, scene, n)) return null;
  if (n is GroupNode && doc.childrenOf(id).isEmpty) return null;
  return containerAt(
        doc,
        scene,
        page: page,
        scope: scope,
        box: scene.frameOf(id),
        shape: n is ShapeNode ? n.shape : null,
        exclude: {
          for (final d in doc.descendantsOf(id, includeSelf: true)) d.id,
        },
      ) ??
      scope;
}

bool _hasOwnPlace(Document doc, SceneGeometry scene, Node n) {
  final p = doc.node(n.parent ?? NodeId.root);
  return p is LayerNode || holdsNodes(scene, p);
}

List<Op> settleOps(Document doc, SceneGeometry scene, Iterable<NodeId> moved) {
  final parents = <NodeId, NodeId>{};
  final lines = <NodeId>{};
  for (final id in moved.toSet()) {
    for (final d in doc.descendantsOf(id, includeSelf: true)) {
      if (d is ConnectorNode) lines.add(d.id);
      for (final c in doc.connectorsAttachedTo(d.id)) {
        lines.add(c.id);
      }
    }
    final n = doc.node(id);
    if (n == null || n is ConnectorNode) continue;
    final home = homeOf(doc, scene, id);
    if (home != null && home != n.parent) parents[id] = home;
  }
  for (final id in lines) {
    final c = doc.node(id);
    final page = doc.pageOf(id)?.id;
    final scope = scopeOf(doc, id);
    if (c is! ConnectorNode || page == null || scope == null) continue;
    if (!_hasOwnPlace(doc, scene, c)) continue;
    final home =
        containerOfLine(
          doc,
          scene,
          c.from,
          c.to,
          page: page,
          scope: scope,
          parents: parents,
        ) ??
        scope;
    if (home != c.parent) parents[id] = home;
  }
  final homes = <NodeId, List<NodeId>>{};
  final ids = parents.keys.toList()..sort((a, b) => compareZ(doc, a, b));
  for (final id in ids) {
    (homes[parents[id]!] ??= []).add(id);
  }
  final ops = <Op>[];
  for (final MapEntry(key: home, value: ids) in homes.entries) {
    final first = doc.orderAtEnd(home);
    final keys = [
      first,
      ...FractionalIndex.nBetween(first, null, ids.length - 1),
    ];
    for (var i = 0; i < ids.length; i++) {
      ops.add(UpdateOp(ids[i], {K.parent: home.value, K.order: keys[i]}));
    }
  }
  return ops;
}

NodeId _unitOf(Document doc, NodeId id, NodeId scope) {
  var unit = id;
  for (final a in doc.ancestorsOf(id)) {
    if (a.id == scope || a is! GroupNode) break;
    unit = a.id;
  }
  return unit;
}

bool _holdsRect(ShapeNode box, Rect2 r) => [
  Vec2(r.left, r.top),
  Vec2(r.right, r.top),
  Vec2(r.right, r.bottom),
  Vec2(r.left, r.bottom),
].every((p) => _holdsPoint(box, p, _insideSlack));

bool _holdsPoint(ShapeNode n, Vec2 p, double slack) {
  final local = n.toPage.inverted()?.apply(p);
  return local != null &&
      local.x >= -slack &&
      local.x <= n.w + slack &&
      local.y >= -slack &&
      local.y <= n.h + slack;
}
