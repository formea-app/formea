library;

import 'dart:math' as math;

import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import 'attach.dart';

const double elbowStub = 16;

const double elbowClearance = 8;

const double _eps = 1e-9;

List<Vec2> elbowPolyline(ResolvedEnd a, ResolvedEnd b, List<Vec2> waypoints) {
  final dirA = a.isBound ? axisSnap(a.direction) : null;
  final dirB = b.isBound ? axisSnap(b.direction) : null;
  final sa = dirA == null ? a.point : a.point + dirA * elbowStub;
  final sb = dirB == null ? b.point : b.point + dirB * elbowStub;
  if (waypoints.isNotEmpty) {
    return _throughWaypoints(a.point, dirA, sa, waypoints, sb, dirB, b.point);
  }
  final boxA = a.bounds ?? _pointRect(a.point);
  final boxB = b.bounds ?? _pointRect(b.point);
  _Candidate? best;
  for (final inner in _innerCandidates(sa, sb, boxA, boxB)) {
    final pts = simplifyOrthogonal([
      a.point,
      if (dirA != null) sa,
      ...inner,
      if (dirB != null) sb,
      b.point,
    ]);
    final c = _Candidate.score(
      pts,
      dirA,
      dirB,
      a.isBound ? boxA.inflate(elbowClearance) : null,
      b.isBound ? boxB.inflate(elbowClearance) : null,
    );
    if (best == null || c.compareTo(best) < 0) best = c;
  }
  return best!.points;
}

Rect2 _pointRect(Vec2 p) => Rect2.fromLTRB(p.x, p.y, p.x, p.y);

Iterable<List<Vec2>> _innerCandidates(
  Vec2 sa,
  Vec2 sb,
  Rect2 boxA,
  Rect2 boxB,
) sync* {
  if ((sa.x - sb.x).abs() <= _eps || (sa.y - sb.y).abs() <= _eps) {
    yield const [];
  }
  yield [Vec2(sb.x, sa.y)];
  yield [Vec2(sa.x, sb.y)];
  final mx = _gapMiddle(
    boxA.left,
    boxA.right,
    boxB.left,
    boxB.right,
    sa.x,
    sb.x,
  );
  final my = _gapMiddle(
    boxA.top,
    boxA.bottom,
    boxB.top,
    boxB.bottom,
    sa.y,
    sb.y,
  );
  yield [Vec2(mx, sa.y), Vec2(mx, sb.y)];
  yield [Vec2(sa.x, my), Vec2(sb.x, my)];
  final top = math.min(
    math.min(boxA.top, boxB.top) - elbowStub,
    math.min(sa.y, sb.y),
  );
  final bottom = math.max(
    math.max(boxA.bottom, boxB.bottom) + elbowStub,
    math.max(sa.y, sb.y),
  );
  final left = math.min(
    math.min(boxA.left, boxB.left) - elbowStub,
    math.min(sa.x, sb.x),
  );
  final right = math.max(
    math.max(boxA.right, boxB.right) + elbowStub,
    math.max(sa.x, sb.x),
  );
  yield [Vec2(sa.x, top), Vec2(sb.x, top)];
  yield [Vec2(sa.x, bottom), Vec2(sb.x, bottom)];
  yield [Vec2(left, sa.y), Vec2(left, sb.y)];
  yield [Vec2(right, sa.y), Vec2(right, sb.y)];
}

double _gapMiddle(
  double a0,
  double a1,
  double b0,
  double b1,
  double sa,
  double sb,
) {
  if (a1 <= b0) return (a1 + b0) / 2;
  if (b1 <= a0) return (b1 + a0) / 2;
  return (sa + sb) / 2;
}

final class _Candidate {
  _Candidate(
    this.points,
    this.tier,
    this.bends,
    this.length,
    this.balance,
    this.key,
  );

  factory _Candidate.score(
    List<Vec2> points,
    Vec2? dirA,
    Vec2? dirB,
    Rect2? boxA,
    Rect2? boxB,
  ) {
    final m = points.length - 1;
    var valid = true;
    if (m >= 1) {
      if (dirA != null && (points[1] - points[0]).dot(dirA) <= 0) {
        valid = false;
      }
      if (dirB != null && (points[m] - points[m - 1]).dot(dirB) >= 0) {
        valid = false;
      }
    }
    var crosses = false;
    for (var k = 0; k < m && !crosses; k++) {
      final p = points[k], q = points[k + 1];
      if (boxA != null && k != 0 && crossesInterior(p, q, boxA)) {
        crosses = true;
      }
      if (boxB != null && k != m - 1 && crossesInterior(p, q, boxB)) {
        crosses = true;
      }
    }
    final canon = _canonical(points);
    var length = 0.0, balance = 0.0;
    for (var k = 1; k < canon.length; k++) {
      final l = canon[k].distanceTo(canon[k - 1]);
      length += l;
      balance += l * l;
    }
    return _Candidate(
      points,
      !valid ? 2 : (crosses ? 1 : 0),
      math.max(0, points.length - 2),
      (length * 1e4).round(),
      (balance * 1e2).round(),
      canon,
    );
  }

  final List<Vec2> points;

  final int tier;

  final int bends;

  final int length;

  final int balance;

  final List<Vec2> key;

  int compareTo(_Candidate o) {
    if (tier != o.tier) return tier.compareTo(o.tier);
    final order = tier == 0
        ? [bends - o.bends, length - o.length]
        : [length - o.length, bends - o.bends];
    for (final c in order) {
      if (c != 0) return c.sign;
    }
    if (balance != o.balance) return balance.compareTo(o.balance);
    return _compareLex(key, o.key);
  }
}

List<Vec2> _canonical(List<Vec2> points) {
  final rev = points.reversed.toList();
  return _compareLex(points, rev) <= 0 ? points : rev;
}

int _compareLex(List<Vec2> a, List<Vec2> b) {
  final n = math.min(a.length, b.length);
  for (var i = 0; i < n; i++) {
    final cx = a[i].x.compareTo(b[i].x);
    if (cx != 0) return cx;
    final cy = a[i].y.compareTo(b[i].y);
    if (cy != 0) return cy;
  }
  return a.length.compareTo(b.length);
}

bool crossesInterior(Vec2 p, Vec2 q, Rect2 r) {
  if (r.isEmpty) return false;
  const e = 1e-7;
  final l = r.left + e, t = r.top + e, rr = r.right - e, b = r.bottom - e;
  if (l >= rr || t >= b) return false;
  var t0 = 0.0, t1 = 1.0;
  final dx = q.x - p.x, dy = q.y - p.y;
  for (final (pp, qq) in [
    (-dx, p.x - l),
    (dx, rr - p.x),
    (-dy, p.y - t),
    (dy, b - p.y),
  ]) {
    if (pp == 0) {
      if (qq < 0) return false;
      continue;
    }
    final u = qq / pp;
    if (pp < 0) {
      if (u > t1) return false;
      if (u > t0) t0 = u;
    } else {
      if (u < t0) return false;
      if (u < t1) t1 = u;
    }
  }
  return t1 - t0 > 1e-12;
}

List<Vec2> simplifyOrthogonal(List<Vec2> points) {
  final out = <Vec2>[];
  bool same(Vec2 a, Vec2 b) =>
      (a.x - b.x).abs() <= _eps && (a.y - b.y).abs() <= _eps;
  bool collinear(Vec2 a, Vec2 b, Vec2 c) {
    final u = b - a, v = c - b;
    return u.cross(v).abs() <= _eps * (1 + u.length * v.length);
  }

  for (final p in points) {
    if (out.isNotEmpty && same(out.last, p)) continue;
    while (out.length >= 2 && collinear(out[out.length - 2], out.last, p)) {
      out.removeLast();
    }
    if (out.isNotEmpty && same(out.last, p)) continue;
    out.add(p);
  }
  return out;
}

List<Vec2> _throughWaypoints(
  Vec2 a,
  Vec2? dirA,
  Vec2 sa,
  List<Vec2> waypoints,
  Vec2 sb,
  Vec2? dirB,
  Vec2 b,
) {
  final pts = <Vec2>[a, if (dirA != null) sa];
  var cur = sa;
  var horizontal = dirA == null ? null : dirA.y == 0;
  final targets = [...waypoints, sb];
  for (var i = 0; i < targets.length; i++) {
    final target = targets[i];
    final d = target - cur;
    var hFirst = horizontal ?? d.x.abs() >= d.y.abs();
    if (i == targets.length - 1 && dirB != null) {
      final lastLeg = hFirst ? Vec2(0, d.y) : Vec2(d.x, 0);
      if (lastLeg.dot(dirB) > _eps) hFirst = !hFirst;
    }
    final corner = hFirst ? Vec2(target.x, cur.y) : Vec2(cur.x, target.y);
    pts
      ..add(corner)
      ..add(target);
    final second = target - corner, first = corner - cur;
    if (second.lengthSquared > _eps * _eps) {
      horizontal = second.y.abs() <= _eps;
    } else if (first.lengthSquared > _eps * _eps) {
      horizontal = first.y.abs() <= _eps;
    }
    cur = target;
  }
  if (dirB != null) pts.add(b);
  return simplifyOrthogonal(pts);
}
