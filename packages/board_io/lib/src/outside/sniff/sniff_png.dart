library;

import 'byte_view.dart';
import 'sniffed_image.dart';

const List<int> _signature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

const double _metresPerInch = 0.0254;

bool looksLikePng(ByteView b) => b.matches(0, _signature);

SniffedImage? sniffPng(ByteView b) {
  if (!looksLikePng(b)) return null;
  if (b.u32be(8) != 13 || !b.matchesAscii(12, 'IHDR') || !b.has(8, 25)) {
    return null;
  }
  final width = b.u32be(16)!;
  final height = b.u32be(20)!;
  if (width == 0 || height == 0 || width > 0x7FFFFFFF || height > 0x7FFFFFFF) {
    return null;
  }
  double? dpiX, dpiY;
  var offset = 33;
  while (b.has(offset, 8)) {
    final length = b.u32be(offset)!;
    final type = b.fourCc(offset + 4)!;
    if (type == 'IDAT' || type == 'IEND') break;
    if (length > b.length - offset - 12) break;
    if (type == 'pHYs' && length >= 9 && b.u8(offset + 16) == 1) {
      final x = b.u32be(offset + 8)!, y = b.u32be(offset + 12)!;
      if (x > 0 && y > 0) {
        dpiX = x * _metresPerInch;
        dpiY = y * _metresPerInch;
      }
    }
    offset += 12 + length;
  }
  return SniffedImage(
    type: ImageType.png,
    width: width,
    height: height,
    dpiX: dpiX,
    dpiY: dpiY,
  );
}
