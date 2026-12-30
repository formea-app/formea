library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../context/selection_style.dart';
import '../l10n/generated/board_l10n.dart';
import '../pickers/color_picker.dart';
import '../pickers/number_field.dart';
import '../pickers/swatch.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/pressable.dart';
import '../widgets/segmented.dart';
import 'inspector_parts.dart';

class TextTab extends StatelessWidget {
  const TextTab({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final allShapes = SelectionStyle.of(c).fill;
    final font = sharedTextStyle(c, (t) => BoardFonts.resolve(t.font));
    T? shapeValue<T>(T Function(ShapeNode n) read) =>
        sharedValue(c, (n) => n is ShapeNode ? read(n) : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        InspectorHeader(l.fontLabel),
        InspectorCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, family) in BoardFonts.families.indexed) ...[
                if (i > 0) const _RowHairline(),
                _FontRow(
                  family: family,
                  selected: family == font,
                  onPressed: () =>
                      c.styleSelection({K.font: family}, label: 'Text'),
                ),
              ],
            ],
          ),
        ),
        InspectorSection(
          title: l.fontSizeLabel,
          child: NumberField(
            label: l.fontSizeLabel,
            icon: LucideIcons.caseSensitive,
            value: sharedFontSize(c),
            min: 4,
            max: 400,
            decimals: 0,
            onChanged: (v, key) => c.styleSelection(
              {K.fontSize: v},
              label: 'Font size',
              mergeKey: key,
            ),
          ),
        ),
        InspectorSection(
          title: l.textStyleLabel,
          child: CommandWrap(
            controller: c,
            ids: const [
              'format.bold',
              'format.italic',
              'format.underline',
              'format.strike',
              'format.bigger',
              'format.smaller',
            ],
          ),
        ),
        InspectorSection(
          title: l.textColorLabel,
          child: ColorPicker(
            colors: c.profile.style.shapePalette,
            selected: swatchOfProp(sharedTextStyle(c, (t) => t.color.toHex())),
            onSelected: (color) {
              if (color != null) {
                c.styleSelection({K.tColor: color.toHex()}, label: 'Text');
              }
            },
          ),
        ),
        InspectorSection(
          title: l.textAlignLabel,
          child: CommandWrap(
            controller: c,
            ids: const [
              'format.alignLeft',
              'format.alignCenter',
              'format.alignRight',
            ],
          ),
        ),
        if (allShapes) ...[
          InspectorSection(
            title: l.vAlignLabel,
            child: BoardSegmented<VAlign>(
              semanticLabel: l.vAlignLabel,
              selected: shapeValue((n) => n.textVAlign),
              segments: [
                Segment(
                  VAlign.top,
                  l.vAlignTop,
                  icon: LucideIcons.alignVerticalJustifyStart,
                ),
                Segment(
                  VAlign.middle,
                  l.vAlignMiddle,
                  icon: LucideIcons.alignVerticalJustifyCenter,
                ),
                Segment(
                  VAlign.bottom,
                  l.vAlignBottom,
                  icon: LucideIcons.alignVerticalJustifyEnd,
                ),
              ],
              onChanged: (v) =>
                  c.styleSelection({K.tVAlign: v.id}, label: 'Text'),
            ),
          ),
          InspectorSection(
            title: l.paddingLabel,
            child: NumberField(
              label: l.paddingLabel,
              value: shapeValue((n) => n.textPadding),
              min: 0,
              max: 200,
              decimals: 0,
              onChanged: (v, key) =>
                  c.styleSelection({K.tPad: v}, label: 'Text', mergeKey: key),
            ),
          ),
          InspectorSection(
            title: l.textFitLabel,
            child: BoardSegmented<TextFit>(
              semanticLabel: l.textFitLabel,
              selected: shapeValue((n) => n.textFit),
              segments: [
                Segment(TextFit.none, l.fitNone),
                Segment(TextFit.grow, l.fitGrow),
                Segment(TextFit.shrink, l.fitShrink),
              ],
              onChanged: (v) => c.styleSelection({K.tFit: v.id}, label: 'Text'),
            ),
          ),
          if (_fillSize(c) case final size?)
            InspectorSwitch(
              label: l.fitFill,
              value: shapeValue((n) => n.textFitMax != null),
              onChanged: (on) => c.styleSelection({
                if (on) K.tFit: TextFit.shrink.id,
                K.tFitMax: on ? size : null,
              }, label: 'Text'),
            ),
        ],
      ],
    );
  }
}

Object? _fillSize(EditorController c) => sharedValue(
  c,
  (n) =>
      n is ShapeNode ? c.shapes.resolve(n.shape).initialProps[K.tFitMax] : null,
);

class _FontRow extends StatelessWidget {
  const _FontRow({
    required this.family,
    required this.selected,
    required this.onPressed,
  });

  final String family;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    return BoardPressable(
      onPressed: onPressed,
      effect: PressEffect.fill,
      selected: selected,
      isToggle: true,
      semanticLabel: family,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: BoardDensity.of(context).minTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: BoardSpace.m),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  family,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.body.copyWith(
                    color: t.text,
                    fontFamily: BoardFonts.engineFamily(family),
                  ),
                ),
              ),
              if (selected)
                Icon(
                  LucideIcons.check,
                  size: BoardMetrics.of(context).glyph,
                  color: t.accent,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowHairline extends StatelessWidget {
  const _RowHairline();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: BoardSpace.m),
    child: Container(
      height: BoardShape.hairline(context),
      color: BoardTheme.of(context).border,
    ),
  );
}
