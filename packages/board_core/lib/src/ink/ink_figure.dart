library;

import 'dart:math' as math;

import '../geometry/rect2.dart';
import '../geometry/vec2.dart';

part 'ink_scribble.dart';

sealed class InkFigure {
  const InkFigure();
}

final class InkLine extends InkFigure {
  const InkLine(this.from, this.to);

  final Vec2 from;

  final Vec2 to;

  @override
  String toString() => 'InkLine($from, $to)';
}

enum InkOutlineKind { rect, ellipse, diamond, triangle }

final class InkOutline extends InkFigure {
  const InkOutline(
    this.kind, {
    required this.center,
    required this.w,
    required this.h,
    this.rotation = 0,
    this.apex = 0.5,
    this.pointsDown = false,
  });

  final InkOutlineKind kind;

  final Vec2 center;

  final double w;

  final double h;

  final double rotation;

  final double apex;

  final bool pointsDown;

  Rect2 get box => Rect2.fromCenter(center, w, h);

  @override
  String toString() =>
      'InkOutline(${kind.name}, $center, $w × $h, $rotation°, apex $apex'
      '${pointsDown ? ', down' : ''})';
}

const double _straightDegrees = 12;

InkFigure? readInkFigure(List<Vec2> points) {
  final path = _clean(points);
  if (path.length < 2) return null;
  final length = _length(path);
  if (!(length > 0)) return null;
  final even = _resample(path, 72);
  return _line(even) ?? _outline(even);
}

InkLine? _line(List<Vec2> p) {
  final a = p.first, b = p.last;
  final chord = a.distanceTo(b);
  if (chord < 0.93 * _length(p)) return null;
  final n = (b - a) / chord;
  for (final q in p) {
    if (n.cross(q - a).abs() > 0.05 * chord) return null;
  }
  final d = b - a;
  const lean = 0.07;
  if (d.y.abs() <= lean * d.x.abs()) {
    final y = (a.y + b.y) / 2;
    return InkLine(Vec2(a.x, y), Vec2(b.x, y));
  }
  if (d.x.abs() <= lean * d.y.abs()) {
    final x = (a.x + b.x) / 2;
    return InkLine(Vec2(x, a.y), Vec2(x, b.y));
  }
  return InkLine(a, b);
}

InkOutline? _outline(List<Vec2> stroke) {
  final ring = _closed(stroke);
  if (ring == null) return null;
  final hull = _hullOf(ring);
  if (hull.length < 3) return null;
  final hullArea = _area(hull).abs();
  if (!(hullArea > 0)) return null;
  if (_area(ring).abs() < 0.86 * hullArea) return null;
  if (_length([...ring, ring.first]) > 1.2 * _length([...hull, hull.first])) {
    return null;
  }
  final around = _smallestBox(hull);
  if (math.min(around.w, around.h) < 0.15 * math.max(around.w, around.h)) {
    return null;
  }

  final scale = math.sqrt(hullArea);
  InkOutline? best;
  var bestError = double.infinity;
  for (final guess in [
    _ellipse(ring),
    _rect(ring, around.turn),
    _diamond(hull),
    _triangle(hull),
  ]) {
    if (guess == null) continue;
    final (corners, figure) = guess;
    var sum = 0.0, worst = 0.0;
    for (final q in ring) {
      final d = _distance(q, corners);
      sum += d;
      worst = math.max(worst, d);
    }
    if (figure.kind != InkOutlineKind.ellipse) {
      for (final corner in corners) {
        worst = math.max(worst, _distance(corner, ring));
      }
    }
    final error = sum / ring.length;
    if (error > _loose(figure.kind) * scale || worst > 0.15 * scale) continue;
    if (error < bestError) {
      bestError = error;
      best = figure;
    }
  }
  return best;
}

double _loose(InkOutlineKind kind) => switch (kind) {
  InkOutlineKind.rect || InkOutlineKind.ellipse => 0.03,
  InkOutlineKind.diamond || InkOutlineKind.triangle => 0.042,
};

typedef _Guess = (List<Vec2> corners, InkOutline figure);

List<Vec2> outlinePointsOf(InkOutline f) {
  final w = f.w / 2, h = f.h / 2;
  final local = switch (f.kind) {
    InkOutlineKind.rect => [Vec2(-w, -h), Vec2(w, -h), Vec2(w, h), Vec2(-w, h)],
    InkOutlineKind.diamond => [
      Vec2(0, -h),
      Vec2(w, 0),
      Vec2(0, h),
      Vec2(-w, 0),
    ],
    InkOutlineKind.triangle => [
      Vec2((f.apex - 0.5) * f.w, f.pointsDown ? h : -h),
      Vec2(w, f.pointsDown ? -h : h),
      Vec2(-w, f.pointsDown ? -h : h),
    ],
    InkOutlineKind.ellipse => [
      for (var i = 0; i < 48; i++)
        Vec2(w * math.cos(i * math.pi / 24), h * math.sin(i * math.pi / 24)),
    ],
  };
  final turn = f.rotation * math.pi / 180;
  return [for (final p in local) f.center + _turned(p, turn)];
}

List<Vec2>? _closed(List<Vec2> p) {
  final reach = p.length ~/ 5;
  var from = 0, to = p.length - 1;
  var gap = double.infinity;
  for (var i = 0; i <= reach; i++) {
    for (var j = p.length - 1 - reach; j < p.length; j++) {
      final d = p[i].distanceTo(p[j]);
      if (d < gap - 1e-9) {
        gap = d;
        from = i;
        to = j;
      }
    }
  }
  final size = Rect2.fromPoints(p);
  final across = math.sqrt(size.width * size.width + size.height * size.height);
  if (gap > 0.2 * across) return null;
  return p.sublist(from, to + 1);
}

_Guess? _ellipse(List<Vec2> ring) {
  var area = 0.0, cx = 0.0, cy = 0.0;
  final o = ring.first;
  for (var i = 0; i < ring.length; i++) {
    final a = ring[i] - o, b = ring[(i + 1) % ring.length] - o;
    final k = a.cross(b);
    area += k;
    cx += (a.x + b.x) * k;
    cy += (a.y + b.y) * k;
  }
  if (area.abs() < 1e-9) return null;
  final c = o + Vec2(cx / (3 * area), cy / (3 * area));
  var xx = 0.0, yy = 0.0, xy = 0.0;
  for (var i = 0; i < ring.length; i++) {
    final a = ring[i] - c, b = ring[(i + 1) % ring.length] - c;
    final k = a.cross(b);
    xx += (a.x * a.x + a.x * b.x + b.x * b.x) * k;
    yy += (a.y * a.y + a.y * b.y + b.y * b.y) * k;
    xy += (a.x * b.y + 2 * a.x * a.y + 2 * b.x * b.y + b.x * a.y) * k;
  }
  xx /= 6 * area;
  yy /= 6 * area;
  xy /= 12 * area;
  final mean = (xx + yy) / 2;
  final spread = math.sqrt((xx - yy) * (xx - yy) / 4 + xy * xy);
  final long = 4 * math.sqrt(math.max(0, mean + spread));
  final short = 4 * math.sqrt(math.max(0, mean - spread));
  if (!(short > 0)) return null;
  var turn = 0.5 * math.atan2(2 * xy, xx - yy) * 180 / math.pi;
  var w = long, h = short;
  if (turn.abs() > 45) {
    turn -= 90 * turn.sign;
    (w, h) = (h, w);
  }
  InkOutline figure(double w, double h, double turn) =>
      InkOutline(InkOutlineKind.ellipse, center: c, w: w, h: h, rotation: turn);
  final drawn = outlinePointsOf(figure(w, h, turn));
  if (long / short < 1.12) {
    final d = math.sqrt(long * short);
    return (drawn, figure(d, d, 0));
  }
  final straight = _straightDegrees + 90 * math.max(0, 1.45 - long / short);
  return (drawn, figure(w, h, turn.abs() <= straight ? 0 : turn));
}

_Guess? _rect(List<Vec2> ring, double around) {
  var turn = around * 180 / math.pi;
  turn -= 90 * (turn / 90).roundToDouble();
  final rad = turn * math.pi / 180;
  final p = [for (final q in ring) _turned(q, -rad)];
  final box = Rect2.fromPoints(p);
  double side(
    double at,
    double Function(Vec2) off,
    double Function(Vec2) on,
    double from,
    double size,
    double depth,
  ) {
    var sum = 0.0;
    var n = 0;
    for (final q in p) {
      final along = (on(q) - from) / size;
      if (along < 0.2 || along > 0.8) continue;
      if ((off(q) - at).abs() > 0.25 * depth) continue;
      sum += off(q);
      n++;
    }
    return n == 0 ? at : sum / n;
  }

  double x(Vec2 q) => q.x;
  double y(Vec2 q) => q.y;
  final l = side(box.left, x, y, box.top, box.height, box.width);
  final r = side(box.right, x, y, box.top, box.height, box.width);
  final t = side(box.top, y, x, box.left, box.width, box.height);
  final b = side(box.bottom, y, x, box.left, box.width, box.height);
  var w = r - l, h = b - t;
  if (!(w > 0) || !(h > 0)) return null;
  if (turn.abs() > 30 && w < 1.25 * h && h < 1.25 * w) return null;
  InkOutline figure(double w, double h, double turn) => InkOutline(
    InkOutlineKind.rect,
    center: _turned(Vec2((l + r) / 2, (t + b) / 2), rad),
    w: w,
    h: h,
    rotation: turn,
  );
  final drawn = outlinePointsOf(figure(w, h, turn));
  if ((w / h - 1).abs() < 0.08) w = h = math.sqrt(w * h);
  return (drawn, figure(w, h, turn.abs() <= _straightDegrees ? 0 : turn));
}

_Guess? _diamond(List<Vec2> hull) {
  Vec2 most(double Function(Vec2) f) =>
      hull.reduce((a, b) => f(a) >= f(b) ? a : b);
  final right = most((p) => p.x), left = most((p) => -p.x);
  final bottom = most((p) => p.y), top = most((p) => -p.y);
  final across = right - left, down = bottom - top;
  final lean =
      (math.atan2(across.y, across.x) + math.atan2(-down.x, down.y)) /
      2 *
      180 /
      math.pi;
  if (lean.abs() > 1.3 * _straightDegrees) return null;
  final center = (right + left + bottom + top) / 4;
  var w = across.length, h = down.length;
  final drawn = [top, right, bottom, left];
  if (!(w > 0) || !(h > 0)) return null;
  if ((left.lerp(right, 0.5) - top.lerp(bottom, 0.5)).length >
      0.12 * math.max(w, h)) {
    return null;
  }
  if ((w / h - 1).abs() < 0.08) w = h = math.sqrt(w * h);
  return (
    drawn,
    InkOutline(InkOutlineKind.diamond, center: center, w: w, h: h),
  );
}

_Guess? _triangle(List<Vec2> hull) {
  (Vec2, Vec2, Vec2)? best;
  var area = 0.0;
  for (var i = 0; i < hull.length - 2; i++) {
    for (var j = i + 1; j < hull.length - 1; j++) {
      for (var k = j + 1; k < hull.length; k++) {
        final a = (hull[j] - hull[i]).cross(hull[k] - hull[i]).abs();
        if (a > area) {
          area = a;
          best = (hull[i], hull[j], hull[k]);
        }
      }
    }
  }
  if (best == null) return null;
  final (a, b, c) = best;
  final middle = (a + b + c) / 3;
  InkOutline? chosen;
  var least = double.infinity;
  for (final (p, q, tip) in [(a, b, c), (b, c, a), (c, a, b)]) {
    final (from, to) = p.x <= q.x ? (p, q) : (q, p);
    final w = from.distanceTo(to);
    final u = (to - from) / w;
    final foot = u.dot(tip - from) / w;
    if (foot < -0.08 || foot > 1.08) continue;
    final height = u.cross(tip - from);
    var turn = math.atan2(u.y, u.x) * 180 / math.pi;
    if (turn.abs() <= _straightDegrees) turn = 0;
    if (90 - turn.abs() <= _straightDegrees) turn = 90 * turn.sign;
    final cost = turn == 0
        ? 0.0
        : turn.abs() == 90
        ? 1.0
        : 2 + 1 / w;
    if (cost >= least) continue;
    least = cost;
    final apex = (foot - 0.5).abs() < 0.08
        ? 0.5
        : foot < 0.08
        ? 0.0
        : foot > 0.92
        ? 1.0
        : foot;
    final h = height.abs();
    final off = Vec2((apex - 0.5) * w / 3, height > 0 ? -h / 6 : h / 6);
    chosen = InkOutline(
      InkOutlineKind.triangle,
      center: middle - _turned(off, turn * math.pi / 180),
      w: w,
      h: h,
      rotation: turn,
      apex: apex,
      pointsDown: height > 0,
    );
  }
  return chosen == null ? null : ([a, b, c], chosen);
}

Vec2 _turned(Vec2 p, double radians) {
  if (radians == 0) return p;
  final c = math.cos(radians), s = math.sin(radians);
  return Vec2(p.x * c - p.y * s, p.x * s + p.y * c);
}

double _length(List<Vec2> p) {
  var sum = 0.0;
  for (var i = 1; i < p.length; i++) {
    sum += p[i].distanceTo(p[i - 1]);
  }
  return sum;
}

double _area(List<Vec2> ring) {
  var sum = 0.0;
  for (var i = 0; i < ring.length; i++) {
    sum += ring[i].cross(ring[(i + 1) % ring.length]);
  }
  return sum / 2;
}

List<Vec2> _resample(List<Vec2> p, int count) {
  final step = _length(p) / (count - 1);
  final out = <Vec2>[p.first];
  var walked = 0.0;
  for (var i = 1; i < p.length && out.length < count - 1; i++) {
    final d = p[i].distanceTo(p[i - 1]);
    while (out.length < count - 1 && walked + d >= step * out.length) {
      out.add(p[i - 1].lerp(p[i], (step * out.length - walked) / d));
    }
    walked += d;
  }
  return out..add(p.last);
}

double _distance(Vec2 p, List<Vec2> ring) {
  var best = double.infinity;
  for (var i = 0; i < ring.length; i++) {
    final a = ring[i], d = ring[(i + 1) % ring.length] - a;
    final l = d.lengthSquared;
    final t = l == 0 ? 0.0 : ((p - a).dot(d) / l).clamp(0.0, 1.0);
    best = math.min(best, p.distanceTo(a + d * t));
  }
  return best;
}

List<Vec2> _hullOf(List<Vec2> points) {
  final p = [...points]
    ..sort((a, b) => a.x != b.x ? a.x.compareTo(b.x) : a.y.compareTo(b.y));
  List<Vec2> half(Iterable<Vec2> from) {
    final out = <Vec2>[];
    for (final q in from) {
      while (out.length > 1 &&
          (out.last - out[out.length - 2]).cross(q - out.last) <= 0) {
        out.removeLast();
      }
      out.add(q);
    }
    return out..removeLast();
  }

  return [...half(p), ...half(p.reversed)];
}

({double turn, double w, double h}) _smallestBox(List<Vec2> hull) {
  var best = (turn: 0.0, w: 0.0, h: 0.0);
  var area = double.infinity;
  for (var i = 0; i < hull.length; i++) {
    final d = hull[(i + 1) % hull.length] - hull[i];
    final turn = math.atan2(d.y, d.x);
    final box = Rect2.fromPoints([for (final q in hull) _turned(q, -turn)]);
    if (box.width * box.height < area) {
      area = box.width * box.height;
      best = (turn: turn, w: box.width, h: box.height);
    }
  }
  return best;
}
