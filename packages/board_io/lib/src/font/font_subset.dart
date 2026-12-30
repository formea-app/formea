library;

import 'dart:typed_data';

import 'package:archive/archive.dart' show getAdler32;

import '../container/deflate.dart';
import 'font_tables.dart';
import 'kerning.dart';
import 'substitutions.dart';

Uint8List subsetFont(Uint8List font, Iterable<int> characters) {
  try {
    final tables = FontTables.open(font);
    if (tables == null) return font;
    final out = _subset(tables, {0x20, ...characters});
    return out.length < font.length ? out : font;
  } on RangeError {
    return font;
  } on FormatException {
    return font;
  }
}

Uint8List _subset(FontTables font, Set<int> characters) {
  final glyphOf = font.glyphsOf(characters.toList()..sort());
  final glyphs = {0, ...glyphOf.values};

  final gsub = font['GSUB'], gpos = font['GPOS'];
  final replaces = gsub != null && SubstitutionClosure(gsub, glyphs).run();
  final marks = characters.any(_isCombining);
  final kerning = gpos == null || marks ? null : kerningOf(gpos, glyphs);

  for (final queue = glyphs.toList(); queue.isNotEmpty;) {
    for (final part in font.componentsOf(queue.removeLast())) {
      if (glyphs.add(part)) queue.add(part);
    }
  }

  final (glyf, loca) = _outlines(font, glyphs);
  return _woff({
    for (final tag in const ['OS/2', 'cvt ', 'fpgm', 'gasp', 'name', 'prep'])
      if (font[tag] != null) tag: font.raw(tag),
    if (font['GDEF'] != null && (replaces || (gpos != null && kerning == null)))
      'GDEF': font.raw('GDEF'),
    if (replaces) 'GSUB': font.raw('GSUB'),
    if (gpos != null && kerning == null) 'GPOS': font.raw('GPOS'),
    if (kerning != null && kerning.isNotEmpty) 'kern': kernTable(kerning),
    'cmap': _cmap(glyphOf),
    'glyf': glyf,
    'head': _head(font),
    'hhea': font.raw('hhea'),
    'hmtx': _widths(font, glyphs),
    'loca': loca,
    'maxp': font.raw('maxp'),
    'post': _post(font),
  });
}

bool _isCombining(int c) =>
    (c >= 0x300 && c <= 0x36F) ||
    (c >= 0x1AB0 && c <= 0x1AFF) ||
    (c >= 0x1DC0 && c <= 0x1DFF) ||
    (c >= 0x20D0 && c <= 0x20FF);

(Uint8List, Uint8List) _outlines(FontTables font, Set<int> glyphs) {
  final glyf = BytesBuilder(copy: false);
  final loca = ByteData(4 * (font.glyphCount + 1));
  for (var g = 0; g < font.glyphCount; g++) {
    if (glyphs.contains(g)) {
      final outline = font.outline(g);
      glyf
        ..add(outline)
        ..add(Uint8List(-outline.length & 3));
    }
    loca.setUint32(4 * (g + 1), glyf.length);
  }
  return (glyf.takeBytes(), Uint8List.sublistView(loca));
}

Uint8List _widths(FontTables font, Set<int> glyphs) {
  final from = font.raw('hmtx');
  final out = Uint8List(from.length);
  final long = font['hhea']!.getUint16(34);
  void keep(int at, int length) => out.setRange(at, at + length, from, at);
  for (final g in glyphs) {
    if (g < long) {
      keep(4 * g, 4);
    } else {
      keep(4 * (long - 1), 4);
      keep(4 * long + 2 * (g - long), 2);
    }
  }
  return out;
}

Uint8List _head(FontTables font) {
  final head = Uint8List.fromList(font.raw('head'));
  ByteData.sublistView(head)
    ..setUint32(8, 0)
    ..setInt16(50, 1);
  return head;
}

Uint8List _post(FontTables font) {
  final out = Uint8List(32);
  final from = font['post'];
  if (from != null && from.lengthInBytes >= 32) {
    out.setRange(0, 32, Uint8List.sublistView(from));
  }
  ByteData.sublistView(out).setUint32(0, 0x00030000);
  return out;
}

Uint8List _cmap(Map<int, int> glyphOf) {
  final all = glyphOf.keys.toList()..sort();
  final basic = [
    for (final c in all)
      if (c < 0xFFFF) c,
  ];
  final n = basic.length + 1;
  final log = n.bitLength - 1, search = 2 << log;
  final low = ByteData(16 + 8 * n)
    ..setUint16(0, 4)
    ..setUint16(2, 16 + 8 * n)
    ..setUint16(6, 2 * n)
    ..setUint16(8, search)
    ..setUint16(10, log)
    ..setUint16(12, 2 * n - search);
  for (var i = 0; i < n; i++) {
    final last = i == n - 1;
    final c = last ? 0xFFFF : basic[i];
    low
      ..setUint16(14 + 2 * i, c)
      ..setUint16(16 + 2 * n + 2 * i, c)
      ..setUint16(16 + 4 * n + 2 * i, last ? 1 : (glyphOf[c]! - c) & 0xFFFF);
  }
  final full = basic.length < all.length;
  final high = ByteData(full ? 16 + 12 * all.length : 0);
  if (full) {
    high
      ..setUint16(0, 12)
      ..setUint32(4, high.lengthInBytes)
      ..setUint32(12, all.length);
    for (final (i, c) in all.indexed) {
      high
        ..setUint32(16 + 12 * i, c)
        ..setUint32(20 + 12 * i, c)
        ..setUint32(24 + 12 * i, glyphOf[c]!);
    }
  }
  final count = full ? 2 : 1, header = 4 + 8 * count;
  final head = ByteData(header)
    ..setUint16(2, count)
    ..setUint16(4, 3)
    ..setUint16(6, 1)
    ..setUint32(8, header);
  if (full) {
    head
      ..setUint16(12, 3)
      ..setUint16(14, 10)
      ..setUint32(16, header + low.lengthInBytes);
  }
  return (BytesBuilder(copy: false)
        ..add(Uint8List.sublistView(head))
        ..add(Uint8List.sublistView(low))
        ..add(Uint8List.sublistView(high)))
      .takeBytes();
}

int _checksum(Uint8List bytes) {
  var sum = 0;
  for (var i = 0; i < bytes.length; i++) {
    sum = (sum + (bytes[i] << (24 - 8 * (i & 3)))) & 0xFFFFFFFF;
  }
  return sum;
}

int _padded(int length) => (length + 3) & ~3;

Uint8List _woff(Map<String, Uint8List> tables) {
  final tags = tables.keys.toList()..sort();
  final n = tags.length, log = n.bitLength - 1, search = 16 << log;

  final plain = ByteData(12 + 16 * n)
    ..setUint32(0, 0x00010000)
    ..setUint16(4, n)
    ..setUint16(6, search)
    ..setUint16(8, log)
    ..setUint16(10, 16 * n - search);
  final sums = <String, int>{};
  var offset = plain.lengthInBytes, whole = 0;
  for (final (i, tag) in tags.indexed) {
    final t = tables[tag]!;
    final sum = sums[tag] = _checksum(t);
    whole += sum;
    for (var k = 0; k < 4; k++) {
      plain.setUint8(12 + 16 * i + k, tag.codeUnitAt(k));
    }
    plain
      ..setUint32(16 + 16 * i, sum)
      ..setUint32(20 + 16 * i, offset)
      ..setUint32(24 + 16 * i, t.length);
    offset += _padded(t.length);
  }
  whole += _checksum(Uint8List.sublistView(plain));
  ByteData.sublistView(
    tables['head']!,
  ).setUint32(8, (0xB1B0AFBA - whole) & 0xFFFFFFFF);

  final directory = ByteData(44 + 20 * n);
  final body = BytesBuilder(copy: false);
  for (final (i, tag) in tags.indexed) {
    final t = tables[tag]!;
    final packed = _zlib(t);
    final stored = packed.length < t.length ? packed : t;
    final at = 44 + 20 * i;
    for (var k = 0; k < 4; k++) {
      directory.setUint8(at + k, tag.codeUnitAt(k));
    }
    directory
      ..setUint32(at + 4, directory.lengthInBytes + body.length)
      ..setUint32(at + 8, stored.length)
      ..setUint32(at + 12, t.length)
      ..setUint32(at + 16, sums[tag]!);
    body
      ..add(stored)
      ..add(Uint8List(-stored.length & 3));
  }
  directory
    ..setUint32(0, 0x774F4646)
    ..setUint32(4, 0x00010000)
    ..setUint32(8, directory.lengthInBytes + body.length)
    ..setUint16(12, n)
    ..setUint32(16, offset)
    ..setUint16(20, 1);
  return (BytesBuilder(copy: false)
        ..add(Uint8List.sublistView(directory))
        ..add(body.takeBytes()))
      .takeBytes();
}

Uint8List _zlib(Uint8List bytes) {
  final tail = ByteData(4)..setUint32(0, getAdler32(bytes));
  return (BytesBuilder(copy: false)
        ..add(const [0x78, 0x9C])
        ..add(deflateRaw(bytes))
        ..add(Uint8List.sublistView(tail)))
      .takeBytes();
}
