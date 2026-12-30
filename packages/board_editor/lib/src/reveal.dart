part of 'controller.dart';

const double revealMinLinePx = 9;

const double revealLinePx = 16;

const double revealMarginPx = 24;

extension RectReveal on EditorController {
  void revealRect(
    NodeId page,
    Rect2 rect, {
    double lineHeight = 0,
    double margin = revealMarginPx,
  }) {
    if (document.node(page) is! PageNode) return;
    _batched(() {
      pageId = page;
      if (!_viewportKnown) return;
      var cam = _camera;
      if (lineHeight > 0 && lineHeight * cam.zoom < revealMinLinePx) {
        cam = cam.zoomAbout(
          cam.toScreen(rect.center),
          revealLinePx / lineHeight,
        );
      }
      final top = _stripInsets.top;
      final width = _viewportSize.x;
      final height = math.max(1.0, _viewportSize.y - top - _stripInsets.bottom);
      final a = cam.toScreen(rect.topLeft), b = cam.toScreen(rect.bottomRight);
      double sideways() {
        final m = margin;
        if (b.x - a.x > width - 2 * m) return m - a.x;
        if (a.x < m) return m - a.x;
        return b.x > width - m ? width - m - b.x : 0;
      }

      double upOrDown() {
        final m = math.min(margin, height / 4);
        if (a.y >= top + m && b.y <= top + height - m) return 0;
        if (b.y - a.y > height - 2 * m) return top + m - a.y;
        return top + height / 2 - (a.y + b.y) / 2;
      }

      camera = cam.panBy(Vec2(sideways(), upOrDown()));
      _viewMoved = false;
    });
  }
}
