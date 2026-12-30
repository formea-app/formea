library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_ui.dart';
import '../corner/view_toggles.dart' show viewToggleIds;
import '../l10n/generated/board_l10n.dart';
import '../menu/command_menu.dart';
import '../menu/menu_parts.dart';
import '../menu/menu_row.dart';
import '../notebook/add_page_sheet.dart';
import '../notebook/clear_page.dart';
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/popover.dart';
import 'top_bar.dart' show ProfileSwitch, touchPageMenuIds;

void showTopBarMenu(
  BuildContext buttonContext, {
  required EditorController controller,
  required bool compact,
  required bool touch,
  required bool profile,
  bool redo = false,
  void Function(BuildContext anchorContext)? onInsert,
  required VoidCallback onToggleLibrary,
  required VoidCallback onToggleInspector,
  VoidCallback? onPageSettings,
  void Function(BuildContext anchorContext)? onAddPage,
  void Function(BuildContext anchorContext)? onPages,
}) {
  final l = BoardL10n.of(buttonContext);
  final maxHeight = MediaQuery.sizeOf(buttonContext).height - 96;
  showBoardPopover<void>(
    context: buttonContext,
    anchor: anchorRectOf(buttonContext),
    builder: (popoverContext) {
      void close() => closeRouteOf(popoverContext);
      Widget row(String label, IconData icon, VoidCallback onTap, Key key) =>
          MenuRow(
            key: key,
            label: label,
            icon: icon,
            onTap: () {
              close();
              onTap();
            },
          );
      final pageSettings = onPageSettings;
      final insert = onInsert, addPage = onAddPage, pages = onPages;
      final onSheet = compact && controller.strip != null;
      final pageIds = [
        for (final id in touchPageMenuIds)
          if (!(onSheet && addPage != null && id == 'page.add')) id,
      ];
      final viewIds = <String?>[
        if (compact) ...viewToggleIds,
        if (compact && !touch) ...[
          null,
          'view.zoomToFit',
          'view.zoomToSelection',
          'view.actualSize',
        ],
      ];
      Widget commands(List<String?> ids) => CommandMenu(
        controller: controller,
        ids: ids,
        showShortcuts: !touch,
        onDone: close,
      );
      return BoardMenuPanel(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight.clamp(160, 900)),
          child: SingleChildScrollView(
            child: SizedBox(
              width: touch ? 270 : 248,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: menuRowsWithSeparators([
                  if (insert != null)
                    row(
                      l.insertLabel,
                      LucideIcons.plus,
                      () => insert(buttonContext),
                      const ValueKey('menu:insert'),
                    ),
                  if (redo) ...[
                    commands(const ['edit.redo']),
                    null,
                  ],
                  if (onSheet && pages != null)
                    row(
                      l.notebookPagesTitle,
                      LucideIcons.files,
                      () => pages(buttonContext),
                      const ValueKey('menu:pages'),
                    ),
                  if (onSheet && addPage != null)
                    row(
                      CommandUi.label(l, 'page.add'),
                      CommandUi.icon('page.add')!,
                      () => addPage(buttonContext),
                      const ValueKey('menu:addPage'),
                    ),
                  null,
                  if (profile) ...[
                    _titled(
                      l.profileLabel,
                      ProfileSwitch(
                        controller: controller,
                        asList: true,
                        sheetContext: buttonContext,
                      ),
                    ),
                    null,
                  ],
                  if (compact) ...[
                    row(
                      l.librariesToggle,
                      LucideIcons.panelLeft,
                      onToggleLibrary,
                      const ValueKey('menu:library'),
                    ),
                    row(
                      l.inspectorToggle,
                      LucideIcons.panelRight,
                      onToggleInspector,
                      const ValueKey('menu:inspector'),
                    ),
                    null,
                  ],
                  if (controller.profile.id == BoardProfile.notebook)
                    row(
                      CommandUi.label(l, 'page.setPaper'),
                      CommandUi.icon('page.setPaper')!,
                      () => unawaited(
                        showAddPageSheet(
                          buttonContext,
                          controller,
                          mode: AddPageMode.changePaper,
                          anchor: anchorRectOf(buttonContext),
                        ),
                      ),
                      const ValueKey('menu:paper'),
                    ),
                  if (controller.canRun('page.clear'))
                    row(
                      CommandUi.label(l, 'page.clear'),
                      CommandUi.icon('page.clear')!,
                      () => unawaited(
                        clearPageWithConfirm(buttonContext, controller),
                      ),
                      const ValueKey('menu:clearPage'),
                    ),
                  if (pageSettings != null)
                    row(
                      l.pageSettingsTitle,
                      LucideIcons.fileCog,
                      pageSettings,
                      const ValueKey('menu:pageSettings'),
                    ),
                  null,
                  _titled(l.pagesAndLayersLabel, commands(pageIds)),
                  if (viewIds.isNotEmpty) ...[null, commands(viewIds)],
                ]),
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget _titled(String title, Widget rows) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [MenuSectionTitle(title), rows],
);

class MenuSectionTitle extends StatelessWidget {
  const MenuSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      BoardSpace.l,
      BoardSpace.s,
      BoardSpace.l,
      BoardSpace.xs,
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: BoardType.of(
        context,
      ).footnote.copyWith(color: BoardTheme.of(context).textMuted),
    ),
  );
}

class PaperBarButton extends StatelessWidget {
  const PaperBarButton({
    super.key,
    required this.controller,
    this.labelled = true,
  });

  final EditorController controller;

  final bool labelled;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    return ChromeButton(
      key: const ValueKey('topbar:paper'),
      tooltip: CommandUi.label(l, 'page.setPaper'),
      fitContent: labelled,
      round: true,
      icon: labelled ? null : CommandUi.icon('page.setPaper'),
      onPressed: () => unawaited(
        showAddPageSheet(
          context,
          controller,
          mode: AddPageMode.changePaper,
          anchor: anchorRectOf(context),
        ),
      ),
      child: !labelled
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CommandUi.icon('page.setPaper')),
                  const SizedBox(width: BoardSpace.xs),
                  Text(l.notebookPaperTab, maxLines: 1),
                ],
              ),
            ),
    );
  }
}

class SheetBarButtons extends StatelessWidget {
  const SheetBarButtons({super.key, this.onAddPage, this.onPages});

  final void Function(BuildContext anchorContext)? onAddPage;

  final void Function(BuildContext anchorContext)? onPages;

  @override
  Widget build(BuildContext context) {
    final addPage = onAddPage, pages = onPages;
    final l = BoardL10n.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (addPage != null)
          Builder(
            builder: (b) => ChromeButton(
              key: const ValueKey('topbar:addPage'),
              tooltip: CommandUi.label(l, 'page.add'),
              icon: CommandUi.icon('page.add'),
              round: true,
              onPressed: () => addPage(b),
            ),
          ),
        if (pages != null)
          Builder(
            builder: (b) => ChromeButton(
              key: const ValueKey('topbar:pages'),
              tooltip: l.notebookPagesTitle,
              icon: LucideIcons.files,
              round: true,
              onPressed: () => pages(b),
            ),
          ),
      ],
    );
  }
}
