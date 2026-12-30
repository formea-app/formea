library;

import 'package:board_core/board_core.dart';

import 'drawio_shapes.dart';
import 'drawio_style.dart';

const double drawioStrokeWidth = 1;

const double drawioFontSize = 11;

const double drawioShapeFontSize = 12;

const double drawioSpacing = 2;

const double drawioEdgeArcSize = 20;

final class VisualStyle {
  const VisualStyle({
    required this.fill,
    required this.stroke,
    required this.shadow,
    required this.textStyle,
    required this.align,
    required this.vAlign,
    required this.padding,
    required this.opacity,
  });

  final Fill fill;

  final StrokeSpec stroke;

  final bool shadow;

  final TextStyleSpec textStyle;

  final HAlign align;

  final VAlign vAlign;

  final double padding;

  final double opacity;

  VisualStyle copyWith({
    Fill? fill,
    StrokeSpec? stroke,
    TextStyleSpec? textStyle,
  }) => VisualStyle(
    fill: fill ?? this.fill,
    stroke: stroke ?? this.stroke,
    shadow: shadow,
    textStyle: textStyle ?? this.textStyle,
    align: align,
    vAlign: vAlign,
    padding: padding,
    opacity: opacity,
  );
}

VisualStyle readVisualStyle(
  DrawioStyle s, {
  required bool filled,
  required bool stroked,
  required void Function(String key) unsupported,
  double fontSize = drawioFontSize,
}) {
  final fillParsed = parseDrawioColor(s['fillColor']);
  final hatched = s.flag('sketch') && s['fillStyle'] != 'solid';
  final fillAlpha = (_percent(s, 'fillOpacity') ?? 1) * (hatched ? 0.5 : 1);
  final Fill fill = switch (fillParsed.kind) {
    ColorKind.value => SolidFill(_alpha(fillParsed.color!, fillAlpha)),
    ColorKind.none => const NoFill(),
    ColorKind.invalid || ColorKind.absent || ColorKind.defaultColor =>
      filled ? SolidFill(_alpha(ColorValue.white, fillAlpha)) : const NoFill(),
  };
  if (fillParsed.kind == ColorKind.invalid) unsupported('fillColor');
  final gradient = parseDrawioColor(s['gradientColor']);
  if (gradient.kind == ColorKind.value) unsupported('gradientColor');

  final strokeParsed = parseDrawioColor(s['strokeColor']);
  final strokeAlpha = _percent(s, 'strokeOpacity');
  final ColorValue? strokeColor = switch (strokeParsed.kind) {
    ColorKind.value => _alpha(strokeParsed.color!, strokeAlpha),
    ColorKind.none => null,
    ColorKind.invalid || ColorKind.absent || ColorKind.defaultColor =>
      stroked ? _alpha(StrokeSpec.defaultColor, strokeAlpha) : null,
  };
  if (strokeParsed.kind == ColorKind.invalid) unsupported('strokeColor');
  final width = s.number('strokeWidth');

  final fontParsed = parseDrawioColor(s['fontColor']);
  final textAlpha = _percent(s, 'textOpacity');
  final ColorValue textColor = switch (fontParsed.kind) {
    ColorKind.value => _alpha(fontParsed.color!, textAlpha),
    ColorKind.none => ColorValue.transparent,
    _ => _alpha(ColorValue.ink, textAlpha),
  };
  if (fontParsed.kind == ColorKind.invalid) unsupported('fontColor');
  final family = s['fontFamily'];
  if (family != null && family.isNotEmpty && family != 'Helvetica') {
    unsupported('fontFamily');
  }
  final fontStyle = s.number('fontStyle')?.toInt() ?? 0;
  final size = s.number('fontSize');

  if (s.flag('sketch')) unsupported('sketch');
  final opacity = _percent(s, 'opacity');

  return VisualStyle(
    fill: fill,
    stroke: StrokeSpec(
      color: strokeColor,
      width: width != null && width >= 0 ? width : drawioStrokeWidth,
      dash: mapDrawioDash(s),
    ),
    shadow: s.flag('shadow') && fill is SolidFill,
    textStyle: TextStyleSpec(
      fontSize: size != null && size > 0 ? size : fontSize,
      color: textColor,
      bold: fontStyle & 1 != 0,
      italic: fontStyle & 2 != 0,
      underline: fontStyle & 4 != 0,
      strike: fontStyle & 8 != 0,
    ),
    align: switch (s['align']) {
      'left' => HAlign.left,
      'right' => HAlign.right,
      _ => HAlign.center,
    },
    vAlign: switch (s['verticalAlign']) {
      'top' => VAlign.top,
      'bottom' => VAlign.bottom,
      _ => VAlign.middle,
    },
    padding: (s.number('spacing') ?? drawioSpacing).clamp(0, 1000),
    opacity: opacity ?? 1,
  );
}

double? _percent(DrawioStyle s, String key) {
  final v = s.number(key);
  return v == null ? null : (v / 100).clamp(0.0, 1.0);
}

ColorValue _alpha(ColorValue c, double? alpha) =>
    alpha == null ? c : c.withOpacity(c.opacity * alpha);
