library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/touch_commands.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/command_menu.dart';
import '../menu/context_menu.dart' show linkIds;
import '../menu/menu_pages.dart';
import '../menu/menu_parts.dart';
import '../menu/menu_row.dart';
import '../widgets/popover.dart';
import 'chrome_scope.dart';
import 'insert_menu.dart';

const String selectSameKindCommand = 'edit.selectSameKind';

const String addLinkCommand = 'edit.addLink';

List<String?> touchNodeMenuIds({required bool hasClipboard}) => [
  'edit.cut',
  'edit.copy',
  if (hasClipboard) 'edit.paste',
  'edit.duplicate',
  'edit.delete',
  null,
  'arrange.lock',
  'arrange.bringToFront',
  'arrange.sendToBack',
  null,
  selectSameKindCommand,
  'edit.editText',
  addLinkCommand,
];

const List<String?> touchCanvasMenuTailIds = ['edit.selectAll', 'tool.lasso'];

class TouchContextMenu extends StatefulWidget {
  const TouchContextMenu({
    super.key,
    required this.controller,
    required this.request,
    required this.hasClipboard,
    this.onDone,
    this.width = 248,
  });

  final EditorController controller;

  final ContextMenuRequest request;

  final bool hasClipboard;

  final VoidCallback? onDone;

  final double width;

  @override
  State<TouchContextMenu> createState() => _TouchContextMenuState();
}

class _TouchContextMenuState extends State<TouchContextMenu> {
  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = widget.controller;
    final r = widget.request;
    Widget menu(
      List<String?> ids, {
      Map<String, Object?> arguments = const {},
    }) => CommandMenu(
      controller: c,
      ids: ids,
      arguments: arguments,
      showShortcuts: false,
      width: widget.width,
      onDone: widget.onDone,
    );
    if (r.target != null) {
      return menu([
        ...linkIds(c, r),
        ...touchNodeMenuIds(hasClipboard: widget.hasClipboard),
      ]);
    }
    final paste = widget.hasClipboard && c.commands[pasteHereCommand] != null;
    return SizedBox(
      width: widget.width,
      child: BoardMenuPages(
        builder: (pageContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: menuRowsWithSeparators([
            if (paste)
              menu(
                const [pasteHereCommand],
                arguments: {pasteHereCommand: r.pagePosition},
              ),
            MenuRow(
              key: const ValueKey('touchmenu:insert'),
              label: l.insertLabel,
              icon: LucideIcons.plus,
              trailing: const MenuChevron(),
              onTap: () => BoardMenuPages.of(pageContext).open(
                l.insertLabel,
                (_) => InsertMenu(
                  controller: c,
                  at: r.pagePosition,
                  onDone: widget.onDone,
                ),
              ),
            ),
            null,
            menu(touchCanvasMenuTailIds),
          ]),
        ),
      ),
    );
  }
}

Future<void> showTouchContextMenu({
  required BuildContext context,
  required EditorController controller,
  required ContextMenuRequest request,
  required Offset globalPosition,
  required bool hasClipboard,
}) {
  ensureTouchCommands(controller);
  final anchor = Rect.fromCircle(center: globalPosition, radius: 24);
  return showAdaptiveSurface<void>(
    context: context,
    anchor: anchor,
    preferAbove: true,
    menu: true,
    builder: (menuContext, inSheet) => SingleChildScrollView(
      key: const ValueKey('touchmenu:scroll'),
      child: TouchContextMenu(
        controller: controller,
        request: request,
        hasClipboard: hasClipboard,
        width: inSheet ? double.infinity : 248,
        onDone: () => closeRouteOf(menuContext),
      ),
    ),
  );
}
