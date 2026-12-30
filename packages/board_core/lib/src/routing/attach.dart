library;

import 'dart:math' as math;

import '../geometry/path_data.dart';
import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../values/enums.dart';
import 'connector_router.dart';
import 'elbow_route.dart' show crossesInterior;

final class ResolvedEnd {
  const ResolvedEnd({required this.point, this.direction, this.bounds});

  final Vec2 point;

  final Vec2? direction;

  final Rect2? bounds;

  bool get isBound => bounds != null;
}

Vec2 finiteVec(Vec2 v) => (v.x.isFinite && v.y.isFinite)
    ? v
    : Vec2(v.x.isFinite ? v.x : 0, v.y.isFinite ? v.y : 0);

Rect2? _finiteRect(Rect2? r) {
  if (r == null) return null;
  if (!r.left.isFinite ||
      !r.top.isFinite ||
      !r.right.isFinite ||
      !r.bottom.isFinite) {
    return null;
  }
  return r;
}

Vec2? unitOrNull(Vec2? v) {
  if (v == null || !v.x.isFinite || !v.y.isFinite) return null;
  final n = v.normalized();
  return n == Vec2.zero ? null : n;
}

Vec2? axisSnap(Vec2? v) {
  if (v == null) return null;
  if (v.x == 0 && v.y == 0) return null;
  if (v.x.abs() >= v.y.abs()) return Vec2(v.x >= 0 ? 1 : -1, 0);
  return Vec2(0, v.y >= 0 ? 1 : -1);
}

ResolvedEnd resolveEnd(RouteEnd end, Vec2 reference, RouteKind kind) {
  final at = _attach(end, reference, kind);
  final name = _finiteRect(end.name);
  if (name == null || !at.isBound) return at;
  final ref = finiteVec(reference);
  final out = kind == RouteKind.straight
      ? null
      : kind == RouteKind.elbow
      ? axisSnap(at.direction)
      : at.direction;
  final to = out == null
      ? ref
      : at.point +
            out * (name.width + name.height + at.point.distanceTo(name.center));
  final past = _leaves(at.point, to, name);
  if (past == null) return at;
  return ResolvedEnd(
    point: past,
    direction: at.direction,
    bounds: at.bounds!.union(name),
  );
}

Vec2? _leaves(Vec2 from, Vec2 to, Rect2 box) {
  if (!crossesInterior(from, to, box) || box.contains(to)) return null;
  final hits = PathData.rect(box).intersectSegment(from, to);
  return hits.isEmpty ? null : hits.last;
}

ResolvedEnd _attach(RouteEnd end, Vec2 reference, RouteKind kind) {
  final point = finiteVec(end.point);
  final outline = end.outline;
  final given = unitOrNull(end.direction);
  if (outline == null) return ResolvedEnd(point: point, direction: given);
  final bounds = _finiteRect(end.bounds) ?? _finiteRect(outline.bounds);
  final box = bounds ?? Rect2.fromLTRB(point.x, point.y, point.x, point.y);
  if (!end.isAuto) {
    return ResolvedEnd(
      point: point,
      direction: given ?? _nearestSideNormal(box, point),
      bounds: box,
    );
  }
  final ref = finiteVec(reference);
  if (kind == RouteKind.elbow) return _attachToFacingSide(outline, box, ref);
  return _attachAlongRay(outline, box, point, ref, kind);
}

ResolvedEnd _attachToFacingSide(PathData outline, Rect2 box, Vec2 reference) {
  final c = box.center;
  final v = reference - c;
  final Vec2 dir;
  final Vec2 mid;
  if (v.x.abs() >= v.y.abs()) {
    dir = Vec2(v.x >= 0 ? 1 : -1, 0);
    mid = Vec2(v.x >= 0 ? box.right : box.left, c.y);
  } else {
    dir = Vec2(0, v.y >= 0 ? 1 : -1);
    mid = Vec2(c.x, v.y >= 0 ? box.bottom : box.top);
  }
  final hits = outline.intersectSegment(mid, c);
  return ResolvedEnd(
    point: hits.isEmpty ? mid : hits.first,
    direction: dir,
    bounds: box,
  );
}

const double levelSlide = 24;

const double _sameLevel = 0.01;

(ResolvedEnd, ResolvedEnd) levelEnds(
  RouteEnd from,
  ResolvedEnd a,
  RouteEnd to,
  ResolvedEnd b,
) {
  final same = (a, b);
  final dirA = axisSnap(a.direction), dirB = axisSnap(b.direction);
  final dir = dirA ?? (dirB == null ? null : -dirB);
  if (dir == null) return same;
  if (dirB != null && dirB != -dir) return same;
  if ((b.point - a.point).dot(dir) <= 0) return same;
  final level = dir.y == 0;
  double along(Vec2 p) => level ? p.y : p.x;
  final apart = (along(a.point) - along(b.point)).abs();
  if (apart == 0) return same;
  if (apart < _sameLevel) {
    final v = (along(a.point) + along(b.point)) / 2;
    ResolvedEnd at(ResolvedEnd e) => ResolvedEnd(
      point: level ? Vec2(e.point.x, v) : Vec2(v, e.point.y),
      direction: e.direction,
      bounds: e.bounds,
    );
    return (at(a), at(b));
  }
  if (!from.isAuto && !to.isAuto) return same;

  (double, double) range(RouteEnd end, ResolvedEnd at) {
    final v = along(at.point);
    final box = at.bounds;
    if (!end.isAuto || box == null || at.direction == null) return (v, v);
    final slide = math.min(levelSlide, (level ? box.height : box.width) / 4);
    return (v - slide, v + slide);
  }

  final (a0, a1) = range(from, a);
  final (b0, b1) = range(to, b);
  final low = math.max(a0, b0), high = math.min(a1, b1);
  if (low > high) return same;
  final v = ((along(a.point) + along(b.point)) / 2).clamp(low, high);

  ResolvedEnd slid(RouteEnd end, ResolvedEnd at, Vec2 out) {
    final box = at.bounds, outline = end.outline;
    if (!end.isAuto || box == null || outline == null) return at;
    if (along(at.point) == v) return at;
    final c = box.center;
    final side = level
        ? Vec2(out.x > 0 ? box.right : box.left, v)
        : Vec2(v, out.y > 0 ? box.bottom : box.top);
    final hits = outline.intersectSegment(
      side,
      level ? Vec2(c.x, v) : Vec2(v, c.y),
    );
    final p = hits.isEmpty ? side : hits.first;
    return ResolvedEnd(
      point: level ? Vec2(p.x, v) : Vec2(v, p.y),
      direction: at.direction,
      bounds: box,
    );
  }

  return (slid(from, a, dir), slid(to, b, -dir));
}

ResolvedEnd _attachAlongRay(
  PathData outline,
  Rect2 box,
  Vec2 centre,
  Vec2 reference,
  RouteKind kind,
) {
  if (reference == centre || outline.contains(reference)) {
    return ResolvedEnd(point: centre, bounds: box);
  }
  final hits = outline.intersectSegment(centre, reference);
  if (hits.isEmpty) return ResolvedEnd(point: centre, bounds: box);
  final p = hits.last;
  final ray = unitOrNull(reference - centre);
  final dir = kind == RouteKind.curve
      ? (_outwardNormal(outline, p, centre) ?? ray)
      : ray;
  return ResolvedEnd(point: p, direction: dir, bounds: box);
}

Vec2? _outwardNormal(PathData outline, Vec2 p, Vec2 centre) {
  Vec2? best;
  var bestD = double.infinity;
  final away = p - centre;
  for (final poly in outline.flatten()) {
    final pts = poly.points;
    final n = pts.length;
    final edges = poly.closed ? n : n - 1;
    for (var i = 0; i < edges; i++) {
      final a = pts[i];
      final b = pts[(i + 1) % n];
      final e = b - a;
      final len2 = e.lengthSquared;
      if (len2 == 0) continue;
      final t = ((p - a).dot(e) / len2).clamp(0.0, 1.0);
      final d = (a + e * t).distanceTo(p);
      var normal = e.perpendicular().normalized();
      if (normal.dot(away) < 0) normal = -normal;
      if (best == null) {
        bestD = d;
        best = normal;
        continue;
      }
      final tie = (d - bestD).abs() <= 1e-9 * (1 + bestD);
      if (tie) {
        if (normal.x.abs() > best.x.abs()) best = normal;
      } else if (d < bestD) {
        bestD = d;
        best = normal;
      }
    }
  }
  return best;
}

Vec2 _nearestSideNormal(Rect2 box, Vec2 p) {
  final candidates = [
    (p.x - box.left).abs(),
    (box.right - p.x).abs(),
    (p.y - box.top).abs(),
    (box.bottom - p.y).abs(),
  ];
  const normals = [Vec2(-1, 0), Vec2(1, 0), Vec2(0, -1), Vec2(0, 1)];
  var best = 0;
  for (var i = 1; i < 4; i++) {
    if (candidates[i] < candidates[best]) best = i;
  }
  return normals[best];
}
