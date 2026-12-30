library;

enum BoardLayout {
  compact,

  medium,

  wide;

  static const double mediumMin = 700;

  static const double wideMin = 1100;

  static BoardLayout of(double width) {
    if (width >= wideMin) return wide;
    if (width >= mediumMin) return medium;
    return compact;
  }
}
