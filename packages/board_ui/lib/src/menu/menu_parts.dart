library;

import 'package:flutter/material.dart';

import '../theme/board_theme.dart';
import '../widgets/glass.dart';

class BoardMenuPanel extends StatelessWidget {
  const BoardMenuPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GlassPanel(blur: true, child: child);
}

class MenuHairline extends StatelessWidget {
  const MenuHairline({super.key});

  @override
  Widget build(BuildContext context) => Container(
    height: BoardShape.hairline(context),
    color: BoardTheme.of(context).border,
  );
}

class MenuGroupGap extends StatelessWidget {
  const MenuGroupGap({super.key});

  @override
  Widget build(BuildContext context) =>
      Container(height: BoardSpace.s, color: BoardTheme.of(context).fill);
}

List<Widget> menuRowsWithSeparators(List<Widget?> rows) {
  final out = <Widget>[];
  var gap = false;
  for (final row in rows) {
    if (row == null) {
      gap = out.isNotEmpty;
      continue;
    }
    if (out.isNotEmpty) {
      out.add(gap ? const MenuGroupGap() : const MenuHairline());
    }
    gap = false;
    out.add(row);
  }
  return out;
}
