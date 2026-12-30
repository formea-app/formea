import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/container/deflate.dart';
import 'package:test/test.dart';

import 'support.dart';

const String fragment =
    '<mxGraphModel><root><mxCell id="0"/><mxCell id="1" parent="0"/>'
    '<mxCell id="2" value="Copied &amp; pasted" style="rounded=1;" '
    'vertex="1" parent="1"><mxGeometry x="160" y="80" width="120" '
    'height="60" as="geometry"/></mxCell>'
    '<mxCell id="3" value="Ünïcode ✓" style="ellipse;" vertex="1" '
    'parent="1"><mxGeometry x="360" y="80" width="80" height="80" '
    'as="geometry"/></mxCell>'
    '<mxCell id="4" style="endArrow=block;" edge="1" parent="1" source="2" '
    'target="3"><mxGeometry relative="1" as="geometry"/></mxCell>'
    '</root></mxGraphModel>';

String _urlEncoded(String xml) => Uri.encodeComponent(xml);

String _deflatedPlain(String xml) =>
    base64.encode(deflateRaw(Uint8List.fromList(utf8.encode(xml))));

void _expectFragment(ImportResult r) {
  final doc = r.document;
  expect(r.warnings, isEmpty);
  expect(doc.pages, hasLength(1));
  final a = doc.shapeWithText('Copied & pasted');
  expect(a.shape, 'basic.roundRect');
  expect(a.x, 160);
  final b = doc.shapeWithText('Ünïcode ✓');
  expect(b.shape, 'basic.ellipse');
  final edge = doc.all<ConnectorNode>().single;
  expect((edge.from as BoundEndpoint).node, a.id);
  expect((edge.to as BoundEndpoint).node, b.id);
  expect(edge.endMarker, Marker.triangle);
}

void main() {
  final forms = <String, String>{
    'raw XML': fragment,
    'raw XML with leading white space': '\n  $fragment\n',
    'URL-encoded': _urlEncoded(fragment),
    'URL-encoded, lower-case escapes': _urlEncoded(
      fragment,
    ).replaceAllMapped(RegExp('%[0-9A-F]{2}'), (m) => m[0]!.toLowerCase()),
    'compressed (Base64, DEFLATE, URL-encoded)': compressPage(fragment),
    'compressed without URL encoding': _deflatedPlain(fragment),
    'URL-encoded mxfile': _urlEncoded(
      '<mxfile><diagram name="Page-1">$fragment</diagram></mxfile>',
    ),
    'URL-encoded mxfile of a compressed page': _urlEncoded(
      '<mxfile><diagram name="Page-1">${compressPage(fragment)}</diagram>'
      '</mxfile>',
    ),
  };

  group('import accepts every clipboard form', () {
    for (final MapEntry(key: name, value: text) in forms.entries) {
      test(name, () => _expectFragment(importXml(text)));
    }
  });

  group('looksLikeDrawio recognises every clipboard form', () {
    for (final MapEntry(key: name, value: text) in forms.entries) {
      test(name, () => expect(DrawioImporter.looksLikeDrawio(text), isTrue));
    }

    test('a long compressed text is sniffed from its start only', () {
      final big = StringBuffer(
        '<mxGraphModel><root><mxCell id="0"/><mxCell id="1" parent="0"/>',
      );
      for (var i = 0; i < 20000; i++) {
        big.write(
          '<mxCell id="c$i" value="$i" vertex="1" parent="1">'
          '<mxGeometry x="${i * 3}" width="10" height="10" as="geometry"/>'
          '</mxCell>',
        );
      }
      big.write('</root></mxGraphModel>');
      final text = compressPage(big.toString());
      expect(text.length, greaterThan(4096));
      expect(DrawioImporter.looksLikeDrawio(text), isTrue);
    });
  });

  group('looksLikeDrawio rejects other text', () {
    final others = {
      'empty': '',
      'a sentence': 'Hello world, this is a sentence.',
      'Base64-looking words': 'abcdefghijklmnopqrstuvwxyz',
      'Base64 of plain text': base64.encode(
        utf8.encode('just some text that is long enough'),
      ),
      'Base64 of deflated plain text': base64.encode(
        deflateRaw(Uint8List.fromList(utf8.encode('just some text' * 40))),
      ),
      'an SVG': '<svg xmlns="http://www.w3.org/2000/svg"/>',
      'URL-encoded SVG': _urlEncoded('<svg/>'),
      'a URL': 'https://example.com/diagram.drawio',
    };
    for (final MapEntry(key: name, value: text) in others.entries) {
      test(name, () => expect(DrawioImporter.looksLikeDrawio(text), isFalse));
    }
  });

  group('other text is refused as not draw.io', () {
    for (final text in [
      'Hello world, this is a sentence.',
      'abcdefghijklmnopqrstuvwxyz',
      base64.encode(utf8.encode('just some text that is long enough')),
      _urlEncoded('<svg/>'),
    ]) {
      test(text, () {
        expect(
          () => importXml(text),
          throwsA(
            isA<DrawioImportException>().having(
              (e) => e.error,
              'error',
              DrawioImportError.notDrawio,
            ),
          ),
        );
      });
    }
  });

  test('a broken URL escape is malformed, not a crash', () {
    expect(
      () => importXml('%3CmxGraphModel%3E%E0%A4%A'),
      throwsA(
        isA<DrawioImportException>().having(
          (e) => e.error,
          'error',
          DrawioImportError.malformed,
        ),
      ),
    );
  });
}
