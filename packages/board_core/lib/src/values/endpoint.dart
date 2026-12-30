library;

import '../geometry/vec2.dart';
import '../util/ids.dart';
import '../util/json.dart';

const String _kNode = 'node';
const String _kAnchor = 'anchor';
const String _kX = 'x';
const String _kY = 'y';
const String _kAuto = 'auto';

sealed class Anchor {
  const Anchor();

  Object toJson();

  static Anchor fromJson(Object? json) {
    if (json is List<Object?> && json.length == 2) {
      final u = json[0], v = json[1];
      if (u is num && v is num && u.isFinite && v.isFinite) {
        return FixedAnchor(u.toDouble(), v.toDouble());
      }
    }
    return const AutoAnchor();
  }
}

final class AutoAnchor extends Anchor {
  const AutoAnchor();

  @override
  String toJson() => _kAuto;

  @override
  bool operator ==(Object other) => other is AutoAnchor;

  @override
  int get hashCode => (AutoAnchor).hashCode;

  @override
  String toString() => 'AutoAnchor()';
}

final class FixedAnchor extends Anchor {
  const FixedAnchor(this.u, this.v);

  final double u;

  final double v;

  @override
  List<Object> toJson() => [jsonFraction(u), jsonFraction(v)];

  @override
  bool operator ==(Object other) =>
      other is FixedAnchor && other.u == u && other.v == v;

  @override
  int get hashCode => Object.hash(u, v);

  @override
  String toString() => 'FixedAnchor($u, $v)';
}

sealed class Endpoint {
  const Endpoint();

  Vec2 get fallback;

  Json toJson();

  static Endpoint fromJson(
    Object? json, {
    Endpoint fallback = const FreeEndpoint(Vec2.zero),
  }) {
    if (json is! Map<String, Object?>) return fallback;
    double coord(String k) => switch (json[k]) {
      final num v when v.isFinite => v.toDouble(),
      _ => 0.0,
    };
    final point = Vec2(coord(_kX), coord(_kY));
    final node = json[_kNode];
    if (node is String && NodeId.isValid(node)) {
      return BoundEndpoint(
        NodeId(node),
        anchor: Anchor.fromJson(json[_kAnchor]),
        fallback: point,
      );
    }
    return FreeEndpoint(point);
  }
}

final class FreeEndpoint extends Endpoint {
  const FreeEndpoint(this.point);

  final Vec2 point;

  @override
  Vec2 get fallback => point;

  @override
  Json toJson() => {_kX: jsonNum(point.x), _kY: jsonNum(point.y)};

  @override
  bool operator ==(Object other) =>
      other is FreeEndpoint && other.point == point;

  @override
  int get hashCode => Object.hash(FreeEndpoint, point);

  @override
  String toString() => 'FreeEndpoint($point)';
}

final class BoundEndpoint extends Endpoint {
  const BoundEndpoint(
    this.node, {
    this.anchor = const AutoAnchor(),
    this.fallback = Vec2.zero,
  });

  final NodeId node;

  final Anchor anchor;

  @override
  final Vec2 fallback;

  BoundEndpoint withFallback(Vec2 fallback) =>
      BoundEndpoint(node, anchor: anchor, fallback: fallback);

  @override
  Json toJson() => {
    _kNode: node.value,
    _kAnchor: anchor.toJson(),
    _kX: jsonNum(fallback.x),
    _kY: jsonNum(fallback.y),
  };

  @override
  bool operator ==(Object other) =>
      other is BoundEndpoint &&
      other.node == node &&
      other.anchor == anchor &&
      other.fallback == fallback;

  @override
  int get hashCode => Object.hash(node, anchor, fallback);

  @override
  String toString() => 'BoundEndpoint(${node.value}, $anchor, $fallback)';
}
