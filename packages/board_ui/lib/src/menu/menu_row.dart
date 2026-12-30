library;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/pressable.dart';

class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.label,
    required this.onTap,
    this.detail,
    this.icon,
    this.leading,
    this.trailing,
    this.danger = false,
    this.checked,
    this.shortcut,
    this.autofocus = false,
    this.semanticLabel,
  });

  final String label;

  final VoidCallback? onTap;

  final String? detail;

  final IconData? icon;

  final Widget? leading;

  final Widget? trailing;

  final bool danger;

  final bool? checked;

  final String? shortcut;

  final bool autofocus;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final touch = type.isTouch;
    final enabled = onTap != null;
    final fg = !enabled ? t.textFaint : (danger ? t.danger : t.text);
    final glyphSize = touch ? 20.0 : 16.0;
    final glyph = icon;
    final check = checked == true
        ? Icon(LucideIcons.check, size: glyphSize, color: t.accent)
        : null;
    final own = leading;
    final lead = own != null
        ? Center(child: own)
        : check ??
              (glyph == null ? null : Icon(glyph, size: glyphSize, color: fg));
    final keys = shortcut;
    final says = detail;
    final end = trailing;
    final height = BoardDensity.of(context).minTarget;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: type.body.copyWith(color: fg),
    );
    final row = Container(
      height: says == null ? height : null,
      constraints: BoxConstraints(minHeight: height),
      padding: EdgeInsets.symmetric(
        horizontal: touch ? 16 : 10,
        vertical: says == null ? 0 : BoardSpace.s,
      ),
      child: Row(
        children: [
          SizedBox(width: glyphSize + 4, child: lead),
          SizedBox(width: touch ? 12 : 8),
          Expanded(
            child: says == null
                ? text
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      text,
                      const SizedBox(height: 2),
                      Text(
                        says,
                        style: type.footnote.copyWith(color: t.textMuted),
                      ),
                    ],
                  ),
          ),
          if (keys != null)
            Padding(
              padding: const EdgeInsets.only(left: BoardSpace.s),
              child: Text(keys, style: type.body.copyWith(color: t.textMuted)),
            ),
          if (own != null && check != null) ...[
            const SizedBox(width: BoardSpace.s),
            check,
          ],
          if (end != null) ...[const SizedBox(width: BoardSpace.s), end],
        ],
      ),
    );
    return Semantics(
      checked: checked,
      child: BoardPressable(
        onPressed: onTap,
        effect: PressEffect.fill,
        hover: true,
        shape: BoardShape.of(0),
        autofocus: autofocus,
        semanticLabel:
            semanticLabel ?? (says == null ? label : '$label. $says'),
        child: row,
      ),
    );
  }
}

class MenuChevron extends StatelessWidget {
  const MenuChevron({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    LucideIcons.chevronRight,
    size: BoardType.of(context).isTouch ? 18 : 14,
    color: BoardTheme.of(context).textMuted,
  );
}
