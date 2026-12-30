library;

import 'package:board_core/board_core.dart';

const String stickyNoteShape = 'note.sticky';

const ColorValue shadowColor = ColorValue(0x2E000000);

const Vec2 shadowOffset = Vec2(0, 2);

const double shadowBlurRadius = 6;

double get shadowBlurSigma => shadowBlurRadius * 0.57735 + 0.5;

const double highlighterOpacity = 0.35;

const ColorValue imagePlaceholderFill = ColorValue(0xFFE8EAED);

const ColorValue imagePlaceholderGlyph = ColorValue(0xFF9AA0A6);

const ColorValue placeholderColor = ColorValue(0xFF8A9099);

const ColorValue placeholderFill = ColorValue(0x148A9099);

const double labelPlateRadius = 3;

const int maxDashSegments = 20000;

const double exportContentMargin = 24;

ColorValue scaleAlpha(ColorValue color, double factor) {
  if (factor >= 1) return color;
  final f = factor.isNaN ? 0.0 : factor.clamp(0.0, 1.0);
  final a = (color.alpha * f).round();
  return ColorValue((a << 24) | (color.argb & 0x00FFFFFF));
}
