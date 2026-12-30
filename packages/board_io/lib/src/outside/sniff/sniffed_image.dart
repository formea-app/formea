library;

enum ImageType {
  png('image/png', isStorable: true),

  jpeg('image/jpeg', isStorable: true),

  gif('image/gif', isStorable: true),

  webp('image/webp', isStorable: true),

  bmp('image/bmp', isStorable: false),

  tiff('image/tiff', isStorable: false),

  heic('image/heic', isStorable: false),

  avif('image/avif', isStorable: false);

  const ImageType(this.mime, {required this.isStorable});

  final String mime;

  final bool isStorable;
}

final class SniffedImage {
  const SniffedImage({
    required this.type,
    this.width,
    this.height,
    this.orientation = 1,
    this.dpiX,
    this.dpiY,
  });

  static const double doubleDensityMinDpi = 140;

  static const double doubleDensityMaxDpi = 150;

  final ImageType type;

  final int? width;

  final int? height;

  final int orientation;

  final double? dpiX;

  final double? dpiY;

  bool get isSized => width != null && height != null;

  bool get isStorable => type.isStorable && isSized;

  double get densityScale {
    final x = dpiX ?? dpiY;
    final y = dpiY ?? dpiX;
    if (x == null || y == null) return 1;
    bool doubled(double dpi) =>
        dpi >= doubleDensityMinDpi && dpi <= doubleDensityMaxDpi;
    return doubled(x) && doubled(y) ? 2 : 1;
  }

  bool get swapsSides => orientation >= 5 && orientation <= 8;

  ({double w, double h})? get naturalSize {
    final w = width, h = height;
    if (w == null || h == null) return null;
    final s = densityScale;
    return swapsSides ? (w: h / s, h: w / s) : (w: w / s, h: h / s);
  }

  @override
  bool operator ==(Object other) =>
      other is SniffedImage &&
      other.type == type &&
      other.width == width &&
      other.height == height &&
      other.orientation == orientation &&
      other.dpiX == dpiX &&
      other.dpiY == dpiY;

  @override
  int get hashCode => Object.hash(type, width, height, orientation, dpiX, dpiY);

  @override
  String toString() =>
      'SniffedImage(${type.name}, ${width}x$height, '
      'orientation $orientation, dpi $dpiX/$dpiY)';
}
