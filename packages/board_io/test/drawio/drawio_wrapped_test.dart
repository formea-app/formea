import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/container/deflate.dart';
import 'package:test/test.dart';

import 'support.dart';

Uint8List _file(String name) => File('test/fixtures/$name').readAsBytesSync();

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

const List<int> _signature = [137, 80, 78, 71, 13, 10, 26, 10];

Uint8List _png(List<(String, List<int>)> chunks) {
  final out = BytesBuilder()..add(_signature);
  for (final (type, data) in chunks) {
    out
      ..add((ByteData(4)..setUint32(0, data.length)).buffer.asUint8List())
      ..add(latin1.encode(type))
      ..add(data)
      ..add(const [0, 0, 0, 0]);
  }
  return out.toBytes();
}

const String _model =
    '<mxGraphModel><root><mxCell id="0"/><mxCell id="1" parent="0"/>'
    '<mxCell id="a" value="A + b" vertex="1" parent="1"><mxGeometry width="10" '
    'height="10" as="geometry"/></mxCell></root></mxGraphModel>';

void main() {
  for (final name in ['wrapped.drawio.svg', 'wrapped.drawio.png']) {
    test('$name opens as the diagram it carries', () {
      final text = DrawioImporter.textIn(_file(name));
      expect(text, isNotNull);
      final result = importXml(text!);
      expect(result.document.pages.single.name, 'Wrapped');
      expect(
        result.document.shapeWithText('Café & té').shape,
        'basic.roundRect',
      );
      expect(result.document.shapeWithText('100 % + 1').shape, 'basic.ellipse');
      expect(
        result.document.connectorWithText('sí').from,
        isA<BoundEndpoint>(),
      );
      expect(result.warnings, isEmpty);
    });
  }

  test('a plain draw.io file is its own text', () {
    final text = DrawioImporter.textIn(_file('basic.drawio'));
    expect(text, fixture('basic.drawio'));
  });

  test('an SVG text is recognised and imported as it is', () {
    final svg = fixture('wrapped.drawio.svg');
    expect(DrawioImporter.looksLikeDrawio(svg), isTrue);
    expect(importXml(svg).document.all<ShapeNode>(), hasLength(2));
  });

  group('the ways a PNG has carried it', () {
    final encoded = Uri.encodeComponent(_model);
    final deflated = deflateRaw(_bytes(encoded));
    List<int> key(String k) => [...latin1.encode(k), 0];
    final ways = <String, (String, List<int>)>{
      'tEXt': ('tEXt', [...key('mxfile'), ...latin1.encode(encoded)]),
      'tEXt, not encoded': (
        'tEXt',
        [...key('mxGraphModel'), ...latin1.encode(_model)],
      ),
      'zTXt, raw': ('zTXt', [...key('mxGraphModel'), 0, ...deflated]),
      'zTXt, raw, spaces as plus': (
        'zTXt',
        [
          ...key('mxGraphModel'),
          0,
          ...deflateRaw(_bytes(encoded.replaceAll('%20', '+'))),
        ],
      ),
      'zTXt, in zlib': (
        'zTXt',
        [...key('mxfile'), 0, ...zlib.encode(_bytes(encoded))],
      ),
      'iTXt': ('iTXt', [...key('mxfile'), 0, 0, 0, 0, ..._bytes(_model)]),
      'iTXt, compressed': (
        'iTXt',
        [
          ...key('mxfile'),
          1,
          0,
          ...key('en'),
          0,
          ...zlib.encode(_bytes(_model)),
        ],
      ),
    };
    for (final MapEntry(key: name, value: chunk) in ways.entries) {
      test(name, () {
        final text = DrawioImporter.textIn(
          _png([
            ('IHDR', List.filled(13, 0)),
            ('tEXt', [...key('Software'), ...latin1.encode('someone')]),
            ('IDAT', List.filled(40, 7)),
            chunk,
            ('IEND', const []),
          ]),
        );
        expect(text, isNotNull);
        expect(
          importXml(text!).document.all<ShapeNode>().single.text.plainText,
          'A + b',
        );
      });
    }
  });

  group('a picture without a diagram has nothing to import', () {
    List<int> named(String k, List<int> v) => [...latin1.encode(k), 0, ...v];
    final pictures = <String, Uint8List>{
      'an SVG': _bytes('<svg xmlns="http://www.w3.org/2000/svg"><g/></svg>'),
      'an SVG with an empty copy': _bytes('<svg content=""><g/></svg>'),
      'an SVG with something else inside': _bytes('<svg content="hello"/>'),
      'an SVG that names itself': _bytes(
        '<svg content="&lt;svg content=&quot;x&quot;/&gt;"/>',
      ),
      'a page with an SVG': _bytes(
        '<html><svg content="&lt;mxfile/&gt;"/></html>',
      ),
      'a PNG': _png([('IHDR', List.filled(13, 0)), ('IEND', const [])]),
      'a PNG with another text': _png([
        ('tEXt', named('mxfile', [65, 66])),
      ]),
      'a PNG with a damaged copy': _png([
        ('zTXt', named('mxfile', [0, 1, 2, 3, 4, 5])),
      ]),
      'a PNG with a bad escape': _png([
        ('tEXt', named('mxfile', latin1.encode('%3Cmxfile%ZZ'))),
      ]),
      'a PNG cut short': _png([
        ('tEXt', named('mxfile', latin1.encode(_model))),
      ]).sublist(0, 60),
      'a PNG with an impossible length': Uint8List.fromList([
        ..._signature,
        0xFF,
        0xFF,
        0xFF,
        0xFF,
        ...latin1.encode('tEXt'),
        1,
        2,
        3,
        4,
        5,
        6,
      ]),
      'only a signature': Uint8List.fromList(_signature),
      'nothing': Uint8List(0),
    };
    for (final MapEntry(key: name, value: bytes) in pictures.entries) {
      test(name, () => expect(DrawioImporter.textIn(bytes), isNull));
    }
  });

  test('a compressed copy that never ends stops at the limit', () {
    final bomb = zlib.encode(Uint8List(80 << 20));
    final text = DrawioImporter.textIn(
      _png([
        ('zTXt', [...latin1.encode('mxfile'), 0, 0, ...bomb]),
      ]),
    );
    expect(text, isNull);
  });

  test('random bytes after a real start never crash', () {
    final random = math.Random(5);
    final png = _file('wrapped.drawio.png'), svg = _file('wrapped.drawio.svg');
    for (var i = 0; i < 400; i++) {
      final bytes = Uint8List.fromList(i.isEven ? png : svg);
      for (var k = 0; k < 6; k++) {
        bytes[8 + random.nextInt(bytes.length - 8)] = random.nextInt(256);
      }
      final text = DrawioImporter.textIn(bytes);
      if (text == null) continue;
      try {
        importXml(text);
      } on DrawioImportException {}
    }
  });

  test('an SVG is read no further than its first tag', () {
    final huge = '<svg width="1">${'<g/>' * 2000000}</svg>';
    final watch = Stopwatch()..start();
    expect(DrawioImporter.looksLikeDrawio(huge), isFalse);
    expect(watch.elapsedMilliseconds, lessThan(200));
  });
}
