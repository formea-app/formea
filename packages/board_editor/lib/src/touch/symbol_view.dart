part of '../controller.dart';

extension _SymbolView on EditorController {
  Rect2? _besideSymbol(ShapeDef def) =>
      touchDensity && def.isWired ? scene.boundsOfAll(_selection.ids) : null;

  void _bringSymbolToHand(NodeId id, {Rect2? beside}) {
    final n = document.node(id);
    if (!touchDensity || n is! ShapeNode || !isSymbol(this, n)) return;
    final frame = scene.boundsOf(id);
    final size = n.textStyle.fontSize;
    var cam = _camera;
    if (!_settings.zoomLocked &&
        size > 0 &&
        size * cam.zoom < symbolLabelMinPx) {
      cam = cam.zoomAbout(cam.toScreen(frame.center), textEditZoomPx / size);
    }
    final insets = strip == null ? StripInsets.zero : _stripInsets;
    final width = _viewportSize.x;
    final height = _viewportSize.y - insets.top - insets.bottom;
    final hand = frame.inflate(symbolReachPx / cam.zoom);
    final both = beside?.union(hand);
    final show =
        both != null &&
            both.width * cam.zoom <= width &&
            both.height * cam.zoom <= height
        ? both
        : hand;
    double shift(double lo, double hi, double from, double room) {
      if (hi - lo > room) return from + (room - (hi - lo)) / 2 - lo;
      if (lo < from) return from - lo;
      if (hi > from + room) return from + room - hi;
      return 0;
    }

    final a = cam.toScreen(show.topLeft), b = cam.toScreen(show.bottomRight);
    camera = cam.panBy(
      Vec2(shift(a.x, b.x, 0, width), shift(a.y, b.y, insets.top, height)),
    );
  }

  bool _arrowCoversAnother(NodeId own, Vec2 at) {
    final radius = touchHandleHitPx / 2 / _camera.zoom;
    final mine = scene.frameOf(own);
    bool another(Node n) =>
        n.id != own &&
        n is BoxedNode &&
        !document.isLocked(n.id) &&
        !document.ancestorsOf(n.id).any((a) => a.id == own);
    final near = Rect2.fromCenter(at, 2 * radius, 2 * radius);
    for (final id in scene.nodesInRect(_pageId, near)) {
      final n = document.node(id)!;
      if (n is InkNode || !another(n)) continue;
      final box = scene.frameOf(id);
      if (box.containsRect(mine)) continue;
      final edge = Vec2(
        at.x.clamp(box.left, box.right).toDouble(),
        at.y.clamp(box.top, box.bottom).toDouble(),
      );
      if (edge.distanceTo(at) < radius) return true;
    }
    return scene.hitTest(
          _pageId,
          at,
          tolerance: 0,
          where: (n) => n is InkNode && another(n),
        ) !=
        null;
  }
}
