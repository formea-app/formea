import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:board_io/board_io.dart';
import 'package:board_io/src/font/font_subset.dart';
import 'package:board_io/src/font/font_tables.dart';
import 'package:board_io/src/font/kerning.dart';
import 'package:board_io/src/font/substitutions.dart';
import 'package:test/test.dart';

import 'support.dart';

Uint8List _bundled(String name) =>
    File('../board_view/assets/fonts/$name.ttf').readAsBytesSync();

Uint8List _unpacked(Uint8List woff) {
  final d = ByteData.sublistView(woff);
  expect(d.getUint32(0), 0x774F4646);
  expect(d.getUint32(8), woff.length);
  final n = d.getUint16(12);
  final out = BytesBuilder();
  final head = ByteData(12 + 16 * n)
    ..setUint32(0, d.getUint32(4))
    ..setUint16(4, n);
  final body = BytesBuilder();
  for (var i = 0; i < n; i++) {
    final at = 44 + 20 * i;
    final offset = d.getUint32(at + 4), packed = d.getUint32(at + 8);
    final length = d.getUint32(at + 12);
    final stored = Uint8List.sublistView(woff, offset, offset + packed);
    final table = packed == length
        ? stored
        : Uint8List.fromList(zlib.decode(stored));
    expect(table, hasLength(length));
    head
      ..setUint32(12 + 16 * i, d.getUint32(at))
      ..setUint32(20 + 16 * i, 12 + 16 * n + body.length)
      ..setUint32(24 + 16 * i, length);
    body
      ..add(table)
      ..add(Uint8List(-length & 3));
  }
  expect(d.getUint32(16), head.lengthInBytes + body.length);
  out
    ..add(Uint8List.sublistView(head))
    ..add(body.toBytes());
  return out.toBytes();
}

int _width(FontTables f, int glyph) {
  final long = f['hhea']!.getUint16(34);
  return f['hmtx']!.getUint16(4 * (glyph < long ? glyph : long - 1));
}

void main() {
  const faces = [
    'Inter-Regular',
    'Inter-BoldItalic',
    'Caveat-Regular',
    'JetBrainsMono-Regular',
  ];

  group('a subset', () {
    for (final face in faces) {
      test('of $face draws its characters as the whole font does', () {
        final font = _bundled(face);
        const text = 'Año — Thevenin: 3 × 4 = 12 Ω, fi AV To';
        final small = subsetFont(font, text.runes);
        expect(small.length, lessThan(font.length ~/ 6));

        final whole = FontTables.open(font)!;
        final part = FontTables.open(_unpacked(small))!;
        final was = whole.glyphsOf(text.runes), now = part.glyphsOf(text.runes);
        expect(now, was);
        expect(was, isNotEmpty);
        for (final g in was.values) {
          expect(
            part.outline(g).take(whole.outline(g).length),
            whole.outline(g),
          );
          expect(_width(part, g), _width(whole, g));
          for (final c in whole.componentsOf(g)) {
            expect(part.outline(c), isNotEmpty, reason: 'part $c of $g');
          }
        }
      });
    }

    test('does not have what the text does not use', () {
      final part = FontTables.open(
        _unpacked(subsetFont(_bundled('Inter-Regular'), 'abc'.runes)),
      )!;
      expect(part.glyphsOf('xyz'.runes), isEmpty);
      final drawn = [
        for (var g = 0; g < part.glyphCount; g++)
          if (part.outline(g).isNotEmpty) g,
      ];
      expect(drawn, hasLength(4));
    });

    test('of a few letters is a few kilobytes', () {
      final size = subsetFont(
        _bundled('Inter-Regular'),
        'Browser Server Database HTTPS'.runes,
      ).length;
      expect(size, lessThan(9000));
    });

    test('is the same every time', () {
      final font = _bundled('Caveat-Regular');
      expect(
        subsetFont(font, 'hello'.runes),
        subsetFont(font, 'olleh'.runes.toList()),
      );
    });
  });

  group('the look of the text is kept', () {
    test('the glyphs a letter becomes next to others are there', () {
      final font = _bundled('JetBrainsMono-Regular');
      final whole = FontTables.open(font)!;
      final glyphs = {...whole.glyphsOf('=>'.runes).values};
      final typed = {...glyphs};
      expect(SubstitutionClosure(whole['GSUB']!, glyphs).run(), isTrue);
      final joined = glyphs.difference(typed);
      expect(joined, isNotEmpty);

      final part = FontTables.open(_unpacked(subsetFont(font, '=>'.runes)))!;
      expect(part['GSUB'], isNotNull);
      for (final g in joined) {
        expect(part.outline(g).take(whole.outline(g).length), whole.outline(g));
      }
    });

    test('and nothing is carried for text that is never replaced', () {
      final part = FontTables.open(
        _unpacked(subsetFont(_bundled('Inter-Regular'), 'Hola'.runes)),
      )!;
      expect(part['GSUB'], isNull);
      expect(part['GDEF'], isNull);
    });

    test('the spacing of pairs moves to a small table', () {
      final font = _bundled('Inter-Regular');
      final whole = FontTables.open(font)!;
      final g = whole.glyphsOf('AVo'.runes);
      final pairs = kerningOf(whole['GPOS']!, {...g.values})!;
      final av = g[0x41]! << 16 | g[0x56]!;
      expect(pairs[av], isNegative);

      final part = FontTables.open(_unpacked(subsetFont(font, 'AVo'.runes)))!;
      expect(part['GPOS'], isNull);
      final kern = part['kern']!;
      expect(
        kern.getUint16(10),
        kerningOf(whole['GPOS']!, {
          0,
          ...g.values,
          ...whole.glyphsOf([0x20]).values,
        })!.length,
      );
      expect(kern.lengthInBytes, 18 + 6 * kern.getUint16(10));
      final listed = {
        for (var i = 0; i < kern.getUint16(10); i++)
          kern.getUint32(18 + 6 * i): kern.getInt16(22 + 6 * i),
      };
      expect(listed[av], pairs[av]);
      expect(listed.keys, orderedEquals(listed.keys.toList()..sort()));
    });

    test('an accent on its own keeps the table that places it', () {
      final part = FontTables.open(
        _unpacked(subsetFont(_bundled('Inter-Regular'), 'e\u0301'.runes)),
      )!;
      expect(part['GPOS'], isNotNull);
      expect(part['GDEF'], isNotNull);
    });
  });

  group('a font it cannot take apart is embedded whole', () {
    test('not a font, a CFF font, a web font', () {
      for (final bytes in [
        Uint8List(0),
        Uint8List.fromList([1, 2, 3]),
        Uint8List.fromList(ascii.encode('OTTO this is not glyf')),
        Uint8List.fromList(ascii.encode('wOF2 already a web font')),
      ]) {
        expect(subsetFont(bytes, 'a'.runes), same(bytes));
      }
    });

    test('a file cut or damaged anywhere never throws', () {
      final font = _bundled('Caveat-Regular');
      for (var cut = 0; cut < font.length; cut += font.length ~/ 37) {
        final part = Uint8List.sublistView(font, 0, cut);
        expect(subsetFont(part, 'a'.runes).length, lessThanOrEqualTo(cut));
      }
      for (var at = 0; at < 4000; at += 97) {
        final bad = Uint8List.fromList(font)..fillRange(at, at + 4, 0xFF);
        subsetFont(bad, 'Hola fi 12'.runes);
      }
    });
  });

  test('an SVG of three shapes with its fonts is under 100 KB', () {
    ExportFont face(String family, String file, {bool bold = false}) =>
        ExportFont(family: family, bytes: _bundled(file), bold: bold);
    final svg = SvgExporter.export(
      sceneOf(threeShapes()),
      threeShapesPage,
      fonts: [
        face('Inter', 'Inter-Regular'),
        face('Inter', 'Inter-SemiBold'),
        face('Inter', 'Inter-Bold', bold: true),
        face('Caveat', 'Caveat-Regular'),
        face('JetBrains Mono', 'JetBrainsMono-Regular'),
      ],
    );
    expect('@font-face'.allMatches(svg), hasLength(1));
    expect(utf8.encode(svg).length, lessThan(20000));
  });
}
