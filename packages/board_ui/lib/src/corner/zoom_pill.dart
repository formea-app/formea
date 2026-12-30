library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_ui.dart';
import '../commands/touch_commands.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/command_menu.dart';
import '../menu/menu_parts.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/chrome_button.dart';
import '../widgets/glass.dart';
import '../widgets/popover.dart';

const List<String?> zoomMenuIds = [
  'view.zoomIn',
  'view.zoomOut',
  null,
  'view.zoomToFit',
  'view.zoomToSelection',
  'view.actualSize',
  null,
  'view.lockZoom',
];

const List<String?> touchZoomMenuIds = [
  zoomTo50Command,
  'view.actualSize',
  zoomTo200Command,
  null,
  'view.zoomToFit',
  'view.zoomToSelection',
  null,
  'view.lockZoom',
];

String formatZoom(BuildContext context, double zoom) =>
    NumberFormat.percentPattern(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(zoom);

void showZoomMenu(BuildContext buttonContext, EditorController controller) {
  final touch = BoardDensity.of(buttonContext).isTouch;
  if (touch) ensureTouchCommands(controller);
  showBoardPopover<void>(
    context: buttonContext,
    anchor: anchorRectOf(buttonContext),
    preferAbove: true,
    builder: (popoverContext) => BoardMenuPanel(
      child: CommandMenu(
        controller: controller,
        ids: touch ? touchZoomMenuIds : zoomMenuIds,
        showShortcuts: !touch,
        onDone: () => closeRouteOf(popoverContext),
      ),
    ),
  );
}

class ZoomPill extends StatelessWidget {
  const ZoomPill({super.key, required this.controller, this.compact = false});

  final EditorController controller;

  final bool compact;

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: controller,
    flags: EditorChange.camera | EditorChange.selection | EditorChange.settings,
    builder: (context, c, _) {
      final l = BoardL10n.of(context);
      Widget step(String id) => ChromeButton(
        tooltip: CommandUi.tooltip(c, id, l),
        icon: CommandUi.icon(id),
        round: true,
        onPressed: c.canRun(id) ? () => c.run(id) : null,
      );
      return FocusTraversalGroup(
        child: GlassCapsule(
          children: [
            if (!compact) step('view.zoomOut'),
            Builder(
              builder: (b) => ChromeButton(
                tooltip: l.zoomMenuLabel,
                fitContent: true,
                onPressed: () => showZoomMenu(b, c),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? BoardSpace.s : BoardSpace.xs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (c.settings.zoomLocked)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: BoardSpace.xs,
                          ),
                          child: Icon(
                            LucideIcons.lock,
                            key: const ValueKey('zoom:locked'),
                            size: 13,
                            color: BoardTheme.of(context).text,
                          ),
                        ),
                      Text(
                        formatZoom(context, c.camera.zoom),
                        maxLines: 1,
                        style: BoardType.of(context).subhead.copyWith(
                          fontWeight: FontWeight.w600,
                          color: BoardTheme.of(context).text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (!compact) step('view.zoomIn'),
          ],
        ),
      );
    },
  );
}
