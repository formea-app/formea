library;

import '../geometry/affine2.dart';
import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../util/ids.dart';
import '../util/json.dart';
import '../values/color.dart';
import '../values/endpoint.dart';
import '../values/enums.dart';
import '../values/fill.dart';
import '../values/recording.dart';
import '../values/rich_text.dart';
import '../values/stroke.dart';
import '../values/text.dart';
import 'keys.dart';
import 'props.dart';

part 'nodes/connector_node.dart';
part 'nodes/container_nodes.dart';
part 'nodes/image_node.dart';
part 'nodes/ink_node.dart';
part 'nodes/shape_node.dart';
part 'nodes/unknown_node.dart';

sealed class Node {
  Node._(this.id, this.props);

  factory Node.decode(NodeId id, String kind, Props props) => switch (kind) {
    NodeKind.doc => DocNode(id, props),
    NodeKind.page => PageNode(id, props),
    NodeKind.layer => LayerNode(id, props),
    NodeKind.group => GroupNode(id, props),
    NodeKind.shape => ShapeNode(id, props),
    NodeKind.connector => ConnectorNode(id, props),
    NodeKind.ink => InkNode(id, props),
    NodeKind.image => ImageNode(id, props),
    NodeKind.scene => SceneNode(id, props),
    _ => UnknownNode(id, kind, props),
  };

  final NodeId id;

  final Props props;

  String get kind;

  late final NodeId? parent = switch (props.string(K.parent)) {
    final String p when NodeId.isValid(p) => NodeId(p),
    _ => null,
  };

  late final String order = props.string(K.order) ?? '';

  late final String? name = props.string(K.name);

  late final bool locked = props.flag(K.locked) ?? false;

  late final bool hidden = props.flag(K.hidden) ?? false;

  late final String? link = sanitizeLink(props[K.link]);

  late final Map<String, String> data = _decodeData(props.map(K.data));

  NodeId? get linkedPage => switch (data[pageLinkKey]) {
    final String id when NodeId.isValid(id) => NodeId(id),
    _ => null,
  };

  Node patched(Map<String, Object?> patch) =>
      Node.decode(id, kind, props.merged(patch));

  Json toJson() => {
    K.id: id.value,
    K.kind: kind,
    for (final e in props.toJson().entries)
      if (e.key != K.id && e.key != K.kind) e.key: e.value,
  };

  static Node fromJson(Json json) {
    final node = tryFromJson(json);
    if (node == null) {
      throw FormatException('Not a node: missing or invalid id/kind', json);
    }
    return node;
  }

  static Node? tryFromJson(Json json) {
    final id = json[K.id];
    final kind = json[K.kind];
    if (id is! String || !NodeId.isValid(id)) return null;
    if (kind is! String || kind.isEmpty) return null;
    final props = <String, Object?>{
      for (final e in json.entries)
        if (e.key != K.id && e.key != K.kind) e.key: e.value,
    };
    return Node.decode(NodeId(id), kind, Props(props));
  }

  static bool canParent(String parentKind, String childKind) =>
      switch (childKind) {
        NodeKind.doc => false,
        NodeKind.page => parentKind == NodeKind.doc,
        NodeKind.layer || NodeKind.scene => parentKind == NodeKind.page,
        NodeKind.group ||
        NodeKind.shape ||
        NodeKind.connector ||
        NodeKind.ink ||
        NodeKind.image =>
          parentKind == NodeKind.layer ||
              parentKind == NodeKind.group ||
              parentKind == NodeKind.shape,
        _ => true,
      };

  late final int _hash = Object.hash(id, kind, props.contentHash);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Node &&
        other.id == id &&
        other.kind == kind &&
        other.props.sameAs(props);
  }

  @override
  int get hashCode => _hash;

  @override
  String toString() => '$runtimeType(${toJson()})';
}

mixin BoxedNode on Node {
  late final double x = _real(props, K.x, 0);

  late final double y = _real(props, K.y, 0);

  late final double w = _real(props, K.w, 100);

  late final double h = _real(props, K.h, 100);

  late final double rotation = _real(props, K.rot, 0);

  late final bool flipH = props.flag(K.flipH) ?? false;

  late final bool flipV = props.flag(K.flipV) ?? false;

  late final double opacity = _real(props, K.opacity, 1).clamp(0.0, 1.0);

  Rect2 get box => Rect2.fromLTWH(x, y, w, h);

  late final Affine2 toPage = Affine2.forBox(
    x: x,
    y: y,
    w: w,
    h: h,
    rotationDegrees: rotation,
    flipH: flipH,
    flipV: flipV,
  );
}

double _real(Props props, String key, double fallback) {
  final v = props.real(key);
  return (v != null && v.isFinite) ? v : fallback;
}

Map<String, String> _decodeData(Map<String, Object?>? raw) {
  if (raw == null || raw.isEmpty) return const {};
  return Map.unmodifiable({
    for (final e in raw.entries)
      if (e.value is String) e.key: e.value! as String,
  });
}

const String pageLinkKey = 'link.page';

void _putCommon(
  Map<String, Object?> out, {
  required NodeId? parent,
  required String? order,
  required String? name,
  required bool locked,
  required bool hidden,
  required String? link,
  required Map<String, String>? data,
}) {
  if (parent != null) out[K.parent] = parent.value;
  if (order != null) out[K.order] = order;
  if (name != null) out[K.name] = name;
  if (locked) out[K.locked] = true;
  if (hidden) out[K.hidden] = true;
  if (link != null) out[K.link] = link;
  if (data != null && data.isNotEmpty) out[K.data] = data;
}

void _putBox(
  Map<String, Object?> out, {
  required double x,
  required double y,
  required double w,
  required double h,
  required double rotation,
  required bool flipH,
  required bool flipV,
  required double opacity,
}) {
  if (x != 0) out[K.x] = jsonNum(x);
  if (y != 0) out[K.y] = jsonNum(y);
  if (w != 100) out[K.w] = jsonNum(w);
  if (h != 100) out[K.h] = jsonNum(h);
  if (rotation != 0) out[K.rot] = jsonNum(rotation);
  if (flipH) out[K.flipH] = true;
  if (flipV) out[K.flipV] = true;
  if (opacity != 1) out[K.opacity] = jsonNum(opacity);
}
