library;

import 'package:flutter/rendering.dart';

enum BoardLayer { grid, scene, ink, overlay, text }

final class LayerPainter extends CustomPainter {
  LayerPainter(this.layer, this.inner, {super.repaint});

  final BoardLayer layer;

  final CustomPainter inner;

  int _paints = 0;

  int get paints => _paints;

  @override
  void paint(Canvas canvas, Size size) {
    assert(() {
      _paints++;
      return true;
    }());
    inner.paint(canvas, size);
  }

  @override
  bool shouldRepaint(LayerPainter oldDelegate) =>
      !identical(oldDelegate.inner, inner);

  @override
  bool? hitTest(Offset position) => false;
}
