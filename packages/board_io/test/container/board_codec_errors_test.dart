import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:board_io/board_io.dart';
import 'package:board_io/src/container/zip_writer.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

Matcher throwsFormat(BoardFormatError error) =>
    throwsA(isA<BoardFormatException>().having((e) => e.error, 'error', error));

Uint8List validFile() => BoardCodec.encode(
  sampleDocument(),
  assets: {pngAsset.id: pngAsset, svgAsset.id: svgAsset},
  modifiedAt: t0,
);

void put32(Uint8List b, int at, int v) =>
    ByteData.sublistView(b).setUint32(at, v, Endian.little);

int centralEntry(Uint8List b, String name) {
  final target = utf8.encode(name);
  for (var p = 0; p + 46 < b.length; p++) {
    if (b[p] == 0x50 && b[p + 1] == 0x4B && b[p + 2] == 1 && b[p + 3] == 2) {
      final len = b[p + 28] | b[p + 29] << 8;
      final candidate = b.sublist(p + 46, p + 46 + len);
      if (_same(candidate, target)) return p;
    }
  }
  throw StateError('no entry $name');
}

bool _same(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

void main() {
  group('notABoardFile', () {
    test('random bytes', () {
      final random = Random(1);
      final bytes = Uint8List.fromList(
        List<int>.generate(4096, (_) => random.nextInt(256)),
      );
      expect(
        () => BoardCodec.decode(bytes),
        throwsFormat(BoardFormatError.notABoardFile),
      );
      expect(
        () => BoardCodec.peekManifest(bytes),
        throwsFormat(BoardFormatError.notABoardFile),
      );
    });

    test('empty and tiny inputs', () {
      for (final b in [
        <int>[],
        [0x50],
        [0x50, 0x4B, 3, 4],
      ]) {
        expect(
          () => BoardCodec.decode(Uint8List.fromList(b)),
          throwsFormat(BoardFormatError.notABoardFile),
        );
      }
    });

    test('a ZIP without manifest', () {
      final bytes = handMadeFile(includeManifest: false, nodes: minimalNodes());
      expect(
        () => BoardCodec.decode(bytes),
        throwsFormat(BoardFormatError.notABoardFile),
      );
      expect(
        () => BoardCodec.decode(writeZip(const [])),
        throwsFormat(BoardFormatError.notABoardFile),
      );
    });

    test('a ZIP whose manifest is not a board manifest', () {
      final bytes = handMadeFile(
        manifest: {'format': 'something-else', 'formatVersion': 1},
      );
      expect(
        () => BoardCodec.decode(bytes),
        throwsFormat(BoardFormatError.notABoardFile),
      );
    });
  });

  group('corrupt', () {
    test('a truncated archive', () {
      final bytes = validFile();
      for (final cut in [
        bytes.length - 1,
        bytes.length - 30,
        bytes.length ~/ 2,
        40,
      ]) {
        expect(
          () => BoardCodec.decode(Uint8List.sublistView(bytes, 0, cut)),
          throwsFormat(BoardFormatError.corrupt),
          reason: 'cut at $cut',
        );
      }
    });

    test('path-traversal and other unsafe entry names', () {
      for (final name in [
        '../evil.txt',
        'assets/../../evil',
        '/etc/passwd',
        r'assets\evil',
        'C:/evil',
        'a//b',
        './manifest.json',
        'nul\u0000byte',
      ]) {
        final bytes = handMadeFile(
          nodes: minimalNodes(),
          extra: [
            ZipWriteEntry(name, Uint8List.fromList([1])),
          ],
        );
        expect(
          () => BoardCodec.decode(bytes),
          throwsFormat(BoardFormatError.corrupt),
          reason: name,
        );
      }
    });

    test('unparsable manifest and document', () {
      ZipWriteEntry text(String name, String s) =>
          ZipWriteEntry(name, Uint8List.fromList(utf8.encode(s)));
      final cases = {
        'manifest not JSON': handMadeFile(
          includeManifest: false,
          extra: [text('manifest.json', '{format: board')],
        ),
        'manifest not an object': handMadeFile(manifest: ['board']),
        'manifest without version': handMadeFile(manifest: {'format': 'board'}),
        'manifest with a bad version': handMadeFile(
          manifest: {'format': 'board', 'formatVersion': '1'},
        ),
        'no document.json': handMadeFile(includeDocument: false),
        'document without nodes': handMadeFile(
          includeDocument: false,
          extra: [text('document.json', '{"nodez": []}')],
        ),
        'document not UTF-8': handMadeFile(
          includeDocument: false,
          extra: [
            ZipWriteEntry('document.json', Uint8List.fromList([0xFF, 0xFE, 0])),
          ],
        ),
      };
      cases.forEach((label, bytes) {
        expect(
          () => BoardCodec.decode(bytes),
          throwsFormat(BoardFormatError.corrupt),
          reason: label,
        );
      });
    });

    test('a checksum mismatch', () {
      final bytes = validFile();
      final p = centralEntry(bytes, 'document.json');
      put32(bytes, p + 16, 0x12345678);
      expect(
        () => BoardCodec.decode(bytes),
        throwsFormat(BoardFormatError.corrupt),
      );
    });

    test('an entry that inflates past its declared size (zip bomb)', () {
      final bomb = Uint8List(10 << 20);
      final bytes = handMadeFile(
        includeDocument: false,
        extra: [ZipWriteEntry('document.json', bomb)],
      );
      put32(bytes, centralEntry(bytes, 'document.json') + 24, 100);
      expect(
        () => BoardCodec.decode(bytes),
        throwsFormat(BoardFormatError.corrupt),
      );
    });

    test('a declared total size above 1 GiB', () {
      final bytes = validFile();
      put32(bytes, centralEntry(bytes, 'document.json') + 24, 0xC0000000);
      expect(
        () => BoardCodec.decode(bytes),
        throwsFormat(BoardFormatError.corrupt),
      );
      expect(
        () => BoardCodec.peekManifest(bytes),
        throwsFormat(BoardFormatError.corrupt),
      );
    });

    test('more than 20 000 entries', () {
      final one = Uint8List.fromList([1]);
      final bytes = handMadeFile(
        nodes: minimalNodes(),
        extra: [
          for (var i = 0; i < BoardCodec.maxEntries; i++)
            ZipWriteEntry('x/$i', one, compress: false),
        ],
      );
      expect(
        () => BoardCodec.decode(bytes),
        throwsFormat(BoardFormatError.corrupt),
      );
    });

    test('absurd nesting and node counts', () {
      final deepFile = handMadeFile(
        includeDocument: false,
        extra: [
          ZipWriteEntry(
            'document.json',
            Uint8List.fromList(
              utf8.encode(
                '{"nodes":[{"id":"s","kind":"shape","deep":'
                '${'[' * 100000}${']' * 100000}}]}',
              ),
            ),
          ),
        ],
      );
      expect(
        () => BoardCodec.decode(deepFile),
        throwsFormat(BoardFormatError.corrupt),
      );

      final many = handMadeFile(
        includeDocument: false,
        extra: [
          ZipWriteEntry(
            'document.json',
            Uint8List.fromList(
              utf8.encode(
                '{"nodes":[${List.filled(BoardCodec.maxNodes + 1, '0').join(',')}]}',
              ),
            ),
          ),
        ],
      );
      expect(
        () => BoardCodec.decode(many),
        throwsFormat(BoardFormatError.corrupt),
      );
    });

    test('encrypted entries', () {
      final bytes = validFile();
      final p = centralEntry(bytes, 'document.json');
      bytes[p + 8] |= 1;
      expect(
        () => BoardCodec.decode(bytes),
        throwsFormat(BoardFormatError.corrupt),
      );
    });
  });

  test('damaged files never throw anything but BoardFormatException', () {
    final original = validFile();
    final random = Random(42);
    var opened = 0;
    for (var i = 0; i < 400; i++) {
      final bytes = Uint8List.fromList(original);
      final flips = 1 + random.nextInt(8);
      for (var f = 0; f < flips; f++) {
        bytes[random.nextInt(bytes.length)] = random.nextInt(256);
      }
      final cut = random.nextInt(4) == 0
          ? random.nextInt(bytes.length)
          : bytes.length;
      final input = Uint8List.sublistView(bytes, 0, cut);
      try {
        BoardCodec.decode(input);
        opened++;
      } on BoardFormatException {}
      try {
        BoardCodec.peekManifest(input);
      } on BoardFormatException {}
    }
    expect(opened, greaterThan(0));
  });
}
