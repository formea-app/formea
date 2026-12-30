library;

import 'dart:math' as math;

import '../geometry/vec2.dart';
import 'attach.dart';
import 'route_segments.dart';

List<RouteSegment> curveSegments(
  ResolvedEnd a,
  ResolvedEnd b,
  List<Vec2> waypoints,
) {
  final pts = <Vec2>[a.point];
  for (final w in waypoints) {
    if (w != pts.last) pts.add(w);
  }
  if (b.point != pts.last || pts.length == 1) {
    pts.add(b.point);
  } else {
    pts[pts.length - 1] = b.point;
  }
  if (pts.length <= 2) return [_singleCubic(a, b)];
  return _catmullRom(pts, a.direction, b.direction);
}

RouteSegment _singleCubic(ResolvedEnd a, ResolvedEnd b) {
  final p0 = a.point, p1 = b.point;
  final da = a.direction, db = b.direction;
  final dist = p0.distanceTo(p1);
  if (dist == 0 || (da == null && db == null)) return LineSegment(p0, p1);
  final k = (0.4 * dist).clamp(24.0, 240.0);
  return CubicSegment(
    p0,
    da == null ? p0 : p0 + da * k,
    db == null ? p1 : p1 + db * k,
    p1,
  );
}

List<RouteSegment> _catmullRom(List<Vec2> p, Vec2? exitA, Vec2? exitB) {
  final n = p.length;
  final out = <RouteSegment>[];
  for (var i = 0; i < n - 1; i++) {
    final p1 = p[i], p2 = p[i + 1];
    final p0 = i == 0 ? p1 * 2 - p2 : p[i - 1];
    final p3 = i + 2 < n ? p[i + 2] : p2 * 2 - p1;
    final t01 = math.sqrt(p1.distanceTo(p0));
    final t12 = math.sqrt(p2.distanceTo(p1));
    final t23 = math.sqrt(p3.distanceTo(p2));
    Vec2 c1, c2;
    if (t01 < 1e-12 || t12 < 1e-12 || t23 < 1e-12) {
      c1 = p1 + (p2 - p0) / 6;
      c2 = p2 - (p3 - p1) / 6;
    } else {
      final m1 =
          (p1 - p0) * (t12 / t01) - (p2 - p0) * (t12 / (t01 + t12)) + (p2 - p1);
      final m2 =
          (p2 - p1) - (p3 - p1) * (t12 / (t12 + t23)) + (p3 - p2) * (t12 / t23);
      c1 = p1 + m1 / 3;
      c2 = p2 - m2 / 3;
    }
    final chord = p1.distanceTo(p2);
    final k = math.min(0.4 * chord, 240.0);
    if (i == 0 && exitA != null) c1 = p1 + exitA * k;
    if (i == n - 2 && exitB != null) c2 = p2 + exitB * k;
    out.add(CubicSegment(p1, c1, c2, p2));
  }
  return out;
}
