library;

import 'byte_view.dart';
import 'sniffed_image.dart';

bool looksLikeJpeg(ByteView b) =>
    b.u8(0) == 0xFF && b.u8(1) == 0xD8 && b.u8(2) == 0xFF;

SniffedImage? sniffJpeg(ByteView b) {
  if (!looksLikeJpeg(b)) return null;
  final density = _Density();
  var orientation = 1;
  var offset = 2;
  while (true) {
    if (b.u8(offset) != 0xFF) return null;
    while (b.u8(offset) == 0xFF) {
      offset++;
    }
    final marker = b.u8(offset);
    if (marker == null) return null;
    offset++;
    if (marker == 0x01 ||
        marker == 0xD8 ||
        (marker >= 0xD0 && marker <= 0xD7)) {
      continue;
    }
    if (marker == 0xDA || marker == 0xD9) return null;
    final length = b.u16be(offset);
    if (length == null || length < 2) return null;
    final start = offset + 2;
    final end = offset + length;
    if (end > b.length) return null;
    if (_isStartOfFrame(marker)) {
      if (length < 7) return null;
      final height = b.u16be(start + 1)!;
      final width = b.u16be(start + 3)!;
      if (width == 0 || height == 0) return null;
      return SniffedImage(
        type: ImageType.jpeg,
        width: width,
        height: height,
        orientation: orientation,
        dpiX: density.x,
        dpiY: density.y,
      );
    }
    if (marker == 0xE0) {
      _readJfif(b, start, end, density);
    } else if (marker == 0xE1 && b.matchesAscii(start, 'Exif\x00\x00')) {
      final exif = _readExif(b, start + 6, end);
      if (exif.orientation != null) orientation = exif.orientation!;
      density.exif(exif.dpiX, exif.dpiY);
    }
    offset = end;
  }
}

bool _isStartOfFrame(int m) =>
    m >= 0xC0 && m <= 0xCF && m != 0xC4 && m != 0xC8 && m != 0xCC;

final class _Density {
  double? _jfifX, _jfifY, _exifX, _exifY;

  double? get x => _jfifX ?? _exifX;
  double? get y => _jfifY ?? _exifY;

  void jfif(double x, double y) {
    _jfifX = x;
    _jfifY = y;
  }

  void exif(double? x, double? y) {
    if (x != null || y != null) {
      _exifX = x;
      _exifY = y;
    }
  }
}

void _readJfif(ByteView b, int start, int end, _Density density) {
  if (end - start < 14 || !b.matchesAscii(start, 'JFIF\x00')) return;
  final unit = b.u8(start + 7)!;
  final x = b.u16be(start + 8)!, y = b.u16be(start + 10)!;
  if (x == 0 || y == 0) return;
  switch (unit) {
    case 1:
      density.jfif(x.toDouble(), y.toDouble());
    case 2:
      density.jfif(x * 2.54, y * 2.54);
  }
}

const int _tagOrientation = 0x0112;
const int _tagXResolution = 0x011A;
const int _tagYResolution = 0x011B;
const int _tagResolutionUnit = 0x0128;
const int _typeShort = 3;
const int _typeRational = 5;

({int? orientation, double? dpiX, double? dpiY}) _readExif(
  ByteView b,
  int start,
  int end,
) {
  const none = (orientation: null, dpiX: null, dpiY: null);
  final bool big;
  if (b.matchesAscii(start, 'MM')) {
    big = true;
  } else if (b.matchesAscii(start, 'II')) {
    big = false;
  } else {
    return none;
  }
  if (end - start < 8 || b.u16(start + 2, bigEndian: big) != 42) return none;
  final ifdOffset = b.u32(start + 4, bigEndian: big)!;
  if (ifdOffset < 8 || ifdOffset > end - start - 2) return none;
  final ifd = start + ifdOffset;
  final count = b.u16(ifd, bigEndian: big)!;
  int? orientation, unit;
  double? xRes, yRes;
  double? rational(int entry) {
    final at = b.u32(entry + 8, bigEndian: big)!;
    if (at < 8 || at > end - start - 8) return null;
    final numerator = b.u32(start + at, bigEndian: big)!;
    final denominator = b.u32(start + at + 4, bigEndian: big)!;
    return denominator == 0 || numerator == 0 ? null : numerator / denominator;
  }

  for (var i = 0; i < count; i++) {
    final entry = ifd + 2 + 12 * i;
    if (entry + 12 > end) break;
    final tag = b.u16(entry, bigEndian: big)!;
    final type = b.u16(entry + 2, bigEndian: big)!;
    switch (tag) {
      case _tagOrientation when type == _typeShort:
        final v = b.u16(entry + 8, bigEndian: big)!;
        if (v >= 1 && v <= 8) orientation = v;
      case _tagXResolution when type == _typeRational:
        xRes = rational(entry);
      case _tagYResolution when type == _typeRational:
        yRes = rational(entry);
      case _tagResolutionUnit when type == _typeShort:
        unit = b.u16(entry + 8, bigEndian: big);
    }
  }
  final factor = switch (unit ?? 2) {
    2 => 1.0,
    3 => 2.54,
    _ => null,
  };
  return (
    orientation: orientation,
    dpiX: factor == null || xRes == null ? null : xRes * factor,
    dpiY: factor == null || yRes == null ? null : yRes * factor,
  );
}
