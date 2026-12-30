library;

import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart' show customShapeAssetOf;

final class ClipboardPayload {
  ClipboardPayload({required List<Json> nodes, List<String> assets = const []})
    : nodes = List.unmodifiable(nodes),
      assets = List.unmodifiable(assets);

  static const int version = 1;

  static const String marker = 'boardClipboard';

  final List<Json> nodes;

  final List<String> assets;

  bool get isEmpty => nodes.isEmpty;

  Json toJson() => {marker: version, 'nodes': nodes, 'assets': assets};

  String toJsonString() => jsonEncode(toJson());

  static ClipboardPayload? tryParse(String text) {
    final trimmed = text.trimLeft();
    if (!trimmed.startsWith('{')) return null;
    try {
      return fromJson(jsonDecode(trimmed));
    } on FormatException {
      return null;
    }
  }

  static ClipboardPayload? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final v = json[marker];
    if (v is! num || v.toInt() != version) return null;
    final rawNodes = json['nodes'];
    if (rawNodes is! List<Object?>) return null;
    final rawAssets = json['assets'];
    return ClipboardPayload(
      nodes: [
        for (final n in rawNodes)
          if (n is Map<String, Object?>) n,
      ],
      assets: [
        if (rawAssets is List<Object?>)
          for (final a in rawAssets)
            if (a is String) a,
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClipboardPayload && jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => jsonHash(toJson());
}

ClipboardPayload buildPayload(
  Document doc,
  Iterable<NodeId> roots, {
  SceneGeometry? scene,
}) {
  final nodes = <Json>[];
  final assets = <String>{};
  for (final id in roots) {
    for (final n in doc.descendantsOf(id, includeSelf: true)) {
      if (scene != null && n is ConnectorNode && doc.isAttached(n.id)) {
        Endpoint fresh(Endpoint e, bool start) => switch (e) {
          BoundEndpoint() => e.withFallback(
            scene.endpointPosition(n.id, start: start),
          ),
          FreeEndpoint() => e,
        };
        nodes.add(
          n.patched({
            K.from: fresh(n.from, true).toJson(),
            K.to: fresh(n.to, false).toJson(),
          }).toJson(),
        );
      } else {
        nodes.add(n.toJson());
      }
      if (n is ImageNode && n.asset != null) assets.add(n.asset!);
      if (n is ShapeNode) {
        if (customShapeAssetOf(n.shape) case final asset?) assets.add(asset);
      }
    }
  }
  return ClipboardPayload(nodes: nodes, assets: assets.toList());
}

const Set<String> _pasteableKinds = {
  NodeKind.group,
  NodeKind.shape,
  NodeKind.connector,
  NodeKind.ink,
  NodeKind.image,
};

Rect2? payloadBounds(Iterable<Node> nodes) {
  Rect2? out;
  void add(Rect2 r) => out = out == null ? r : out!.union(r);
  for (final n in nodes) {
    switch (n) {
      case BoxedNode():
        add(n.toPage.applyToRect(Rect2.fromLTWH(0, 0, n.w, n.h)));
      case ConnectorNode():
        add(Rect2.fromPoints([n.from.fallback, n.to.fallback, ...n.points]));
      default:
        break;
    }
  }
  return out;
}

final class PastePlan {
  const PastePlan(this.ops, this.roots);

  final List<Op> ops;

  final List<NodeId> roots;
}

PastePlan planPaste(
  Document doc,
  ClipboardPayload payload,
  NodeId parent,
  Vec2 offset,
  IdGenerator ids,
) {
  final decoded = <Node>[
    for (final j in payload.nodes)
      if (Node.tryFromJson(j) case final Node n
          when _pasteableKinds.contains(n.kind) ||
              (!NodeKind.all.contains(n.kind) && n.parent != null))
        n,
  ];
  final remap = <NodeId, NodeId>{};
  final kindOf = <NodeId, String>{};
  for (final n in decoded) {
    if (remap.containsKey(n.id)) continue;
    var fresh = ids.next();
    while (doc.contains(fresh) || remap.containsValue(fresh)) {
      fresh = ids.next();
    }
    remap[n.id] = fresh;
    kindOf[n.id] = n.kind;
  }
  final parentNode = doc.node(parent);
  final parentKind = parentNode?.kind ?? NodeKind.layer;
  final topLevel = <Node>[];
  final accepted = <NodeId>{};
  for (final n in decoded) {
    final p = n.parent;
    if (p != null && remap.containsKey(p)) {
      if (accepted.contains(p) && Node.canParent(kindOf[p]!, n.kind)) {
        accepted.add(n.id);
      }
    } else if (Node.canParent(parentKind, n.kind)) {
      topLevel.add(n);
      accepted.add(n.id);
    }
  }
  final orders = topLevel.isEmpty
      ? const <String>[]
      : FractionalIndex.nBetween(
          doc.childrenOf(parent).isEmpty
              ? null
              : doc.childrenOf(parent).last.order,
          null,
          topLevel.length,
        );
  final topIndex = {
    for (var i = 0; i < topLevel.length; i++) topLevel[i].id: i,
  };
  final ops = <Op>[];
  final seen = <NodeId>{};
  for (final n in decoded) {
    if (!accepted.contains(n.id) || !seen.add(n.id)) continue;
    final patch = <String, Object?>{...n.props.toJson()};
    final i = topIndex[n.id];
    if (i != null) {
      patch[K.parent] = parent.value;
      patch[K.order] = orders[i];
    } else {
      patch[K.parent] = remap[n.parent]!.value;
    }
    patch.addAll(_moved(n, offset, remap));
    ops.add(CreateOp(remap[n.id]!, n.kind, Props(patch)));
  }
  return PastePlan(ops, [for (final n in topLevel) remap[n.id]!]);
}

Map<String, Object?> _moved(Node n, Vec2 offset, Map<NodeId, NodeId> remap) {
  switch (n) {
    case BoxedNode():
      return {K.x: n.x + offset.x, K.y: n.y + offset.y};
    case ConnectorNode():
      Endpoint end(Endpoint e) => switch (e) {
        FreeEndpoint(:final point) => FreeEndpoint(point + offset),
        BoundEndpoint(:final node, :final anchor, :final fallback) =>
          remap[node] == null
              ? FreeEndpoint(fallback + offset)
              : BoundEndpoint(
                  remap[node]!,
                  anchor: anchor,
                  fallback: fallback + offset,
                ),
      };
      return {
        K.from: end(n.from).toJson(),
        K.to: end(n.to).toJson(),
        if (n.points.isNotEmpty)
          K.points: [
            for (final p in n.points) [p.x + offset.x, p.y + offset.y],
          ],
      };
    default:
      return const {};
  }
}
