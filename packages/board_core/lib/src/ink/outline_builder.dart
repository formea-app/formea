library;

import 'dart:math' as math;

import '../geometry/path_builder.dart';
import '../geometry/path_data.dart';
import '../geometry/vec2.dart';

const double _maxTurn = 1.75;

const double _arcTolerance = 0.1;

PathData buildStrokeOutline(List<Vec2> points, List<double> radii) =>
    (_Builder(points, radii)..run()).out.toPath();

final class _Builder {
  _Builder(this.c, this.r)
    : d = [
        for (var i = 0; i + 1 < c.length; i++) (c[i + 1] - c[i]).normalized(),
      ];

  final List<Vec2> c;
  final List<double> r;

  final List<Vec2> d;

  final PathBuilder out = PathBuilder();

  final List<Vec2> left = [];
  final List<Vec2> right = [];

  int start = 0;
  int last = 0;

  int markL = 0;
  int markR = 0;

  void run() {
    final n = c.length;
    _begin(0);
    for (var i = 1; i < n - 1; i++) {
      final dIn = d[i - 1], dOut = d[i];
      final turn = math.atan2(dIn.cross(dOut), dIn.dot(dOut));
      if (turn.abs() > _maxTurn) {
        _endAt(i);
        _begin(i);
        continue;
      }
      final j = _join(i, turn);
      if (!_advances(j.inL, j.inR, dIn)) {
        if (last > start) {
          _closeAtLast();
          _begin(last);
        }
        if (!_advances(j.inL, j.inR, dIn)) {
          _finish(i);
          _begin(i);
          continue;
        }
      }
      markL = left.length;
      markR = right.length;
      left.addAll(j.l);
      right.addAll(j.r);
      last = i;
    }
    _endAt(n - 1);
  }

  void _begin(int i) {
    final nn = d[i].perpendicular() * r[i];
    left
      ..clear()
      ..add(c[i] + nn);
    right
      ..clear()
      ..add(c[i] - nn);
    start = i;
    last = i;
    markL = 1;
    markR = 1;
  }

  bool _advances(Vec2 inL, Vec2 inR, Vec2 dir) =>
      (inL - left.last).dot(dir) > 1e-9 && (inR - right.last).dot(dir) > 1e-9;

  void _endAt(int i) {
    final nn = d[i - 1].perpendicular() * r[i];
    if (!_advances(c[i] + nn, c[i] - nn, d[i - 1]) && last > start) {
      _closeAtLast();
      _begin(last);
    }
    _finish(i);
  }

  void _closeAtLast() {
    left.length = markL;
    right.length = markR;
    _finish(last);
  }

  void _finish(int i) {
    final nn = d[i - 1].perpendicular() * r[i];
    left.add(c[i] + nn);
    right.add(c[i] - nn);
    _emit(i);
  }

  void _emit(int e) {
    final s = start;
    out.moveTo(left.first.x, left.first.y);
    for (var k = 1; k < left.length; k++) {
      out.lineTo(left[k].x, left[k].y);
    }
    final nEnd = d[e - 1].perpendicular();
    _cap(c[e], r[e], math.atan2(nEnd.y, nEnd.x));
    for (var k = right.length - 2; k >= 0; k--) {
      out.lineTo(right[k].x, right[k].y);
    }
    final nStart = d[s].perpendicular();
    _cap(c[s], r[s], math.atan2(-nStart.y, -nStart.x));
    out.close();
  }

  void _cap(Vec2 centre, double radius, double from) {
    const step = -math.pi / 2;
    final k = 4 / 3 * math.tan(step / 4) * radius;
    var a = from;
    for (var i = 0; i < 2; i++) {
      final b = a + step;
      final ca = math.cos(a), sa = math.sin(a);
      final cb = math.cos(b), sb = math.sin(b);
      out.cubicTo(
        centre.x + radius * ca - k * sa,
        centre.y + radius * sa + k * ca,
        centre.x + radius * cb + k * sb,
        centre.y + radius * sb - k * cb,
        centre.x + radius * cb,
        centre.y + radius * sb,
      );
      a = b;
    }
  }

  ({List<Vec2> l, List<Vec2> r, Vec2 inL, Vec2 inR}) _join(int i, double turn) {
    final ci = c[i], ri = r[i];
    final nIn = d[i - 1].perpendicular(), nOut = d[i].perpendicular();
    if (turn.abs() < 1e-9) {
      final pl = ci + nIn * ri, pr = ci - nIn * ri;
      return (l: [pl], r: [pr], inL: pl, inR: pr);
    }
    final bis = (nIn + nOut).normalized();
    final mitre = bis * (ri / bis.dot(nIn));
    final leftInside = turn > 0;
    final inner = leftInside ? ci + mitre : ci - mitre;
    final sign = leftInside ? -1.0 : 1.0;
    final arc = _arc(ci, ri, nIn * sign, turn);
    return leftInside
        ? (l: [inner], r: arc, inL: inner, inR: arc.first)
        : (l: arc, r: [inner], inL: arc.first, inR: inner);
  }

  List<Vec2> _arc(Vec2 centre, double radius, Vec2 from, double sweep) {
    final maxStep = radius > _arcTolerance
        ? 2 * math.acos(1 - _arcTolerance / radius)
        : math.pi / 2;
    final steps = math.max(1, (sweep.abs() / maxStep).ceil());
    final out = <Vec2>[];
    for (var k = 0; k <= steps; k++) {
      out.add(centre + from.rotatedRadians(sweep * k / steps) * radius);
    }
    return out;
  }
}
