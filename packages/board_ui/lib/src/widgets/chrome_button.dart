library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/board_theme.dart';
import '../theme/density.dart';
import 'hit_target.dart';
import 'pressable.dart';

class ChromeButton extends StatelessWidget {
  const ChromeButton({
    super.key,
    required this.tooltip,
    this.icon,
    this.child,
    this.onPressed,
    this.onKeyboardActivate,
    this.selected = false,
    this.isToggle = false,
    this.semanticLabel,
    this.width,
    this.slotWidth,
    this.foreground,
    this.danger = false,
    this.autofocus = false,
    this.focusNode,
    this.round = false,
    this.fitContent = false,
  }) : assert(icon != null || child != null);

  final String tooltip;

  final IconData? icon;

  final Widget? child;

  final VoidCallback? onPressed;

  final VoidCallback? onKeyboardActivate;

  final bool selected;

  final bool isToggle;

  final String? semanticLabel;

  final double? width;

  final double? slotWidth;

  final Color? foreground;

  final bool danger;

  final bool autofocus;

  final FocusNode? focusNode;

  final bool round;

  final bool fitContent;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final metrics = BoardMetrics.of(context);
    final side = metrics.bar;
    final enabled = onPressed != null;
    final fg = !enabled
        ? t.textFaint
        : foreground ??
              (danger
                  ? t.danger
                  : selected
                  ? t.accent
                  : t.text);
    final shape = BoardShape.of(
      round ? BoardRadii.capsule : BoardRadii.of(context).field,
    );
    final face = child ?? Icon(icon, size: metrics.glyph, color: fg);
    final target = BoardDensity.of(context).minTarget;
    final slot = fitContent ? null : slotWidth;
    final minWidth = slot == null ? side : math.min(side, slot);
    final button = BoardPressable(
      onPressed: onPressed,
      onKeyboardActivate: onKeyboardActivate,
      tooltip: tooltip,
      semanticLabel: semanticLabel ?? tooltip,
      selected: isToggle ? selected : (selected ? true : null),
      isToggle: isToggle,
      hover: true,
      shape: shape,
      autofocus: autofocus,
      focusNode: focusNode,
      child: Container(
        width: fitContent ? null : (width ?? minWidth),
        height: round && !fitContent ? minWidth : side,
        constraints: BoxConstraints(minWidth: minWidth),
        alignment: fitContent ? null : Alignment.center,
        decoration: selected
            ? ShapeDecoration(color: t.selected, shape: shape)
            : null,
        child: IconTheme.merge(
          data: IconThemeData(color: fg, size: metrics.glyph),
          child: DefaultTextStyle.merge(
            style: BoardType.of(context).body.copyWith(color: fg),
            child: fitContent ? Center(widthFactor: 1, child: face) : face,
          ),
        ),
      ),
    );
    return HitTarget(minSize: Size(slot ?? target, target), child: button);
  }
}
