library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'connector_painter.dart';
import 'convert.dart';
import 'media_painter.dart';
import 'picture_cache.dart';
import 'placeholder_painter.dart';
import 'shape_painter.dart';
import 'sheet_strip.dart';
import 'view_transform.dart';

final class SceneChanges extends ChangeNotifier {
  SceneChanges(SceneGeometry scene) {
    _unlisten = scene.document.changes.listen((_) => notifyListeners());
  }

  late final void Function() _unlisten;

  void refresh() => notifyListeners();

  @override
  void dispose() {
    _unlisten();
    super.dispose();
  }
}

final class ScenePainter extends CustomPainter {
  ScenePainter({
    required this.scene,
    required this.page,
    required this.view,
    required this.cache,
    this.changes,
    this.textSuppressed,
    this.sheets,
  }) : assert(identical(cache.scene, scene), 'cache of another scene'),
       super(
         repaint: Listenable.merge([view, changes, textSuppressed, sheets]),
       );

  static const double minVisiblePixels = 0.5;

  static const double flatPixels = 3;

  static const double minTextPixels = 2.5;

  static const double overscan = 2 * shadowBlurRadius + 2;

  final SceneGeometry scene;

  final NodeId page;

  final ValueListenable<ViewTransform> view;

  final NodePictureCache cache;

  final Listenable? changes;

  final ValueListenable<NodeId?>? textSuppressed;

  final ValueListenable<SheetStrip?>? sheets;

  final ui.Paint _flat = ui.Paint();

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    final v = view.value;
    final zoom = v.zoom;
    final visible = v.visibleRect(size);
    final suppressed = textSuppressed?.value;

    cache.beginFrame();
    canvas
      ..save()
      ..clipRect(ui.Offset.zero & size)
      ..scale(zoom)
      ..translate(-v.origin.x, -v.origin.y);
    final strip = sheets?.value;
    if (strip == null) {
      _paintPage(canvas, page, visible.inflate(overscan), zoom, suppressed);
    } else {
      for (final s in strip.visibleIn(visible)) {
        final off = s.offset;
        final local = visible.translate(-off).inflate(overscan);
        final paper = s.paper.translate(-off);
        final query = local.intersection(paper.inflate(overscan));
        if (query == null) continue;
        canvas
          ..save()
          ..clipRect(toUiRect(s.paper))
          ..translate(off.x, off.y);
        _paintPage(canvas, s.pageId, query, zoom, suppressed);
        canvas.restore();
      }
    }
    canvas.restore();
    cache.endFrame();
  }

  void _paintPage(
    ui.Canvas canvas,
    NodeId pageId,
    Rect2 query,
    double zoom,
    NodeId? suppressed,
  ) {
    final ids = scene.nodesInRect(pageId, query);
    final doc = scene.document;
    final shared = scene.sharedRuns(pageId);
    for (final id in ids) {
      final node = doc.node(id);
      if (node == null) continue;
      final double px;
      if (node is BoxedNode) {
        px = math.max(node.w.abs(), node.h.abs()) * zoom;
      } else {
        final b = scene.boundsOf(id);
        px = math.max(b.width, b.height) * zoom;
      }
      if (px < minVisiblePixels) continue;
      if (px < flatPixels) {
        _drawFlat(canvas, node);
        continue;
      }
      final e = cache.entryFor(node);
      if (e == null) continue;
      final withText =
          e.hasText &&
          e.maxFontSize * zoom >= minTextPixels &&
          id != suppressed;
      final picture = e.picture(withText: withText);
      if (e.pageSpace) {
        paintOffShared(
          canvas,
          shared[id] ?? const [],
          () => canvas.drawPicture(picture),
        );
        continue;
      }
      final shadow = e.shadow;
      if (shadow != null) {
        canvas
          ..save()
          ..transform(e.shadowMatrix)
          ..drawPicture(shadow)
          ..restore();
      }
      canvas
        ..save()
        ..transform(e.matrix)
        ..drawPicture(picture)
        ..restore();
    }
    paintStruckLabels(
      canvas,
      scene
          .struckLabels(pageId)
          .where(
            (l) =>
                l.connector != suppressed &&
                query.overlaps(l.label.plate) &&
                l.label.request.style.fontSize * zoom >= minTextPixels,
          ),
      scene,
      cache.context,
    );
    paintWireJoints(canvas, [
      for (final j in scene.wireJoints(pageId))
        if (query.contains(j.position) && 2 * j.radius * zoom >= 1) j,
    ], zoom: zoom);
  }

  void _drawFlat(ui.Canvas canvas, Node node) {
    final ColorValue? color;
    var opacity = 1.0;
    switch (node) {
      case ShapeNode(:final fill, :final stroke, :final textStyle):
        color = fill is SolidFill
            ? fill.color
            : (stroke.color ?? textStyle.color);
        opacity = node.opacity;
      case ConnectorNode(:final stroke):
        color = stroke.color;
        opacity = node.opacity;
      case InkNode():
        color = node.color;
        opacity = node.opacity;
      case ImageNode():
        color = imagePlaceholderFill;
        opacity = node.opacity;
      default:
        color = placeholderColor;
    }
    if (color == null || opacity <= 0) return;
    _flat.color = toUiColorWithOpacity(color, opacity);
    canvas.drawRect(toUiRect(scene.boundsOf(node.id)), _flat);
  }

  @override
  bool shouldRepaint(ScenePainter oldDelegate) =>
      !identical(oldDelegate.scene, scene) ||
      oldDelegate.page != page ||
      !identical(oldDelegate.view, view) ||
      !identical(oldDelegate.cache, cache) ||
      !identical(oldDelegate.changes, changes) ||
      !identical(oldDelegate.textSuppressed, textSuppressed) ||
      !identical(oldDelegate.sheets, sheets);
}
