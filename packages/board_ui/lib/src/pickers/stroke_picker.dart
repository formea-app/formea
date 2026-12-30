library;

import 'package:board_core/board_core.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/scrub.dart';
import '../widgets/surfaces.dart';
import 'color_picker.dart';
import 'swatch.dart';

typedef StrokeChanged =
    void Function(Map<String, Object?> patch, {String? mergeKey});

class StrokePicker extends StatelessWidget {
  const StrokePicker({
    super.key,
    required this.color,
    required this.width,
    required this.dash,
    required this.palette,
    required this.onChanged,
    this.allowNone = true,
    this.maxWidth = 12,
  });

  final Object? color;

  final Object? width;

  final Object? dash;

  final List<ColorValue> palette;

  final StrokeChanged onChanged;

  final bool allowNone;

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final isNone = color == 'none';
    final currentDash = dash == null ? Dash.solid : Dash.fromId(dash);
    final w = width is num ? (width! as num).toDouble() : null;

    Widget dashButton(Dash? d, String label) {
      final selected = d == null ? isNone : (!isNone && currentDash == d);
      return ChromeButton(
        tooltip: label,
        selected: selected,
        onPressed: () {
          if (d == null) {
            onChanged({K.stroke: 'none'});
          } else {
            onChanged({
              K.dash: d.id,
              if (isNone) K.stroke: StrokeSpec.defaultColor.toHex(),
            });
          }
        },
        child: CustomPaint(
          size: const Size(24, 18),
          painter: _DashGlyph(d, BoardTheme.of(context), selected: selected),
        ),
      );
    }

    return SizedBox(
      width: 5 * 34 + 4,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(l.strokeStyleLabel),
          Wrap(
            spacing: 2,
            runSpacing: 2,
            children: [
              if (allowNone) dashButton(null, l.strokeNoneLabel),
              dashButton(Dash.solid, l.dashSolid),
              dashButton(Dash.dashed, l.dashDashed),
              dashButton(Dash.dotted, l.dashDotted),
              dashButton(Dash.dashDot, l.dashDashDot),
            ],
          ),
          SectionLabel(l.strokeWidthLabel),
          ScrubSlider(
            value: w,
            min: 0.5,
            max: maxWidth,
            semanticLabel: l.strokeWidthLabel,
            onChanged: (v, key) {
              final rounded = (v * 2).round() / 2;
              onChanged({K.strokeW: rounded}, mergeKey: key);
            },
          ),
          ColorPicker(
            title: l.strokeColorLabel,
            colors: palette,
            selected: swatchOfProp(color),
            onSelected: (c) {
              if (c != null) onChanged({K.stroke: c.toHex()});
            },
          ),
        ],
      ),
    );
  }
}

class _DashGlyph extends CustomPainter {
  _DashGlyph(this.dash, this.theme, {required this.selected});

  final Dash? dash;
  final BoardTheme theme;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final color = selected ? theme.accent : theme.text;
    final y = size.height / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final d = dash;
    if (d == null) {
      final c = size.center(Offset.zero);
      canvas
        ..drawCircle(
          c,
          6,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = color
            ..strokeWidth = 1.5,
        )
        ..drawLine(c + const Offset(-4, 4), c + const Offset(4, -4), paint);
      return;
    }
    final pattern = switch (d) {
      Dash.solid => const <double>[],
      Dash.dotted => const <double>[0, 5],
      Dash.dashDot => const <double>[7, 4.5, 0, 4.5],
      _ => const <double>[5, 4],
    };
    if (pattern.isEmpty) {
      canvas.drawLine(Offset(1, y), Offset(size.width - 1, y), paint);
      return;
    }
    var x = 2.0;
    var i = 0;
    while (x <= size.width - 2) {
      final len = pattern[i % pattern.length];
      if (i.isEven) {
        final end = (x + len).clamp(x, size.width - 2).toDouble();
        canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      }
      x += len;
      i++;
    }
  }

  @override
  bool shouldRepaint(_DashGlyph old) =>
      old.dash != dash || old.selected != selected || old.theme != theme;
}
