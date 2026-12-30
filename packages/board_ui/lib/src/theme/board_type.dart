library;

import 'package:board_view/board_view.dart';
import 'package:flutter/widgets.dart';

import 'density.dart';

@immutable
final class BoardType {
  BoardType._(this.isTouch, List<(double, double)> sizes)
    : largeTitle = _style(sizes[0], FontWeight.w700),
      title1 = _style(sizes[1], FontWeight.w700),
      title2 = _style(sizes[2], FontWeight.w700),
      title3 = _style(sizes[3], FontWeight.w600),
      headline = _style(sizes[4], FontWeight.w600),
      body = _style(sizes[5], FontWeight.w400),
      callout = _style(sizes[6], FontWeight.w400),
      subhead = _style(sizes[7], FontWeight.w400),
      footnote = _style(sizes[8], FontWeight.w400),
      caption = _style(sizes[9], FontWeight.w400);

  static final BoardType touch = BoardType._(true, const [
    (34, 41),
    (28, 34),
    (22, 28),
    (20, 25),
    (17, 22),
    (17, 22),
    (16, 21),
    (15, 20),
    (13, 18),
    (12, 16),
  ]);

  static final BoardType mouse = BoardType._(false, const [
    (26, 32),
    (22, 26),
    (17, 22),
    (15, 20),
    (13, 16),
    (13, 16),
    (12, 15),
    (11, 14),
    (10, 13),
    (10, 13),
  ]);

  static BoardType of(BuildContext context) =>
      forDensity(BoardDensity.of(context));

  static BoardType forDensity(BoardDensity density) =>
      density.isTouch ? touch : mouse;

  final bool isTouch;

  final TextStyle largeTitle;

  final TextStyle title1;

  final TextStyle title2;

  final TextStyle title3;

  final TextStyle headline;

  final TextStyle body;

  final TextStyle callout;

  final TextStyle subhead;

  final TextStyle footnote;

  final TextStyle caption;

  TextStyle get control => isTouch ? subhead : body;

  TextStyle get segment => isTouch ? footnote : body;
}

final String _family = BoardFonts.engineFamily(BoardFonts.inter);

TextStyle _style((double, double) sizeLeading, FontWeight weight) {
  final (size, leading) = sizeLeading;
  return TextStyle(
    fontFamily: _family,
    fontSize: size,
    height: leading / size,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: weight,
    letterSpacing: size >= 17 ? -0.0175 * size : 0,
  );
}
