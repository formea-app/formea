library;

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
// ignore_for_file: implementation_imports
import 'package:pdf/src/pdf/format/array.dart';
import 'package:pdf/src/pdf/format/dict.dart';
import 'package:pdf/src/pdf/format/num.dart';
import 'package:pdf/src/pdf/format/string.dart';
import 'package:pdf/src/pdf/obj/object.dart';
import 'package:pdf/src/pdf/obj/object_stream.dart';

const int _advance = 500;

const int _ascent = 800, _descent = -200;

const int _maxCodes = 0xFFFF;

const int _mapBlock = 100;

final class HiddenTextFont extends PdfFont {
  HiddenTextFont(PdfDocument pdfDocument)
    : super.create(pdfDocument, subtype: '/Type0') {
    _file = PdfObjectStream(pdfDocument, isBinary: true);
    _glyphs = PdfObjectStream(pdfDocument, isBinary: true);
    _unicode = PdfObjectStream(pdfDocument);
    _descriptor = PdfObject<PdfDict>(pdfDocument, params: PdfDict());
  }

  late final PdfObjectStream _file, _glyphs, _unicode;
  late final PdfObject<PdfDict> _descriptor;

  final Map<int, int> _codes = {};

  @override
  String get fontName => 'HiddenText';

  @override
  double get ascent => _ascent / 1000;

  @override
  double get descent => _descent / 1000;

  @override
  int get unitsPerEm => 1000;

  @override
  bool isRuneSupported(int charCode) => true;

  @override
  PdfFontMetrics glyphMetrics(int charCode) => PdfFontMetrics(
    left: 0,
    top: descent,
    right: _advance / 1000,
    bottom: ascent,
  );

  double widthOf(String text) => text.runes.length * _advance / 1000;

  @override
  void putText(PdfStream stream, String text) {
    stream.putString('<');
    for (final rune in text.runes) {
      final known = _codes[rune];
      if (known == null && _codes.length >= _maxCodes) continue;
      stream.putString(_hex(known ?? (_codes[rune] = _codes.length + 1)));
    }
    stream.putString('>');
  }

  @override
  void prepare() {
    super.prepare();
    final file = boxGlyphFont();
    _file.buf.putBytes(file);
    _file.params['/Length1'] = PdfNum(file.length);
    _glyphs.buf.putBytes(Uint8List((_codes.length + 1) * 2));
    _unicode.buf.putString(_characterMap());
    final name = PdfName('/$fontName');
    _descriptor.params
      ..['/Type'] = const PdfName('/FontDescriptor')
      ..['/FontName'] = name
      ..['/Flags'] = const PdfNum(4)
      ..['/FontBBox'] = PdfArray.fromNum([0, _descent, _advance, _ascent])
      ..['/ItalicAngle'] = const PdfNum(0)
      ..['/Ascent'] = const PdfNum(_ascent)
      ..['/Descent'] = const PdfNum(_descent)
      ..['/CapHeight'] = const PdfNum(_ascent)
      ..['/StemV'] = const PdfNum(80)
      ..['/FontFile2'] = _file.ref();
    params
      ..['/BaseFont'] = name
      ..['/Encoding'] = const PdfName('/Identity-H')
      ..['/ToUnicode'] = _unicode.ref()
      ..['/DescendantFonts'] = PdfArray([
        PdfDict.values({
          '/Type': const PdfName('/Font'),
          '/Subtype': const PdfName('/CIDFontType2'),
          '/BaseFont': name,
          '/CIDSystemInfo': PdfDict.values({
            '/Registry': PdfString.fromString('Adobe'),
            '/Ordering': PdfString.fromString('Identity'),
            '/Supplement': const PdfNum(0),
          }),
          '/FontDescriptor': _descriptor.ref(),
          '/DW': const PdfNum(_advance),
          '/CIDToGIDMap': _glyphs.ref(),
        }),
      ]);
  }

  String _characterMap() {
    final out = StringBuffer(
      '/CIDInit /ProcSet findresource begin\n'
      '12 dict begin\n'
      'begincmap\n'
      '/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> '
      'def\n'
      '/CMapName /Adobe-Identity-UCS def\n'
      '/CMapType 2 def\n'
      '1 begincodespacerange\n<0000> <FFFF>\nendcodespacerange\n',
    );
    final entries = _codes.entries.toList();
    for (var i = 0; i < entries.length; i += _mapBlock) {
      final block = entries.skip(i).take(_mapBlock).toList();
      out.write('${block.length} beginbfchar\n');
      for (final MapEntry(key: rune, value: code) in block) {
        final units = String.fromCharCode(rune).codeUnits.map(_hex).join();
        out.write('<${_hex(code)}> <$units>\n');
      }
      out.write('endbfchar\n');
    }
    out.write(
      'endcmap\nCMapName currentdict /CMap defineresource pop\nend\nend',
    );
    return out.toString();
  }

  static String _hex(int v) =>
      v.toRadixString(16).toUpperCase().padLeft(4, '0');
}

Uint8List boxGlyphFont() {
  final head = ByteData(54)
    ..setUint32(0, 0x00010000)
    ..setUint32(4, 0x00010000)
    ..setUint32(12, 0x5F0F3CF5)
    ..setUint16(18, 1000)
    ..setInt16(38, _descent)
    ..setInt16(40, _advance)
    ..setInt16(42, _ascent)
    ..setUint16(46, 8)
    ..setInt16(48, 2);
  final hhea = ByteData(36)
    ..setUint32(0, 0x00010000)
    ..setInt16(4, _ascent)
    ..setInt16(6, _descent)
    ..setUint16(10, _advance)
    ..setInt16(18, 1)
    ..setUint16(34, 1);
  final maxp = ByteData(32)
    ..setUint32(0, 0x00010000)
    ..setUint16(4, 1)
    ..setUint16(6, 4)
    ..setUint16(8, 1)
    ..setUint16(14, 1);
  final hmtx = ByteData(4)..setUint16(0, _advance);
  final cmap = ByteData(36)
    ..setUint16(2, 1)
    ..setUint16(4, 3)
    ..setUint16(6, 1)
    ..setUint32(8, 12)
    ..setUint16(12, 4)
    ..setUint16(14, 24)
    ..setUint16(18, 2)
    ..setUint16(20, 2)
    ..setUint16(26, 0xFFFF)
    ..setUint16(30, 0xFFFF)
    ..setUint16(32, 1);
  final post = ByteData(32)..setUint32(0, 0x00030000);
  final glyf = ByteData(36)
    ..setInt16(0, 1)
    ..setInt16(4, _descent)
    ..setInt16(6, _advance)
    ..setInt16(8, _ascent)
    ..setUint16(10, 3);
  for (var i = 0; i < 4; i++) {
    glyf.setUint8(14 + i, 1);
  }
  glyf
    ..setInt16(22, _advance)
    ..setInt16(26, _descent)
    ..setInt16(28, _ascent - _descent)
    ..setInt16(30, 0)
    ..setInt16(32, _descent - _ascent);
  final loca = ByteData(4)..setUint16(2, glyf.lengthInBytes ~/ 2);
  final tables = <(String, Uint8List)>[
    ('cmap', cmap.buffer.asUint8List()),
    ('glyf', glyf.buffer.asUint8List()),
    ('head', head.buffer.asUint8List()),
    ('hhea', hhea.buffer.asUint8List()),
    ('hmtx', hmtx.buffer.asUint8List()),
    ('loca', loca.buffer.asUint8List()),
    ('maxp', maxp.buffer.asUint8List()),
    ('post', post.buffer.asUint8List()),
  ];
  var offset = 12 + 16 * tables.length;
  final directory = ByteData(offset)
    ..setUint32(0, 0x00010000)
    ..setUint16(4, tables.length)
    ..setUint16(6, 128)
    ..setUint16(8, 3)
    ..setUint16(10, 16 * tables.length - 128);
  final body = BytesBuilder();
  var at = 12, headAt = 0;
  for (final (tag, data) in tables) {
    if (tag == 'head') headAt = offset;
    for (var i = 0; i < 4; i++) {
      directory.setUint8(at + i, tag.codeUnitAt(i));
    }
    directory
      ..setUint32(at + 4, _checksum(data))
      ..setUint32(at + 8, offset)
      ..setUint32(at + 12, data.length);
    final padded = Uint8List((data.length + 3) & ~3)..setAll(0, data);
    body.add(padded);
    offset += padded.length;
    at += 16;
  }
  final font =
      (BytesBuilder()
            ..add(directory.buffer.asUint8List())
            ..add(body.takeBytes()))
          .takeBytes();
  ByteData.sublistView(
    font,
  ).setUint32(headAt + 8, (0xB1B0AFBA - _checksum(font)) & 0xFFFFFFFF);
  return font;
}

int _checksum(Uint8List data) {
  var sum = 0;
  for (var i = 0; i < data.length; i += 4) {
    var word = 0;
    for (var j = 0; j < 4; j++) {
      word = word * 256 + (i + j < data.length ? data[i + j] : 0);
    }
    sum = (sum + word) & 0xFFFFFFFF;
  }
  return sum;
}
