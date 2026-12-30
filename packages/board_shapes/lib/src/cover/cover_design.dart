library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

part 'cover_geometric.dart';
part 'cover_kit.dart';
part 'cover_pattern.dart';
part 'cover_plain.dart';

abstract class CoverDesign {
  const CoverDesign();

  String get id;

  String get group;

  ColorValue get defaultColor;

  Rect2? get titleArea => const Rect2.fromLTRB(0.17, 0.15, 0.91, 0.37);

  List<ShapeDetail> build(double width, double height, ColorValue color);
}

abstract final class CoverDesigns {
  static const List<String> groups = ['plain', 'geometric', 'pattern'];

  static const double spineFraction = 0.08;

  static const List<ColorValue> palette = [
    ColorValue(0xFF2F6FED),
    ColorValue(0xFF12A594),
    ColorValue(0xFF46A758),
    ColorValue(0xFFF5A524),
    ColorValue(0xFFE5484D),
    ColorValue(0xFFD6409F),
    ColorValue(0xFF8E4EC6),
    ColorValue(0xFF1F2328),
  ];

  static List<CoverDesign> get all => _all;

  static CoverDesign? resolve(String? id) {
    if (id == null) return null;
    for (final d in _all) {
      if (d.id == id) return d;
    }
    return null;
  }

  static const List<CoverDesign> _all = [
    _Plain(),
    _Linen(),
    _Ribbon(),
    _Marble(),
    _Bands(),
    _Circles(),
    _Sunrise(),
    _Mountains(),
    _Tiles(),
    _Terrazzo(),
    _Waves(),
    _Constellation(),
    _Halftone(),
    _Chevron(),
  ];
}

ColorValue coverShade(ColorValue color, double amount) {
  final t = amount.abs().clamp(0.0, 1.0);
  final target = amount >= 0 ? 255 : 0;
  int mix(int channel) => (channel + (target - channel) * t).round();
  return ColorValue(
    (color.alpha << 24) |
        (mix(color.red) << 16) |
        (mix(color.green) << 8) |
        mix(color.blue),
  );
}
