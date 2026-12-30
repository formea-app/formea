library;

final class Limits {
  const Limits({
    this.maxFileBytes = 64 << 20,
    this.maxHistoryPerDocument = 50,
    this.maxHistoryBytes = 512 << 20,
    this.historyDays = 30,
  });

  final int maxFileBytes;

  final int maxHistoryPerDocument;

  final int maxHistoryBytes;

  final int historyDays;

  static const int maxRequestBytes = 4 << 20;

  static const int maxPathLength = 240, maxPathDepth = 8;

  static const int maxSegmentLength = 120;

  static const int maxListedDocuments = 500;

  static const int maxScanBytes = 256 << 20;

  static const int maxItemsPerCall = 200;

  static const int maxTextLength = 4000;

  static const int maxTextBlocks = 40;

  static const int maxTitleLength = 200;

  static const int maxOutlineText = 600;

  static const int maxOutlineNodes = 200, defaultOutlineNodes = 100;

  static const int maxAnswerBytes = 64 << 10;

  static const int maxInlineSvgBytes = 256 << 10;

  static const int maxPictureSide = 1568,
      minPictureSide = 256,
      defaultPictureSide = 1400;

  static const int maxPictureBytes = 1500 << 10;

  static const int maxSearchHits = 50;

  static const int maxQueryLength = 200;

  static const double maxCoordinate = 1e6;

  static const int maxPages = 500;

  static const int maxCallsPerMinute = 240;

  static const int maxTrashFiles = 50;

  static const int maxListedVersions = 100;
}
