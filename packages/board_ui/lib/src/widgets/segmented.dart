library;

import 'package:flutter/material.dart';

import '../theme/board_theme.dart';
import '../theme/density.dart';
import 'hit_target.dart';
import 'pressable.dart';

@immutable
final class Segment<T> {
  const Segment(this.value, this.label, {this.icon});

  final T value;

  final String label;

  final IconData? icon;
}

class BoardSegmented<T> extends StatelessWidget {
  const BoardSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.compact = false,
    this.semanticLabel,
  });

  final List<Segment<T>> segments;

  final T? selected;

  final ValueChanged<T> onChanged;

  final bool compact;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    final radius = BoardRadii.of(context).field;
    const inset = 2.0;
    final n = segments.length;
    final index = segments.indexWhere((s) => s.value == selected);
    Widget seg(Segment<T> s) {
      final on = s.value == selected;
      final icon = s.icon;
      final face = icon != null
          ? Icon(
              icon,
              size: metrics.glyph * 0.85,
              color: on ? t.text : t.textMuted,
            )
          : Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? BoardSpace.s : BoardSpace.xs,
              ),
              child: Text(
                s.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: type.segment.copyWith(
                  color: t.text,
                  fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            );
      return BoardPressable(
        key: ValueKey('segment:${s.value}'),
        onPressed: () => onChanged(s.value),
        tooltip: icon != null ? s.label : null,
        semanticLabel: s.label,
        selected: on,
        isToggle: true,
        shape: BoardShape.of(radius - inset),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: metrics.bar),
          child: Center(child: face),
        ),
      );
    }

    final thumb = index < 0
        ? const SizedBox.shrink()
        : AnimatedAlign(
            duration: BoardMotion.settle,
            curve: BoardMotion.settleCurve,
            alignment: Alignment(n == 1 ? 0 : -1 + 2 * index / (n - 1), 0),
            child: FractionallySizedBox(
              widthFactor: 1 / n,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoardShape.decoration(
                  radius: radius - inset,
                  color: t.raised,
                  side: BoardShape.hairlineSide(
                    context,
                    t.border.withValues(alpha: t.border.a * 0.4),
                  ),
                  shadows: t.thumbShadow,
                ),
              ),
            ),
          );
    Widget row = Row(
      children: [for (final s in segments) Expanded(child: seg(s))],
    );
    if (compact) row = IntrinsicWidth(child: row);
    final track = Container(
      height: metrics.segmented,
      padding: const EdgeInsets.all(inset),
      decoration: BoardShape.decoration(radius: radius, color: t.fill),
      child: Stack(
        children: [
          Positioned.fill(child: thumb),
          row,
        ],
      ),
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      child: FocusTraversalGroup(
        child: HitTarget(
          minSize: Size(0, BoardDensity.of(context).minTarget),
          child: track,
        ),
      ),
    );
  }
}
