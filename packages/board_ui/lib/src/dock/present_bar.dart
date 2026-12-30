library;

import 'dart:math' as math;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../pickers/swatch.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/chrome_button.dart';
import '../widgets/glass.dart';
import '../widgets/surfaces.dart';
import 'pen_popovers.dart';
import 'pen_row.dart';
import 'present_controls.dart';
import 'tool_dock.dart';

class PresentBar extends StatelessWidget {
  const PresentBar({
    super.key,
    required this.controller,
    required this.onLeave,
    this.trailing,
  });

  final EditorController controller;

  final VoidCallback onLeave;

  final Widget? trailing;

  static double heightOf(BuildContext context) =>
      BoardDensity.of(context).minTarget + 2 * dockPadding;

  @override
  Widget build(BuildContext context) => PenPaletteOnRequest(
    controller: controller,
    child: GlassPanel(
      radius: BoardRadii.of(context).palette,
      padding: const EdgeInsets.all(dockPadding),
      child: LayoutBuilder(
        builder: (context, box) => EditorBuilder(
          controller: controller,
          flags:
              EditorChange.tool |
              EditorChange.settings |
              EditorChange.document |
              EditorChange.page,
          builder: (context, c, _) => _row(context, c, box.maxWidth),
        ),
      ),
    ),
  );

  Widget _row(BuildContext context, EditorController c, double width) {
    final l = BoardL10n.of(context);
    final target = BoardDensity.of(context).minTarget;
    final pages = c.document.pages.length > 1;
    final app = trailing;
    final fixed = app == null ? 5 : 6;
    final fit = PresentFit.of(width, fixed: fixed, pages: pages);
    final count = fit.count(fixed, pages: pages) - 1;
    final clearBottom =
        heightOf(context) + MediaQuery.paddingOf(context).bottom;
    final leave = _leaveWidth(context, l.presentLeaveLabel);
    final named = (width - leave - 2 * BarDivider.extent) / count;
    final isNamed = named >= dockMinSlot;
    final slot = math.min(target, isNamed ? named : width / (count + 1));
    ChromeButton tool(String id, String label, IconData icon) => ChromeButton(
      key: ValueKey('present:$id'),
      tooltip: label,
      icon: icon,
      slotWidth: slot,
      isToggle: true,
      selected: c.toolId == id,
      onPressed: () => c.setTool(c.toolId == id ? 'hand' : id),
    );
    return Semantics(
      container: true,
      label: l.toolsLabel,
      explicitChildNodes: true,
      child: FocusTraversalGroup(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Builder(
              builder: (b) {
                final points =
                    !fit.hasPointer && c.toolId == PointerTool.toolId;
                final armed = c.toolId == 'pen' || points;
                final icon = Icon(
                  points ? presentPointerIcon : brushIcon(armedInk(c).brush),
                );
                return ChromeButton(
                  key: const ValueKey('present:pen'),
                  tooltip: l.cmd_tool_pen,
                  slotWidth: slot,
                  isToggle: true,
                  selected: armed,
                  onPressed: () => armed
                      ? showPresentPens(
                          b,
                          c,
                          extras: (card) => presentPenExtras(card, c, fit),
                        )
                      : c.setTool('pen'),
                  child: armed ? OpensChoices(child: icon) : icon,
                );
              },
            ),
            tool('eraser', l.cmd_tool_eraser, LucideIcons.eraser),
            if (fit.hasPointer) presentPointer(l, c, slot: slot),
            Builder(
              builder: (b) => ChromeButton(
                key: const ValueKey('present:colors'),
                tooltip: l.allInkColorsLabel,
                slotWidth: slot,
                onPressed: () => showInkColors(b, c),
                child: OpensChoices(
                  child: SwatchDot(value: SwatchColor(armedInk(c).color)),
                ),
              ),
            ),
            ChromeButton(
              key: const ValueKey('present:undo'),
              tooltip: l.cmd_edit_undo,
              icon: LucideIcons.undo2,
              slotWidth: slot,
              onPressed: c.canUndo ? () => c.run('edit.undo') : null,
            ),
            if (fit.hasRedo) presentRedo(l, c, slot: slot),
            if (fit.hasShowAll)
              presentShowAll(l, c, slot: slot, clearBottom: clearBottom),
            if (pages)
              ...presentPageButtons(
                l,
                c,
                fit: fit,
                slot: slot,
                clearBottom: clearBottom,
              ),
            if (isNamed) const BarDivider(),
            if (app != null)
              SizedBox(
                width: slot,
                child: Center(child: app),
              ),
            if (isNamed) const BarDivider(),
            ChromeButton(
              key: const ValueKey('present:leave'),
              tooltip: l.presentLeaveTooltip,
              fitContent: isNamed,
              slotWidth: slot,
              foreground: BoardTheme.of(context).accent,
              onPressed: onLeave,
              child: isNamed
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: BoardSpace.s,
                      ),
                      child: Text(
                        l.presentLeaveLabel,
                        maxLines: 1,
                        style: _leaveStyle(
                          context,
                        ).copyWith(color: BoardTheme.of(context).accent),
                      ),
                    )
                  : const Icon(LucideIcons.x),
            ),
          ],
        ),
      ),
    );
  }

  static TextStyle _leaveStyle(BuildContext context) =>
      BoardType.of(context).body.copyWith(fontWeight: FontWeight.w600);

  static double _leaveWidth(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(context).style.merge(_leaveStyle(context)),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return math.max(
      BoardDensity.of(context).minTarget,
      width.ceilToDouble() + 2 * BoardSpace.s,
    );
  }
}
