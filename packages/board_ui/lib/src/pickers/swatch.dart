library;

import 'package:board_core/board_core.dart';
import 'package:flutter/material.dart';

import '../theme/board_theme.dart';

sealed class SwatchValue {
  const SwatchValue();
}

final class SwatchColor extends SwatchValue {
  const SwatchColor(this.color);

  final ColorValue color;
}

final class SwatchNone extends SwatchValue {
  const SwatchNone();
}

final class SwatchMixed extends SwatchValue {
  const SwatchMixed();
}

SwatchValue swatchOfProp(Object? value, {ColorValue? fallback}) {
  if (value == 'none') return const SwatchNone();
  final c = ColorValue.fromJson(value) ?? fallback;
  return c == null ? const SwatchMixed() : SwatchColor(c);
}

bool blendsWithChrome(Color color, BoardTheme theme) {
  final a = color.computeLuminance(), b = theme.chrome.computeLuminance();
  final hi = a > b ? a : b, lo = a > b ? b : a;
  return (hi + 0.05) / (lo + 0.05) < 1.6;
}

Color swatchOutline(Color color, BoardTheme theme) =>
    theme.text.withValues(alpha: blendsWithChrome(color, theme) ? 0.6 : 0.22);

class StrokeRing extends StatelessWidget {
  const StrokeRing({super.key, required this.color, this.diameter = 18});

  final Color? color;

  final double diameter;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return CustomPaint(
      size: Size.square(diameter),
      painter: _RingPainter(color ?? t.textMuted, t),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.color, this.theme);

  final Color color;
  final BoardTheme theme;

  static const double _band = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(
      c,
      r - _band / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _band
        ..color = color,
    );
    if (!blendsWithChrome(color, theme)) return;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = swatchOutline(color, theme);
    canvas
      ..drawCircle(c, r - 0.5, edge)
      ..drawCircle(c, r - _band + 0.5, edge);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.theme != theme;
}

class SwatchDot extends StatelessWidget {
  const SwatchDot({super.key, required this.value, this.diameter = 18});

  final SwatchValue value;

  final double diameter;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(diameter),
    painter: _SwatchPainter(value, BoardTheme.of(context)),
  );
}

class _SwatchPainter extends CustomPainter {
  _SwatchPainter(this.value, this.theme);

  final SwatchValue value;
  final BoardTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = theme.text.withValues(alpha: 0.22);
    switch (value) {
      case SwatchColor(:final color):
        final fill = Color(color.argb);
        canvas.drawCircle(c, r, Paint()..color = fill);
        canvas.drawCircle(c, r - 0.5, ring..color = swatchOutline(fill, theme));
      case SwatchNone():
        canvas.drawCircle(c, r - 0.5, ring);
        canvas.drawLine(
          c + Offset(-r * 0.62, r * 0.62),
          c + Offset(r * 0.62, -r * 0.62),
          Paint()
            ..color = theme.danger
            ..strokeWidth = 1.5
            ..strokeCap = StrokeCap.round,
        );
      case SwatchMixed():
        final rect = Rect.fromCircle(center: c, radius: r);
        canvas
          ..drawArc(rect, 0.785, 3.1416, true, Paint()..color = theme.text)
          ..drawArc(
            rect,
            0.785 + 3.1416,
            3.1416,
            true,
            Paint()..color = theme.chromeAlt,
          )
          ..drawCircle(c, r - 0.5, ring);
    }
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.theme != theme ||
      switch ((old.value, value)) {
        (SwatchColor(color: final a), SwatchColor(color: final b)) => a != b,
        _ => old.value.runtimeType != value.runtimeType,
      };
}
