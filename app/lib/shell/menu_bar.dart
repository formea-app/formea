library;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';

import 'app_menu.dart';
import 'menus.dart';
import 'shell_controller.dart';

class ShellMenuBar extends StatelessWidget {
  const ShellMenuBar({super.key, required this.shell});

  final ShellController shell;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final menus = shellMenus(context, shell, platform: platform);
    return Row(
      key: const ValueKey('shell:menubar'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final m in menus)
          _MenuTitle(
            label: m.label,
            entries: () =>
                appMenuEntries(context, shell, m.children, platform: platform),
          ),
      ],
    );
  }
}

class _MenuTitle extends StatelessWidget {
  const _MenuTitle({required this.label, required this.entries});

  final String label;
  final List<AppMenuEntry> Function() entries;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    return BoardPressable(
      effect: PressEffect.fill,
      hover: true,
      shape: BoardShape.of(BoardRadii.of(context).field),
      semanticLabel: label,
      onPressed: () => showAppMenu(
        context,
        anchor: anchorRectOf(context),
        entries: entries(),
        startAligned: true,
      ),
      child: Container(
        height: metrics.bar,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s + 2),
        child: Text(
          label,
          maxLines: 1,
          style: type.control.copyWith(color: t.text),
        ),
      ),
    );
  }
}
