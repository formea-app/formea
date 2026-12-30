library;

import 'dart:math' as math;

import 'path_data.dart';
import 'rect2.dart';
import 'vec2.dart';

const int _maxCurveSegments = 4096;

bool _finiteCommand(PathCommand c) => switch (c) {
  MoveTo(:final p) || LineTo(:final p) => _ok(p),
  QuadTo(c: final c1, :final p) => _ok(c1) && _ok(p),
  CubicTo(:final c1, :final c2, :final p) => _ok(c1) && _ok(c2) && _ok(p),
  ClosePath() => true,
};

bool _ok(Vec2 p) => p.x.isFinite && p.y.isFinite;

Rect2 computePathBounds(PathData path) {
  var l = double.infinity, t = double.infinity;
  var r = double.negativeInfinity, b = double.negativeInfinity;
  void add(Vec2 p) {
    if (!_ok(p)) return;
    if (p.x < l) l = p.x;
    if (p.x > r) r = p.x;
    if (p.y < t) t = p.y;
    if (p.y > b) b = p.y;
  }

  Vec2 current = Vec2.zero;
  Vec2 start = Vec2.zero;
  var pendingMove = false;
  void beginDraw() {
    if (pendingMove) {
      add(current);
      pendingMove = false;
    }
  }

  for (final c in path.commands) {
    if (!_finiteCommand(c)) continue;
    switch (c) {
      case MoveTo(:final p):
        current = p;
        start = p;
        pendingMove = true;
      case LineTo(:final p):
        beginDraw();
        add(current);
        add(p);
        current = p;
      case QuadTo(c: final c1, :final p):
        beginDraw();
        add(current);
        add(p);
        for (final tt in _quadExtrema(current, c1, p)) {
          add(_quadAt(current, c1, p, tt));
        }
        current = p;
      case CubicTo(:final c1, :final c2, :final p):
        beginDraw();
        add(current);
        add(p);
        for (final tt in _cubicExtrema(current, c1, c2, p)) {
          add(_cubicAt(current, c1, c2, p, tt));
        }
        current = p;
      case ClosePath():
        current = start;
    }
  }
  if (l == double.infinity) return Rect2.zero;
  return Rect2.fromLTRB(l, t, r, b);
}

List<Polyline> flattenPath(PathData path, double tolerance) {
  final tol = tolerance > 0 ? tolerance : defaultFlattenTolerance;
  final out = <Polyline>[];
  var points = <Vec2>[];
  Vec2 current = Vec2.zero;
  Vec2 start = Vec2.zero;

  void finish({required bool closed}) {
    if (closed && points.length > 1 && points.last == points.first) {
      points.removeLast();
    }
    if (points.length > 1) out.add(Polyline(points, closed: closed));
    points = <Vec2>[];
  }

  void push(Vec2 p) {
    if (!_ok(p)) return;
    if (points.isEmpty) points.add(current);
    if (points.last != p) points.add(p);
  }

  for (final c in path.commands) {
    if (!_finiteCommand(c)) continue;
    switch (c) {
      case MoveTo(:final p):
        finish(closed: false);
        current = p;
        start = p;
      case LineTo(:final p):
        push(p);
        current = p;
      case QuadTo(c: final c1, :final p):
        final dd = (current - c1 * 2 + p).length;
        final n = _segments(dd / (4 * tol));
        final p0 = current;
        for (var i = 1; i <= n; i++) {
          push(i == n ? p : _quadAt(p0, c1, p, i / n));
        }
        current = p;
      case CubicTo(:final c1, :final c2, :final p):
        final m = math.max(
          (current - c1 * 2 + c2).length,
          (c1 - c2 * 2 + p).length,
        );
        final n = _segments(3 * m / (4 * tol));
        final p0 = current;
        for (var i = 1; i <= n; i++) {
          push(i == n ? p : _cubicAt(p0, c1, c2, p, i / n));
        }
        current = p;
      case ClosePath():
        finish(closed: true);
        current = start;
    }
  }
  finish(closed: false);
  return List<Polyline>.unmodifiable(out);
}

bool pathContains(PathData path, Vec2 p) {
  if (path.isEmpty || !path.bounds.contains(p)) return false;
  var winding = 0;
  for (final poly in path.flatten()) {
    final pts = poly.points;
    final n = pts.length;
    for (var i = 0; i < n; i++) {
      final a = pts[i];
      final b = pts[(i + 1) % n];
      if (a.y <= p.y) {
        if (b.y > p.y && _isLeft(a, b, p) > 0) winding++;
      } else {
        if (b.y <= p.y && _isLeft(a, b, p) < 0) winding--;
      }
    }
  }
  return winding != 0;
}

({Vec2 point, double distance}) pathNearestPoint(PathData path, Vec2 p) {
  var best = p;
  var bestD2 = double.infinity;
  for (final poly in path.flatten()) {
    _forEachEdge(poly, (a, b) {
      final q = _closestOnSegment(a, b, p);
      final d2 = (q - p).lengthSquared;
      if (d2 < bestD2) {
        bestD2 = d2;
        best = q;
      }
    });
  }
  return (point: best, distance: math.sqrt(bestD2));
}

List<Vec2> pathIntersectSegment(PathData path, Vec2 a, Vec2 b) {
  final hits = <(double, Vec2)>[];
  final d = b - a;
  for (final poly in path.flatten()) {
    _forEachEdge(poly, (p, q) {
      final e = q - p;
      final denom = d.cross(e);
      if (denom == 0) return;
      final w = p - a;
      final t = w.cross(e) / denom;
      final u = w.cross(d) / denom;
      const eps = 1e-12;
      if (!t.isFinite || !u.isFinite) return;
      if (t < -eps || t > 1 + eps || u < -eps || u > 1 + eps) return;
      hits.add((t.clamp(0.0, 1.0), a + d * t.clamp(0.0, 1.0)));
    });
  }
  hits.sort((x, y) => x.$1.compareTo(y.$1));
  final out = <Vec2>[];
  for (final (_, point) in hits) {
    if (out.isNotEmpty && (out.last - point).lengthSquared < 1e-18) continue;
    out.add(point);
  }
  return out;
}

void _forEachEdge(Polyline poly, void Function(Vec2 a, Vec2 b) edge) {
  final pts = poly.points;
  for (var i = 1; i < pts.length; i++) {
    edge(pts[i - 1], pts[i]);
  }
  if (poly.closed && pts.length > 2) edge(pts.last, pts.first);
}

int _segments(double squared) {
  if (!(squared > 0)) return 1;
  final root = math.sqrt(squared);
  if (!(root < _maxCurveSegments)) return _maxCurveSegments;
  return math.max(1, root.ceil());
}

double _isLeft(Vec2 a, Vec2 b, Vec2 p) =>
    (b.x - a.x) * (p.y - a.y) - (p.x - a.x) * (b.y - a.y);

Vec2 _closestOnSegment(Vec2 a, Vec2 b, Vec2 p) {
  final ab = b - a;
  final len2 = ab.lengthSquared;
  if (len2 == 0) return a;
  final t = ((p - a).dot(ab) / len2).clamp(0.0, 1.0);
  return a + ab * t;
}

Vec2 _quadAt(Vec2 p0, Vec2 c, Vec2 p1, double t) {
  final mt = 1 - t;
  return p0 * (mt * mt) + c * (2 * mt * t) + p1 * (t * t);
}

Vec2 _cubicAt(Vec2 p0, Vec2 c1, Vec2 c2, Vec2 p1, double t) {
  final mt = 1 - t;
  return p0 * (mt * mt * mt) +
      c1 * (3 * mt * mt * t) +
      c2 * (3 * mt * t * t) +
      p1 * (t * t * t);
}

List<double> _quadExtrema(Vec2 p0, Vec2 c, Vec2 p1) {
  final out = <double>[];
  for (final (a, b, d) in [(p0.x, c.x, p1.x), (p0.y, c.y, p1.y)]) {
    final den = a - 2 * b + d;
    if (den == 0) continue;
    final t = (a - b) / den;
    if (t > 0 && t < 1) out.add(t);
  }
  return out;
}

List<double> _cubicExtrema(Vec2 p0, Vec2 c1, Vec2 c2, Vec2 p1) {
  final out = <double>[];
  for (final (s0, s1, s2, s3) in [
    (p0.x, c1.x, c2.x, p1.x),
    (p0.y, c1.y, c2.y, p1.y),
  ]) {
    final a0 = s1 - s0, b0 = s2 - s1, c0 = s3 - s2;
    final qa = a0 - 2 * b0 + c0;
    final qb = 2 * (b0 - a0);
    final qc = a0;
    if (qa.abs() < 1e-12) {
      if (qb != 0) {
        final t = -qc / qb;
        if (t > 0 && t < 1) out.add(t);
      }
      continue;
    }
    final disc = qb * qb - 4 * qa * qc;
    if (disc < 0) continue;
    final sq = math.sqrt(disc);
    for (final t in [(-qb + sq) / (2 * qa), (-qb - sq) / (2 * qa)]) {
      if (t > 0 && t < 1) out.add(t);
    }
  }
  return out;
}
