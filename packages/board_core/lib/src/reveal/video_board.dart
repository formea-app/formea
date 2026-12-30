library;

import '../values/color.dart';

enum VideoBoard {
  whiteboard,

  chalkboard,

  glass,

  greenScreen;

  bool get isDark => this == chalkboard || this == glass;

  ColorValue? get background => switch (this) {
    whiteboard => null,
    chalkboard => const ColorValue(0xFF22302B),
    glass => const ColorValue(0xFF0D1524),
    greenScreen => const ColorValue(0xFF00B140),
  };

  double get _saturation => this == glass ? 1.5 : 0.8;

  double get _gain => this == glass ? 1.0 : 0.95;

  List<double>? get inkMatrix {
    if (!isDark) return null;
    final s = _saturation, g = _gain;
    final off = -g * (s + 1) / 3;
    final on = g * s + off;
    return [
      on,
      off,
      off,
      0,
      255 * g,
      off,
      on,
      off,
      0,
      255 * g,
      off,
      off,
      on,
      0,
      255 * g,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  ColorValue inkColor(ColorValue color) {
    final m = inkMatrix;
    if (m == null) return color;
    final r = color.red, g = color.green, b = color.blue;
    int channel(int row) =>
        (m[row] * r + m[row + 1] * g + m[row + 2] * b + m[row + 4])
            .round()
            .clamp(0, 255);
    return ColorValue(
      (color.alpha << 24) |
          (channel(0) << 16) |
          (channel(5) << 8) |
          channel(10),
    );
  }
}
