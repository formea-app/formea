library;

import 'dart:typed_data';

extension type const ByteView(Uint8List bytes) {
  int get length => bytes.length;

  bool has(int offset, int count) =>
      offset >= 0 && count >= 0 && offset <= bytes.length - count;

  int? u8(int offset) => has(offset, 1) ? bytes[offset] : null;

  int? u16be(int offset) =>
      has(offset, 2) ? (bytes[offset] << 8) | bytes[offset + 1] : null;

  int? u16le(int offset) =>
      has(offset, 2) ? bytes[offset] | (bytes[offset + 1] << 8) : null;

  int? u24le(int offset) => has(offset, 3)
      ? bytes[offset] | (bytes[offset + 1] << 8) | (bytes[offset + 2] << 16)
      : null;

  int? u32be(int offset) => has(offset, 4)
      ? (bytes[offset] << 24 |
                bytes[offset + 1] << 16 |
                bytes[offset + 2] << 8 |
                bytes[offset + 3]) &
            0xFFFFFFFF
      : null;

  int? u32le(int offset) => has(offset, 4)
      ? (bytes[offset] |
                bytes[offset + 1] << 8 |
                bytes[offset + 2] << 16 |
                bytes[offset + 3] << 24) &
            0xFFFFFFFF
      : null;

  int? u16(int offset, {required bool bigEndian}) =>
      bigEndian ? u16be(offset) : u16le(offset);

  int? u32(int offset, {required bool bigEndian}) =>
      bigEndian ? u32be(offset) : u32le(offset);

  bool matches(int offset, List<int> signature) {
    if (!has(offset, signature.length)) return false;
    for (var i = 0; i < signature.length; i++) {
      if (bytes[offset + i] != signature[i]) return false;
    }
    return true;
  }

  bool matchesAscii(int offset, String text) => matches(offset, text.codeUnits);

  String? fourCc(int offset) =>
      has(offset, 4) ? String.fromCharCodes(bytes, offset, offset + 4) : null;
}
