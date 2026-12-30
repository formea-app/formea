library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../widgets/popover.dart';
import 'command_menu.dart';
import 'menu_parts.dart';

List<String?> contextMenuIds(ContextMenuRequest request) =>
    request.target != null
    ? const [
        'edit.cut',
        'edit.copy',
        'edit.paste',
        'edit.duplicate',
        null,
        'edit.editText',
        'format.copyStyle',
        'format.pasteStyle',
        null,
        'arrange.bringToFront',
        'arrange.bringForward',
        'arrange.sendBackward',
        'arrange.sendToBack',
        null,
        'arrange.group',
        'arrange.ungroup',
        'arrange.lock',
        null,
        'edit.delete',
      ]
    : const [
        'edit.paste',
        'edit.selectAll',
        null,
        'view.zoomToFit',
        'view.actualSize',
        null,
        'view.toggleGrid',
        'view.toggleSnap',
        'view.toggleConnectorMode',
        null,
        'arrange.unlockAll',
      ];

List<String?> linkIds(EditorController c, ContextMenuRequest request) => [
  if (request.target != null)
    for (final id in const ['edit.openLink', 'page.goToLinked'])
      if (c.canRun(id)) ...[id, null],
];

class BoardContextMenu extends StatelessWidget {
  const BoardContextMenu({
    super.key,
    required this.controller,
    required this.request,
    this.onDone,
  });

  final EditorController controller;

  final ContextMenuRequest request;

  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => BoardMenuPanel(
    child: CommandMenu(
      controller: controller,
      ids: [...linkIds(controller, request), ...contextMenuIds(request)],
      onDone: onDone,
    ),
  );
}

Future<void> showBoardContextMenu({
  required BuildContext context,
  required EditorController controller,
  required ContextMenuRequest request,
  required Offset globalPosition,
}) => showBoardPopover<void>(
  context: context,
  anchor: Rect.fromLTWH(globalPosition.dx, globalPosition.dy, 0, 0),
  startAligned: true,
  builder: (popoverContext) => BoardContextMenu(
    controller: controller,
    request: request,
    onDone: () => closeRouteOf(popoverContext),
  ),
);
