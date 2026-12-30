library;

import 'package:board_core/board_core.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/chrome_button.dart';
import '../widgets/surfaces.dart';
import 'swatch.dart';

class ColorPicker extends StatelessWidget {
  const ColorPicker({
    super.key,
    required this.colors,
    required this.selected,
    required this.onSelected,
    this.tints = const [],
    this.allowNone = false,
    this.title,
    this.noneLabel,
    this.columns = 5,
  });

  final List<ColorValue> colors;

  final List<ColorValue> tints;

  final SwatchValue selected;

  final ValueChanged<ColorValue?> onSelected;

  final bool allowNone;

  final String? title;

  final String? noneLabel;

  final int columns;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    Widget swatch(ColorValue? c) {
      final value = c == null ? const SwatchNone() : SwatchColor(c);
      final isSelected = switch ((selected, value)) {
        (SwatchColor(color: final a), SwatchColor(color: final b)) => a == b,
        (SwatchNone(), SwatchNone()) => true,
        _ => false,
      };
      final label = c == null
          ? (noneLabel ?? l.noColorLabel)
          : l.colorLabel(c.toHex());
      return ChromeButton(
        tooltip: label,
        selected: isSelected,
        round: true,
        onPressed: () => onSelected(c),
        child: SwatchDot(value: value),
      );
    }

    return SizedBox(
      width: columns * (BoardDensity.of(context).minTarget + 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) SectionLabel(title!),
          Wrap(
            spacing: 2,
            runSpacing: 2,
            children: [
              if (allowNone) swatch(null),
              for (final c in colors) swatch(c),
            ],
          ),
          if (tints.isNotEmpty) ...[
            SectionLabel(l.fillTintsLabel),
            Wrap(
              spacing: 2,
              runSpacing: 2,
              children: [for (final c in tints) swatch(c)],
            ),
          ],
          const SizedBox(height: BoardSpace.xs),
        ],
      ),
    );
  }
}
