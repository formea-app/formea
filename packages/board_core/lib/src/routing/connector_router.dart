library;

import '../geometry/path_data.dart';
import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../values/enums.dart';

final class RouteEnd {
  const RouteEnd({
    required this.point,
    this.outline,
    this.bounds,
    this.name,
    this.isAuto = false,
    this.direction,
  });

  const RouteEnd.free(this.point)
    : outline = null,
      bounds = null,
      name = null,
      isAuto = false,
      direction = null;

  final Vec2 point;

  final PathData? outline;

  final Rect2? bounds;

  final Rect2? name;

  final bool isAuto;

  final Vec2? direction;

  bool get isBound => outline != null;
}

final class RouteRequest {
  const RouteRequest({
    required this.from,
    required this.to,
    this.kind = RouteKind.straight,
    this.waypoints = const [],
    this.strokeWidth = 1.5,
    this.startMarker = Marker.none,
    this.endMarker = Marker.none,
    this.cornerRadius = 0,
    this.obstacles,
  });

  final RouteEnd from;

  final RouteEnd to;

  final RouteKind kind;

  final List<Vec2> waypoints;

  final double strokeWidth;

  final Marker startMarker;

  final Marker endMarker;

  final double cornerRadius;

  final List<Rect2> Function(Rect2 area)? obstacles;
}

final class ConnectorRoute {
  ConnectorRoute({
    required this.points,
    required this.path,
    required this.start,
    required this.end,
    required this.startDirection,
    required this.endDirection,
    Rect2? bounds,
  }) : bounds = bounds ?? path.bounds;

  final List<Vec2> points;

  final PathData path;

  final Vec2 start;

  final Vec2 end;

  final Vec2 startDirection;

  final Vec2 endDirection;

  final Rect2 bounds;

  late final List<Vec2> _flat = _flatten();
  late final List<double> _cumulative = _lengths();

  List<Vec2> _flatten() {
    final out = <Vec2>[];
    for (final line in path.flatten()) {
      out.addAll(line.points);
    }
    if (out.isEmpty) out.addAll([start, end]);
    return out;
  }

  List<double> _lengths() {
    final out = List<double>.filled(_flat.length, 0);
    for (var i = 1; i < _flat.length; i++) {
      out[i] = out[i - 1] + _flat[i].distanceTo(_flat[i - 1]);
    }
    return out;
  }

  double get length => _cumulative.isEmpty ? 0 : _cumulative.last;

  ({Vec2 point, Vec2 tangent}) at(double t) {
    final flat = _flat;
    if (flat.length < 2 || length == 0) {
      return (
        point: flat.isEmpty ? start : flat.first,
        tangent: const Vec2(1, 0),
      );
    }
    final target = (t.isNaN ? 0.0 : t.clamp(0.0, 1.0)) * length;
    var lo = 1;
    var hi = flat.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (_cumulative[mid] < target) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    final a = flat[lo - 1];
    final b = flat[lo];
    final segment = _cumulative[lo] - _cumulative[lo - 1];
    final f = segment == 0 ? 0.0 : (target - _cumulative[lo - 1]) / segment;
    final tangent = (b - a).normalized();
    return (
      point: a.lerp(b, f),
      tangent: tangent == Vec2.zero ? const Vec2(1, 0) : tangent,
    );
  }
}

abstract interface class ConnectorRouter {
  ConnectorRoute route(RouteRequest request);
}

final class MarkerGeometry {
  const MarkerGeometry({
    required this.path,
    this.filled = false,
    this.hollow = false,
    this.inset = 0,
  });

  final PathData path;

  final bool filled;

  final bool hollow;

  final double inset;
}
