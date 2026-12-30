import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/container/canonical_json.dart';
import 'package:board_io/src/container/deflate.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('canonical JSON', () {
    test('numbers', () {
      expect(canonicalNumber(10), '10');
      expect(canonicalNumber(10.0), '10');
      expect(canonicalNumber(-0.0), '0');
      expect(canonicalNumber(0.1), '0.1');
      expect(canonicalNumber(1.5e-7), '1.5e-7');
      expect(canonicalNumber(1e21), '1e+21');
      expect(canonicalNumber(1e16), '10000000000000000');
      expect(canonicalNumber(double.nan), 'null');
      expect(canonicalNumber(double.infinity), 'null');
      for (final v in [0.1, 1 / 3, 123456.789, -2.5e-300, 9.87e+120]) {
        expect(double.parse(canonicalNumber(v)), v);
      }
    });

    test('maps are sorted, leading keys first', () {
      expect(
        canonical(
          {
            'b': 1,
            'a': {'y': 1, 'x': 2},
            'id': 'n',
          },
          leadingKeys: ['id'],
        ),
        '{"id":"n","a":{"x":2,"y":1},"b":1}',
      );
    });

    test('strings round-trip exactly, lone surrogates included', () {
      for (final s in [
        'plain',
        'quote " backslash \\ slash /',
        'controls \u0000 \u0001 \b \f \n \r \t \u001f',
        'emoji \u{1F600} and accents é',
        'lone \uD800 lead',
        'lone \uDC00 trail',
        'reversed \uDC00\uD800 pair',
      ]) {
        final text = canonical(s);
        expect(jsonDecode(utf8.decode(utf8.encode(text))), s, reason: text);
      }
    });

    test('non-JSON values are rejected', () {
      expect(() => canonical(Object()), throwsArgumentError);
    });

    test('depth check', () {
      expect(jsonDepthAtMost(1, 0), isTrue);
      expect(jsonDepthAtMost([], 0), isFalse);
      expect(
        jsonDepthAtMost({
          'a': [
            {'b': 1},
          ],
        }, 3),
        isTrue,
      );
      expect(
        jsonDepthAtMost({
          'a': [
            {'b': <Object?>[]},
          ],
        }, 3),
        isFalse,
      );
    });

    test('a text with every kind of character survives a file round trip', () {
      final text = String.fromCharCodes([
        for (var c = 0; c < 0x300; c++) c,
        0xD800,
        0x41,
        0xDFFF,
      ]);
      final doc = Document.fromNodes([
        Node.decode(NodeId.root, NodeKind.doc, Props({K.title: text})),
      ]);
      final file = BoardCodec.decode(BoardCodec.encode(doc, modifiedAt: t0));
      expect(file.document.root.title, text);
      expect(file.manifest.title, text);
    });
  });

  group('bounded inflate', () {
    test('round trip and limits', () {
      final data = Uint8List.fromList(
        List<int>.generate(100000, (i) => i % 251),
      );
      final packed = deflateRaw(data);
      expect(inflateRaw(packed, maxOutput: data.length), data);
      expect(
        () => inflateRaw(packed, maxOutput: data.length - 1),
        throwsA(isA<InflateException>()),
      );
      expect(
        () => inflateRaw(
          Uint8List.sublistView(packed, 0, packed.length ~/ 2),
          maxOutput: data.length,
        ),
        throwsA(isA<InflateException>()),
      );
      expect(
        () => inflateRaw(Uint8List.fromList([0xFF, 0xFF, 0xFF]), maxOutput: 10),
        throwsA(isA<InflateException>()),
      );
    });
  });
}
