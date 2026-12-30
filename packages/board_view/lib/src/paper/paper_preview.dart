library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/widgets.dart';

import '../render/convert.dart';
import 'art_picture_cache.dart';

class PaperPreview extends StatelessWidget {
  const PaperPreview({
    super.key,
    this.template,
    this.paperWidth = 595.28,
    this.paperHeight = 841.89,
    this.color = ColorValue.white,
  });

  final String? template;

  final double paperWidth;

  final double paperHeight;

  final ColorValue color;

  @override
  Widget build(BuildContext context) {
    final ratio = paperWidth > 0 && paperHeight > 0
        ? paperWidth / paperHeight
        : 1.0;
    return AspectRatio(
      aspectRatio: ratio,
      child: CustomPaint(
        painter: PaperPreviewPainter(
          template: template,
          paperWidth: paperWidth,
          paperHeight: paperHeight,
          color: color,
        ),
      ),
    );
  }
}

class PaperPreviewPainter extends CustomPainter {
  PaperPreviewPainter({
    required this.template,
    required this.paperWidth,
    required this.paperHeight,
    required this.color,
    ArtPictureCache? cache,
  }) : cache = cache ?? ArtPictureCache.shared;

  final String? template;

  final double paperWidth;

  final double paperHeight;

  final ColorValue color;

  final ArtPictureCache cache;

  static const double minLineWidth = 0.5;

  @override
  void paint(Canvas canvas, Size size) {
    if (!(paperWidth > 0 && paperHeight > 0) || size.isEmpty) return;
    final pad = math.max(1.0, size.shortestSide * 0.035);
    final room = (Offset.zero & size).deflate(pad);
    if (room.isEmpty) return;
    final scale = math.min(room.width / paperWidth, room.height / paperHeight);
    final sheet = Rect.fromCenter(
      center: room.center,
      width: paperWidth * scale,
      height: paperHeight * scale,
    );
    final paper = PaperContext(paperWidth, paperHeight, background: color);

    final blur = math.max(0.8, sheet.shortestSide * 0.018);
    canvas.drawRect(
      sheet.shift(Offset(0, blur * 0.5)),
      Paint()
        ..color = const Color(0x2E000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
    canvas.drawRect(sheet, Paint()..color = toUiColor(color));

    final t = PaperTemplates.resolve(template);
    if (t != null) {
      final step = (math.log(scale) / math.log(1.15)).round();
      final floor = minLineWidth / math.pow(1.15, step);
      final picture = cache.obtain(
        'paper|${t.id}|$paperWidth|$paperHeight|${color.argb}|$step',
        () => [for (final d in t.build(paper)) _floored(d, floor)],
      );
      canvas
        ..save()
        ..clipRect(sheet)
        ..translate(sheet.left, sheet.top)
        ..scale(scale)
        ..drawPicture(picture)
        ..restore();
    }

    canvas.drawRect(
      sheet.deflate(0.25),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = paper.isDark
            ? const Color(0x29FFFFFF)
            : const Color(0x24000000),
    );
  }

  @override
  bool shouldRepaint(PaperPreviewPainter old) =>
      old.template != template ||
      old.paperWidth != paperWidth ||
      old.paperHeight != paperHeight ||
      old.color != color ||
      old.cache != cache;
}

ShapeDetail _floored(ShapeDetail d, double width) {
  final stroke = d.stroke;
  if (stroke == null || d.strokeWidth >= width) return d;
  final thinning = math.sqrt(math.max(d.strokeWidth, 0) / width);
  return ShapeDetail.art(
    d.path,
    fill: d.fill,
    stroke: switch (stroke) {
      ArtColor(:final color) => ArtColor(
        color.withOpacity(color.opacity * thinning),
      ),
      _ => stroke,
    },
    strokeWidth: width,
    opacity: d.opacity,
    evenOdd: d.evenOdd,
  );
}
