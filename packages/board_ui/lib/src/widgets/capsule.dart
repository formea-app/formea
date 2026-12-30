library;

import 'package:flutter/widgets.dart';

import '../theme/board_theme.dart';
import '../theme/density.dart';
import 'hit_target.dart';
import 'pressable.dart';

class FilterCapsule extends StatelessWidget {
  const FilterCapsule({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.color,
    this.icon,
  });

  final String label;

  final bool selected;

  final VoidCallback? onPressed;

  final Color? color;

  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    final tint = color ?? t.accent;
    final fg = onPressed == null ? t.textFaint : (selected ? tint : t.text);
    final style = type.control.copyWith(color: fg);
    final shape = BoardShape.of(BoardRadii.capsule);
    final glyph = icon;
    final text = Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: 0,
          child: Text(
            label,
            maxLines: 1,
            style: style.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
    final face = Container(
      height: metrics.capsule,
      padding: EdgeInsets.symmetric(horizontal: type.isTouch ? 14 : 10),
      decoration: ShapeDecoration(
        color: selected ? tint.withValues(alpha: 0.18) : t.fill,
        shape: shape,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            Icon(glyph, size: style.fontSize! * 1.1, color: fg),
            const SizedBox(width: 6),
          ],
          Flexible(child: text),
        ],
      ),
    );
    final target = BoardDensity.of(context).minTarget;
    return HitTarget(
      minSize: Size(metrics.capsule, target),
      child: BoardPressable(
        onPressed: onPressed,
        effect: PressEffect.darken,
        shape: shape,
        selected: selected,
        isToggle: true,
        child: face,
      ),
    );
  }
}
