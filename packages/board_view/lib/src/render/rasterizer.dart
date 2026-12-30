library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import 'asset_images.dart';
import 'connector_painter.dart';
import 'convert.dart';
import 'node_painter.dart';
import 'page_backdrops.dart';
import 'paint_context.dart';
import 'paper_paint.dart';
import 'text_layout.dart';

const double rasterContentMargin = 24;

const int maxRasterSide = 16384;

Future<ui.Image> renderPageToImage(
  SceneGeometry scene,
  NodeId page, {
  Rect2? area,
  double pixelRatio = 2,
  ColorValue? background,
  Iterable<NodeId>? only,
  AssetImages? images,
  FlutterTextMeasurer? text,
  PageBackdrops? backdrops,
}) async {
  final doc = scene.document;
  final pageNode = doc.node(page);
  final sheet = pageNode is PageNode && only == null ? pageNode : null;
  final paper = sheet?.paperRect;
  final query = area ?? paper ?? scene.boundsOf(page);
  var ids = scene.nodesInRect(page, query);
  if (only != null) {
    final allowed = <NodeId>{};
    for (final id in only) {
      for (final n in doc.descendantsOf(id, includeSelf: true)) {
        allowed.add(n.id);
      }
    }
    ids = [
      for (final id in ids)
        if (allowed.contains(id)) id,
    ];
  }
  final target =
      area ?? paper ?? scene.boundsOfAll(ids)?.inflate(rasterContentMargin);
  if (target == null || target.isEmpty || !(pixelRatio > 0)) {
    return _blank();
  }

  var ratio = pixelRatio;
  final longest = math.max(target.width, target.height) * ratio;
  if (longest > maxRasterSide) ratio *= maxRasterSide / longest;
  final w = math.max(1, (target.width * ratio).ceil());
  final h = math.max(1, (target.height * ratio).ceil());

  if (images != null) {
    await images.preload([
      for (final id in ids)
        if (doc.node(id) case ImageNode(:final asset?)) asset,
    ]);
  }

  if (sheet != null && paper != null && backdrops != null) {
    if (sheet.paperAsset case final asset?) {
      await backdrops.load(asset, sheet.paperAssetPage, paper.width * ratio);
    }
  }

  final opaque = background != null && background.alpha == 0xFF
      ? background
      : null;
  final ctx = PaintContext(
    background:
        opaque ??
        (pageNode is PageNode ? pageNode.background : null) ??
        ColorValue.white,
    images: images,
    text: text,
  );

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  if (background != null && background.alpha > 0) {
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      ui.Paint()..color = toUiColor(background),
    );
  }
  canvas
    ..scale(ratio)
    ..translate(-target.left, -target.top);
  if (sheet != null && paper != null) {
    paintSheetPaper(
      canvas,
      sheet,
      widthPx: paper.width * ratio,
      backdrops: backdrops,
    );
    canvas
      ..save()
      ..clipRect(toUiRect(paper));
  }
  final shown = ids.toSet();
  final shared = scene.sharedRuns(page);
  for (final id in ids) {
    final node = doc.node(id);
    if (node == null) continue;
    paintOffShared(
      canvas,
      (shared[id] ?? const []).where((r) => shown.contains(r.under)),
      () => paintNodeOnPage(canvas, node, scene, ctx),
    );
  }
  paintStruckLabels(
    canvas,
    scene.struckLabels(page).where((l) => l.showsWith(shown.contains)),
    scene,
    ctx,
  );
  paintWireJoints(
    canvas,
    scene.wireJoints(page).where((j) => j.showsWith(shown.contains)),
    zoom: ratio,
  );
  if (paper != null) canvas.restore();
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(w, h);
  } finally {
    picture.dispose();
  }
}

void paintNodeOnPage(
  ui.Canvas canvas,
  Node node,
  SceneGeometry scene,
  PaintContext ctx,
) {
  final toPage = nodeToPage(node, scene);
  if (toPage == null) {
    paintNode(canvas, node, scene, ctx);
    return;
  }
  canvas
    ..save()
    ..transform(toMatrix4Storage(toPage));
  paintNode(canvas, node, scene, ctx);
  canvas.restore();
}

Future<ui.Image> _blank() async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder);
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(1, 1);
  } finally {
    picture.dispose();
  }
}
