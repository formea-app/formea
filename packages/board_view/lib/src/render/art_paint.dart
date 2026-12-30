library;

import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import 'convert.dart';

void paintArtDetail(ui.Canvas canvas, ShapeDetail detail, [double alpha = 1]) {
  final opacity =
      (detail.opacity.isFinite ? detail.opacity : 1.0).clamp(0.0, 1.0) * alpha;
  if (opacity <= 0 || detail.path.isEmpty) return;
  final fill = detail.fill;
  final stroke = detail.stroke;
  final strokeWidth = detail.strokeWidth;
  final strokes = stroke != null && strokeWidth.isFinite && strokeWidth > 0;
  if (fill == null && !strokes) return;

  final path = toUiPath(
    detail.path,
    fillType: detail.evenOdd
        ? ui.PathFillType.evenOdd
        : ui.PathFillType.nonZero,
  );
  final layered = opacity < 1 && fill != null && strokes;
  final partAlpha = layered ? 1.0 : opacity;
  if (layered) {
    canvas.saveLayer(
      toUiRect(detail.path.bounds.inflate(strokeWidth + 1)),
      ui.Paint()..color = ui.Color.fromRGBO(0, 0, 0, opacity),
    );
  }
  if (fill != null) {
    canvas.drawPath(path, artPaint(fill, partAlpha));
  }
  if (strokes) {
    canvas.drawPath(
      path,
      artPaint(stroke, partAlpha)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = ui.StrokeJoin.round
        ..strokeCap = ui.StrokeCap.round,
    );
  }
  if (layered) canvas.restore();
}

ui.Paint artPaint(ArtPaint art, [double alpha = 1]) {
  final paint = ui.Paint()..isAntiAlias = true;
  switch (art) {
    case ArtColor(:final color):
      paint.color = toUiColorWithOpacity(color, alpha);
    case ArtLinearGradient(:final from, :final to, :final stops, :final colors):
      if (!_valid(stops, colors) || from == to) {
        paint.color = _flat(colors, alpha, last: from == to);
      } else {
        paint.shader = ui.Gradient.linear(toUiOffset(from), toUiOffset(to), [
          for (final c in colors) toUiColorWithOpacity(c, alpha),
        ], _clampStops(stops));
      }
    case ArtRadialGradient(
      :final center,
      :final radius,
      :final stops,
      :final colors,
    ):
      if (!_valid(stops, colors) || !(radius > 0) || !radius.isFinite) {
        paint.color = _flat(colors, alpha, last: true);
      } else {
        paint.shader = ui.Gradient.radial(toUiOffset(center), radius, [
          for (final c in colors) toUiColorWithOpacity(c, alpha),
        ], _clampStops(stops));
      }
  }
  return paint;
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
  return out;
}

ui.Color _flat(List<ColorValue> colors, double alpha, {required bool last}) {
  if (colors.isEmpty) return const ui.Color(0x00000000);
  return toUiColorWithOpacity(last ? colors.last : colors.first, alpha);
}
