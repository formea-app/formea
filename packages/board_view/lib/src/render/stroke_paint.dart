library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import 'convert.dart';

const int maxDashSegments = 20000;

ui.Path dashPath(ui.Path source, List<double> pattern) {
  var period = 0.0;
  for (final v in pattern) {
    if (!v.isFinite || v < 0) return source;
    period += v;
  }
  if (pattern.length < 2 || period <= 0) return source;

  final metrics = source.computeMetrics().toList();
  var segments = 0.0;
  for (final m in metrics) {
    segments += m.length / period * pattern.length / 2;
  }
  if (segments > maxDashSegments) return source;

  final out = ui.Path();
  for (final m in metrics) {
    final length = m.length;
    if (length <= 0) continue;
    var scale = 1.0;
    if (m.isClosed) {
      final n = math.max(1, (length / period).round());
      scale = length / (n * period);
    }
    var d = 0.0;
    var i = 0;
    while (d < length) {
      final seg = pattern[i % pattern.length] * scale;
      if (i.isEven) {
        final end = math.min(d + seg, length);
        out.addPath(
          m.extractPath(d, end > d ? end : math.min(d + 1e-3, length)),
          ui.Offset.zero,
        );
      }
      d += seg;
      i++;
    }
  }
  return out;
}

ui.Paint strokePaint(
  StrokeSpec stroke, {
  double opacity = 1,
  bool roundJoins = false,
  bool roundCaps = false,
}) {
  final dashed = stroke.dash.intervals.isNotEmpty;
  return ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..isAntiAlias = true
    ..strokeWidth = stroke.width
    ..color = toUiColorWithOpacity(
      stroke.color ?? ColorValue.transparent,
      opacity,
    )
    ..strokeJoin = roundJoins ? ui.StrokeJoin.round : ui.StrokeJoin.miter
    ..strokeCap = (dashed || roundCaps)
        ? ui.StrokeCap.round
        : ui.StrokeCap.butt;
}

void drawStroke(
  ui.Canvas canvas,
  ui.Path path,
  StrokeSpec stroke, {
  double opacity = 1,
  bool roundJoins = false,
  bool roundCaps = false,
}) {
  if (!stroke.isVisible) return;
  final intervals = stroke.dash.intervals;
  final drawn = intervals.isEmpty
      ? path
      : dashPath(path, [for (final v in intervals) v * stroke.width]);
  canvas.drawPath(
    drawn,
    strokePaint(
      stroke,
      opacity: opacity,
      roundJoins: roundJoins,
      roundCaps: roundCaps,
    ),
  );
}
