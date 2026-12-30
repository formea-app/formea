library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_io/src/stencil/stencil_source.dart';
import 'package:test/test.dart';

void main() {
  test('zip reading skips folders, debris and non-SVG files', () {
    final zip = _storedZip({
      'set/a.svg': '<svg viewBox="0 0 1 1"/>',
      '__MACOSX/set/._a.svg': 'junk',
      'set/.hidden.svg': 'junk',
      'set/readme.txt': 'text',
    });
    final files = readStencilZip(zip);
    expect(files.map((f) => f.path), ['set/a.svg']);
    expect(
      () => readStencilZip(Uint8List.fromList([1, 2, 3])),
      throwsA(isA<StencilSourceException>()),
    );
  });

  test('names that are SVG sources', () {
    expect(isStencilSourcePath('a/b/icon.svg'), isTrue);
    expect(isStencilSourcePath('a/b/ICON.SVG'), isTrue);
    expect(isStencilSourcePath('__MACOSX/a/._icon.svg'), isFalse);
    expect(isStencilSourcePath('a/.icon.svg'), isFalse);
    expect(isStencilSourcePath('a/icon.png'), isFalse);
  });
}

Uint8List _storedZip(Map<String, String> entries) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  void u16(BytesBuilder b, int v) => b.add([v & 0xFF, v >> 8 & 0xFF]);
  void u32(BytesBuilder b, int v) =>
      b.add([v & 0xFF, v >> 8 & 0xFF, v >> 16 & 0xFF, v >> 24 & 0xFF]);
  for (final e in entries.entries) {
    final name = utf8.encode(e.key);
    final data = utf8.encode(e.value);
    final crc = _crc32(data);
    final offset = out.length;
    u32(out, 0x04034B50);
    u16(out, 20);
    u16(out, 0);
    u16(out, 0);
    u16(out, 0);
    u16(out, 0);
    u32(out, crc);
    u32(out, data.length);
    u32(out, data.length);
    u16(out, name.length);
    u16(out, 0);
    out
      ..add(name)
      ..add(data);
    u32(central, 0x02014B50);
    u16(central, 20);
    u16(central, 20);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u32(central, crc);
    u32(central, data.length);
    u32(central, data.length);
    u16(central, name.length);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u32(central, 0);
    u32(central, offset);
    central.add(name);
  }
  final cdOffset = out.length;
  final cd = central.takeBytes();
  out.add(cd);
  u32(out, 0x06054B50);
  u16(out, 0);
  u16(out, 0);
  u16(out, entries.length);
  u16(out, entries.length);
  u32(out, cd.length);
  u32(out, cdOffset);
  u16(out, 0);
  return out.takeBytes();
}

int _crc32(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final b in data) {
    crc ^= b;
    for (var k = 0; k < 8; k++) {
      crc = crc & 1 != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}
