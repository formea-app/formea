library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/board_theme.dart';
import 'chrome_button.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius,
    this.blur = false,
    this.padding = EdgeInsets.zero,
    this.shadow = true,
  });

  final Widget child;

  final double? radius;

  final bool blur;

  final EdgeInsetsGeometry padding;

  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final r = radius ?? BoardRadii.of(context).menu;
    final shape = BoardShape.of(r);
    final highlight = t.brightness == Brightness.dark ? 0.08 : 0.5;
    Widget body = DecoratedBox(
      decoration: ShapeDecoration(
        color: blur ? t.glassTint : t.glassSolid,
        shape: shape,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: const Alignment(0, -0.6),
            colors: [
              t.chrome.withValues(alpha: highlight),
              t.chrome.withValues(alpha: 0),
            ],
          ),
          shape: shape,
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: BoardShape.of(
              r,
              side: BoardShape.hairlineSide(context, t.border),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
    if (blur) {
      body = BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: body,
      );
    }
    body = ClipRSuperellipse(
      borderRadius: BorderRadius.all(Radius.circular(r)),
      child: body,
    );
    if (!shadow) return body;
    return CustomPaint(
      painter: OuterShadowPainter(shape: shape, shadows: t.floatingShadow),
      child: body,
    );
  }
}

class OuterShadowPainter extends CustomPainter {
  const OuterShadowPainter({required this.shape, required this.shadows});

  final ShapeBorder shape;

  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final outline = shape.getOuterPath(rect);
    canvas
      ..save()
      ..clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(rect.inflate(64)),
          outline,
        ),
      );
    for (final s in shadows) {
      final path = shape.getOuterPath(
        rect.shift(s.offset).inflate(s.spreadRadius),
      );
      canvas.drawPath(path, s.toPaint());
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(OuterShadowPainter old) =>
      old.shape != shape || old.shadows != shadows;
}

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.blur = false,
    this.selected = false,
  });

  final IconData icon;

  final String tooltip;

  final VoidCallback? onPressed;

  final bool blur;

  final bool selected;

  @override
  Widget build(BuildContext context) => Center(
    widthFactor: 1,
    heightFactor: 1,
    child: GlassPanel(
      radius: BoardRadii.capsule,
      blur: blur,
      child: ChromeButton(
        tooltip: tooltip,
        icon: icon,
        round: true,
        selected: selected,
        onPressed: onPressed,
      ),
    ),
  );
}

class GlassCapsule extends StatelessWidget {
  const GlassCapsule({super.key, required this.children, this.blur = false});

  final List<Widget> children;

  final bool blur;

  @override
  Widget build(BuildContext context) => GlassPanel(
    radius: BoardRadii.capsule,
    blur: blur,
    padding: const EdgeInsets.symmetric(horizontal: BoardSpace.xs / 2),
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  );
}
