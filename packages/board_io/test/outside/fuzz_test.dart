import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/outside_notice.dart';
import 'package:board_io/src/outside/outside_plan.dart';
import 'package:board_io/src/outside/sniff/sniff_image.dart';
import 'package:test/test.dart';

import 'support.dart';

final List<Uint8List> _images = [
  png(640, 480),
  png(800, 600, ppm: 5669),
  jpeg(
    100,
    50,
    segments: [jfif(), exif(bigEndian: true, orientation: 6, dpi: 144)],
  ),
  jpeg(100, 50, segments: [exif(bigEndian: false, orientation: 8)], sof: 0xC2),
  gif(10, 10),
  webpLossy(30, 20),
  webpLossless(30, 20),
  webpExtended(30, 20),
  bmp(),
  tiff(),
  ftyp('heic', ['mif1']),
  ftyp('mif1', ['avif']),
];

final String _payload = jsonEncode({
  'boardClipboard': 1,
  'nodes': [
    {'id': 'a', 'kind': 'shape', 'x': 1, 'y': 2, 'w': 30, 'h': 40, 'rot': 30},
    {
      'id': 'c',
      'kind': 'connector',
      'from': {'node': 'a', 'anchor': 'auto', 'x': 0, 'y': 0},
      'to': {'x': 100, 'y': 5},
      'points': [
        [10, 10],
      ],
    },
    {'id': 'i', 'kind': 'image', 'x': 5, 'w': 1e300, 'h': 1e300, 'rot': 45},
  ],
  'assets': <String>[],
});

String _html() {
  final gz = const GZipEncoder().encodeBytes(utf8.encode(_payload));
  return '<div data-board="${base64.encode(gz)}"><p>Hi <b>x</b></p>'
      '<img src="https://example.org/a.png"></div>';
}

const List<String> _types = [
  OutsideContent.ownType,
  'text/html',
  'text/plain',
  'text/uri-list',
  'image/png',
  'image/jpeg',
  'image/gif',
  'image/webp',
  'image/svg+xml',
  'image/heic',
  'application/octet-stream',
  'application/pdf',
  '',
];

const List<String?> _names = [
  null,
  'a.png',
  'b.JPG',
  'c.board',
  'd.txt',
  'e.svg',
  'f.drawio',
  '.hidden',
  'noext',
  'g.heic',
];

Uint8List _mutate(Random r, Uint8List bytes) {
  final out = List<int>.of(bytes);
  final edits = 1 + r.nextInt(6);
  for (var e = 0; e < edits && out.isNotEmpty; e++) {
    final at = r.nextInt(out.length);
    switch (r.nextInt(5)) {
      case 0:
        out[at] = r.nextInt(256);
      case 1:
        out.removeRange(at, out.length);
      case 2:
        out.insertAll(at, List.filled(1 + r.nextInt(4), 0xFF));
      case 3:
        for (var i = at; i < at + 4 && i < out.length; i++) {
          out[i] = 0xFF;
        }
      default:
        out[at] = 0;
    }
  }
  return Uint8List.fromList(out);
}

Uint8List _randomBytes(Random r, int max) =>
    Uint8List.fromList(List.generate(r.nextInt(max), (_) => r.nextInt(256)));

Uint8List _formBytes(Random r) {
  switch (r.nextInt(7)) {
    case 0:
      return _randomBytes(r, 200);
    case 1:
      return _images[r.nextInt(_images.length)];
    case 2:
      return _mutate(r, _images[r.nextInt(_images.length)]);
    case 3:
      return _mutate(r, utf8Bytes(_payload));
    case 4:
      return r.nextBool() ? utf8Bytes(_payload) : utf8Bytes(_html());
    case 5:
      return _mutate(r, utf8Bytes(_html()));
    default:
      return utf8Bytes(
        String.fromCharCodes(
          List.generate(r.nextInt(60), (_) => r.nextInt(0xD7FF)),
        ),
      );
  }
}

void main() {
  test('sniffImage never throws on random or mutated bytes', () {
    final r = Random(20261205);
    void check(Uint8List bytes) {
      final s = sniffImage(bytes);
      if (s != null && s.isStorable) {
        expect(s.width, greaterThan(0));
        expect(s.height, greaterThan(0));
        final n = s.naturalSize!;
        expect(n.w.isFinite && n.h.isFinite, isTrue);
      }
    }

    for (var i = 0; i < 3000; i++) {
      check(_randomBytes(r, 300));
    }
    for (final image in _images) {
      for (var i = 0; i < 500; i++) {
        check(_mutate(r, image));
      }
    }
  });

  test('the interpreter never throws and never writes a non-finite number', () {
    final r = Random(7);
    for (var round = 0; round < 400; round++) {
      final content = OutsideContent(
        items: [
          for (var i = 0; i < 1 + r.nextInt(4); i++)
            OutsideItem(
              forms: {
                for (var f = 0; f < r.nextInt(4); f++)
                  _types[r.nextInt(_types.length)]: _formBytes(r),
              },
              fileName: _names[r.nextInt(_names.length)],
            ),
        ],
        origin: r.nextBool() ? OutsideOrigin.drop : OutsideOrigin.clipboard,
      );
      final options = OutsideOptions(
        viewportWidth: [double.nan, 0.0, 800.0, double.infinity][r.nextInt(4)],
        viewportHeight: [-1.0, 600.0, 1e308][r.nextInt(3)],
        maxTextWidth: [double.nan, 0.0, 420.0, 1e-9][r.nextInt(4)],
        plainTextOnly: r.nextInt(5) == 0,
      );
      final plan = interpret(content, options);
      final reason = 'round $round: $content';
      expect(allFinite(plan.nodes), isTrue, reason: reason);
      for (final n in plan.nodes) {
        expect(Node.tryFromJson(n), isNotNull, reason: reason);
      }
      expect(
        plan.notices.where((n) => n.kind == OutsideNoticeKind.failed),
        isEmpty,
        reason: reason,
      );
      expect(plan.decisions, hasLength(content.items.length), reason: reason);
      final again = interpret(content, options);
      expect(again.nodes, plan.nodes, reason: reason);
      expect(again.notices, plan.notices, reason: reason);
    }
  });
}
