library;

import 'package:flutter/material.dart';

import '../theme/board_theme.dart';
import 'glass.dart';

class FloatingBar extends StatelessWidget {
  const FloatingBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(BoardSpace.xs),
    this.radius = BoardRadii.capsule,
  });

  final Widget child;

  final EdgeInsetsGeometry padding;

  final double radius;

  @override
  Widget build(BuildContext context) =>
      GlassPanel(radius: radius, padding: padding, child: child);
}

class PopoverSurface extends StatelessWidget {
  const PopoverSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(BoardSpace.s),
  });

  final Widget child;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) =>
      GlassPanel(blur: true, padding: padding, child: child);
}

class DockedPanel extends StatelessWidget {
  const DockedPanel({
    super.key,
    required this.child,
    required this.width,
    required this.side,
  });

  final Widget child;

  final double width;

  final AxisDirection side;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final line = BoardShape.hairlineSide(context, t.border);
    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: t.chrome,
          border: Border(
            left: side == AxisDirection.left ? line : BorderSide.none,
            right: side == AxisDirection.right ? line : BorderSide.none,
          ),
        ),
        child: child,
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: BoardSpace.m, bottom: BoardSpace.xs),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: BoardType.of(
        context,
      ).footnote.copyWith(color: BoardTheme.of(context).textMuted),
    ),
  );
}

class BarDivider extends StatelessWidget {
  const BarDivider({super.key});

  static const double extent = 1 + 2 * BoardSpace.xs;

  @override
  Widget build(BuildContext context) => Container(
    width: BoardShape.hairline(context),
    height: 20,
    margin: const EdgeInsets.symmetric(horizontal: BoardSpace.xs),
    color: BoardTheme.of(context).border,
  );
}
