library;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

sealed class AppMenuEntry {
  const AppMenuEntry();
}

final class AppMenuAction extends AppMenuEntry {
  const AppMenuAction({
    required this.label,
    required this.onSelected,
    this.detail,
    this.key,
    this.icon,
    this.danger = false,
    this.checked,
    this.shortcut,
    this.locked = false,
  });

  final Key? key;

  final String label;

  final String? detail;

  final IconData? icon;

  final VoidCallback? onSelected;

  final bool danger;

  final bool? checked;

  final String? shortcut;

  final bool locked;
}

final class AppSubmenu extends AppMenuEntry {
  const AppSubmenu({
    required this.label,
    required this.entries,
    this.key,
    this.icon,
  });

  final Key? key;

  final String label;

  final IconData? icon;

  final List<AppMenuEntry> entries;
}

final class AppMenuGap extends AppMenuEntry {
  const AppMenuGap();
}

double appMenuWidth(BuildContext context) =>
    BoardDensity.of(context).isTouch ? 270 : 240;

Future<void> showAppMenu(
  BuildContext context, {
  required Rect anchor,
  required List<AppMenuEntry> entries,
  bool startAligned = false,
  bool preferAbove = false,
}) => showBoardPopover<void>(
  context: context,
  anchor: anchor,
  startAligned: startAligned,
  preferAbove: preferAbove,
  builder: (popover) =>
      AppMenu(entries: entries, onDone: () => closeRouteOf(popover)),
);

class AppMenu extends StatelessWidget {
  const AppMenu({super.key, required this.entries, required this.onDone});

  final List<AppMenuEntry> entries;

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => BoardMenuPanel(
    child: Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
      },
      child: FocusTraversalGroup(
        child: SizedBox(
          width: appMenuWidth(context),
          child: SingleChildScrollView(
            child: BoardMenuPages(
              builder: (context) =>
                  _AppMenuPage(entries: entries, onDone: onDone),
            ),
          ),
        ),
      ),
    ),
  );
}

class _AppMenuPage extends StatelessWidget {
  const _AppMenuPage({required this.entries, required this.onDone});

  final List<AppMenuEntry> entries;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget?>[];
    var focus = true;
    for (final e in entries) {
      switch (e) {
        case AppMenuGap():
          rows.add(null);
        case AppMenuAction():
          final run = e.onSelected;
          rows.add(
            MenuRow(
              key: e.key,
              label: e.label,
              detail: e.detail,
              icon: e.icon,
              danger: e.danger,
              checked: e.checked,
              shortcut: e.shortcut,
              trailing: e.locked ? const BoardLockBadge() : null,
              autofocus: focus && run != null,
              onTap: run == null
                  ? null
                  : () {
                      onDone();
                      run();
                    },
            ),
          );
          if (run != null) focus = false;
        case AppSubmenu():
          rows.add(
            Builder(
              builder: (row) => MenuRow(
                key: e.key,
                label: e.label,
                icon: e.icon,
                autofocus: focus,
                trailing: const MenuChevron(),
                onTap: () => BoardMenuPages.of(row).open(
                  e.label,
                  (_) => _AppMenuPage(entries: e.entries, onDone: onDone),
                ),
              ),
            ),
          );
          focus = false;
      }
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: menuRowsWithSeparators(rows),
    );
  }
}

class AppMenuButton extends StatelessWidget {
  const AppMenuButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.entries,
    this.foreground,
  });

  final String tooltip;

  final IconData icon;

  final List<AppMenuEntry> Function(BuildContext context) entries;

  final Color? foreground;

  @override
  Widget build(BuildContext context) => ChromeButton(
    tooltip: tooltip,
    icon: icon,
    foreground: foreground,
    onPressed: () => showAppMenu(
      context,
      anchor: anchorRectOf(context),
      entries: entries(context),
    ),
  );
}
