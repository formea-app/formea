library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_ui.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/menu_parts.dart';
import '../menu/menu_row.dart';
import '../theme/density.dart';
import '../widgets/popover.dart';
import 'chrome_scope.dart';

class InsertMenu extends StatelessWidget {
  const InsertMenu({super.key, required this.controller, this.at, this.onDone});

  final EditorController controller;

  final Vec2? at;

  final VoidCallback? onDone;

  static void insertText(EditorController c, Vec2? at) {
    if (at == null) {
      c.run('tool.text');
    } else {
      c.createTextAt(at);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final scope = BoardChromeScope.maybeOf(context);
    final touch = BoardDensity.of(context).isTouch;
    void then(VoidCallback action) {
      onDone?.call();
      action();
    }

    final picture = scope?.onInsertPicture;
    final libraries = scope?.onOpenLibraries;
    final chooseShape = scope?.onChooseShape;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: menuRowsWithSeparators([
        MenuRow(
          key: const ValueKey('insert:sticky'),
          label: CommandUi.label(l, 'insert.sticky'),
          icon: CommandUi.icon('insert.sticky'),
          onTap: () => then(() => c.run('insert.sticky', at)),
        ),
        MenuRow(
          key: const ValueKey('insert:text'),
          label: CommandUi.label(l, 'insert.text'),
          icon: CommandUi.icon('insert.text'),
          onTap: () => then(() => insertText(c, at)),
        ),
        if (chooseShape != null)
          MenuRow(
            key: const ValueKey('insert:shape'),
            label: l.insertShapeLabel,
            icon: CommandUi.icon('insert.shape'),
            onTap: () => then(() => chooseShape(at)),
          ),
        if (picture != null) ...[
          null,
          if (touch)
            MenuRow(
              key: const ValueKey('insert:photos'),
              label: l.insertPhotosLabel,
              icon: LucideIcons.images,
              onTap: () => then(() => picture(PictureSource.photos, at)),
            ),
          MenuRow(
            key: const ValueKey('insert:files'),
            label: l.insertPictureFileLabel,
            icon: CommandUi.icon('insert.image'),
            onTap: () => then(() => picture(PictureSource.files, at)),
          ),
          if (touch)
            MenuRow(
              key: const ValueKey('insert:camera'),
              label: l.insertCameraLabel,
              icon: LucideIcons.camera,
              onTap: () => then(() => picture(PictureSource.camera, at)),
            ),
        ],
        if (libraries != null) ...[
          null,
          MenuRow(
            key: const ValueKey('insert:libraries'),
            label: l.librariesToggle,
            icon: LucideIcons.library,
            onTap: () => then(libraries),
          ),
        ],
      ]),
    );
  }
}

Future<void> showInsertMenu(
  BuildContext context,
  EditorController controller, {
  required Rect anchor,
  Vec2? at,
}) => showAdaptiveSurface<void>(
  context: context,
  anchor: anchor,
  menu: true,
  title: BoardL10n.of(context).insertLabel,
  builder: (menuContext, inSheet) => SizedBox(
    width: inSheet ? double.infinity : 248,
    child: InsertMenu(
      controller: controller,
      at: at,
      onDone: () => closeRouteOf(menuContext),
    ),
  ),
);
