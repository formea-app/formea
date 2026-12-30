library;

import 'dart:math' as math;

import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../model/keys.dart';
import '../model/node.dart';
import '../util/json.dart';
import 'ink_box.dart';
import 'ink_curve.dart';
import 'stroke_outline.dart';

List<List<InkSample>>? rubInk(
  List<InkSample> samples, {
  required StrokeOutlineOptions options,
  required Vec2 from,
  required Vec2 to,
  required double radius,
}) {
  final size = options.size;
  final raw = <InkSample>[];
  final p = <Vec2>[];
  for (final s in samples) {
    final v = Vec2(s.x, s.y);
    if (!v.x.isFinite || !v.y.isFinite) continue;
    if (p.isNotEmpty && (v - p.last).lengthSquared < 1e-12) continue;
    raw.add(s);
    p.add(v);
  }
  if (raw.isEmpty || !(radius > 0)) return null;
  final thinning = options.thinning.clamp(0.0, 1.0);
  final pressures = strokePressures(raw, options);
  double reach(double pressure) =>
      radius + size / 2 * (1 - thinning * (1 - pressure));

  if (p.length == 1) {
    final gone = _toSegment(p.single, from, to) <= reach(pressures.single);
    return gone ? const [] : null;
  }

  final curve = InkCurve(p);
  final erased = _erased(curve, pressures, from, to, reach, radius + size / 2);
  if (erased.isEmpty) return null;

  final last = (p.length - 1).toDouble();
  final crumb = math.max(size / 2, 2.0);
  final pieces = <List<InkSample>>[];
  void keep(double a, double b) {
    if (b <= a) return;
    final piece = _piece(raw, pressures, curve, a, b, math.max(size, 4));
    if (_length(piece) >= crumb) pieces.add(_pressed(piece, options));
  }

  var at = 0.0;
  for (final (a, b) in erased) {
    if (a > at) keep(at, a);
    at = b;
  }
  if (at < last) keep(at, last);
  return pieces;
}

Map<String, Object?> inkPiecePatch(InkNode node, List<InkSample> samples) {
  final r = Rect2.fromPoints([for (final s in samples) Vec2(s.x, s.y)]);
  final w = math.max(r.width, 1.0), h = math.max(r.height, 1.0);
  final left = r.center.x - w / 2, top = r.center.y - h / 2;
  final centre = node.toPage.apply(r.center);
  return {
    K.x: jsonNum(centre.x - w / 2),
    K.y: jsonNum(centre.y - h / 2),
    K.w: jsonNum(w),
    K.h: jsonNum(h),
    K.bw: jsonNum(w),
    K.bh: jsonNum(h),
    ...InkNode.encodeSamples([
      for (final s in samples)
        InkSample(
          s.x - left,
          s.y - top,
          pressure: s.pressure,
          altitude: s.altitude,
          azimuth: s.azimuth,
          timeMs: s.timeMs,
        ),
    ]),
  };
}

List<Map<String, Object?>>? rubInkNode(
  InkNode node, {
  required Vec2 from,
  required Vec2 to,
  required double radius,
}) {
  final inside = node.toPage.inverted();
  if (inside == null) return null;
  final pieces = rubInk(
    inkNodeLocalSamples(node),
    options: StrokeOutlineOptions.forBrush(node.brush, node.size),
    from: inside.apply(from),
    to: inside.apply(to),
    radius: radius,
  );
  if (pieces == null) return null;
  final byLength = [for (final s in pieces) (_length(s), s)]
    ..sort((a, b) => b.$1.compareTo(a.$1));
  return [for (final (_, s) in byLength) inkPiecePatch(node, s)];
}

const double _hair = 0.2;

List<(double, double)> _erased(
  InkCurve curve,
  List<double> pressures,
  Vec2 from,
  Vec2 to,
  double Function(double pressure) reach,
  double farthest,
) {
  final p = curve.points;
  final area = Rect2.fromPoints([from, to]).inflate(farthest);
  final out = <(double, double)>[];
  var start = -1.0, end = -1.0, length = 0.0;
  void close() {
    final whole = start <= 0 && end >= p.length - 1;
    if (start >= 0 && (length > _hair || whole)) out.add((start, end));
    start = -1;
    length = 0;
  }

  for (var i = 0; i + 1 < p.length; i++) {
    final a = p[i], b = p[i + 1];
    final gap = a.distanceTo(b);
    if (math.min(a.x, b.x) - gap / 2 > area.right ||
        math.max(a.x, b.x) + gap / 2 < area.left ||
        math.min(a.y, b.y) - gap / 2 > area.bottom ||
        math.max(a.y, b.y) + gap / 2 < area.top) {
      continue;
    }
    final parts = (gap / 2).ceil().clamp(1, 64);
    final segment = parts == 1 ? null : curve.segment(i);
    var u = a;
    for (var k = 0; k < parts; k++) {
      final v = k == parts - 1 ? b : segment!.at((k + 1) / parts);
      final w =
          pressures[i] + (pressures[i + 1] - pressures[i]) * (k + 0.5) / parts;
      final cut = _inside(u, v, from, to, reach(w));
      if (cut != null) {
        final c0 = i + (k + cut.$1) / parts, c1 = i + (k + cut.$2) / parts;
        if (start >= 0 && c0 - end > 1e-9) close();
        if (start < 0) start = c0;
        end = c1;
        length += u.distanceTo(v) * (cut.$2 - cut.$1);
      }
      u = v;
    }
  }
  close();
  return out;
}

(double, double)? _inside(Vec2 a, Vec2 b, Vec2 c, Vec2 d, double r) {
  var lo = double.infinity, hi = double.negativeInfinity;
  void add(double t0, double t1) {
    final x = math.max(t0, 0.0), y = math.min(t1, 1.0);
    if (y <= x) return;
    lo = math.min(lo, x);
    hi = math.max(hi, y);
  }

  final ab = b - a;
  final len2 = ab.lengthSquared;
  if (len2 == 0) return null;
  void disc(Vec2 o) {
    final m = a - o;
    final half = m.dot(ab) / len2;
    final root = half * half - (m.lengthSquared - r * r) / len2;
    if (root <= 0) return;
    final s = math.sqrt(root);
    add(-half - s, -half + s);
  }

  disc(c);
  final cd = d - c;
  final long = cd.length;
  if (long > 0) {
    disc(d);
    final along = cd / long;
    final m = a - c;
    final (x0, x1) = _between(m.dot(along), ab.dot(along), 0, long);
    final (y0, y1) = _between(along.cross(m), along.cross(ab), -r, r);
    add(math.max(x0, y0), math.min(x1, y1));
  }
  return hi > lo ? (lo, hi) : null;
}

(double, double) _between(double start, double slope, double lo, double hi) {
  if (slope.abs() < 1e-12) {
    return start >= lo && start <= hi
        ? (double.negativeInfinity, double.infinity)
        : (1, 0);
  }
  final a = (lo - start) / slope, b = (hi - start) / slope;
  return a < b ? (a, b) : (b, a);
}

List<InkSample> _piece(
  List<InkSample> raw,
  List<double> pressures,
  InkCurve curve,
  double a,
  double b,
  double spacing,
) {
  final out = <InkSample>[];
  final last = raw.length - 1;
  void whole(int i) => out.add(_withPressure(raw[i], pressures[i]));
  void between(int i, double t) =>
      out.add(_mix(raw, pressures, i, t, curve.segment(i).at(t)));

  void along(int i, double t0, double t1) {
    final gap = curve.points[i].distanceTo(curve.points[i + 1]) * (t1 - t0);
    final parts = (gap / spacing).round();
    for (var k = 1; k < parts; k++) {
      between(i, t0 + (t1 - t0) * k / parts);
    }
  }

  final i0 = math.min(a.floor(), last), i1 = math.min(b.floor(), last);
  final t0 = a - i0, t1 = b - i1;
  if (t0 > 0) {
    between(i0, t0);
    along(i0, t0, i0 == i1 ? t1 : 1);
  } else {
    whole(i0);
    if (i0 == i1 && t1 > 0) along(i0, 0, t1);
  }
  for (var i = i0 + 1; i <= i1; i++) {
    whole(i);
    if (i == i1 && t1 > 0) along(i, 0, t1);
  }
  if (t1 > 0) between(i1, t1);
  return out;
}

InkSample _mix(
  List<InkSample> raw,
  List<double> pressures,
  int i,
  double t,
  Vec2 at,
) {
  final a = raw[i], b = raw[i + 1];
  final near = t < 0.5 ? a : b;
  final ta = a.timeMs, tb = b.timeMs;
  return InkSample(
    at.x,
    at.y,
    pressure: pressures[i] + (pressures[i + 1] - pressures[i]) * t,
    altitude: near.altitude,
    azimuth: near.azimuth,
    timeMs: ta == null || tb == null ? null : ta + ((tb - ta) * t).round(),
  );
}

InkSample _withPressure(InkSample s, double pressure) => s.pressure == pressure
    ? s
    : InkSample(
        s.x,
        s.y,
        pressure: pressure,
        altitude: s.altitude,
        azimuth: s.azimuth,
        timeMs: s.timeMs,
      );

List<InkSample> _pressed(List<InkSample> piece, StrokeOutlineOptions options) {
  if (!options.simulatePressure || piece.any((s) => s.pressure < 0.9995)) {
    return piece;
  }
  return [_withPressure(piece.first, 0.999), ...piece.skip(1)];
}

double _length(List<InkSample> s) {
  var out = 0.0;
  for (var i = 1; i < s.length; i++) {
    final dx = s[i].x - s[i - 1].x, dy = s[i].y - s[i - 1].y;
    out += math.sqrt(dx * dx + dy * dy);
  }
  return out;
}

double _toSegment(Vec2 p, Vec2 a, Vec2 b) {
  final ab = b - a;
  final len2 = ab.lengthSquared;
  if (len2 == 0) return p.distanceTo(a);
  final t = ((p - a).dot(ab) / len2).clamp(0.0, 1.0);
  return p.distanceTo(a + ab * t);
}
