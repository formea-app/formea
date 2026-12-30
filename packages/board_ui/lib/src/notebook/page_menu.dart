library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_ui.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/menu_parts.dart';
import '../menu/menu_row.dart';
import '../theme/board_theme.dart';
import '../widgets/popover.dart';

void goToPage(EditorController c, NodeId id) {
  if (c.pageId != id && c.canRun('page.goTo')) c.run('page.goTo', id.value);
}

void movePage(EditorController c, NodeId id, int to) {
  goToPage(c, id);
  if (c.pageId == id && c.canRun('page.move')) c.run('page.move', to);
}

void runOnPage(EditorController c, NodeId id, String command) {
  goToPage(c, id);
  if (c.pageId == id && c.canRun(command)) c.run(command);
}

class PageMenu extends StatelessWidget {
  const PageMenu({
    super.key,
    required this.controller,
    required this.pageId,
    required this.onTitle,
    required this.onChangePaper,
    this.onDone,
  });

  final EditorController controller;

  final NodeId pageId;

  final VoidCallback onTitle;

  final VoidCallback onChangePaper;

  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final pages = c.document.pages;
    final i = pages.indexWhere((p) => p.id == pageId);
    final n = pages.length;
    VoidCallback then(VoidCallback action) => () {
      onDone?.call();
      action();
    };
    MenuRow command(
      String key,
      String id, {
      bool danger = false,
      bool enabled = true,
    }) => MenuRow(
      key: ValueKey('pageMenu:$key'),
      label: CommandUi.label(l, id),
      icon: CommandUi.icon(id),
      danger: danger,
      onTap: enabled ? then(() => runOnPage(c, pageId, id)) : null,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: menuRowsWithSeparators([
        MenuRow(
          key: const ValueKey('pageMenu:title'),
          label: CommandUi.label(l, 'page.setTitle'),
          icon: CommandUi.icon('page.setTitle'),
          onTap: then(onTitle),
        ),
        command('duplicate', 'page.duplicate'),
        MenuRow(
          key: const ValueKey('pageMenu:paper'),
          label: CommandUi.label(l, 'page.setPaper'),
          icon: CommandUi.icon('page.setPaper'),
          onTap: then(() {
            goToPage(c, pageId);
            if (c.pageId == pageId) onChangePaper();
          }),
        ),
        null,
        MenuRow(
          key: const ValueKey('pageMenu:earlier'),
          label: l.notebookMoveEarlier,
          icon: LucideIcons.arrowUp,
          onTap: i > 0 ? then(() => movePage(c, pageId, i - 1)) : null,
        ),
        MenuRow(
          key: const ValueKey('pageMenu:later'),
          label: l.notebookMoveLater,
          icon: LucideIcons.arrowDown,
          onTap: i >= 0 && i < n - 1
              ? then(() => movePage(c, pageId, i + 1))
              : null,
        ),
        null,
        command('delete', 'page.delete', danger: true, enabled: n > 1),
      ]),
    );
  }
}

Future<void> showPageMenu(
  BuildContext buttonContext,
  EditorController controller,
  NodeId pageId, {
  required VoidCallback onTitle,
  required VoidCallback onChangePaper,
}) => showBoardPopover<void>(
  context: buttonContext,
  anchor: anchorRectOf(buttonContext),
  builder: (menuContext) => SizedBox(
    width: BoardType.of(menuContext).isTouch ? 250 : 220,
    child: BoardMenuPanel(
      child: PageMenu(
        controller: controller,
        pageId: pageId,
        onTitle: onTitle,
        onChangePaper: onChangePaper,
        onDone: () => closeRouteOf(menuContext),
      ),
    ),
  ),
);
