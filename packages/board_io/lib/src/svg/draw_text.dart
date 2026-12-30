library;

import 'package:board_core/board_core.dart';

import 'draw_ops.dart';
import 'draw_style.dart';

List<TextLineOp> textLineOps(
  TextLayoutResult result,
  Vec2 origin, {
  ColorValue? recolorFrom,
  ColorValue? recolorTo,
}) {
  final recolor =
      recolorFrom != null && recolorTo != null && recolorFrom != recolorTo;
  final out = <TextLineOp>[];
  for (final line in result.lines) {
    final spans = <TextSpanOp>[];
    for (final run in line.runs) {
      if (run.text.isEmpty) continue;
      var style = run.style;
      if (recolor && style.color == recolorFrom) {
        style = style.copyWith(color: recolorTo);
      }
      spans.add(
        TextSpanOp(
          x: origin.x + run.x,
          width: run.width,
          text: run.text,
          style: style,
        ),
      );
    }
    if (spans.isEmpty) continue;
    out.add(
      TextLineOp(
        top: origin.y + line.top,
        height: line.height,
        baseline: origin.y + line.baseline,
        spans: List.unmodifiable(spans),
      ),
    );
  }
  return out;
}

List<DrawOp> shapeTextOps(
  ShapeNode node,
  ShapeGeometry geometry,
  ShapeTextLayout layout,
) {
  final children = <DrawOp>[
    ...textLineOps(
      layout.result,
      layout.origin,
      recolorFrom: layout.request.style.color,
      recolorTo: node.textStyle.color,
    ),
  ];
  final rules = layout.result.ruleOffsets;
  final stroke = node.stroke;
  final ruleColor = stroke.color;
  if (rules.isNotEmpty && stroke.isVisible && ruleColor != null) {
    final across = textFrameBox(geometry.textBox, layout.turns);
    for (final r in rules) {
      final y = layout.origin.y + r;
      children.add(
        StrokeOp(
          PathData.polygon([
            Vec2(across.left, y),
            Vec2(across.right, y),
          ], closed: false),
          ArtColor(ruleColor),
          width: 1,
        ),
      );
    }
  }
  if (children.isEmpty) return const [];

  final frame = layout.frame;
  final List<DrawOp> placed = frame == Affine2.identity
      ? children
      : [GroupOp(children, transform: frame)];
  if (node.shape == stickyNoteShape && node.textFit == TextFit.none) {
    return [GroupOp(placed, clip: geometry.outline)];
  }
  return placed;
}

List<DrawOp> labelOps(
  ConnectorLabel label,
  ColorValue plateColor,
  ColorValue textColor,
) => [
  FillOp(
    PathData.roundedRect(label.plate, labelPlateRadius),
    ArtColor(plateColor),
  ),
  ...textLineOps(
    label.result,
    label.origin,
    recolorFrom: label.request.style.color,
    recolorTo: textColor,
  ),
];
