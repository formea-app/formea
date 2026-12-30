library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import 'art_paint.dart';
import 'convert.dart';
import 'paint_context.dart';
import 'placeholder_painter.dart';
import 'stroke_paint.dart';

const String stickyNoteShape = 'note.sticky';

const ColorValue shadowColor = ColorValue(0x2E000000);

const Vec2 shadowOffset = Vec2(0, 2);

const double shadowBlurRadius = 6;

void paintShape(
  ui.Canvas canvas,
  ShapeNode node,
  SceneGeometry scene,
  PaintContext ctx,
) {
  final opacity = node.opacity;
  if (opacity <= 0) return;
  final geometry = scene.shapeGeometry(node);
  final layout = ctx.detail == PaintDetail.full ? scene.textLayout(node) : null;
  if (!scene.shapes.has(node.shape)) {
    final (:box, :label, :centred) = missingShapeBox(node, scene);
    paintPlaceholder(canvas, box, label, scene, ctx, centred: centred);
    if (layout != null) _paintText(canvas, node, geometry, layout, scene, ctx);
    return;
  }

  if (ctx.shadows && node.shadow) {
    final m = node.toPage;
    final local = ui.Offset(
      m.b * shadowOffset.y + m.a * shadowOffset.x,
      m.d * shadowOffset.y + m.c * shadowOffset.x,
    );
    paintShapeShadow(canvas, node, geometry, offset: local);
  }

  final outline = toUiPath(geometry.outline);
  final fill = node.fill;
  final stroke = node.stroke;
  final paintsFill =
      geometry.outlinePaint == OutlinePaint.fillAndStroke && fill is SolidFill;
  final paintsStroke =
      geometry.outlinePaint != OutlinePaint.none && stroke.isVisible;
  final parts =
      (paintsFill ? 1 : 0) +
      (paintsStroke ? 1 : 0) +
      geometry.details.length +
      (layout != null ? 1 : 0);
  final layered = opacity < 1 && parts > 1;
  final alpha = layered ? 1.0 : opacity;
  if (layered) {
    canvas.saveLayer(
      _paintBounds(geometry, layout, stroke),
      ui.Paint()..color = ui.Color.fromRGBO(0, 0, 0, opacity),
    );
  }

  if (paintsFill) {
    canvas.drawPath(
      outline,
      ui.Paint()..color = toUiColorWithOpacity(fill.color, alpha),
    );
  }
  if (paintsStroke) {
    final lineArt = geometry.outlinePaint == OutlinePaint.strokeOnly;
    drawStroke(
      canvas,
      outline,
      stroke,
      opacity: alpha,
      roundJoins: lineArt,
      roundCaps: lineArt,
    );
  }
  for (final d in geometry.details) {
    _paintDetail(canvas, d, node, alpha);
  }
  if (layout != null) {
    _paintText(canvas, node, geometry, layout, scene, ctx, alpha);
  }
  if (layered) canvas.restore();
}

void paintShapeText(
  ui.Canvas canvas,
  ShapeNode node,
  SceneGeometry scene,
  PaintContext ctx,
) {
  final opacity = node.opacity;
  if (opacity <= 0) return;
  final layout = scene.textLayout(node);
  if (layout == null) return;
  _paintText(
    canvas,
    node,
    scene.shapeGeometry(node),
    layout,
    scene,
    ctx,
    opacity,
  );
}

void paintShapeShadow(
  ui.Canvas canvas,
  ShapeNode node,
  ShapeGeometry geometry, {
  ui.Offset offset = ui.Offset.zero,
}) {
  if (geometry.outlinePaint != OutlinePaint.fillAndStroke) return;
  final paint = ui.Paint()
    ..color = toUiColorWithOpacity(shadowColor, node.opacity)
    ..maskFilter = ui.MaskFilter.blur(
      ui.BlurStyle.normal,
      _radiusToSigma(shadowBlurRadius),
    );
  final rect = _axisAlignedRect(geometry.outline);
  if (rect != null) {
    canvas.drawRect(toUiRect(rect).shift(offset), paint);
  } else {
    canvas.drawPath(toUiPath(geometry.outline).shift(offset), paint);
  }
}

bool castsShadow(ShapeNode node, ShapeGeometry geometry) =>
    node.shadow &&
    node.opacity > 0 &&
    geometry.outlinePaint == OutlinePaint.fillAndStroke;

double maxFontSizeOf(TextLayoutResult result, TextStyleSpec base) {
  var size = 0.0;
  for (final line in result.lines) {
    for (final run in line.runs) {
      size = math.max(size, run.style.fontSize);
    }
  }
  return size > 0 ? size : base.fontSize;
}

void _paintDetail(
  ui.Canvas canvas,
  ShapeDetail d,
  ShapeNode node,
  double alpha,
) {
  if (d.paint == DetailPaint.art) {
    paintArtDetail(canvas, d, alpha);
    return;
  }
  final path = toUiPath(d.path);
  final fill = node.fill;
  final stroke = node.stroke;
  void fillWith(ColorValue? c) {
    if (c == null) return;
    canvas.drawPath(path, ui.Paint()..color = toUiColorWithOpacity(c, alpha));
  }

  void strokeIt() => drawStroke(
    canvas,
    path,
    stroke,
    opacity: alpha,
    roundJoins: true,
    roundCaps: true,
  );

  switch (d.paint) {
    case DetailPaint.stroke:
      strokeIt();
    case DetailPaint.fill:
      if (fill is SolidFill) fillWith(fill.color);
    case DetailPaint.fillAndStroke:
      if (fill is SolidFill) fillWith(fill.color);
      strokeIt();
    case DetailPaint.strokeFill:
      if (stroke.isVisible) fillWith(stroke.color);
    case DetailPaint.textFill:
      fillWith(node.textStyle.color);
    case DetailPaint.art:
      break;
  }
}

void _paintText(
  ui.Canvas canvas,
  ShapeNode node,
  ShapeGeometry geometry,
  ShapeTextLayout layout,
  SceneGeometry scene,
  PaintContext ctx, [
  double alpha = 1,
]) {
  var request = layout.request;
  final color = node.textStyle.color;
  if (request.style.color != color) {
    request = TextLayoutRequest(
      text: request.text,
      style: request.style.copyWith(color: color),
      align: request.align,
      maxWidth: request.maxWidth,
      sectionStyles: request.sectionStyles,
    );
  }
  final paragraphs = ctx.measurerFor(scene).paragraphFor(request);

  if (alpha < 1) {
    canvas.saveLayer(
      toUiRect(layout.localContentRect.inflate(2)),
      ui.Paint()..color = ui.Color.fromRGBO(0, 0, 0, alpha),
    );
  } else {
    canvas.save();
  }
  if (node.shape == stickyNoteShape && node.textFit == TextFit.none) {
    canvas.clipPath(toUiPath(geometry.outline));
  }
  if (!layout.isPlainFrame) {
    canvas.transform(toMatrix4Storage(layout.frame));
  }
  paragraphs.paint(canvas, toUiOffset(layout.origin));

  final rules = paragraphs.result.ruleOffsets;
  final stroke = node.stroke;
  if (rules.isNotEmpty && stroke.isVisible) {
    final across = textFrameBox(geometry.textBox, layout.turns);
    final paint = ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = toUiColor(stroke.color!);
    for (final r in rules) {
      final y = layout.origin.y + r;
      canvas.drawLine(
        ui.Offset(across.left, y),
        ui.Offset(across.right, y),
        paint,
      );
    }
  }
  canvas.restore();
}

ui.Rect _paintBounds(
  ShapeGeometry geometry,
  ShapeTextLayout? layout,
  StrokeSpec stroke,
) {
  var r = geometry.outline.bounds;
  var pad = stroke.isVisible ? stroke.width : 0.0;
  for (final d in geometry.details) {
    if (!d.path.isEmpty) r = r.union(d.path.bounds);
    if (d.paint == DetailPaint.art) pad = math.max(pad, d.strokeWidth);
  }
  if (layout != null) r = r.union(layout.localContentRect);
  return toUiRect(r.inflate(pad + 1));
}

Rect2? _axisAlignedRect(PathData path) {
  final c = path.commands;
  final pts = <Vec2>[];
  for (var i = 0; i < c.length; i++) {
    switch (c[i]) {
      case MoveTo(:final p) when i == 0:
        pts.add(p);
      case LineTo(:final p):
        pts.add(p);
      case ClosePath() when i == c.length - 1:
        break;
      default:
        return null;
    }
  }
  if (pts.length == 5 && pts.first == pts.last) pts.removeLast();
  if (pts.length != 4) return null;
  for (var i = 0; i < 4; i++) {
    final a = pts[i], b = pts[(i + 1) % 4];
    if (a.x != b.x && a.y != b.y) return null;
  }
  final r = Rect2.fromPoints(pts);
  return r.isEmpty ? null : r;
}

double _radiusToSigma(double radius) => radius > 0 ? radius * 0.57735 + 0.5 : 0;
