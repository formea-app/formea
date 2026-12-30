library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../dock/pen_popovers.dart';
import '../dock/pen_row.dart';
import '../l10n/generated/board_l10n.dart';
import '../pickers/ink_color_panel.dart';
import '../pickers/number_field.dart';
import '../pickers/swatch.dart';
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/surfaces.dart';
import 'selection_style.dart';
import 'style_buttons.dart';

class InkColorButton extends StatelessWidget {
  const InkColorButton({super.key, required this.controller});

  final EditorController controller;

  static void _style(EditorController c, ColorValue v) =>
      c.styleSelection({K.color: v.toHex()}, label: 'Ink');

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    String? color(EditorController c) =>
        sharedValue(c, (n) => n is InkNode ? n.color.toHex() : null);
    return Builder(
      builder: (b) => ChromeButton(
        tooltip: l.inkColorLabel,
        onPressed: () => openLivePopover(
          b,
          c,
          (context, c) => InkColorPanel(
            title: l.inkColorLabel,
            palette: c.profile.style.inkPalette(
              sharedValue(c, (n) => n is InkNode ? n.brush : null) ??
                  InkBrush.pen,
            ),
            selected: swatchOfProp(color(c), fallback: ColorValue.ink),
            mixed: c.settings.ink.mixed,
            onSelected: (v) => _style(c, v),
            onMixed: (v) {
              rememberMixed(c, v);
              _style(c, v);
            },
          ),
        ),
        child: SwatchDot(
          value: swatchOfProp(color(c), fallback: ColorValue.ink),
        ),
      ),
    );
  }
}

class InkSizeButton extends StatelessWidget {
  const InkSizeButton({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final number = NumberFormat(
      '0.#',
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Builder(
      builder: (b) => ChromeButton(
        tooltip: l.inkSizeLabel,
        icon: LucideIcons.lineSquiggle,
        onPressed: () => openLivePopover(
          b,
          c,
          (context, c) => SizedBox(
            width: 160,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel(l.inkSizeLabel),
                NumberField(
                  label: l.inkSizeLabel,
                  value: sharedValue(c, (n) => n is InkNode ? n.size : null),
                  min: 0.5,
                  max: 64,
                  step: 0.5,
                  onChanged: (v, key) => c.styleSelection(
                    {K.size: v},
                    label: 'Ink',
                    mergeKey: key,
                  ),
                ),
                const SizedBox(height: BoardSpace.s),
                Wrap(
                  children: [
                    for (final s in penSizes)
                      ChromeButton(
                        tooltip: l.penSizeLabel(number.format(s)),
                        onPressed: () =>
                            c.styleSelection({K.size: s}, label: 'Ink'),
                        child: Icon(
                          LucideIcons.circle,
                          size: (6 + s).clamp(6, 18).toDouble(),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
