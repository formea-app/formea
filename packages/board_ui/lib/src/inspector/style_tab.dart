library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../commands/command_button.dart';
import '../context/selection_style.dart';
import '../context/style_buttons.dart';
import '../l10n/generated/board_l10n.dart';
import '../pickers/color_picker.dart';
import '../pickers/number_field.dart';
import '../pickers/stroke_picker.dart';
import '../pickers/swatch.dart';
import '../theme/board_theme.dart';
import '../widgets/scrub.dart';
import 'inspector_parts.dart';

class StyleTab extends StatelessWidget {
  const StyleTab({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final s = SelectionStyle.of(c);
    final palette = c.profile.style.shapePalette;
    Widget fill(
      List<ColorValue> colors, {
      List<ColorValue> tints = const [],
      bool none = false,
    }) => ColorPicker(
      colors: colors,
      tints: tints,
      allowNone: none,
      selected: swatchOfProp(sharedFill(c)),
      onSelected: (color) =>
          c.styleSelection({K.fill: color?.toHex() ?? 'none'}, label: 'Fill'),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (s.fill)
          InspectorSection(
            title: l.fillLabel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (s.sticky) fill(c.profile.style.stickyPalette),
                fill(palette, tints: c.profile.style.shapeTints, none: true),
              ],
            ),
          ),
        if (s.stroke)
          InspectorSection(
            title: l.strokeLabel,
            child: StrokePicker(
              color: sharedStrokeColor(c),
              width: sharedStrokeWidth(c),
              dash: sharedDash(c),
              palette: palette,
              allowNone: !s.connector,
              onChanged: (patch, {mergeKey}) =>
                  c.styleSelection(patch, label: 'Line', mergeKey: mergeKey),
            ),
          ),
        if (s.connector)
          InspectorSection(
            title: l.routeLabel,
            child: Wrap(
              spacing: 2,
              runSpacing: 2,
              children: [
                for (final id in const [
                  'connector.straight',
                  'connector.elbow',
                  'connector.curve',
                  'connector.reverse',
                ])
                  CommandButton(controller: c, id: id),
                MarkerButton(controller: c, atStart: true),
                MarkerButton(controller: c, atStart: false),
              ],
            ),
          ),
        if (s.ink) ...[
          InspectorSection(
            title: l.inkColorLabel,
            child: ColorPicker(
              colors: palette,
              selected: swatchOfProp(
                sharedValue(c, (n) => n is InkNode ? n.color.toHex() : null),
                fallback: ColorValue.ink,
              ),
              onSelected: (v) {
                if (v != null) {
                  c.styleSelection({K.color: v.toHex()}, label: 'Ink');
                }
              },
            ),
          ),
          InspectorSection(
            title: l.inkSizeLabel,
            child: NumberField(
              label: l.inkSizeLabel,
              value: sharedValue(c, (n) => n is InkNode ? n.size : null),
              min: 0.5,
              max: 64,
              step: 0.5,
              onChanged: (v, key) =>
                  c.styleSelection({K.size: v}, label: 'Ink', mergeKey: key),
            ),
          ),
        ],
        if (s.opacity) _OpacityRow(controller: c),
        if (s.shadow)
          InspectorRows(
            children: [
              InspectorSwitch(
                label: l.shadowLabel,
                value: sharedValue(c, (n) => n is ShapeNode ? n.shadow : null),
                onChanged: (v) => c.styleSelection({
                  K.shadow: v ? true : null,
                }, label: 'Shadow'),
              ),
            ],
          ),
      ],
    );
  }
}

class _OpacityRow extends StatelessWidget {
  const _OpacityRow({required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final value = sharedOpacity(c);
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return InspectorSection(
      title: l.opacityLabel,
      child: Row(
        children: [
          Expanded(
            child: ScrubSlider(
              value: value ?? 1,
              min: 0.05,
              max: 1,
              semanticLabel: l.opacityLabel,
              onChanged: (v, key) => c.styleSelection(
                {K.opacity: (v * 100).round() / 100},
                label: 'Opacity',
                mergeKey: key,
              ),
            ),
          ),
          SizedBox(
            width: 52,
            child: Text(
              value == null ? l.mixedValue : percent.format(value),
              textAlign: TextAlign.end,
              maxLines: 1,
              style: BoardType.of(context).subhead.copyWith(
                color: BoardTheme.of(context).textMuted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
