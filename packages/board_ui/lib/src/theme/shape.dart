library;

import 'package:flutter/widgets.dart';

abstract final class BoardShape {
  static RoundedSuperellipseBorder of(
    double radius, {
    BorderSide side = BorderSide.none,
  }) => RoundedSuperellipseBorder(
    borderRadius: BorderRadius.all(Radius.circular(radius)),
    side: side,
  );

  static RoundedSuperellipseBorder top(
    double radius, {
    BorderSide side = BorderSide.none,
  }) => RoundedSuperellipseBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
    side: side,
  );

  static ShapeDecoration decoration({
    required double radius,
    Color? color,
    BorderSide side = BorderSide.none,
    List<BoxShadow>? shadows,
  }) => ShapeDecoration(
    color: color,
    shape: of(radius, side: side),
    shadows: shadows,
  );

  static double hairline(BuildContext context) =>
      1 / MediaQuery.maybeDevicePixelRatioOf(context).orOne;

  static BorderSide hairlineSide(BuildContext context, Color color) =>
      BorderSide(color: color, width: hairline(context));
}

extension on double? {
  double get orOne {
    final v = this;
    return v == null || v <= 0 ? 1 : v;
  }
}
