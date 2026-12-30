library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_ui.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/command_menu.dart';
import '../pickers/color_picker.dart';
import '../pickers/marker_picker.dart';
import '../pickers/stroke_picker.dart';
import '../pickers/swatch.dart';
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/popover.dart';
import '../widgets/surfaces.dart';
import 'selection_style.dart';

const List<String?> contextualMoreIds = [
  'edit.duplicate',
  'arrange.lock',
  null,
  'arrange.bringToFront',
  'arrange.bringForward',
  'arrange.sendBackward',
  'arrange.sendToBack',
  null,
  'arrange.group',
  'arrange.ungroup',
  null,
  'format.copyStyle',
  'format.pasteStyle',
  null,
  'edit.delete',
];

void openLivePopover(
  BuildContext buttonContext,
  EditorController c,
  Widget Function(BuildContext context, EditorController c) builder,
) {
  showBoardPopover<void>(
    context: buttonContext,
    anchor: anchorRectOf(buttonContext),
    preferAbove: true,
    keepFocus: c.textEdit != null,
    builder: (_) => PopoverSurface(
      child: EditorBuilder(
        controller: c,
        flags: EditorChange.document | EditorChange.selection,
        builder: (context, c, _) => builder(context, c),
      ),
    ),
  );
}

class FillButton extends StatelessWidget {
  const FillButton({super.key, required this.controller, this.slotWidth});

  final EditorController controller;

  final double? slotWidth;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    return Builder(
      builder: (b) => ChromeButton(
        key: const ValueKey('style:fill'),
        tooltip: l.fillLabel,
        slotWidth: slotWidth,
        onPressed: () => openLivePopover(b, c, (context, c) {
          final style = c.profile.style;
          final sticky = SelectionStyle.of(c).sticky;
          return ColorPicker(
            title: l.fillLabel,
            colors: sticky ? style.stickyPalette : style.shapePalette,
            tints: sticky ? const [] : style.shapeTints,
            allowNone: !sticky,
            columns: sticky ? 4 : 5,
            selected: swatchOfProp(sharedFill(c)),
            onSelected: (color) {
              c.styleSelection({
                K.fill: color?.toHex() ?? 'none',
              }, label: 'Fill');
              if (sticky) closeRouteOf(context);
            },
          );
        }),
        child: SwatchDot(value: swatchOfProp(sharedFill(c))),
      ),
    );
  }
}

class StrokeButton extends StatelessWidget {
  const StrokeButton({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final color = sharedStrokeColor(c);
    final onlyConnectors = SelectionStyle.of(c).connector;
    return Builder(
      builder: (b) => ChromeButton(
        tooltip: l.strokeLabel,
        onPressed: () => openLivePopover(
          b,
          c,
          (context, c) => StrokePicker(
            color: sharedStrokeColor(c),
            width: sharedStrokeWidth(c),
            dash: sharedDash(c),
            palette: c.profile.style.shapePalette,
            allowNone: !onlyConnectors,
            onChanged: (patch, {mergeKey}) =>
                c.styleSelection(patch, label: 'Line', mergeKey: mergeKey),
          ),
        ),
        child: StrokeRing(
          color: switch (swatchOfProp(color)) {
            SwatchColor(:final color) => Color(color.argb),
            _ => null,
          },
        ),
      ),
    );
  }
}

class TextColorButton extends StatelessWidget {
  const TextColorButton({super.key, required this.controller, this.slotWidth});

  final EditorController controller;

  final double? slotWidth;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final current = sharedTextStyle(c, (t) => t.color);
    return Builder(
      builder: (b) => ChromeButton(
        tooltip: l.textColorLabel,
        slotWidth: slotWidth,
        onPressed: () => openLivePopover(
          b,
          c,
          (context, c) => ColorPicker(
            title: l.textColorLabel,
            colors: c.profile.style.shapePalette,
            selected: swatchOfProp(sharedTextStyle(c, (t) => t.color.toHex())),
            onSelected: (color) {
              if (color != null) {
                c.styleSelection({K.tColor: color.toHex()}, label: 'Text');
              }
            },
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TextColorGlyph(current == null ? null : Color(current.argb)),
            _ColorBar(current == null ? null : Color(current.argb), width: 18),
          ],
        ),
      ),
    );
  }
}

class TextAlignButton extends StatelessWidget {
  const TextAlignButton({super.key, required this.controller, this.slotWidth});

  final EditorController controller;

  final double? slotWidth;

  static const List<String> _ids = [
    'format.alignLeft',
    'format.alignCenter',
    'format.alignRight',
  ];

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final current = _ids.firstWhere(
      (id) => c.commands[id]?.isChecked?.call(c) ?? false,
      orElse: () => 'format.alignCenter',
    );
    return Builder(
      builder: (b) => ChromeButton(
        tooltip: l.textAlignLabel,
        slotWidth: slotWidth,
        icon: CommandUi.icon(current),
        onPressed: () => openLivePopover(
          b,
          c,
          (context, c) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final id in _ids)
                ChromeButton(
                  tooltip: CommandUi.tooltip(c, id, l),
                  icon: CommandUi.icon(id),
                  selected: c.commands[id]?.isChecked?.call(c) ?? false,
                  onPressed: c.canRun(id) ? () => c.run(id) : null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class RouteButton extends StatelessWidget {
  const RouteButton({super.key, required this.controller});

  final EditorController controller;

  static const List<String> _ids = [
    'connector.straight',
    'connector.elbow',
    'connector.curve',
  ];

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final current = _ids.firstWhere(
      (id) => c.commands[id]?.isChecked?.call(c) ?? false,
      orElse: () => 'connector.cycleRoute',
    );
    return Builder(
      builder: (b) => ChromeButton(
        tooltip: l.routeLabel,
        icon: CommandUi.icon(current),
        onPressed: () => openLivePopover(
          b,
          c,
          (context, c) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final id in [..._ids, null, 'connector.reverse'])
                if (id == null)
                  const BarDivider()
                else
                  ChromeButton(
                    tooltip: CommandUi.tooltip(c, id, l),
                    icon: CommandUi.icon(id),
                    selected: c.commands[id]?.isChecked?.call(c) ?? false,
                    onPressed: c.canRun(id) ? () => c.run(id) : null,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class MarkerButton extends StatelessWidget {
  const MarkerButton({
    super.key,
    required this.controller,
    required this.atStart,
  });

  final EditorController controller;

  final bool atStart;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    Marker? current(EditorController c) => sharedValue(
      c,
      (n) =>
          n is ConnectorNode ? (atStart ? n.startMarker : n.endMarker) : null,
    );
    final key = atStart ? K.startMarker : K.endMarker;
    return Builder(
      builder: (b) => ChromeButton(
        tooltip: atStart ? l.startMarkerLabel : l.endMarkerLabel,
        width: 44,
        onPressed: () => openLivePopover(
          b,
          c,
          (context, c) => MarkerPicker(
            selected: current(c),
            atStart: atStart,
            onSelected: (m) =>
                c.styleSelection({key: m.id}, label: 'Line ends'),
          ),
        ),
        child: MarkerGlyph(
          marker: current(c) ?? Marker.none,
          atStart: atStart,
          size: const Size(28, 14),
        ),
      ),
    );
  }
}

class MoreButton extends StatelessWidget {
  const MoreButton({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    return Builder(
      builder: (b) => ChromeButton(
        tooltip: l.moreLabel,
        icon: LucideIcons.ellipsis,
        onPressed: () => showBoardPopover<void>(
          context: b,
          anchor: anchorRectOf(b),
          preferAbove: true,
          builder: (popoverContext) => PopoverSurface(
            padding: const EdgeInsets.all(4),
            child: CommandMenu(
              controller: controller,
              ids: contextualMoreIds,
              onDone: () => closeRouteOf(popoverContext),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorBar extends StatelessWidget {
  const _ColorBar(this.color, {this.width = 16});

  final Color? color;

  final double width;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final fill = color ?? t.textMuted;
    return Container(
      width: width,
      height: 4,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(2),
        border: blendsWithChrome(fill, t)
            ? Border.all(width: 0.5, color: swatchOutline(fill, t))
            : null,
      ),
    );
  }
}

class _TextColorGlyph extends StatelessWidget {
  const _TextColorGlyph(this.color);

  final Color? color;

  static const String _letter = 'A';

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final c = color;
    final ink = c == null || blendsWithChrome(c, t) ? t.text : c;
    return Text(
      _letter,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: 15,
        height: 1.05,
        fontWeight: FontWeight.w800,
        color: ink,
      ),
    );
  }
}
