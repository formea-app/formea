library;

import 'dart:math' as math;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../commands/command_ui.dart';
import '../commands/tool_args.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/chrome_button.dart';
import '../widgets/glass.dart';
import '../widgets/popover.dart';
import 'eraser_row.dart';
import 'pen_popovers.dart';
import 'pen_row.dart';
import 'shapes_popover.dart';
import 'sticky_row.dart';

const String stickyShapeId = 'note.sticky';

const double dockPadding = BoardSpace.xs;

double? dockSlotWidth(double available, int count, double target) {
  if (count == 0 || !available.isFinite || count * target <= available) {
    return null;
  }
  return math.min(target, math.max(dockMinSlot, available / count));
}

double dockTallestHeight(BuildContext context) =>
    2 * BoardDensity.of(context).minTarget + BoardSpace.xs + 2 * dockPadding;

bool dockHasSecondRow(EditorController c) =>
    c.toolId == 'pen' ||
    c.toolId == 'eraser' ||
    (c.toolId == 'shape' && c.toolArgs[ToolArgs.shape] == stickyShapeId);

class ToolDock extends StatelessWidget {
  const ToolDock({
    super.key,
    required this.controller,
    this.spanWidth = false,
    this.atTop = false,
  });

  final EditorController controller;

  final bool spanWidth;

  final bool atTop;

  @override
  Widget build(BuildContext context) =>
      PenPaletteOnRequest(controller: controller, child: _dock());

  Widget _dock() => EditorBuilder(
    controller: controller,
    flags: EditorChange.tool | EditorChange.settings,
    builder: (context, c, _) {
      final l = BoardL10n.of(context);
      final tools = c.profile.toolbar;
      Widget mainRow([double? slot]) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [for (final id in tools) _button(context, c, l, id, slot)],
      );
      final Widget? second = switch (c.toolId) {
        'pen' => PenRow(controller: c),
        'eraser' => EraserRow(controller: c),
        'shape' when c.toolArgs[ToolArgs.shape] == stickyShapeId => StickyRow(
          controller: c,
        ),
        _ => null,
      };
      Widget scroll(Widget row) =>
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: row);
      Widget secondRow(Widget row) =>
          row is PenRow || row is EraserRow ? row : scroll(row);
      final rows = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (second != null && !atTop) ...[
            secondRow(second),
            const SizedBox(height: BoardSpace.xs),
          ],
          if (spanWidth)
            LayoutBuilder(
              builder: (context, box) => scroll(
                mainRow(
                  dockSlotWidth(
                    box.maxWidth,
                    tools.length,
                    BoardDensity.of(context).minTarget,
                  ),
                ),
              ),
            )
          else
            scroll(mainRow()),
          if (second != null && atTop) ...[
            const SizedBox(height: BoardSpace.xs),
            secondRow(second),
          ],
        ],
      );
      final semantic = Semantics(
        container: true,
        label: l.toolsLabel,
        explicitChildNodes: true,
        child: FocusTraversalGroup(child: rows),
      );
      return GlassPanel(
        radius: BoardRadii.of(context).palette,
        padding: const EdgeInsets.all(dockPadding),
        child: spanWidth
            ? Center(widthFactor: 1, heightFactor: 1, child: semantic)
            : semantic,
      );
    },
  );

  Widget _button(
    BuildContext context,
    EditorController c,
    BoardL10n l,
    String id,
    double? slot,
  ) {
    switch (id) {
      case 'insert.shape':
        final armed =
            c.toolId == 'shape' &&
                c.toolArgs[ToolArgs.shape] != stickyShapeId ||
            c.toolId == 'connector' &&
                !c.profile.toolbar.contains('tool.connector');
        return Builder(
          builder: (buttonContext) => ChromeButton(
            key: ValueKey('dock:$id'),
            tooltip: CommandUi.label(l, id),
            icon: CommandUi.icon(id),
            slotWidth: slot,
            selected: armed,
            onPressed: () => showShapesPopover(
              buttonContext,
              c,
              anchorRectOf(buttonContext),
            ),
          ),
        );
      default:
        final command = c.commands[id];
        return ChromeButton(
          key: ValueKey('dock:$id'),
          tooltip: CommandUi.tooltip(c, id, l),
          icon: CommandUi.icon(id) ?? CommandUi.icon('tool.select'),
          slotWidth: slot,
          selected: command?.isChecked?.call(c) ?? false,
          isToggle: command?.isChecked != null,
          onPressed: command != null && c.canRun(id) ? () => c.run(id) : null,
        );
    }
  }
}
