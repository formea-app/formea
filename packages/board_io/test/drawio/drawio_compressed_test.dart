import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/container/deflate.dart';
import 'package:test/test.dart';

import 'support.dart';

const String compressedModel =
    '<mxGraphModel grid="1" gridSize="20"><root><mxCell id="0"/>'
    '<mxCell id="1" parent="0"/>'
    '<mxCell id="x" value="Café &amp; té" style="fillColor=#d5e8d4;" '
    'vertex="1" parent="1"><mxGeometry x="10" y="20" width="120" '
    'height="60" as="geometry"/></mxCell>'
    '<mxCell id="y" value="Second" style="shape=hexagon;" vertex="1" '
    'parent="1"><mxGeometry x="200" y="20" width="120" height="60" '
    'as="geometry"/></mxCell>'
    '<mxCell id="xy" style="endArrow=diamond;endFill=0;" edge="1" '
    'parent="1" source="x" target="y"><mxGeometry relative="1" '
    'as="geometry"/></mxCell></root></mxGraphModel>';

String _file(String name, String body) =>
    '<mxfile compressed="true"><diagram name="$name">$body</diagram></mxfile>';

List<Object?> _pageJson(Document doc, int page) => [
  for (final n in doc.descendantsOf(doc.pages[page].id)) n.toJson(),
];

void main() {
  test('a page compressed here imports like the plain model', () {
    final compressed = importXml(_file('P', compressPage(compressedModel)));
    final plain = importXml(
      '<mxfile><diagram name="P">$compressedModel</diagram></mxfile>',
    );
    expect(compressed.warnings, isEmpty);
    expect(_pageJson(compressed.document, 0), _pageJson(plain.document, 0));
    expect(compressed.document.shapeWithText('Café & té').shape, 'basic.rect');
  });

  test('the fixture page is the same model', () {
    final fixturePage = importFixture('compressed.drawio');
    final built = importXml(
      '<mxfile compressed="true"><diagram name="Compressed">'
      '${compressPage(compressedModel)}</diagram><diagram name="Broken">!'
      '</diagram></mxfile>',
    );
    List<Object?> look(Document doc) => [
      for (final n in doc.descendantsOf(doc.pages.first.id))
        {...n.toJson()}..remove(K.data),
    ];
    expect(look(fixturePage.document), look(built.document));
  });

  test('Base64 split over lines is accepted', () {
    final b64 = compressPage(compressedModel);
    final wrapped = [
      for (var i = 0; i < b64.length; i += 60)
        b64.substring(i, i + 60 > b64.length ? b64.length : i + 60),
    ].join('\n      ');
    final r = importXml(_file('P', '\n      $wrapped\n    '));
    expect(r.warnings, isEmpty);
    expect(r.document.all<ShapeNode>(), hasLength(2));
  });

  test('older files deflate the XML without URL encoding', () {
    final raw = base64.encode(
      deflateRaw(Uint8List.fromList(utf8.encode(compressedModel))),
    );
    final r = importXml(_file('P', raw));
    expect(r.warnings, isEmpty);
    expect(r.document.shapeWithText('Café & té'), isNotNull);
  });

  group('a damaged page is imported empty and reported', () {
    final cases = {
      'not Base64': 'this is not base64 !!',
      'not DEFLATE': base64.encode(utf8.encode('plain text, not deflated')),
      'truncated': () {
        final b64 = compressPage(compressedModel);
        return b64.substring(0, b64.length ~/ 2);
      }(),
      'not a model': compressPage('<svg/>'),
      'malformed model': compressPage('<mxGraphModel><root><mxCell></root>'),
    };
    for (final MapEntry(key: what, value: body) in cases.entries) {
      test(what, () {
        final r = importXml(
          '<mxfile><diagram name="Good"><mxGraphModel><root>'
          '<mxCell id="0"/><mxCell id="1" parent="0"/>'
          '<mxCell id="a" value="A" vertex="1" parent="1">'
          '<mxGeometry width="10" height="10" as="geometry"/></mxCell>'
          '</root></mxGraphModel></diagram>'
          '<diagram name="Bad">$body</diagram></mxfile>',
        );
        expect(r.document.pages, hasLength(2));
        expect(r.document.shapeWithText('A').shape, 'basic.rect');
        expect(r.document.onPage(1).whereType<ShapeNode>(), isEmpty);
        expect(
          {for (final w in r.warnings) (w.kind, w.page)},
          {(ImportWarningKind.unreadablePage, 'Bad')},
        );
      });
    }
  });

  test('an empty diagram element is an empty page', () {
    final r = importXml(
      '<mxfile><diagram name="A"/><diagram name="B">  </diagram></mxfile>',
    );
    expect(r.document.pages.map((p) => p.name), ['A', 'B']);
    expect(r.warnings, isEmpty);
  });
}
