library;

import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../values/enums.dart';
import 'attach.dart';
import 'connector_router.dart';
import 'curve_route.dart';
import 'detour.dart';
import 'elbow_route.dart';
import 'markers.dart';
import 'route_segments.dart';

final class StandardConnectorRouter implements ConnectorRouter {
  const StandardConnectorRouter();

  @override
  ConnectorRoute route(RouteRequest request) {
    final sw = request.strokeWidth.isFinite && request.strokeWidth > 0
        ? request.strokeWidth
        : 0.0;
    final waypoints = [for (final w in request.waypoints) finiteVec(w)];
    final refFrom = waypoints.isNotEmpty
        ? waypoints.first
        : finiteVec(request.to.point);
    final refTo = waypoints.isNotEmpty
        ? waypoints.last
        : finiteVec(request.from.point);
    var a = resolveEnd(request.from, refFrom, request.kind);
    var b = resolveEnd(request.to, refTo, request.kind);
    if (request.kind == RouteKind.elbow && waypoints.isEmpty) {
      (a, b) = levelEnds(request.from, a, request.to, b);
    }

    final List<Vec2> points;
    final List<RouteSegment> segments;
    switch (request.kind) {
      case RouteKind.straight:
        points = [a.point, ...waypoints, b.point];
        segments = polylineSegments(points);
      case RouteKind.curve:
        points = [a.point, ...waypoints, b.point];
        segments = curveSegments(a, b, waypoints);
      case RouteKind.elbow:
        final plain = _pastNames(request, a, b, waypoints);
        final obstacles = request.obstacles;
        points = waypoints.isEmpty && obstacles != null
            ? aroundObstacles(a, b, plain, obstacles)
            : plain;
        final radius = request.cornerRadius.isFinite
            ? request.cornerRadius
            : 0.0;
        segments = roundedPolylineSegments(points, radius);
    }

    final startDirection = _orFallback(
      -initialDirection(segments),
      a,
      isStart: true,
    );
    final endDirection = _orFallback(
      finalDirection(segments),
      b,
      isStart: false,
    );
    final startMarker = markerGeometry(
      request.startMarker,
      a.point,
      startDirection,
      sw,
    );
    final endMarker = markerGeometry(
      request.endMarker,
      b.point,
      endDirection,
      sw,
    );
    final trimmed = trimSegments(
      segments,
      startMarker?.inset ?? 0,
      endMarker?.inset ?? 0,
    );
    final path = segmentsToPath(trimmed, a.point);
    var bounds = path.bounds.inflate(sw / 2);
    for (final m in [startMarker, endMarker]) {
      if (m != null) bounds = bounds.union(m.path.bounds.inflate(sw / 2));
    }
    return ConnectorRoute(
      points: List.unmodifiable(points),
      path: path,
      start: a.point,
      end: b.point,
      startDirection: startDirection,
      endDirection: endDirection,
      bounds: bounds,
    );
  }

  static List<Vec2> _pastNames(
    RouteRequest request,
    ResolvedEnd a,
    ResolvedEnd b,
    List<Vec2> waypoints,
  ) {
    final plain = elbowPolyline(a, b, waypoints);
    ResolvedEnd wide(ResolvedEnd end, Rect2? name) {
      final box = end.bounds;
      if (name == null || box == null) return end;
      for (var i = 1; i < plain.length; i++) {
        if (crossesInterior(plain[i - 1], plain[i], name)) {
          return ResolvedEnd(
            point: end.point,
            direction: end.direction,
            bounds: box.union(name),
          );
        }
      }
      return end;
    }

    final wideA = wide(a, request.from.name), wideB = wide(b, request.to.name);
    return identical(wideA, a) && identical(wideB, b)
        ? plain
        : elbowPolyline(wideA, wideB, waypoints);
  }

  static Vec2 _orFallback(Vec2 d, ResolvedEnd e, {required bool isStart}) {
    if (d != Vec2.zero && d.x.isFinite && d.y.isFinite) return d;
    final exit = e.direction;
    if (exit != null) return -exit;
    final Rect2? box = e.bounds;
    if (box != null) {
      final toCentre = unitOrNull(box.center - e.point);
      if (toCentre != null) return toCentre;
    }
    return isStart ? const Vec2(-1, 0) : const Vec2(1, 0);
  }
}
