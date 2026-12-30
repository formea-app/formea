library;

import 'dart:io' show GZipCodec;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_shapes/src/stencil/gzip.dart';
import 'package:test/test.dart';

Uint8List _gz(List<int> data, {int level = 6}) =>
    Uint8List.fromList(GZipCodec(level: level).encode(data));

void main() {
  final rnd = math.Random(5);
  final text = List<int>.generate(
    200000,
    (i) => 'the quick brown fox jumps over the lazy dog '.codeUnitAt(
      (i * 7 + rnd.nextInt(3)) % 44,
    ),
  );
  final noise = List<int>.generate(70000, (_) => rnd.nextInt(256));

  test('reads stored, fixed and dynamic Huffman blocks', () {
    for (final level in [0, 1, 6, 9]) {
      for (final data in [text, noise, <int>[], 'a'.codeUnits]) {
        final out = gunzip(_gz(data, level: level));
        expect(out, data, reason: 'level $level, ${data.length} bytes');
      }
    }
  });

  test('skips the optional header fields', () {
    final plain = _gz(text);
    final withFields = Uint8List.fromList([
      ...plain.sublist(0, 3),
      0x04 | 0x08 | 0x10 | 0x02,
      ...plain.sublist(4, 10),
      3,
      0,
      1,
      2,
      3,
      ...'pack.json'.codeUnits,
      0,
      ...'a comment'.codeUnits,
      0,
      0xAB,
      0xCD,
      ...plain.sublist(10),
    ]);
    expect(gunzip(withFields), text);
  });

  test('detects the magic number', () {
    expect(isGzip(_gz(text)), isTrue);
    expect(isGzip(Uint8List.fromList('{"format"'.codeUnits)), isFalse);
    expect(isGzip(Uint8List(1)), isFalse);
  });

  test('rejects damaged, truncated and oversized streams', () {
    final good = _gz(text);
    Uint8List changed(int at) => Uint8List.fromList(good)..[at] ^= 0x40;
    expect(() => gunzip(Uint8List(0)), throwsFormatException);
    expect(
      () => gunzip(Uint8List.fromList('not gzip at all, really'.codeUnits)),
      throwsFormatException,
    );
    expect(() => gunzip(changed(2)), throwsFormatException, reason: 'method');
    expect(
      () => gunzip(changed(good.length - 6)),
      throwsFormatException,
      reason: 'checksum',
    );
    expect(
      () => gunzip(changed(good.length - 2)),
      throwsFormatException,
      reason: 'size',
    );
    for (final cut in [11, good.length ~/ 2, good.length - 4]) {
      expect(
        () => gunzip(Uint8List.sublistView(good, 0, cut)),
        throwsFormatException,
        reason: 'cut at $cut',
      );
    }
    expect(
      () => gunzip(good, maxOutput: text.length - 1),
      throwsFormatException,
      reason: 'over the cap',
    );
    expect(gunzip(good, maxOutput: text.length), text);
  });

  test('never throws anything but FormatException on garbage', () {
    final good = _gz(noise.sublist(0, 4000), level: 1);
    final r = math.Random(11);
    for (var i = 0; i < 300; i++) {
      final bad = Uint8List.fromList(good);
      for (var k = 0; k < 4; k++) {
        bad[10 + r.nextInt(bad.length - 10)] = r.nextInt(256);
      }
      try {
        gunzip(bad, maxOutput: 1 << 20);
      } on FormatException {}
    }
  });
}
