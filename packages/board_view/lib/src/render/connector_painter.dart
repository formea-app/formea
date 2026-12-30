library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import 'convert.dart';
import 'paint_context.dart';
import 'stroke_paint.dart';

const double labelPlateRadius = 3;

(MarkerGeometry?, MarkerGeometry?) connectorMarkers(
  ConnectorNode node,
  ConnectorRoute route,
) {
  final w = node.stroke.width;
  return (
    markerGeometry(node.startMarker, route.start, route.startDirection, w),
    markerGeometry(node.endMarker, route.end, route.endDirection, w),
  );
}

void paintConnector(
  ui.Canvas canvas,
  ConnectorNode node,
  SceneGeometry scene,
  PaintContext ctx,
) {
  final opacity = node.opacity;
  if (opacity <= 0) return;
  final route = scene.routeOf(node.id);
  final labels = ctx.detail == PaintDetail.full
      ? scene.labelsOf(node.id)
      : const <ConnectorLabel>[];
  final stroke = node.stroke;
  final (start, end) = stroke.isVisible
      ? connectorMarkers(node, route)
      : (null, null);

  final layered =
      opacity < 1 && (start != null || end != null || labels.isNotEmpty);
  final alpha = layered ? 1.0 : opacity;
  if (layered) {
    var b = route.bounds;
    for (final l in labels) {
      b = b.union(l.plate);
    }
    canvas.saveLayer(
      toUiRect(b.inflate(stroke.width + 1)),
      ui.Paint()..color = ui.Color.fromRGBO(0, 0, 0, opacity),
    );
  }

  drawStroke(
    canvas,
    toUiPath(route.path),
    stroke,
    opacity: alpha,
    roundJoins: true,
    roundCaps: true,
  );
  if (start != null) _paintMarker(canvas, start, stroke, ctx.background, alpha);
  if (end != null) _paintMarker(canvas, end, stroke, ctx.background, alpha);

  _paintLabels(canvas, node, labels, scene, ctx, alpha);
  if (layered) canvas.restore();
}

void _paintLabels(
  ui.Canvas canvas,
  ConnectorNode node,
  Iterable<ConnectorLabel> labels,
  SceneGeometry scene,
  PaintContext ctx,
  double alpha,
) {
  if (labels.isEmpty) return;
  final measurer = ctx.measurerFor(scene);
  final plate = ui.Paint()..color = toUiColorWithOpacity(ctx.background, alpha);
  final color = node.textStyle.color;
  for (final l in labels) {
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(
        toUiRect(l.plate),
        const ui.Radius.circular(labelPlateRadius),
      ),
      plate,
    );
    var request = l.request;
    if (request.style.color != color) {
      request = TextLayoutRequest(
        text: request.text,
        style: request.style.copyWith(color: color),
        align: request.align,
        maxWidth: request.maxWidth,
        sectionStyles: request.sectionStyles,
      );
    }
    measurer.paragraphFor(request).paint(canvas, toUiOffset(l.origin));
  }
}

void paintStruckLabels(
  ui.Canvas canvas,
  Iterable<StruckLabel> labels,
  SceneGeometry scene,
  PaintContext ctx,
) {
  for (final s in labels) {
    final node = scene.document.node(s.connector);
    if (node is! ConnectorNode || node.opacity <= 0) continue;
    final layered = node.opacity < 1;
    if (layered) {
      canvas.saveLayer(
        toUiRect(s.label.plate.inflate(1)),
        ui.Paint()..color = ui.Color.fromRGBO(0, 0, 0, node.opacity),
      );
    }
    _paintLabels(canvas, node, [s.label], scene, ctx, 1);
    if (layered) canvas.restore();
  }
}

const double minJointPixels = 5;

void paintWireJoints(
  ui.Canvas canvas,
  Iterable<WireJoint> joints, {
  double zoom = 1,
}) {
  for (final j in joints) {
    canvas.drawCircle(
      toUiOffset(j.position),
      math.max(j.radius, minJointPixels / 2 / zoom),
      ui.Paint()..color = toUiColorWithOpacity(j.color, j.opacity),
    );
  }
}

void paintOffShared(
  ui.Canvas canvas,
  Iterable<SharedRun> runs,
  void Function() paint,
) {
  if (runs.isEmpty) {
    paint();
    return;
  }
  canvas.save();
  for (final r in runs) {
    canvas.clipRect(toUiRect(r.area), clipOp: ui.ClipOp.difference);
  }
  paint();
  canvas.restore();
}

void _paintMarker(
  ui.Canvas canvas,
  MarkerGeometry m,
  StrokeSpec stroke,
  ColorValue background,
  double alpha,
) {
  final path = toUiPath(m.path);
  final color = stroke.color!;
  if (m.filled) {
    canvas.drawPath(
      path,
      ui.Paint()..color = toUiColorWithOpacity(color, alpha),
    );
    return;
  }
  if (m.hollow) {
    canvas.drawPath(
      path,
      ui.Paint()..color = toUiColorWithOpacity(background, alpha),
    );
  }
  canvas.drawPath(
    path,
    strokePaint(
      stroke.copyWith(dash: Dash.solid),
      opacity: alpha,
      roundJoins: true,
      roundCaps: true,
    ),
  );
}
