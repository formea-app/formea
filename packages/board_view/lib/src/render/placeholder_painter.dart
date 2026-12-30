library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import 'convert.dart';
import 'paint_context.dart';
import 'stroke_paint.dart';

const ColorValue placeholderColor = ColorValue(0xFF8A9099);

const ColorValue placeholderFill = ColorValue(0x148A9099);

void paintPlaceholder(
  ui.Canvas canvas,
  Rect2 box,
  String label,
  SceneGeometry scene,
  PaintContext ctx, {
  bool centred = false,
}) {
  final rect = ui.Rect.fromLTRB(
    math.min(box.left, box.right),
    math.min(box.top, box.bottom),
    math.max(box.left, box.right),
    math.max(box.top, box.bottom),
  );
  canvas.drawRect(rect, ui.Paint()..color = toUiColor(placeholderFill));
  drawStroke(
    canvas,
    ui.Path()..addRect(rect),
    const StrokeSpec(color: placeholderColor, width: 1, dash: Dash.dashed),
  );
  if (ctx.detail != PaintDetail.full || label.isEmpty) return;
  const pad = placeholderLabelPadding;
  if (rect.width <= 2 * pad || rect.height <= 2 * pad) return;
  final paragraphs = ctx
      .measurerFor(scene)
      .paragraphFor(
        TextLayoutRequest(
          text: RichText.plain(label),
          style: const TextStyleSpec(
            fontSize: placeholderLabelSize,
            color: placeholderColor,
          ),
          maxWidth: rect.width - 2 * pad,
          align: centred ? HAlign.center : HAlign.left,
        ),
      );
  final drop = centred
      ? math.max(0.0, (rect.height - paragraphs.result.height) / 2 - pad)
      : 0.0;
  canvas
    ..save()
    ..clipRect(rect);
  paragraphs.paint(canvas, rect.topLeft.translate(pad, pad + drop));
  canvas.restore();
}
