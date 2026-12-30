library;

import 'dart:math' as math;

import '../geometry/path_builder.dart';
import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../values/enums.dart';
import 'connector_router.dart';

double markerLength(double strokeWidth) =>
    math.max(8.0, 4 * _sanitizeWidth(strokeWidth));

MarkerGeometry? markerGeometry(
  Marker marker,
  Vec2 tip,
  Vec2 directionIntoShape,
  double strokeWidth,
) {
  if (marker == Marker.none) return null;
  final sw = _sanitizeWidth(strokeWidth);
  final f = _Frame(
    tip.x.isFinite && tip.y.isFinite ? tip : Vec2.zero,
    _sanitizeDirection(directionIntoShape),
  );
  final l = markerLength(sw);
  final s = sw / 2;
  final b = PathBuilder();
  switch (marker) {
    case Marker.none:
      return null;
    case Marker.arrow:
      final w = 0.4 * l;
      f.polygon(b, [(0, 0), (l, w), (0.8 * l, 0), (l, -w)]);
      return MarkerGeometry(path: b.toPath(), filled: true, inset: 0.8 * l);
    case Marker.arrowOpen:
      final w = 0.45 * l;
      f.polyline(b, [(s + l, w), (s, 0), (s + l, -w)]);
      return MarkerGeometry(path: b.toPath(), inset: s);
    case Marker.triangle:
      final w = 0.5 * l;
      f.polygon(b, [(0, 0), (l, w), (l, -w)]);
      return MarkerGeometry(path: b.toPath(), filled: true, inset: l);
    case Marker.triangleOpen:
      final w = 0.5 * l;
      f.polygon(b, [(s, 0), (s + l, w), (s + l, -w)]);
      return MarkerGeometry(path: b.toPath(), hollow: true, inset: s + l);
    case Marker.diamond:
      final d = 1.5 * l, w = 0.4 * l;
      f.polygon(b, [(0, 0), (d / 2, w), (d, 0), (d / 2, -w)]);
      return MarkerGeometry(path: b.toPath(), filled: true, inset: d);
    case Marker.diamondOpen:
      final d = 1.5 * l, w = 0.4 * l;
      f.polygon(b, [(s, 0), (s + d / 2, w), (s + d, 0), (s + d / 2, -w)]);
      return MarkerGeometry(path: b.toPath(), hollow: true, inset: s + d);
    case Marker.circle:
      final r = 0.4 * l;
      f.circle(b, r, r);
      return MarkerGeometry(path: b.toPath(), filled: true, inset: 2 * r);
    case Marker.circleOpen:
      final r = 0.4 * l;
      f.circle(b, s + r, r);
      return MarkerGeometry(path: b.toPath(), hollow: true, inset: s + 2 * r);
    case Marker.bar:
      f.bar(b, s, 0.5 * l);
      return MarkerGeometry(path: b.toPath(), inset: s);
    case Marker.crowOne:
      f
        ..bar(b, s + 0.5 * l, 0.5 * l)
        ..bar(b, s + 0.9 * l, 0.5 * l);
      return MarkerGeometry(path: b.toPath(), inset: s);
    case Marker.crowMany:
      f.crowFoot(b, s, l, 0.5 * l);
      return MarkerGeometry(path: b.toPath(), inset: s);
    case Marker.crowOneOrMany:
      f
        ..crowFoot(b, s, l, 0.5 * l)
        ..bar(b, s + 1.35 * l, 0.5 * l);
      return MarkerGeometry(path: b.toPath(), inset: s);
    case Marker.crowZeroOrOne:
      final r = 0.35 * l;
      f
        ..bar(b, s + 0.5 * l, 0.5 * l)
        ..circle(b, s + l + r, r);
      return MarkerGeometry(path: b.toPath(), hollow: true, inset: s);
    case Marker.crowZeroOrMany:
      final r = 0.35 * l;
      f
        ..crowFoot(b, s, l, 0.5 * l)
        ..circle(b, s + 1.3 * l + r, r);
      return MarkerGeometry(path: b.toPath(), hollow: true, inset: s);
    case Marker.slash:
      final a = s + 0.9 * l;
      f.polyline(b, [(a + 0.25 * l, 0.5 * l), (a - 0.25 * l, -0.5 * l)]);
      return MarkerGeometry(path: b.toPath(), inset: s);
  }
}

double _sanitizeWidth(double w) => w.isFinite && w > 0 ? w : 0.0;

Vec2 _sanitizeDirection(Vec2 d) {
  if (!d.x.isFinite || !d.y.isFinite) return const Vec2(1, 0);
  final n = d.normalized();
  return n == Vec2.zero ? const Vec2(1, 0) : n;
}

final class _Frame {
  _Frame(this.tip, Vec2 directionIntoShape)
    : back = -directionIntoShape,
      side = directionIntoShape.perpendicular();

  final Vec2 tip;
  final Vec2 back;
  final Vec2 side;

  Vec2 at(double a, double b) => tip + back * a + side * b;

  void polygon(PathBuilder b, List<(double, double)> pts) {
    polyline(b, pts);
    b.close();
  }

  void polyline(PathBuilder b, List<(double, double)> pts) {
    for (var i = 0; i < pts.length; i++) {
      final p = at(pts[i].$1, pts[i].$2);
      if (i == 0) {
        b.moveTo(p.x, p.y);
      } else {
        b.lineTo(p.x, p.y);
      }
    }
  }

  void bar(PathBuilder b, double a, double halfLength) =>
      polyline(b, [(a, halfLength), (a, -halfLength)]);

  void circle(PathBuilder b, double a, double radius) =>
      b.addEllipse(Rect2.fromCenter(at(a, 0), 2 * radius, 2 * radius));

  void crowFoot(PathBuilder b, double front, double length, double halfSpread) {
    final apex = front + length;
    polyline(b, [(apex, 0), (front, halfSpread)]);
    polyline(b, [(apex, 0), (front, -halfSpread)]);
  }
}
