library;

import 'package:board_core/board_core.dart';

import 'draw_media.dart';
import 'draw_ops.dart';
import 'draw_paint.dart';
import 'draw_style.dart';
import 'draw_text.dart';

List<DrawOp> shapeOps(ShapeNode node, SceneGeometry scene) {
  final opacity = node.opacity;
  if (opacity <= 0) return const [];
  final geometry = scene.shapeGeometry(node);
  final layout = scene.textLayout(node);
  if (!scene.shapes.has(node.shape)) {
    final (:box, :label, :centred) = missingShapeBox(node, scene);
    return [
      ...placeholderOps(box, label, scene.textMeasurer, centred: centred),
      if (layout != null) ...shapeTextOps(node, geometry, layout),
    ];
  }

  final ops = <DrawOp>[];
  final fill = node.fill;
  if (geometry.outlinePaint == OutlinePaint.fillAndStroke &&
      fill is SolidFill) {
    ops.add(FillOp(geometry.outline, ArtColor(fill.color)));
  }
  if (geometry.outlinePaint != OutlinePaint.none) {
    final lineArt = geometry.outlinePaint == OutlinePaint.strokeOnly;
    ops.addAll(
      strokeOps(
        geometry.outline,
        node.stroke,
        roundJoins: lineArt,
        roundCaps: lineArt,
      ),
    );
  }
  for (final d in geometry.details) {
    ops.addAll(_detailOps(d, node));
  }
  if (layout != null) ops.addAll(shapeTextOps(node, geometry, layout));
  if (opacity < 1 && ops.isNotEmpty) return [GroupOp(ops, opacity: opacity)];
  return ops;
}

ShadowOp? shapeShadow(ShapeNode node, SceneGeometry scene) {
  if (!node.shadow || node.opacity <= 0) return null;
  final geometry = scene.shapeGeometry(node);
  if (geometry.outlinePaint != OutlinePaint.fillAndStroke) return null;
  if (!scene.shapes.has(node.shape)) return null;
  final toShadow = node.toPage.then(
    Affine2.translation(shadowOffset.x, shadowOffset.y),
  );
  return ShadowOp(
    geometry.outline.transformed(toShadow),
    scaleAlpha(shadowColor, node.opacity),
    shadowBlurSigma,
  );
}

List<DrawOp> _detailOps(ShapeDetail d, ShapeNode node) {
  if (d.paint == DetailPaint.art) return artDetailOps(d);
  final fill = node.fill;
  final stroke = node.stroke;
  List<DrawOp> fillWith(ColorValue? c) =>
      c == null ? const [] : [FillOp(d.path, ArtColor(c))];
  List<DrawOp> strokeIt() =>
      strokeOps(d.path, stroke, roundJoins: true, roundCaps: true);
  return switch (d.paint) {
    DetailPaint.stroke => strokeIt(),
    DetailPaint.fill => fill is SolidFill ? fillWith(fill.color) : const [],
    DetailPaint.fillAndStroke => [
      if (fill is SolidFill) ...fillWith(fill.color),
      ...strokeIt(),
    ],
    DetailPaint.strokeFill =>
      stroke.isVisible ? fillWith(stroke.color) : const [],
    DetailPaint.textFill => fillWith(node.textStyle.color),
    DetailPaint.art => const [],
  };
}

List<DrawOp> connectorOps(
  ConnectorNode node,
  SceneGeometry scene,
  ColorValue background,
) {
  final opacity = node.opacity;
  if (opacity <= 0) return const [];
  final route = scene.routeOf(node.id);
  final labels = scene.labelsOf(node.id);
  final stroke = node.stroke;
  final ops = <DrawOp>[
    ...strokeOps(route.path, stroke, roundJoins: true, roundCaps: true),
  ];
  final color = stroke.color;
  if (stroke.isVisible && color != null) {
    final w = stroke.width;
    final solid = stroke.copyWith(dash: Dash.solid);
    for (final m in [
      markerGeometry(node.startMarker, route.start, route.startDirection, w),
      markerGeometry(node.endMarker, route.end, route.endDirection, w),
    ]) {
      if (m == null) continue;
      if (m.filled) {
        ops.add(FillOp(m.path, ArtColor(color)));
        continue;
      }
      if (m.hollow) ops.add(FillOp(m.path, ArtColor(background)));
      ops.addAll(strokeOps(m.path, solid, roundJoins: true, roundCaps: true));
    }
  }
  for (final l in labels) {
    ops.addAll(labelOps(l, background, node.textStyle.color));
  }
  if (opacity < 1 && ops.isNotEmpty) return [GroupOp(ops, opacity: opacity)];
  return ops;
}
