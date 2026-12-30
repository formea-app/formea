library;

import 'package:flutter/widgets.dart';

import 'density.dart';

abstract final class BoardSpace {
  static const double xs = 4;

  static const double s = 8;

  static const double m = 12;

  static const double l = 16;

  static const double xl = 24;
}

const double _mouseField = 8;
const double _mouseCard = 10;

@immutable
final class BoardRadii {
  const BoardRadii._({
    required this.field,
    required this.card,
    required this.menu,
    required this.palette,
  });

  static const BoardRadii touch = BoardRadii._(
    field: 12,
    card: 20,
    menu: 16,
    palette: 26,
  );

  static const BoardRadii mouse = BoardRadii._(
    field: _mouseField,
    card: _mouseCard,
    menu: 10,
    palette: 14,
  );

  static BoardRadii of(BuildContext context) =>
      forDensity(BoardDensity.of(context));

  static BoardRadii forDensity(BoardDensity density) =>
      density.isTouch ? touch : mouse;

  final double field;

  final double card;

  final double menu;

  final double palette;

  static const double dialog = 20;

  static const double sheet = 32;

  static const double capsule = 999;

  static const double control = _mouseField;

  static const double panel = _mouseCard;

  static const double pill = capsule;
}

const double _mouseGlyph = 18;

@immutable
final class BoardMetrics {
  const BoardMetrics._({
    required this.bar,
    required this.row,
    required this.field,
    required this.search,
    required this.prominent,
    required this.segmented,
    required this.capsule,
    required this.glyph,
  });

  static const BoardMetrics touch = BoardMetrics._(
    bar: 44,
    row: 52,
    field: 44,
    search: 40,
    prominent: 50,
    segmented: 36,
    capsule: 36,
    glyph: 22,
  );

  static const BoardMetrics mouse = BoardMetrics._(
    bar: 28,
    row: 30,
    field: 28,
    search: 28,
    prominent: 32,
    segmented: 26,
    capsule: 26,
    glyph: _mouseGlyph,
  );

  static BoardMetrics of(BuildContext context) =>
      forDensity(BoardDensity.of(context));

  static BoardMetrics forDensity(BoardDensity density) =>
      density.isTouch ? touch : mouse;

  final double bar;

  final double row;

  final double field;

  final double search;

  final double prominent;

  final double segmented;

  final double capsule;

  final double glyph;

  static double screenMargin(double width) => width >= 600 ? 20 : 16;

  static const double topBarHeight = 44;

  static const double libraryWidth = 232;

  static const double inspectorWidth = 264;

  static const double largeWindow = 1800;

  static double dockedLibraryWidth(double window) =>
      window >= largeWindow ? 276 : libraryWidth;

  static double dockedInspectorWidth(double window) =>
      window >= largeWindow ? 300 : inspectorWidth;

  static const double thumbnail = 44;

  static const double icon = _mouseGlyph;

  static const double controlFont = 13;

  static const double labelFont = 12;

  static const double titleFont = 15;
}

abstract final class BoardMotion {
  static const Duration pressIn = Duration(milliseconds: 80);

  static const Duration pressOut = Duration(milliseconds: 220);

  static const Duration settle = Duration(milliseconds: 350);

  static const Curve settleCurve = Cubic(0.32, 0.72, 0, 1);

  static const double pressedOpacity = 0.55;

  static const double pressedDarken = 0.08;

  static const double pressedScale = 0.97;

  static const Duration notice = Duration(seconds: 4);
}
