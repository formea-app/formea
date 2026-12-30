library;

import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../render/convert.dart';
import '../render/media_painter.dart';
import '../render/sheet_strip.dart';
import '../render/view_transform.dart';

final class LiveInkPainter extends CustomPainter {
  LiveInkPainter({required this.stroke, required this.view, this.sheets})
    : super(repaint: Listenable.merge([stroke, view, sheets]));

  final ValueListenable<SheetStrip?>? sheets;

  final ValueListenable<LiveStroke?> stroke;

  final ValueListenable<ViewTransform> view;

  LiveStroke? _outlined;
  ui.Path? _path;
  final ui.Paint _paint = ui.Paint()..isAntiAlias = true;

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    final s = stroke.value;
    if (s == null || s.samples.isEmpty) return;
    if (!identical(s, _outlined)) {
      _outlined = s;
      final outline = strokeOutline(
        s.samples,
        StrokeOutlineOptions.forBrush(s.brush, s.size),
      );
      _path = outline.isEmpty ? null : toUiPath(outline);
    }
    final path = _path;
    if (path == null) return;
    final v = view.value;
    _paint.color = toUiColorWithOpacity(
      s.color,
      s.brush == InkBrush.highlighter ? highlighterOpacity : 1,
    );
    canvas
      ..save()
      ..clipRect(ui.Offset.zero & size)
      ..scale(v.zoom)
      ..translate(-v.origin.x, -v.origin.y);
    final strip = sheets?.value;
    if (strip != null) canvas.clipRect(toUiRect(strip.currentPaper));
    canvas
      ..drawPath(path, _paint)
      ..restore();
  }

  @override
  bool shouldRepaint(LiveInkPainter oldDelegate) =>
      !identical(oldDelegate.stroke, stroke) ||
      !identical(oldDelegate.view, view) ||
      !identical(oldDelegate.sheets, sheets);
}
