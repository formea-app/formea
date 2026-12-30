library;

import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'subject_style.dart';

class SubjectCells extends StatelessWidget {
  const SubjectCells({
    super.key,
    required this.perRow,
    required this.height,
    required this.children,
  });

  final int perRow;

  final double height;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var start = 0; start < children.length; start += perRow)
        SizedBox(
          height: height,
          child: Row(
            children: [
              for (var i = start; i < start + perRow; i++)
                Expanded(
                  child: i < children.length
                      ? children[i]
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );
}

class SubjectColourCell extends StatelessWidget {
  const SubjectColourCell({
    super.key,
    required this.color,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final ColorValue color;

  final bool selected;

  final String label;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final c = subjectColor(color);
    return BoardPressable(
      key: ValueKey('subject:color:${color.toHex()}'),
      onPressed: onTap,
      selected: selected,
      semanticLabel: label,
      shape: BoardShape.of(BoardRadii.capsule),
      child: Center(
        child: Container(
          width: 34,
          height: 34,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: !selected
                  ? const Color(0x00000000)
                  : blendsWithChrome(c, t)
                  ? t.text
                  : c,
              width: 2,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: blendsWithChrome(c, t)
                  ? Border.all(color: swatchOutline(c, t))
                  : null,
            ),
            child: selected
                ? const Icon(
                    LucideIcons.check,
                    size: 14,
                    color: Color(0xFFFFFFFF),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class SubjectIconCell extends StatelessWidget {
  const SubjectIconCell({
    super.key,
    required this.icon,
    required this.color,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final String icon;

  final ColorValue color;

  final bool selected;

  final String label;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final raw = subjectColor(color);
    final c = blendsWithChrome(raw, t) ? t.text : raw;
    final radius = BoardRadii.of(context).field;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: DecoratedBox(
        decoration: BoardShape.decoration(
          radius: radius,
          color: selected ? c.withValues(alpha: 0.16) : const Color(0x00000000),
        ),
        child: BoardPressable(
          key: ValueKey('subject:icon:$icon'),
          onPressed: onTap,
          selected: selected,
          tooltip: label,
          semanticLabel: label,
          effect: PressEffect.fill,
          shape: BoardShape.of(radius),
          child: Center(
            child: Icon(
              subjectIconData(icon),
              size: 20,
              color: selected ? c : t.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
