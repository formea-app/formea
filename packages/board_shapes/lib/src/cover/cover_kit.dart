part of 'cover_design.dart';

ColorValue _white(double alpha) => ColorValue.white.withOpacity(alpha);

ColorValue _black(double alpha) => ColorValue.black.withOpacity(alpha);

Rect2 _bounds(double w, double h) => Rect2.fromLTWH(0, 0, w, h);

ShapeDetail _ground(
  double w,
  double h,
  ColorValue color, [
  double spread = 0.1,
]) => ShapeDetail.art(
  PathData.rect(_bounds(w, h)),
  fill: ArtLinearGradient(
    from: Vec2.zero,
    to: Vec2(w * 0.55, h),
    stops: const [0, 1],
    colors: [coverShade(color, spread), coverShade(color, -spread)],
  ),
);

ShapeDetail _filled(PathBuilder b, ArtPaint paint) =>
    ShapeDetail.art(b.toPath(), fill: paint);

ShapeDetail _flat(PathBuilder b, ColorValue color) =>
    _filled(b, ArtColor(color));

ShapeDetail _lined(PathBuilder b, ColorValue color, double width) =>
    ShapeDetail.art(b.toPath(), stroke: ArtColor(color), strokeWidth: width);

ArtRadialGradient _glow(
  Vec2 center,
  double radius,
  ColorValue color,
  double alpha,
) => ArtRadialGradient(
  center: center,
  radius: radius,
  stops: const [0, 1],
  colors: [color.withOpacity(alpha), color.withOpacity(0)],
);

final class _Rand {
  _Rand(int seed) : _s = seed % 2147483646 + 1;

  int _s;

  double next() {
    _s = (_s * 16807) % 2147483647;
    return (_s - 1) / 2147483646;
  }

  double range(double a, double b) => a + (b - a) * next();
}

List<Vec2> _clip(List<Vec2> poly, Rect2 r) {
  Vec2 atX(Vec2 a, Vec2 b, double x) =>
      Vec2(x, a.y + (b.y - a.y) * (x - a.x) / (b.x - a.x));
  Vec2 atY(Vec2 a, Vec2 b, double y) =>
      Vec2(a.x + (b.x - a.x) * (y - a.y) / (b.y - a.y), y);
  var out = poly;
  out = _clipEdge(out, (p) => p.x >= r.left, (a, b) => atX(a, b, r.left));
  out = _clipEdge(out, (p) => p.x <= r.right, (a, b) => atX(a, b, r.right));
  out = _clipEdge(out, (p) => p.y >= r.top, (a, b) => atY(a, b, r.top));
  return _clipEdge(out, (p) => p.y <= r.bottom, (a, b) => atY(a, b, r.bottom));
}

List<Vec2> _clipEdge(
  List<Vec2> poly,
  bool Function(Vec2 p) inside,
  Vec2 Function(Vec2 a, Vec2 b) cut,
) {
  if (poly.isEmpty) return poly;
  final out = <Vec2>[];
  var prev = poly.last;
  for (final p in poly) {
    final now = inside(p), before = inside(prev);
    if (now) {
      if (!before) out.add(cut(prev, p));
      out.add(p);
    } else if (before) {
      out.add(cut(prev, p));
    }
    prev = p;
  }
  return out;
}

void _polygon(PathBuilder b, List<Vec2> pts, Rect2 r) {
  final c = _clip(pts, r);
  if (c.length < 3) return;
  b.moveTo(c.first.x, c.first.y);
  for (var i = 1; i < c.length; i++) {
    b.lineTo(c[i].x, c[i].y);
  }
  b.close();
}

List<Vec2> _circle(double cx, double cy, double radius, [int n = 96]) => [
  for (var i = 0; i < n; i++)
    Vec2(
      cx + radius * math.cos(2 * math.pi * i / n),
      cy + radius * math.sin(2 * math.pi * i / n),
    ),
];

void _polyline(PathBuilder b, List<Vec2> pts, Rect2 r) {
  Vec2? pen;
  for (var i = 1; i < pts.length; i++) {
    final seg = _clipSegment(pts[i - 1], pts[i], r);
    if (seg == null) {
      pen = null;
      continue;
    }
    if (pen != seg.$1) b.moveTo(seg.$1.x, seg.$1.y);
    b.lineTo(seg.$2.x, seg.$2.y);
    pen = seg.$2 == pts[i] ? seg.$2 : null;
  }
}

(Vec2, Vec2)? _clipSegment(Vec2 a, Vec2 b, Rect2 r) {
  final d = b - a;
  var t0 = 0.0, t1 = 1.0;
  for (final (p, q) in [
    (-d.x, a.x - r.left),
    (d.x, r.right - a.x),
    (-d.y, a.y - r.top),
    (d.y, r.bottom - a.y),
  ]) {
    if (p == 0) {
      if (q < 0) return null;
      continue;
    }
    final t = q / p;
    if (p < 0) {
      if (t > t1) return null;
      if (t > t0) t0 = t;
    } else {
      if (t < t0) return null;
      if (t < t1) t1 = t;
    }
  }
  return (a + d * t0, a + d * t1);
}

List<Vec2> _wave(
  double x0,
  double x1,
  double base,
  double amp,
  double period,
  double phase,
) {
  final n = ((x1 - x0) / 4).clamp(24, 160).round();
  return [
    for (var i = 0; i <= n; i++)
      Vec2(
        x0 + (x1 - x0) * i / n,
        base +
            amp *
                math.sin(
                  2 * math.pi * (x0 + (x1 - x0) * i / n) / period + phase,
                ),
      ),
  ];
}

void _stitches(PathBuilder b, Rect2 r, double dash, double gap) {
  void side(Vec2 from, Vec2 to) {
    final len = (to - from).length - gap;
    if (len <= dash) return;
    final n = math.max(1, ((len + gap) / (dash + gap)).round());
    final g = n > 1 ? (len - n * dash) / (n - 1) : 0.0;
    final dir = (to - from) / (to - from).length;
    var p = from + dir * (gap / 2);
    for (var i = 0; i < n; i++) {
      final q = p + dir * dash;
      b
        ..moveTo(p.x, p.y)
        ..lineTo(q.x, q.y);
      p = q + dir * g;
    }
  }

  side(r.topLeft, r.topRight);
  side(r.topRight, r.bottomRight);
  side(r.bottomRight, r.bottomLeft);
  side(r.bottomLeft, r.topLeft);
}
