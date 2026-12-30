import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/container/deflate.dart';
import 'package:test/test.dart';

import 'support.dart';

Matcher _fails(DrawioImportError error) => throwsA(
  isA<DrawioImportException>().having((e) => e.error, 'error', error),
);

String _model(String cells) =>
    '<mxGraphModel><root><mxCell id="0"/><mxCell id="1" parent="0"/>'
    '$cells</root></mxGraphModel>';

String _vertex(String id, String parent, {String value = '', double x = 0}) =>
    '<mxCell id="$id" value="$value" vertex="1" parent="$parent">'
    '<mxGeometry x="$x" width="10" height="10" as="geometry"/></mxCell>';

void main() {
  group('not draw.io', () {
    for (final text in [
      '',
      '   ',
      'plain text',
      '<svg xmlns="http://www.w3.org/2000/svg"><rect/></svg>',
      '<html><body>hello</body></html>',
      '<diagram>no mxfile</diagram>',
    ]) {
      test('"$text"', () {
        expect(() => importXml(text), _fails(DrawioImportError.notDrawio));
        expect(DrawioImporter.looksLikeDrawio(text), isFalse);
      });
    }
  });

  group('malformed XML', () {
    for (final text in [
      '<mxfile><diagram><mxGraphModel><root></mxfile>',
      '<mxGraphModel><root><mxCell id="0"></root></mxGraphModel>',
      '<mxfile><diagram name="a"></mxfile>',
      '<mxGraphModel><root><mxCell id="0" value="unterminated/></root>',
      '<mxfile></mxfile><mxfile></mxfile>',
      '<mxGraphModel/>trailing<b>',
    ]) {
      test(text, () {
        expect(
          () => importXml(text),
          throwsA(
            isA<DrawioImportException>().having(
              (e) => e.error,
              'error',
              anyOf(DrawioImportError.malformed, DrawioImportError.notDrawio),
            ),
          ),
        );
      });
    }
  });

  test('a DOCTYPE entity is never expanded', () {
    const laughs =
        '<?xml version="1.0"?><!DOCTYPE m [<!ENTITY a "aaaaaaaaaa">'
        '<!ENTITY b "&a;&a;&a;&a;&a;&a;&a;&a;&a;&a;">'
        '<!ENTITY c "&b;&b;&b;&b;&b;&b;&b;&b;&b;&b;">]>';
    final r = importXml(
      '$laughs${_model(_vertex('v', '1', value: '&amp;c;'))}',
    );
    final v = r.document.all<ShapeNode>().single;
    expect(v.text.plainText, '&c;');
  });

  test('a long run of bare ampersands is linear, not quadratic', () {
    final value = '&amp;' * 200000;
    final watch = Stopwatch()..start();
    final r = importXml(_model(_vertex('v', '1', value: value)));
    expect(r.document.all<ShapeNode>().single.text.plainText.length, 200000);
    expect(watch.elapsed, lessThan(const Duration(seconds: 20)));
  });

  test('deep XML nesting inside a cell does not overflow', () {
    const depth = 100000;
    final deep = '${'<x>' * depth}${'</x>' * depth}';
    final r = importXml(
      _model(
        '<mxCell id="v" value="V" vertex="1" parent="1">'
        '<mxGeometry width="10" height="10" as="geometry"/>$deep</mxCell>',
      ),
    );
    expect(r.document.shapeWithText('V').w, 10);
  });

  test('a deep chain of nested cells does not overflow', () {
    const depth = 5000;
    final cells = StringBuffer(_vertex('c0', '1', value: 'top', x: 1));
    for (var i = 1; i < depth; i++) {
      cells.write(_vertex('c$i', 'c${i - 1}', x: 1));
    }
    final r = importXml(_model(cells.toString()));
    final shapes = r.document.all<ShapeNode>();
    expect(shapes, hasLength(depth));
    expect(shapes.map((s) => s.x).reduce((a, b) => a > b ? a : b), depth);
  });

  test('cyclic and missing parents are placed on the first layer', () {
    final r = importXml(
      _model(
        '${_vertex('a', 'b', value: 'A')}${_vertex('b', 'a', value: 'B')}'
        '${_vertex('c', 'nowhere', value: 'C')}${_vertex('c', '1')}',
      ),
    );
    final doc = r.document;
    final layer = doc.childrenOf(doc.pages.single.id).single;
    for (final label in ['A', 'B', 'C']) {
      final n = doc.shapeWithText(label);
      expect(doc.ancestorsOf(n.id).map((a) => a.id), contains(layer.id));
    }
    expect(hasWarning(r, ImportWarningKind.misplacedCell, 'parent'), isTrue);
    expect(
      hasWarning(r, ImportWarningKind.misplacedCell, 'duplicate id'),
      isTrue,
    );
  });

  test('absurd numbers are clamped or ignored', () {
    final r = importXml(
      _model(
        '<mxCell id="v" value="V" style="rotation=NaN;strokeWidth=-4;'
        'fontSize=Infinity;opacity=1e400" vertex="1" parent="1">'
        '<mxGeometry x="1e300" y="-Infinity" width="NaN" height="-50" '
        'as="geometry"/></mxCell>',
      ),
    );
    final v = r.document.shapeWithText('V');
    for (final n in [v.x, v.y, v.w, v.h, v.rotation, v.opacity]) {
      expect(n.isFinite, isTrue);
    }
    expect(v.x, lessThanOrEqualTo(1e9));
    expect(v.h, 50);
  });

  test('more pages than allowed is too large', () {
    final pages = '<diagram/>' * 1001;
    expect(
      () => importXml('<mxfile>$pages</mxfile>'),
      _fails(DrawioImportError.tooLarge),
    );
    expect(
      importXml('<mxfile>${'<diagram/>' * 3}</mxfile>').document.pages,
      hasLength(3),
    );
  });

  group('a compressed bomb', () {
    late String bomb;
    setUpAll(() {
      final raw = Uint8List(65 << 20)..fillRange(0, 65 << 20, 0x20);
      bomb = base64.encode(deflateRaw(raw));
    });

    test('inside a file: the page is unreadable, the rest imports', () {
      final r = importXml(
        '<mxfile><diagram name="Bomb">$bomb</diagram></mxfile>',
      );
      expect(hasWarning(r, ImportWarningKind.unreadablePage), isTrue);
    });

    test('pasted: too large', () {
      expect(() => importXml(bomb), _fails(DrawioImportError.tooLarge));
    });

    test('sniffing it is cheap', () {
      final watch = Stopwatch()..start();
      expect(DrawioImporter.looksLikeDrawio(bomb), isFalse);
      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    });
  });

  test('an embedded image is decoded; a URL is never fetched', () {
    final png = base64.encode(
      Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1]),
    );
    final r = importXml(
      _model(
        '<mxCell id="i" value="Logo" style="shape=image;image=data:image/png,'
        '$png;" vertex="1" parent="1"><mxGeometry width="40" height="20" '
        'as="geometry"/></mxCell>'
        '<mxCell id="u" value="Remote" style="shape=image;'
        'image=https://example.com/x.png;" vertex="1" parent="1">'
        '<mxGeometry x="50" width="40" height="20" as="geometry"/></mxCell>'
        '<mxCell id="bad" value="Bad" style="shape=image;'
        'image=data:image/png,%%%;" vertex="1" parent="1">'
        '<mxGeometry x="100" width="40" height="20" as="geometry"/></mxCell>',
      ),
    );
    final image = r.document.all<ImageNode>().single;
    expect(image.alt, 'Logo');
    expect(r.assets.keys, [image.asset]);
    expect(r.assets[image.asset]!.mime, 'image/png');
    final remote = r.document.shapeWithText('Remote');
    expect(originalOf(remote), contains('https://example.com/x.png'));
    expect(
      hasWarning(
        r,
        ImportWarningKind.externalImage,
        'https://example.com/x.png',
      ),
      isTrue,
    );
    expect(hasWarning(r, ImportWarningKind.unreadableImage), isTrue);
    expect(r.document.shapeWithText('Bad').shape, 'basic.rect');
  });

  test('random bytes never escape as anything but an import exception', () {
    var seed = 7;
    int next() => seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
    const alphabet = '<>/="\' mxCellGraphModelfiediagramrootvertexedge&;#01';
    for (var round = 0; round < 300; round++) {
      final length = next() % 400;
      final text = String.fromCharCodes([
        for (var i = 0; i < length; i++)
          alphabet.codeUnitAt(next() % alphabet.length),
      ]);
      try {
        importXml('<mxGraphModel><root>$text</root></mxGraphModel>');
      } on DrawioImportException {}
    }
  });
}
