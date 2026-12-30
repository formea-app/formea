library;

import 'package:board_core/board_core.dart';

import 'outside_limits.dart';

Object? cleanJson(Object? value, [int depth = 0]) {
  switch (value) {
    case null || bool() || String():
      return value;
    case final num n:
      return n.isFinite ? n : null;
    case final List<Object?> list:
      if (depth >= OutsideLimits.maxJsonDepth) return null;
      return [
        for (final e in list)
          if (cleanJson(e, depth + 1) case final Object kept) kept,
      ];
    case final Map<Object?, Object?> map:
      if (depth >= OutsideLimits.maxJsonDepth) return null;
      return <String, Object?>{
        for (final MapEntry(:key, :value) in map.entries)
          if (key is String)
            if (cleanJson(value, depth + 1) case final Object kept) key: kept,
      };
    default:
      return null;
  }
}

List<Json> cleanNodeList(List<Object?> values) => [
  for (final v in values)
    if (cleanJson(v) case final Json node when Node.tryFromJson(node) != null)
      node,
];

Rect2? nodeJsonBounds(Iterable<Json> nodes) {
  Rect2? out;
  for (final json in nodes) {
    final r = switch (Node.tryFromJson(json)) {
      final BoxedNode n => n.toPage.applyToRect(Rect2.fromLTWH(0, 0, n.w, n.h)),
      final ConnectorNode n => Rect2.fromPoints([
        n.from.fallback,
        n.to.fallback,
        ...n.points,
      ]),
      _ => null,
    };
    if (r == null || !_finiteRect(r)) continue;
    out = out == null ? r : out.union(r);
  }
  return out;
}

bool _finiteRect(Rect2 r) =>
    r.left.isFinite && r.top.isFinite && r.right.isFinite && r.bottom.isFinite;

Json translateNodeJson(Json node, double dx, double dy) {
  if (dx == 0 && dy == 0) return node;
  final patch = switch (Node.tryFromJson(node)) {
    final BoxedNode n => <String, Object?>{
      K.x: jsonNum(n.x + dx),
      K.y: jsonNum(n.y + dy),
    },
    final ConnectorNode n => <String, Object?>{
      K.from: _moveEnd(n.from, dx, dy).toJson(),
      K.to: _moveEnd(n.to, dx, dy).toJson(),
      if (n.points.isNotEmpty)
        K.points: [
          for (final p in n.points) [jsonNum(p.x + dx), jsonNum(p.y + dy)],
        ],
    },
    _ => const <String, Object?>{},
  };
  return patch.isEmpty ? node : {...node, ...patch};
}

Endpoint _moveEnd(Endpoint e, double dx, double dy) => switch (e) {
  FreeEndpoint(:final point) => FreeEndpoint(point + Vec2(dx, dy)),
  BoundEndpoint() => e.withFallback(e.fallback + Vec2(dx, dy)),
};

Json renameNodeJson(Json node, Map<String, String> renames) {
  if (renames.isEmpty) return node;
  final out = {...node};
  String? renamed(Object? id) => id is String ? renames[id] : null;
  if (renamed(node[K.id]) case final String id) out[K.id] = id;
  if (renamed(node[K.parent]) case final String parent) out[K.parent] = parent;
  if (Node.tryFromJson(node) case final ConnectorNode c) {
    for (final (key, end) in [(K.from, c.from), (K.to, c.to)]) {
      if (end case BoundEndpoint(:final node, :final anchor, :final fallback)) {
        if (renames[node.value] case final String target) {
          out[key] = BoundEndpoint(
            NodeId(target),
            anchor: anchor,
            fallback: fallback,
          ).toJson();
        }
      }
    }
  }
  return out;
}

bool isFiniteJson(Object? value) => switch (value) {
  final num n => n.isFinite,
  final List<Object?> list => list.every(isFiniteJson),
  final Map<Object?, Object?> map => map.values.every(isFiniteJson),
  _ => true,
};
