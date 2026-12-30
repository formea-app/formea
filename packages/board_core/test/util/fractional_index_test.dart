import 'dart:math';

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

void main() {
  group('FractionalIndex.between', () {
    test('open on both sides is "V"', () {
      expect(FractionalIndex.between(null, null), 'V');
    });

    test('results are strictly between and valid', () {
      const pairs = [
        ('V', 'W'),
        ('V', 'VV'),
        ('V', 'V01'),
        ('0V', '1'),
        ('A', 'z'),
        ('Vz', 'W'),
        ('VTz', 'VU'),
        ('zzz', null),
        (null, '01'),
        (null, '001'),
        (null, '0000000001'),
        ('zzzzzzzzzzzz', null),
      ];
      for (final (a, b) in pairs) {
        final k = FractionalIndex.between(a, b);
        expect(FractionalIndex.isValid(k), isTrue, reason: '$a..$b → $k');
        if (a != null) expect(a.compareTo(k) < 0, isTrue, reason: '$a < $k');
        if (b != null) expect(k.compareTo(b) < 0, isTrue, reason: '$k < $b');
      }
    });

    test('rejects a >= b and invalid keys', () {
      expect(() => FractionalIndex.between('V', 'V'), throwsArgumentError);
      expect(() => FractionalIndex.between('W', 'V'), throwsArgumentError);
      expect(() => FractionalIndex.between('V0', null), throwsArgumentError);
      expect(() => FractionalIndex.between('', null), throwsArgumentError);
      expect(() => FractionalIndex.between(null, 'a-b'), throwsArgumentError);
    });

    test('isValid', () {
      expect(FractionalIndex.isValid('V'), isTrue);
      expect(FractionalIndex.isValid('a0b'), isTrue);
      expect(FractionalIndex.isValid('a0'), isFalse);
      expect(FractionalIndex.isValid(''), isFalse);
      expect(FractionalIndex.isValid('a b'), isFalse);
    });
  });

  group('FractionalIndex.nBetween', () {
    test('returns n ascending keys inside the gap', () {
      for (final (a, b) in [(null, null), ('V', 'W'), ('A', null)]) {
        final keys = FractionalIndex.nBetween(a, b, 50);
        expect(keys, hasLength(50));
        for (var i = 0; i < keys.length; i++) {
          expect(FractionalIndex.isValid(keys[i]), isTrue);
          if (i > 0) expect(keys[i - 1].compareTo(keys[i]) < 0, isTrue);
        }
        if (a != null) expect(a.compareTo(keys.first) < 0, isTrue);
        if (b != null) expect(keys.last.compareTo(b) < 0, isTrue);
        expect(keys.every((k) => k.length < 8), isTrue);
      }
      expect(FractionalIndex.nBetween('V', 'W', 0), isEmpty);
      expect(() => FractionalIndex.nBetween('W', 'V', 0), throwsArgumentError);
    });
  });

  group('property: 10 000 insertions', () {
    void checkWorkload(String name, int Function(List<String> keys) position) {
      test(name, () {
        final keys = <String>[];
        for (var n = 0; n < 10000; n++) {
          final at = position(keys);
          final a = at == 0 ? null : keys[at - 1];
          final b = at == keys.length ? null : keys[at];
          final k = FractionalIndex.between(a, b);
          expect(k.length, lessThan(40), reason: 'insertion $n: $k');
          keys.insert(at, k);
        }
        for (var i = 1; i < keys.length; i++) {
          expect(keys[i - 1].compareTo(keys[i]) < 0, isTrue);
        }
        final longest = keys.map((k) => k.length).reduce(max);
        expect(longest, lessThan(40));
      });
    }

    checkWorkload('always at the end', (keys) => keys.length);
    checkWorkload('always at the start', (keys) => 0);
    checkWorkload(
      'always at the same gap (after a fixed item)',
      (keys) => keys.isEmpty ? 0 : 1,
    );
    checkWorkload(
      'always at the same gap (before a fixed item)',
      (keys) => keys.length < 2 ? keys.length : keys.length - 1,
    );
    final random = Random(7);
    checkWorkload(
      'random positions',
      (keys) => random.nextInt(keys.length + 1),
    );
  });
}
