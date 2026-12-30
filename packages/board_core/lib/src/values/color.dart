library;

final class ColorValue {
  const ColorValue(int argb) : argb = argb & 0xFFFFFFFF;

  const ColorValue.rgb(int r, int g, int b)
    : argb = 0xFF000000 | (r & 0xFF) << 16 | (g & 0xFF) << 8 | (b & 0xFF);

  final int argb;

  static const ColorValue ink = ColorValue(0xFF1F2328);

  static const ColorValue black = ColorValue(0xFF000000);

  static const ColorValue white = ColorValue(0xFFFFFFFF);

  static const ColorValue transparent = ColorValue(0x00000000);

  int get alpha => (argb >> 24) & 0xFF;

  int get red => (argb >> 16) & 0xFF;

  int get green => (argb >> 8) & 0xFF;

  int get blue => argb & 0xFF;

  double get opacity => alpha / 255;

  ColorValue withOpacity(double opacity) {
    final a = (opacity.clamp(0.0, 1.0) * 255).round();
    return ColorValue((argb & 0x00FFFFFF) | (a << 24));
  }

  String toHex() {
    String h(int v) => v.toRadixString(16).padLeft(2, '0').toUpperCase();
    final rgb = '#${h(red)}${h(green)}${h(blue)}';
    return alpha == 0xFF ? rgb : '$rgb${h(alpha)}';
  }

  String toJson() => toHex();

  static ColorValue? fromJson(Object? json) {
    if (json is! String) return null;
    if (json.length != 7 && json.length != 9) return null;
    if (json.codeUnitAt(0) != 0x23) return null;
    final v = int.tryParse(json.substring(1), radix: 16);
    if (v == null || json.substring(1).contains(RegExp('[^0-9A-Fa-f]'))) {
      return null;
    }
    if (json.length == 7) return ColorValue(0xFF000000 | v);
    return ColorValue(((v & 0xFF) << 24) | (v >> 8));
  }

  @override
  bool operator ==(Object other) => other is ColorValue && other.argb == argb;

  @override
  int get hashCode => argb.hashCode;

  @override
  String toString() => 'ColorValue(${toHex()})';
}
