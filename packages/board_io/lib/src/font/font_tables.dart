library;

import 'dart:typed_data';

final class FontTables {
  FontTables._(this.bytes, this._directory);

  static FontTables? open(Uint8List bytes) {
    if (bytes.length < 12) return null;
    final d = ByteData.sublistView(bytes);
    final version = d.getUint32(0);
    if (version != 0x00010000 && version != 0x74727565) return null;
    final dir = <String, ByteData>{};
    final count = d.getUint16(4);
    for (var i = 0; i < count; i++) {
      final at = 12 + 16 * i;
      final tag = String.fromCharCodes(bytes, at, at + 4);
      final offset = d.getUint32(at + 8), length = d.getUint32(at + 12);
      dir[tag] = ByteData.sublistView(bytes, offset, offset + length);
    }
    const needed = ['cmap', 'glyf', 'head', 'hhea', 'hmtx', 'loca', 'maxp'];
    if (needed.any((t) => !dir.containsKey(t))) return null;
    return FontTables._(bytes, dir);
  }

  final Uint8List bytes;

  final Map<String, ByteData> _directory;

  ByteData? operator [](String tag) => _directory[tag];

  Uint8List raw(String tag) => Uint8List.sublistView(_directory[tag]!);

  late final int glyphCount = _directory['maxp']!.getUint16(4);

  late final bool _longLoca = _directory['head']!.getInt16(50) != 0;

  int _loca(int i) {
    final loca = _directory['loca']!;
    return _longLoca ? loca.getUint32(4 * i) : 2 * loca.getUint16(2 * i);
  }

  Uint8List outline(int glyph) {
    final from = _loca(glyph), to = _loca(glyph + 1);
    return Uint8List.sublistView(_directory['glyf']!, from, to);
  }

  List<int> componentsOf(int glyph) {
    final data = ByteData.sublistView(outline(glyph));
    if (data.lengthInBytes < 10 || data.getInt16(0) >= 0) return const [];
    final out = <int>[];
    var at = 10;
    while (true) {
      final flags = data.getUint16(at);
      out.add(data.getUint16(at + 2));
      at += 4 + (flags & 0x0001 != 0 ? 4 : 2);
      if (flags & 0x0008 != 0) {
        at += 2;
      } else if (flags & 0x0040 != 0) {
        at += 4;
      } else if (flags & 0x0080 != 0) {
        at += 8;
      }
      if (flags & 0x0020 == 0) return out;
    }
  }

  Map<int, int> glyphsOf(Iterable<int> characters) {
    final cmap = _directory['cmap']!;
    final glyphOf = _characterMap(cmap);
    if (glyphOf == null) throw const FormatException('no Unicode cmap');
    return {
      for (final c in characters)
        if (glyphOf(c) case final g when g > 0 && g < glyphCount) c: g,
    };
  }

  static int Function(int)? _characterMap(ByteData cmap) {
    int Function(int)? basic, full;
    final count = cmap.getUint16(2);
    for (var i = 0; i < count; i++) {
      final platform = cmap.getUint16(4 + 8 * i);
      if (platform != 0 && platform != 3) continue;
      final sub = ByteData.sublistView(cmap, cmap.getUint32(8 + 8 * i));
      switch (sub.getUint16(0)) {
        case 4:
          basic ??= (c) => _format4(sub, c);
        case 12:
          full ??= (c) => _format12(sub, c);
      }
    }
    return full ?? basic;
  }

  static int _format4(ByteData t, int c) {
    if (c > 0xFFFF) return 0;
    final segments = t.getUint16(6) ~/ 2;
    final ends = 14, starts = ends + 2 * segments + 2;
    final deltas = starts + 2 * segments, ranges = deltas + 2 * segments;
    for (var i = 0; i < segments; i++) {
      if (t.getUint16(ends + 2 * i) < c) continue;
      final start = t.getUint16(starts + 2 * i);
      if (start > c) return 0;
      final delta = t.getUint16(deltas + 2 * i);
      final range = t.getUint16(ranges + 2 * i);
      if (range == 0) return (c + delta) & 0xFFFF;
      final g = t.getUint16(ranges + 2 * i + range + 2 * (c - start));
      return g == 0 ? 0 : (g + delta) & 0xFFFF;
    }
    return 0;
  }

  static int _format12(ByteData t, int c) {
    final groups = t.getUint32(12);
    for (var i = 0; i < groups; i++) {
      final at = 16 + 12 * i;
      if (t.getUint32(at + 4) < c) continue;
      final start = t.getUint32(at);
      return start > c ? 0 : t.getUint32(at + 8) + c - start;
    }
    return 0;
  }
}
