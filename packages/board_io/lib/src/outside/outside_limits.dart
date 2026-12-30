library;

abstract final class OutsideLimits {
  static const int _mb = 1024 * 1024;

  static const int maxImageBytes = 25 * _mb;

  static const int maxPasteBytes = 64 * _mb;

  static const int maxPictures = 12;

  static const int maxTextLength = 20000;

  static const int maxEmbeddedPayloadBytes = 4 * _mb;

  static const int maxJsonDepth = 32;

  static const double pieceGap = 24;

  static const double viewportShare = 0.6;

  static const double defaultMaxTextWidth = 420;
}
