library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../edit/transform_plan.dart';

const double paperFitMargin = 36;

List<Op> paperFitOps(EditorController c, NodeId pageId, Vec2 paper) {
  final doc = c.document;
  final ids = [
    for (final layer in doc.childrenOf(pageId))
      if (layer is LayerNode) ...doc.childrenOf(layer.id).map((n) => n.id),
  ];
  if (ids.isEmpty) return const [];
  final bounds = c.scene.boundsOfAll(ids);
  if (bounds == null) return const [];
  final sheet = Rect2.fromLTWH(0, 0, paper.x, paper.y);
  if (sheet.containsRect(bounds)) return const [];

  final margin = math.min(paperFitMargin, math.min(paper.x, paper.y) / 8);
  final roomW = paper.x - 2 * margin;
  final roomH = paper.y - 2 * margin;
  var s = 1.0;
  if (bounds.width > roomW) s = math.min(s, roomW / bounds.width);
  if (bounds.height > roomH) s = math.min(s, roomH / bounds.height);

  final plan = TransformPlan.capture(doc, c.scene, ids);
  if (plan.isEmpty) return const [];
  final from = Vec2(bounds.left, bounds.top);
  final to = Vec2(margin, margin);
  if (s >= 1) return plan.translate(to - from);
  final origin = (to - from * s) / (1 - s);
  return plan.scale(
    origin,
    s,
    s,
    minSize: (n) {
      if (n is ShapeNode) {
        final d = c.shapes.resolve(n.shape);
        return (w: d.minWidth, h: d.minHeight);
      }
      return (w: 1.0, h: 1.0);
    },
    growHeight: (n, w) =>
        n.textFit == TextFit.grow ? c.scene.sizeForText(n, width: w).h : null,
  );
}
