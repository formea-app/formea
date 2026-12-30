library;

import 'dart:math' as math;

import '../geometry/path_data.dart';
import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../model/node.dart';
import '../values/enums.dart';
import 'ink_curve.dart';
import 'outline_builder.dart';

final class StrokeOutlineOptions {
  const StrokeOutlineOptions({
    required this.size,
    this.thinning = 0.5,
    this.smoothing = 0.5,
    this.streamline = 0.5,
    this.taperStart = false,
    this.taperEnd = false,
    this.simulatePressure = true,
  });

  factory StrokeOutlineOptions.forBrush(InkBrush brush, double size) =>
      switch (brush) {
        InkBrush.pen => StrokeOutlineOptions(
          size: size,
          thinning: 0.6,
          smoothing: 0.5,
          streamline: 0.5,
        ),
        InkBrush.marker => StrokeOutlineOptions(
          size: size,
          thinning: 0.1,
          smoothing: 0.5,
          streamline: 0.45,
          simulatePressure: false,
        ),
        InkBrush.highlighter => StrokeOutlineOptions(
          size: size,
          thinning: 0,
          smoothing: 0.6,
          streamline: 0.5,
          simulatePressure: false,
        ),
        InkBrush.pencil => StrokeOutlineOptions(
          size: size,
          thinning: 0.5,
          smoothing: 0.35,
          streamline: 0.3,
          taperStart: true,
          taperEnd: true,
        ),
      };

  final double size;

  final double thinning;

  final double smoothing;

  final double streamline;

  final bool taperStart;

  final bool taperEnd;

  final bool simulatePressure;

  @override
  bool operator ==(Object other) =>
      other is StrokeOutlineOptions &&
      other.size == size &&
      other.thinning == thinning &&
      other.smoothing == smoothing &&
      other.streamline == streamline &&
      other.taperStart == taperStart &&
      other.taperEnd == taperEnd &&
      other.simulatePressure == simulatePressure;

  @override
  int get hashCode => Object.hash(
    size,
    thinning,
    smoothing,
    streamline,
    taperStart,
    taperEnd,
    simulatePressure,
  );

  @override
  String toString() =>
      'StrokeOutlineOptions(size: $size, thinning: $thinning, '
      'smoothing: $smoothing, streamline: $streamline, '
      'taper: $taperStart/$taperEnd, simulatePressure: $simulatePressure)';
}

PathData strokeOutline(List<InkSample> samples, StrokeOutlineOptions options) {
  final size = options.size;
  if (!size.isFinite || size <= 0) return PathData.empty;
  final raw = [
    for (final s in samples)
      if (s.x.isFinite && s.y.isFinite) s,
  ];
  if (raw.isEmpty) return PathData.empty;

  final thinning = _unit(options.thinning);
  final hasPressure = raw.any((s) => s.pressure != 1);
  final pressures = strokePressures(raw, options);
  final minRadius = math.max(size * 0.025, 1e-4);
  double radiusOf(double p) =>
      math.max(size / 2 * (1 - thinning * (1 - p)), minRadius);

  final line = _centreLine(raw, pressures, size, options);
  if (line.points.length == 1) {
    final peak = hasPressure ? pressures.reduce(math.max) : 1.0;
    final r = radiusOf(peak);
    return PathData.ellipse(Rect2.fromCenter(line.points.first, 2 * r, 2 * r));
  }
  final radii = _radii(line, radiusOf, minRadius, size, options);
  return buildStrokeOutline(line.points, radii);
}

List<double> strokePressures(
  List<InkSample> samples,
  StrokeOutlineOptions options,
) => samples.any((s) => s.pressure != 1)
    ? [for (final s in samples) _unit(s.pressure, fallback: 1)]
    : options.simulatePressure
    ? _simulatedPressure(samples, options.size)
    : List<double>.filled(samples.length, 1);

double _unit(double v, {double fallback = 0}) =>
    v.isFinite ? v.clamp(0.0, 1.0) : fallback;

List<double> _simulatedPressure(List<InkSample> raw, double size) {
  final out = List<double>.filled(raw.length, 0.6);
  var p = 0.6;
  for (var i = 1; i < raw.length; i++) {
    final a = raw[i - 1], b = raw[i];
    final dist = math.sqrt(
      (b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y),
    );
    final ta = a.timeMs, tb = b.timeMs;
    final dt = (ta != null && tb != null) ? math.max(1, tb - ta) : 16;
    final speed = dist * (16 / dt) / size;
    final target = (1 - 0.12 * speed).clamp(0.25, 1.0);
    p += (target - p) * 0.3;
    out[i] = p;
  }
  return out;
}

typedef _Line = ({List<Vec2> points, List<double> pressures});

_Line _curveThrough(List<InkSample> raw, List<double> pressures, double step) {
  final p = <Vec2>[];
  final w = <double>[];
  for (var i = 0; i < raw.length; i++) {
    final v = Vec2(raw[i].x, raw[i].y);
    if (p.isNotEmpty && (v - p.last).lengthSquared < 1e-12) continue;
    p.add(v);
    w.add(pressures[i]);
  }
  final n = p.length;
  if (n < 3) return (points: p, pressures: w);
  final curve = InkCurve(p);
  final outP = <Vec2>[p.first];
  final outW = <double>[w.first];
  for (var i = 0; i + 1 < n; i++) {
    final parts = (p[i].distanceTo(p[i + 1]) / step).ceil();
    if (parts > 1) {
      final segment = curve.segment(i);
      for (var k = 1; k < parts; k++) {
        final t = k / parts;
        outP.add(segment.at(t));
        outW.add(w[i] + (w[i + 1] - w[i]) * t);
      }
    }
    outP.add(p[i + 1]);
    outW.add(w[i + 1]);
  }
  return (points: outP, pressures: outW);
}

_Line _centreLine(
  List<InkSample> samples,
  List<double> samplePressures,
  double size,
  StrokeOutlineOptions options,
) {
  final filtered = options.streamline > 0 || options.smoothing > 0;
  final curve = _curveThrough(
    samples,
    samplePressures,
    filtered ? math.max(size * 0.25, 0.75) : double.infinity,
  );
  final raw = curve.points, pressures = curve.pressures;
  final follow = 1 - 0.85 * _unit(options.streamline);
  final minDist = math.max(size * 0.08, 0.05);
  final minDist2 = minDist * minDist;
  final pts = <Vec2>[];
  final prs = <double>[];
  var sx = raw.first.x, sy = raw.first.y;
  for (var i = 0; i < raw.length; i++) {
    if (i > 0) {
      sx += (raw[i].x - sx) * follow;
      sy += (raw[i].y - sy) * follow;
    }
    final p = Vec2(sx, sy);
    if (pts.isEmpty || (p - pts.last).lengthSquared >= minDist2) {
      pts.add(p);
      prs.add(pressures[i]);
    }
  }
  final end = raw.last;
  if ((end - pts.last).lengthSquared >= minDist2) {
    pts.add(end);
    prs.add(pressures.last);
  } else if (pts.length > 1) {
    pts[pts.length - 1] = end;
    prs[prs.length - 1] = pressures.last;
  }
  if (pts.length > 2) _smooth(pts, _unit(options.smoothing));
  final outPts = <Vec2>[pts.first];
  final outPrs = <double>[prs.first];
  for (var i = 1; i < pts.length; i++) {
    if ((pts[i] - outPts.last).lengthSquared > 1e-12) {
      outPts.add(pts[i]);
      outPrs.add(prs[i]);
    } else if (i == pts.length - 1) {
      outPts[outPts.length - 1] = pts[i];
    }
  }
  return (points: outPts, pressures: outPrs);
}

void _smooth(List<Vec2> pts, double smoothing) {
  if (smoothing <= 0) return;
  final w = smoothing / 4;
  for (var pass = 0; pass < 2; pass++) {
    var prev = pts.first;
    for (var i = 1; i < pts.length - 1; i++) {
      final cur = pts[i];
      final next = pts[i + 1];
      pts[i] = Vec2(
        cur.x * (1 - 2 * w) + (prev.x + next.x) * w,
        cur.y * (1 - 2 * w) + (prev.y + next.y) * w,
      );
      prev = cur;
    }
  }
}

List<double> _radii(
  _Line line,
  double Function(double) radiusOf,
  double minRadius,
  double size,
  StrokeOutlineOptions options,
) {
  final pts = line.points;
  final n = pts.length;
  final along = List<double>.filled(n, 0);
  for (var i = 1; i < n; i++) {
    along[i] = along[i - 1] + pts[i].distanceTo(pts[i - 1]);
  }
  final total = along.last;
  final taper = 4 * size;
  double ease(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * (2 - x);
  }

  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    var r = radiusOf(line.pressures[i]);
    if (options.taperStart) r *= ease(along[i] / taper);
    if (options.taperEnd) r *= ease((total - along[i]) / taper);
    r = math.max(r, minRadius);
    if (i > 0) {
      final step = 0.5 * (along[i] - along[i - 1]);
      r = r.clamp(math.max(out[i - 1] - step, minRadius), out[i - 1] + step);
    }
    out[i] = r;
  }
  return out;
}
