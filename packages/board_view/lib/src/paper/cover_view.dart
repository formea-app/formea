library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/widgets.dart';

import '../render/convert.dart';
import '../render/fonts.dart';
import 'art_picture_cache.dart';

class CoverView extends StatelessWidget {
  const CoverView({super.key, this.design, this.color, this.title});

  final String? design;

  final ColorValue? color;

  final String? title;

  static const Color ink = Color(0xFF1F2328);

  @override
  Widget build(BuildContext context) {
    final d = CoverDesigns.resolve(design) ?? CoverDesigns.all.first;
    final c = color ?? d.defaultColor;
    final text = title?.trim() ?? '';
    final area = text.isEmpty ? null : d.titleArea;
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.biggest;
          final plate = area == null ? null : _plateRect(area, size);
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: CoverPainter(design: d, color: c, plate: plate),
              ),
              if (plate != null) _title(text, plate),
            ],
          );
        },
      ),
    );
  }

  Widget _title(String text, Rect plate) {
    final pad = plate.height * 0.12;
    final inner = plate.deflate(pad);
    final size = math.max(
      6.0,
      math.min(inner.height / 2.3, 4 + plate.width * 0.085),
    );
    return Positioned.fromRect(
      rect: inner,
      child: Center(
        child: Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: BoardFonts.engineFamily(BoardFonts.inter),
            fontWeight: FontWeight.w600,
            fontSize: size,
            height: 1.15,
            letterSpacing: -0.01 * size,
            color: ink,
          ),
        ),
      ),
    );
  }
}

Rect _plateRect(Rect2 area, Size size) => Rect.fromLTRB(
  area.left * size.width,
  area.top * size.height,
  area.right * size.width,
  area.bottom * size.height,
);

class CoverPainter extends CustomPainter {
  CoverPainter({
    required this.design,
    required this.color,
    this.plate,
    ArtPictureCache? cache,
  }) : cache = cache ?? ArtPictureCache.shared;

  final CoverDesign design;

  final ColorValue color;

  final Rect? plate;

  final ArtPictureCache cache;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width, h = size.height;
    final outer = Radius.circular((w * 0.045).clamp(2.0, 16.0));
    final inner = Radius.circular((w * 0.012).clamp(1.0, 4.0));
    final cover = RRect.fromRectAndCorners(
      Offset.zero & size,
      topLeft: inner,
      bottomLeft: inner,
      topRight: outer,
      bottomRight: outer,
    );
    final blur = math.max(1.0, w * 0.025);
    canvas.drawRRect(
      cover.shift(Offset(0, blur * 0.6)),
      Paint()
        ..color = const Color(0x38000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );

    canvas
      ..save()
      ..clipRRect(cover)
      ..drawPicture(
        cache.obtain(
          'cover|${design.id}|$w|$h|${color.argb}',
          () => design.build(w, h, color),
        ),
      );
    _spine(canvas, w, h);
    if (plate case final p?) _plate(canvas, p, w);
    canvas.restore();

    canvas.drawRRect(
      cover.deflate(0.25),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = const Color(0x1F000000),
    );
  }

  void _spine(Canvas canvas, double w, double h) {
    final sw = w * CoverDesigns.spineFraction;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, sw, h),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(sw, 0),
          const [Color(0x47000000), Color(0x24000000), Color(0x38000000)],
          const [0, 0.7, 1],
        ),
    );
    final line = math.max(0.6, w * 0.006);
    canvas
      ..drawLine(
        Offset(sw, 0),
        Offset(sw, h),
        Paint()
          ..color = const Color(0x33000000)
          ..strokeWidth = line,
      )
      ..drawLine(
        Offset(sw + line * 1.5, 0),
        Offset(sw + line * 1.5, h),
        Paint()
          ..color = const Color(0x26FFFFFF)
          ..strokeWidth = line,
      );
  }

  void _plate(Canvas canvas, Rect p, double w) {
    final radius = Radius.circular((p.height * 0.16).clamp(2.0, 14.0));
    final label = RRect.fromRectAndRadius(p, radius);
    final shadow = math.max(0.6, w * 0.008);
    canvas
      ..drawRRect(
        label.shift(Offset(0, shadow)),
        Paint()
          ..color = const Color(0x33000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadow),
      )
      ..drawRRect(label, Paint()..color = const Color(0xF7FFFDF8));
    final inset = math.max(1.5, p.height * 0.07);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        p.deflate(inset),
        Radius.circular(math.max(1.0, radius.x - inset * 0.6)),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.5, w * 0.0035)
        ..color = toUiColorWithOpacity(coverShade(color, -0.15), 0.45),
    );
  }

  @override
  bool shouldRepaint(CoverPainter old) =>
      old.design != design ||
      old.color != color ||
      old.plate != plate ||
      old.cache != cache;
}
