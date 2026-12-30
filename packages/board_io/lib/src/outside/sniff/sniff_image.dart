library;

import 'dart:typed_data';

import 'byte_view.dart';
import 'sniff_jpeg.dart';
import 'sniff_other.dart';
import 'sniff_png.dart';
import 'sniffed_image.dart';

SniffedImage? sniffImage(Uint8List bytes) {
  final b = ByteView(bytes);
  if (looksLikePng(b)) return sniffPng(b);
  if (looksLikeJpeg(b)) return sniffJpeg(b);
  return sniffGif(b) ??
      sniffWebp(b) ??
      sniffBmp(b) ??
      sniffTiff(b) ??
      sniffIsoImage(b);
}
