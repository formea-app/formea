library;

import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import 'connector_painter.dart';
import 'media_painter.dart';
import 'paint_context.dart';
import 'placeholder_painter.dart';
import 'shape_painter.dart';

void paintNode(
  ui.Canvas canvas,
  Node node,
  SceneGeometry scene,
  PaintContext ctx,
) {
  switch (node) {
    case ShapeNode():
      paintShape(canvas, node, scene, ctx);
    case ConnectorNode():
      paintConnector(canvas, node, scene, ctx);
    case InkNode():
      paintInk(canvas, node);
    case ImageNode():
      paintImage(canvas, node, ctx);
    case UnknownNode():
      final box = scene.boxOf(node.id);
      if (box != null) {
        paintPlaceholder(
          canvas,
          Rect2.fromLTWH(0, 0, box.w, box.h),
          node.kind,
          scene,
          ctx,
        );
      }
    default:
      break;
  }
}

Affine2? nodeToPage(Node node, SceneGeometry scene) => switch (node) {
  BoxedNode() => node.toPage,
  UnknownNode() => scene.boxOf(node.id)?.toPage,
  _ => null,
};

bool paintsInPageSpace(Node node) => node is ConnectorNode;
