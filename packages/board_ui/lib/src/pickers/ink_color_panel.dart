library;

import 'package:board_core/board_core.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import 'color_mixer.dart';
import 'color_picker.dart';
import 'swatch.dart';

class InkColorPanel extends StatefulWidget {
  const InkColorPanel({
    super.key,
    required this.palette,
    required this.mixed,
    required this.selected,
    required this.onSelected,
    required this.onMixed,
    this.title,
  });

  final List<ColorValue> palette;

  final List<ColorValue> mixed;

  final SwatchValue selected;

  final ValueChanged<ColorValue> onSelected;

  final ValueChanged<ColorValue> onMixed;

  final String? title;

  @override
  State<InkColorPanel> createState() => _InkColorPanelState();
}

class _InkColorPanelState extends State<InkColorPanel> {
  bool _mixing = false;

  ColorValue _start(SwatchValue selected) {
    const middle = ColorValue(0xFF3D7BD9);
    if (selected is! SwatchColor) return middle;
    final color = selected.color;
    if (!widget.palette.contains(color)) return color;
    final hsv = HSVColor.fromColor(Color(color.argb));
    return hsv.value < 0.25 || hsv.saturation < 0.25 ? middle : color;
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    if (_mixing) {
      return ColorMixer(
        initial: _start(selected),
        onBack: () => setState(() => _mixing = false),
        onUse: (color) {
          setState(() => _mixing = false);
          widget.palette.contains(color)
              ? widget.onSelected(color)
              : widget.onMixed(color);
        },
      );
    }
    final l = BoardL10n.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ColorPicker(
          title: widget.title,
          colors: widget.palette,
          selected: selected,
          onSelected: (c) {
            if (c != null) widget.onSelected(c);
          },
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            for (final c in widget.mixed)
              if (!widget.palette.contains(c))
                ChromeButton(
                  key: ValueKey('mixed:${c.toHex()}'),
                  tooltip: l.colorLabel(c.toHex()),
                  round: true,
                  selected: selected is SwatchColor && selected.color == c,
                  onPressed: () => widget.onSelected(c),
                  child: SwatchDot(value: SwatchColor(c)),
                ),
            ChromeButton(
              key: const ValueKey('mix:new'),
              tooltip: l.customColorLabel,
              icon: LucideIcons.plus,
              onPressed: () => setState(() => _mixing = true),
            ),
          ],
        ),
        const SizedBox(height: BoardSpace.xs),
      ],
    );
  }
}
