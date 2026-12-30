library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'draw_ops.dart';
import 'draw_style.dart';

ArtPaint scaledArtPaint(ArtPaint art, [double alpha = 1]) {
  switch (art) {
    case ArtColor(:final color):
      return ArtColor(scaleAlpha(color, alpha));
    case ArtLinearGradient(:final from, :final to, :final stops, :final colors):
      if (!_valid(stops, colors) || from == to) {
        return _flat(colors, alpha, last: from == to);
      }
      return ArtLinearGradient(
        from: from,
        to: to,
        stops: _clampStops(stops),
        colors: [for (final c in colors) scaleAlpha(c, alpha)],
      );
    case ArtRadialGradient(
      :final center,
      :final radius,
      :final stops,
      :final colors,
    ):
      if (!_valid(stops, colors) || !(radius > 0) || !radius.isFinite) {
        return _flat(colors, alpha, last: true);
      }
      return ArtRadialGradient(
        center: center,
        radius: radius,
        stops: _clampStops(stops),
        colors: [for (final c in colors) scaleAlpha(c, alpha)],
      );
  }
}

bool _valid(List<double> stops, List<ColorValue> colors) =>
    colors.length >= 2 &&
    stops.length == colors.length &&
    stops.every((s) => s.isFinite);

List<double> _clampStops(List<double> stops) {
  final out = <double>[];
  var prev = 0.0;
  for (final s in stops) {
    final v = s.clamp(prev, 1.0);
    out.add(v);
    prev = v;
  }
  return List.unmodifiable(out);
}

ArtColor _flat(List<ColorValue> colors, double alpha, {required bool last}) {
  if (colors.isEmpty) return const ArtColor(ColorValue.transparent);
  return ArtColor(scaleAlpha(last ? colors.last : colors.first, alpha));
}

List<DrawOp> artDetailOps(ShapeDetail detail) {
  final opacity = (detail.opacity.isFinite ? detail.opacity : 1.0).clamp(
    0.0,
    1.0,
  );
  if (opacity <= 0 || detail.path.isEmpty) return const [];
  final fill = detail.fill;
  final stroke = detail.stroke;
  final strokeWidth = detail.strokeWidth;
  final strokes = stroke != null && strokeWidth.isFinite && strokeWidth > 0;
  if (fill == null && !strokes) return const [];
  final layered = opacity < 1 && fill != null && strokes;
  final partAlpha = layered ? 1.0 : opacity;
  final ops = <DrawOp>[
    if (fill != null)
      FillOp(
        detail.path,
        scaledArtPaint(fill, partAlpha),
        evenOdd: detail.evenOdd,
      ),
    if (strokes)
      StrokeOp(
        detail.path,
        scaledArtPaint(stroke, partAlpha),
        width: strokeWidth,
        cap: LineCap.round,
        join: LineJoin.round,
      ),
  ];
  return layered ? [GroupOp(ops, opacity: opacity)] : ops;
}

List<StrokeOp> strokeOps(
  PathData path,
  StrokeSpec stroke, {
  bool roundJoins = false,
  bool roundCaps = false,
}) {
  final color = stroke.color;
  if (!stroke.isVisible || color == null || path.isEmpty) return const [];
  final paint = ArtColor(color);
  final intervals = stroke.dash.intervals;
  final join = roundJoins ? LineJoin.round : LineJoin.miter;
  final cap = (intervals.isNotEmpty || roundCaps)
      ? LineCap.round
      : LineCap.butt;
  StrokeOp solid() =>
      StrokeOp(path, paint, width: stroke.width, cap: cap, join: join);
  if (intervals.isEmpty) return [solid()];

  final pattern = [for (final v in intervals) v * stroke.width];
  var period = 0.0;
  for (final v in pattern) {
    if (!v.isFinite || v < 0) return [solid()];
    period += v;
  }
  if (pattern.length < 2 || period <= 0) return [solid()];

  final contours = <(PathData, double, bool)>[];
  var segments = 0.0;
  for (final sub in splitSubpaths(path)) {
    var length = 0.0;
    var closed = false;
    for (final poly in sub.flatten()) {
      length += poly.length;
      closed = closed || poly.closed;
    }
    if (!(length > 0) || !length.isFinite) continue;
    segments += length / period * pattern.length / 2;
    contours.add((sub, length, closed));
  }
  if (contours.isEmpty) return const [];
  if (segments > maxDashSegments) return [solid()];

  return [
    for (final (sub, length, closed) in contours)
      StrokeOp(
        sub,
        paint,
        width: stroke.width,
        cap: cap,
        join: join,
        dash: List.unmodifiable(_fitted(pattern, period, length, closed)),
      ),
  ];
}

List<double> _fitted(
  List<double> pattern,
  double period,
  double length,
  bool closed,
) {
  if (!closed) return pattern;
  final n = math.max(1, (length / period).round());
  final scale = length / (n * period);
  return [for (final v in pattern) v * scale];
}

List<PathData> splitSubpaths(PathData path) {
  final out = <PathData>[];
  var current = <PathCommand>[];
  for (final c in path.commands) {
    if (c is MoveTo && current.isNotEmpty) {
      out.add(PathData(List.unmodifiable(current)));
      current = <PathCommand>[];
    }
    current.add(c);
  }
  if (current.isNotEmpty) out.add(PathData(List.unmodifiable(current)));
  return out;
}
