library;

import 'byte_view.dart';
import 'sniffed_image.dart';

SniffedImage? sniffGif(ByteView b) {
  if (!b.matchesAscii(0, 'GIF87a') && !b.matchesAscii(0, 'GIF89a')) {
    return null;
  }
  if (!b.has(6, 7)) return null;
  final width = b.u16le(6)!, height = b.u16le(8)!;
  if (width == 0 || height == 0) return null;
  return SniffedImage(type: ImageType.gif, width: width, height: height);
}

SniffedImage? sniffWebp(ByteView b) {
  if (!b.matchesAscii(0, 'RIFF') || !b.matchesAscii(8, 'WEBP')) return null;
  final int width, height;
  switch (b.fourCc(12)) {
    case 'VP8 ':
      if (!b.matches(23, const [0x9D, 0x01, 0x2A]) || !b.has(26, 4)) {
        return null;
      }
      width = b.u16le(26)! & 0x3FFF;
      height = b.u16le(28)! & 0x3FFF;
    case 'VP8L':
      if (b.u8(20) != 0x2F || !b.has(21, 4)) return null;
      final bits = b.u32le(21)!;
      width = (bits & 0x3FFF) + 1;
      height = ((bits >> 14) & 0x3FFF) + 1;
    case 'VP8X':
      if (!b.has(24, 6)) return null;
      width = b.u24le(24)! + 1;
      height = b.u24le(27)! + 1;
    default:
      return null;
  }
  if (width == 0 || height == 0) return null;
  return SniffedImage(type: ImageType.webp, width: width, height: height);
}

const Set<int> _bmpHeaderSizes = {12, 40, 52, 56, 64, 108, 124};

SniffedImage? sniffBmp(ByteView b) =>
    b.matchesAscii(0, 'BM') && _bmpHeaderSizes.contains(b.u32le(14))
    ? const SniffedImage(type: ImageType.bmp)
    : null;

SniffedImage? sniffTiff(ByteView b) =>
    b.matches(0, const [0x49, 0x49, 0x2A, 0x00]) ||
        b.matches(0, const [0x4D, 0x4D, 0x00, 0x2A])
    ? const SniffedImage(type: ImageType.tiff)
    : null;

const Set<String> _avifBrands = {'avif', 'avis'};
const Set<String> _heicBrands = {
  'heic',
  'heix',
  'hevc',
  'hevx',
  'heim',
  'heis',
  'hevm',
  'hevs',
};

const Set<String> _heifBrands = {'mif1', 'msf1'};

const int _maxBrands = 64;

SniffedImage? sniffIsoImage(ByteView b) {
  if (!b.matchesAscii(4, 'ftyp')) return null;
  final size = b.u32be(0);
  if (size == null || size < 16) return null;
  final major = b.fourCc(8);
  if (major == null) return null;
  final brands = <String>{major};
  final end = size < b.length ? size : b.length;
  for (var i = 0, at = 16; i < _maxBrands && at + 4 <= end; i++, at += 4) {
    brands.add(b.fourCc(at)!);
  }
  if (brands.any(_avifBrands.contains)) {
    return const SniffedImage(type: ImageType.avif);
  }
  if (brands.any(_heicBrands.contains) || _heifBrands.contains(major)) {
    return const SniffedImage(type: ImageType.heic);
  }
  return null;
}
