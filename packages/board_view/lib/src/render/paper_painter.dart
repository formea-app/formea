library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'page_backdrops.dart';
import 'paper_paint.dart';
import 'sheet_strip.dart';
import 'view_transform.dart';

final class PaperPainter extends CustomPainter {
  PaperPainter({
    required this.document,
    required this.sheets,
    required this.view,
    required this.art,
    this.backdrops,
    this.addZone,
    this.desk = const ui.Color(0xFFE6E7EA),
    this.shadow = const ui.Color(0x38000000),
    this.deskInk = const ui.Color(0x6B000000),
    this.devicePixelRatio = 1,
  }) : super(repaint: Listenable.merge([view, sheets, backdrops, addZone]));

  static const double shadowBlurPx = 6;

  static const double shadowDropPx = 2;

  final Document document;

  final ValueListenable<SheetStrip?> sheets;

  final ValueListenable<ViewTransform> view;

  final PaperArtCache art;

  final PageBackdrops? backdrops;

  final ValueListenable<double>? addZone;

  final ui.Color desk;

  final ui.Color shadow;

  final ui.Color deskInk;

  final double devicePixelRatio;

  late final ui.Paint _desk = ui.Paint()..color = desk;
  late final ui.Paint _shadow = ui.Paint()
    ..color = shadow
    ..maskFilter = const ui.MaskFilter.blur(
      ui.BlurStyle.normal,
      shadowBlurPx / 2,
    );
  late final ui.Paint _ink = ui.Paint()
    ..color = deskInk
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..isAntiAlias = true;

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    canvas.drawRect(ui.Offset.zero & size, _desk);
    final strip = sheets.value;
    if (strip == null) return;
    final v = view.value;
    final z = v.zoom;
    final visible = v.visibleRect(size);
    ui.Rect screen(Rect2 r) => ui.Rect.fromLTRB(
      (r.left - v.origin.x) * z,
      (r.top - v.origin.y) * z,
      (r.right - v.origin.x) * z,
      (r.bottom - v.origin.y) * z,
    );

    final room = (shadowBlurPx * 2 + shadowDropPx) / z;
    final inView = strip.visibleIn(visible.inflate(room)).toList();
    for (final s in inView) {
      canvas.drawRect(
        screen(s.paper).shift(const ui.Offset(0, shadowDropPx)),
        _shadow,
      );
    }

    canvas
      ..save()
      ..clipRect(ui.Offset.zero & size)
      ..scale(z)
      ..translate(-v.origin.x, -v.origin.y);
    for (final s in inView) {
      final page = document.node(s.pageId);
      if (page is! PageNode) continue;
      canvas
        ..save()
        ..translate(s.offset.x, s.offset.y);
      paintSheetPaper(
        canvas,
        page,
        widthPx: s.paper.width * z * devicePixelRatio,
        art: art,
        backdrops: backdrops,
      );
      canvas.restore();
    }
    canvas.restore();

    final shown = addZone?.value ?? 1;
    if (shown > 0 && strip.addZone.overlaps(visible)) {
      _paintAddZone(canvas, screen(strip.addZone), shown);
    }
  }

  void _paintAddZone(ui.Canvas canvas, ui.Rect r, double shown) {
    if (r.height < 12 || r.width < 12) return;
    final color = deskInk.withValues(alpha: deskInk.a * shown);
    final inset = r.deflate(math.min(8, r.height / 8));
    final radius = math.min(12.0, inset.height / 4);
    final outline = ui.Path()
      ..addRRect(ui.RRect.fromRectAndRadius(inset, ui.Radius.circular(radius)));
    const dash = 7.0, gap = 5.0;
    final dashes = ui.Path();
    for (final m in outline.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += dash + gap) {
        dashes.addPath(
          m.extractPath(d, math.min(d + dash, m.length)),
          ui.Offset.zero,
        );
      }
    }
    canvas.drawPath(dashes, _ink..color = color);
    final arm = math.min(12.0, inset.height / 4);
    final c = inset.center;
    final plus = ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = ui.StrokeCap.round;
    canvas
      ..drawLine(c.translate(-arm, 0), c.translate(arm, 0), plus)
      ..drawLine(c.translate(0, -arm), c.translate(0, arm), plus);
  }

  @override
  bool shouldRepaint(PaperPainter oldDelegate) =>
      !identical(oldDelegate.document, document) ||
      !identical(oldDelegate.sheets, sheets) ||
      !identical(oldDelegate.view, view) ||
      !identical(oldDelegate.art, art) ||
      !identical(oldDelegate.backdrops, backdrops) ||
      !identical(oldDelegate.addZone, addZone) ||
      oldDelegate.desk != desk ||
      oldDelegate.shadow != shadow ||
      oldDelegate.deskInk != deskInk ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}
