library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

part 'paper_basic.dart';
part 'paper_colors.dart';
part 'paper_kit.dart';
part 'paper_music.dart';
part 'paper_planner.dart';
part 'paper_technical.dart';
part 'paper_writing.dart';

final class PaperContext {
  const PaperContext(
    this.width,
    this.height, {
    this.background = ColorValue.white,
  });

  final double width;

  final double height;

  final ColorValue background;

  double get lightness =>
      (0.299 * background.red +
          0.587 * background.green +
          0.114 * background.blue) /
      255;

  bool get isDark => lightness < 0.45;

  ColorValue get line =>
      isDark ? const ColorValue(0x38FFFFFF) : const ColorValue(0x2E1F2328);

  ColorValue get strongLine =>
      isDark ? const ColorValue(0x5CFFFFFF) : const ColorValue(0x4D1F2328);

  ColorValue get margin =>
      isDark ? const ColorValue(0x80FF8A8A) : const ColorValue(0x73E5484D);
}

typedef PaperLines = ({double first, double spacing});

abstract class PaperTemplate {
  const PaperTemplate();

  String get id;

  String get group;

  List<ShapeDetail> build(PaperContext context);

  PaperLines? linesOf(PaperContext context) => null;
}

final class PaperSize {
  const PaperSize(this.id, this.width, this.height);

  final String id;

  final double width;

  final double height;

  static const PaperSize a4 = PaperSize('a4', 595.28, 841.89);

  static const PaperSize a5 = PaperSize('a5', 419.53, 595.28);

  static const PaperSize letter = PaperSize('letter', 612, 792);

  static const PaperSize pocket = PaperSize('pocket', 360, 640);

  static const List<PaperSize> all = [a4, letter, a5, pocket];

  Vec2 size({bool landscape = false}) =>
      landscape ? Vec2(height, width) : Vec2(width, height);
}

abstract final class PaperTemplates {
  static const String blank = 'blank';

  static const List<String> groups = [
    'basic',
    'writing',
    'planner',
    'technical',
    'music',
  ];

  static List<PaperTemplate> get all => _all;

  static PaperTemplate? resolve(String? id) {
    if (id == null) return null;
    for (final t in _all) {
      if (t.id == id) return t;
    }
    return null;
  }

  static const List<PaperTemplate> _all = [
    _Ruled('ruled.wide', 25.5),
    _Ruled('ruled.narrow', 18),
    _Blank(),
    _Dots(),
    _Grid('grid.small', 5 * _mm, 9 * _mm),
    _Grid('grid.large', 10 * _mm, 8 * _mm),
    _Cornell(),
    _Legal(),
    _ColumnOne(),
    _ColumnTwo(),
    _Todo(),
    _Day(),
    _Week(),
    _Month(),
    _Engineering(),
    _Isometric(),
    _Hex(),
    _Staves('music.staff', _StaffKind.staff),
    _Staves('music.tab', _StaffKind.tab),
    _Staves('music.staffTab', _StaffKind.staffTab),
  ];
}

PathData paperRules(
  PaperContext c, {
  required double spacing,
  required double top,
  double x0 = 0,
  double? x1,
  double bottomMargin = 0,
}) {
  final b = PathBuilder();
  final right = x1 ?? c.width;
  if (!(spacing > 0)) return PathData.empty;
  for (var k = 0; ; k++) {
    final y = top + k * spacing;
    if (y > c.height - bottomMargin + 1e-6) break;
    b
      ..moveTo(x0, y)
      ..lineTo(right, y);
  }
  return b.toPath();
}
