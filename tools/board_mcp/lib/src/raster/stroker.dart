library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_io/draw.dart';

const int _maxDashes = 20000;

List<List<double>> strokePolygons(
  PathData path, {
  required double width,
  required LineCap cap,
  required LineJoin join,
  required double tolerance,
  required double detail,
  List<double> dash = const [],
}) {
  final hw = width / 2;
  if (!(hw > 0) || !hw.isFinite) return const [];
  final out = <List<double>>[];
  final sides = (math.pi * math.sqrt(hw * detail)).ceil().clamp(4, 24) * 2;
  for (final line in path.flatten(tolerance: tolerance)) {
    var points = _distinct(line.points);
    if (points.isEmpty) continue;
    final closed = line.closed && points.length > 2;
    final pattern = [
      for (final d in dash)
        if (d.isFinite && d > 0) d,
    ];
    if (pattern.isNotEmpty && pattern.length == dash.length) {
      if (closed) points = [...points, points.first];
      for (final piece in _dashed(points, pattern)) {
        _stroke(out, piece, hw, cap, join, sides, closed: false);
      }
    } else {
      _stroke(out, points, hw, cap, join, sides, closed: closed);
    }
  }
  return out;
}

List<Vec2> _distinct(List<Vec2> points) {
  final out = <Vec2>[];
  for (final p in points) {
    if (!p.x.isFinite || !p.y.isFinite) continue;
    if (out.isEmpty || (p - out.last).lengthSquared > 1e-12) out.add(p);
  }
  return out;
}

List<List<Vec2>> _dashed(List<Vec2> points, List<double> pattern) {
  var total = 0.0;
  for (var i = 1; i < points.length; i++) {
    total += (points[i] - points[i - 1]).length;
  }
  final cycle = pattern.fold<double>(0, (a, b) => a + b);
  if (total / cycle * pattern.length > _maxDashes) return [points];
  final out = <List<Vec2>>[];
  var index = 0;
  var left = pattern[0];
  var on = true;
  var current = <Vec2>[points.first];
  for (var i = 1; i < points.length; i++) {
    var a = points[i - 1];
    final b = points[i];
    var length = (b - a).length;
    while (length > left) {
      final t = left / length;
      final p = Vec2(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t);
      if (on) {
        current.add(p);
        out.add(current);
      }
      current = <Vec2>[p];
      a = p;
      length -= left;
      index = (index + 1) % pattern.length;
      left = pattern[index];
      on = !on;
    }
    left -= length;
    if (on) {
      current.add(b);
    } else {
      current = <Vec2>[b];
    }
  }
  if (on && current.length > 1) out.add(current);
  return out;
}

void _stroke(
  List<List<double>> out,
  List<Vec2> points,
  double hw,
  LineCap cap,
  LineJoin join,
  int sides, {
  required bool closed,
}) {
  if (points.length == 1) {
    if (cap == LineCap.round) out.add(_disc(points.first, hw, sides));
    return;
  }
  final n = points.length;
  final segments = closed ? n : n - 1;
  for (var i = 0; i < segments; i++) {
    final a = points[i], b = points[(i + 1) % n];
    final d = b - a;
    final length = d.length;
    if (length == 0) continue;
    final nx = -d.y / length * hw, ny = d.x / length * hw;
    out.add([
      a.x - nx,
      a.y - ny,
      b.x - nx,
      b.y - ny,
      b.x + nx,
      b.y + ny,
      a.x + nx,
      a.y + ny,
    ]);
  }
  final firstJoin = closed ? 0 : 1;
  final lastJoin = closed ? n - 1 : n - 2;
  for (var i = firstJoin; i <= lastJoin; i++) {
    final v = points[i];
    if (join == LineJoin.round) {
      out.add(_disc(v, hw, sides));
      continue;
    }
    final miter = _miter(points[(i - 1 + n) % n], v, points[(i + 1) % n], hw);
    if (miter != null) out.add(miter);
  }
  if (!closed && cap == LineCap.round) {
    out
      ..add(_disc(points.first, hw, sides))
      ..add(_disc(points.last, hw, sides));
  }
}

List<double> _disc(Vec2 c, double r, int sides) {
  final out = List<double>.filled(sides * 2, 0);
  for (var i = 0; i < sides; i++) {
    final t = 2 * math.pi * i / sides;
    out[2 * i] = c.x + r * math.cos(t);
    out[2 * i + 1] = c.y + r * math.sin(t);
  }
  return out;
}

List<double>? _miter(Vec2 p, Vec2 v, Vec2 q, double hw) {
  final d1 = v - p, d2 = q - v;
  final l1 = d1.length, l2 = d2.length;
  if (l1 == 0 || l2 == 0) return null;
  final ax = d1.x / l1, ay = d1.y / l1, bx = d2.x / l2, by = d2.y / l2;
  final cross = ax * by - ay * bx;
  if (cross.abs() < 1e-9) return null;
  final side = cross > 0 ? -hw : hw;
  final o1x = -ay * side, o1y = ax * side, o2x = -by * side, o2y = bx * side;
  final denom = 1 + (ax * bx + ay * by);
  final List<double> wedge;
  if (denom >= 0.125) {
    wedge = [
      v.x,
      v.y,
      v.x + o1x,
      v.y + o1y,
      v.x + (o1x + o2x) / denom,
      v.y + (o1y + o2y) / denom,
      v.x + o2x,
      v.y + o2y,
    ];
  } else {
    wedge = [v.x, v.y, v.x + o1x, v.y + o1y, v.x + o2x, v.y + o2y];
  }
  return _positive(wedge);
}

List<double> _positive(List<double> xy) {
  final n = xy.length ~/ 2;
  var area = 0.0;
  for (var i = 0; i < n; i++) {
    final j = (i + 1) % n;
    area += xy[2 * i] * xy[2 * j + 1] - xy[2 * j] * xy[2 * i + 1];
  }
  if (area >= 0) return xy;
  return [
    for (var i = n - 1; i >= 0; i--) ...[xy[2 * i], xy[2 * i + 1]],
  ];
}
