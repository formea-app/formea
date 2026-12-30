library;

import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;

import '../container/deflate.dart';

Uint8List gzipPack(Uint8List bytes) {
  final body = deflateRaw(bytes);
  final crc = getCrc32(bytes);
  final size = bytes.length & 0xFFFFFFFF;
  final out = BytesBuilder(copy: false)
    ..add(const [0x1F, 0x8B, 8, 0, 0, 0, 0, 0, 0, 0xFF])
    ..add(body)
    ..add(_le32(crc))
    ..add(_le32(size));
  return out.toBytes();
}

Uint8List gunzipPack(Uint8List bytes, {required int maxOutput}) {
  if (bytes.length < 18 || bytes[0] != 0x1F || bytes[1] != 0x8B) {
    throw const FormatException('not a gzip stream');
  }
  if (bytes[2] != 8) throw const FormatException('gzip: unknown method');
  final flags = bytes[3];
  var p = 10;
  if (flags & 0x04 != 0) {
    if (p + 2 > bytes.length) throw const FormatException('gzip: truncated');
    p += 2 + (bytes[p] | bytes[p + 1] << 8);
  }
  for (final bit in const [0x08, 0x10]) {
    if (flags & bit == 0) continue;
    while (p < bytes.length && bytes[p] != 0) {
      p++;
    }
    p++;
  }
  if (flags & 0x02 != 0) p += 2;
  if (p + 8 > bytes.length) throw const FormatException('gzip: truncated');
  final Uint8List out;
  try {
    out = inflateRaw(
      Uint8List.sublistView(bytes, p, bytes.length - 8),
      maxOutput: maxOutput,
    );
  } on InflateException catch (e) {
    throw FormatException(
      e.overLimit ? 'pack larger than $maxOutput bytes' : 'damaged pack',
    );
  }
  final t = bytes.length - 8;
  final crc = _u32(bytes, t);
  final size = _u32(bytes, t + 4);
  if (crc != getCrc32(out) || size != (out.length & 0xFFFFFFFF)) {
    throw const FormatException('gzip: checksum mismatch');
  }
  return out;
}

List<int> _le32(int v) => [
  v & 0xFF,
  (v >> 8) & 0xFF,
  (v >> 16) & 0xFF,
  (v >> 24) & 0xFF,
];

int _u32(Uint8List b, int p) =>
    (b[p] | b[p + 1] << 8 | b[p + 2] << 16) + b[p + 3] * 0x1000000;
