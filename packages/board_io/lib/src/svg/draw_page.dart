library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../container/board_file.dart';
import 'draw_media.dart';
import 'draw_nodes.dart';
import 'draw_ops.dart';
import 'draw_sheet.dart';
import 'draw_style.dart';
import 'draw_text.dart';
import 'export_options.dart';

final class ExportRegion {
  const ExportRegion(this.page, {this.area, this.only});

  factory ExportRegion.scene(Document document, NodeId sceneNode) {
    final n = document.node(sceneNode);
    final page = document.pageOf(sceneNode);
    if (n is! SceneNode || page == null) {
      throw ArgumentError.value(
        sceneNode,
        'sceneNode',
        'is not a placed scene',
      );
    }
    final r = Rect2.fromLTWH(0, 0, n.w, n.h);
    return ExportRegion(page.id, area: n.toPage.applyToRect(r));
  }

  final NodeId page;

  final Rect2? area;

  final Iterable<NodeId>? only;
}

DrawPage buildDrawPage(
  SceneGeometry scene,
  ExportRegion region, {
  double margin = exportContentMargin,
  bool background = true,
  Map<String, AssetBlob> assets = const {},
  Map<BackdropRef, Uint8List> backdrops = const {},
  Map<BackdropRef, (AssetBlob, int, int)?>? pictures,
  Map<BackdropRef, List<BackdropWord>> backdropWords = const {},
}) {
  final doc = scene.document;
  final page = doc.node(region.page);
  if (page is! PageNode) {
    throw ArgumentError.value(region.page, 'page', 'is not a page');
  }
  final only = region.only;
  final paper = only == null ? page.paperRect : null;
  final area = region.area ?? paper;
  var ids = scene.nodesInRect(region.page, area ?? scene.boundsOf(region.page));
  if (only != null) {
    final allowed = <NodeId>{
      for (final id in only)
        for (final n in doc.descendantsOf(id, includeSelf: true)) n.id,
    };
    ids = [
      for (final id in ids)
        if (allowed.contains(id)) id,
    ];
  }
  final target = area ?? scene.boundsOfAll(ids)?.inflate(_margin(margin));
  if (target == null || target.isEmpty || !_finite(target)) {
    return const DrawPage(area: Rect2.fromLTWH(0, 0, 1, 1), nodes: []);
  }

  final pageColor = page.background ?? ColorValue.white;
  final nodes = <NodeDrawing>[];
  final dots = _jointOps(scene, region.page, ids);
  final again = _struckOps(scene, region.page, ids, pageColor);
  for (final id in ids) {
    final node = doc.node(id);
    if (node == null) continue;
    nodes.add(
      NodeDrawing(node, [
        ..._nodeOps(node, scene, pageColor, assets),
        ...?again[id],
        ...?dots[id],
      ]),
    );
  }
  if (paper != null) {
    return DrawPage(
      area: target,
      paper: List.unmodifiable(
        sheetPaperOps(
          page,
          backdrops,
          pictures: pictures,
          words: backdropWords,
        ),
      ),
      clip: paper,
      nodes: List.unmodifiable(nodes),
    );
  }
  return DrawPage(
    area: target,
    background: background ? pageColor : null,
    nodes: List.unmodifiable(nodes),
  );
}

Map<NodeId, List<DrawOp>> _struckOps(
  SceneGeometry scene,
  NodeId page,
  List<NodeId> ids,
  ColorValue background,
) {
  final struck = scene.struckLabels(page);
  if (struck.isEmpty) return const {};
  final shown = ids.toSet();
  final out = <NodeId, List<DrawOp>>{};
  for (final s in struck) {
    final node = scene.document.node(s.connector);
    if (node is! ConnectorNode ||
        node.opacity <= 0 ||
        !s.showsWith(shown.contains)) {
      continue;
    }
    final ops = labelOps(s.label, background, node.textStyle.color);
    (out[ids.lastWhere(s.by.contains)] ??= []).addAll(
      node.opacity < 1 ? [GroupOp(ops, opacity: node.opacity)] : ops,
    );
  }
  return out;
}

Map<NodeId, List<DrawOp>> _jointOps(
  SceneGeometry scene,
  NodeId page,
  List<NodeId> ids,
) {
  final joints = scene.wireJoints(page);
  if (joints.isEmpty) return const {};
  final shown = ids.toSet();
  final out = <NodeId, List<DrawOp>>{};
  for (final j in joints) {
    if (!j.showsWith(shown.contains)) continue;
    final dot = FillOp(
      PathData.ellipse(
        Rect2.fromCenter(j.position, 2 * j.radius, 2 * j.radius),
      ),
      ArtColor(j.color),
    );
    (out[j.wires.lastWhere(shown.contains)] ??= []).add(
      j.opacity < 1 ? GroupOp([dot], opacity: j.opacity) : dot,
    );
  }
  return out;
}

double _margin(double m) => m.isFinite && m > 0 ? m : 0;

bool _finite(Rect2 r) =>
    r.left.isFinite && r.top.isFinite && r.right.isFinite && r.bottom.isFinite;

List<DrawOp> _nodeOps(
  Node node,
  SceneGeometry scene,
  ColorValue background,
  Map<String, AssetBlob> assets,
) {
  List<DrawOp> boxed(Affine2 toPage, List<DrawOp> local) =>
      local.isEmpty ? const [] : [GroupOp(local, transform: toPage)];
  switch (node) {
    case ShapeNode():
      final shadow = shapeShadow(node, scene);
      return [?shadow, ...boxed(node.toPage, shapeOps(node, scene))];
    case ConnectorNode():
      return connectorOps(node, scene, background);
    case InkNode():
      return boxed(node.toPage, inkOps(node));
    case ImageNode():
      return boxed(node.toPage, imageOps(node, assets));
    case UnknownNode():
      final box = scene.boxOf(node.id);
      if (box == null) return const [];
      return boxed(
        box.toPage,
        placeholderOps(
          Rect2.fromLTWH(0, 0, box.w, box.h),
          node.kind,
          scene.textMeasurer,
        ),
      );
    default:
      return const [];
  }
}
