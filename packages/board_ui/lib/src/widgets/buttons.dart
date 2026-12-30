library;

import 'package:flutter/cupertino.dart';

import '../theme/board_theme.dart';
import '../theme/density.dart';
import 'hit_target.dart';
import 'locks.dart';
import 'pressable.dart';

enum BoardButtonStyle { prominent, tinted, gray, plain }

enum BoardButtonSize { large, medium, small }

class BoardButton extends StatelessWidget {
  const BoardButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = BoardButtonStyle.prominent,
    this.size = BoardButtonSize.large,
    this.destructive = false,
    this.busy = false,
    this.icon,
    this.locked = false,
    this.expand = false,
    this.color,
    this.autofocus = false,
  });

  final String label;

  final VoidCallback? onPressed;

  final BoardButtonStyle style;

  final BoardButtonSize size;

  final bool destructive;

  final bool busy;

  final IconData? icon;

  final bool locked;

  final bool expand;

  final Color? color;

  final bool autofocus;

  static double _padding(BoardButtonSize size, {required bool touch}) =>
      switch (size) {
        BoardButtonSize.large => touch ? 24.0 : 16.0,
        BoardButtonSize.medium => touch ? 18.0 : 12.0,
        BoardButtonSize.small => touch ? 14.0 : 10.0,
      };

  static const double _tightPadding = 12;

  static const double _gap = 6;

  static double widthOf(
    BuildContext context,
    String label, {
    bool locked = false,
  }) {
    final type = BoardType.of(context);
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: type.headline.copyWith(fontWeight: FontWeight.w600),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    final lock = locked ? _gap + BoardLockBadge.size : 0.0;
    return width + lock + 2 * _tightPadding;
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final metrics = BoardMetrics.of(context);
    final type = BoardType.of(context);
    final enabled = onPressed != null && !busy;
    final tint = destructive ? t.danger : (color ?? t.accent);
    final (Color? bg, Color fg) = switch (style) {
      _ when onPressed == null => (
        style == BoardButtonStyle.plain ? null : t.fill,
        t.textFaint,
      ),
      BoardButtonStyle.prominent => (tint, destructive ? t.onTint : t.onAccent),
      BoardButtonStyle.tinted => (tint.withValues(alpha: 0.15), tint),
      BoardButtonStyle.gray => (t.fill, tint),
      BoardButtonStyle.plain => (null, tint),
    };
    final height = switch (size) {
      BoardButtonSize.large => metrics.prominent,
      BoardButtonSize.medium => metrics.bar,
      BoardButtonSize.small => metrics.capsule,
    };
    final textStyle =
        (size == BoardButtonSize.small ? type.control : type.headline).copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        );
    final pad = expand ? _tightPadding : _padding(size, touch: type.isTouch);
    final glyph = icon;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (glyph != null) ...[
          Icon(glyph, size: textStyle.fontSize! * 1.15, color: fg),
          const SizedBox(width: _gap),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: textStyle,
          ),
        ),
        if (locked) ...[const SizedBox(width: _gap), const BoardLockBadge()],
      ],
    );
    final shape = BoardShape.of(BoardRadii.capsule);
    final face = Container(
      height: height,
      constraints: BoxConstraints(minWidth: height),
      padding: EdgeInsets.symmetric(horizontal: pad),
      decoration: bg == null ? null : ShapeDecoration(color: bg, shape: shape),
      child: busy
          ? Stack(
              alignment: Alignment.center,
              children: [
                Opacity(opacity: 0, child: content),
                CupertinoActivityIndicator(
                  color: fg,
                  radius: textStyle.fontSize! * 0.55,
                ),
              ],
            )
          : Center(
              widthFactor: expand ? null : 1,
              child: expand
                  ? FittedBox(fit: BoxFit.scaleDown, child: content)
                  : content,
            ),
    );
    Widget button = BoardPressable(
      onPressed: enabled ? onPressed : null,
      effect: bg == null ? PressEffect.dim : PressEffect.darken,
      shape: shape,
      hover: bg == null,
      autofocus: autofocus,
      child: face,
    );
    if (expand) button = SizedBox(width: double.infinity, child: button);
    final target = BoardDensity.of(context).minTarget;
    return Semantics(
      label: busy ? label : null,
      child: HitTarget(minSize: Size.square(target), child: button),
    );
  }
}
