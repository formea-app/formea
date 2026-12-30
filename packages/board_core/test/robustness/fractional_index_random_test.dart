import 'dart:math';

import 'package:test/test.dart';

import 'support.dart';

void _expectStrictlyAscendingValid(List<String> keys) {
  for (var i = 0; i < keys.length; i++) {
    expect(FractionalIndex.isValid(keys[i]), isTrue, reason: keys[i]);
    if (i > 0) {
      expect(
        keys[i - 1].compareTo(keys[i]),
        lessThan(0),
        reason: '${keys[i - 1]} !< ${keys[i]}',
      );
    }
  }
}

void main() {
  test('10 000 insertions into random gaps keep order and validity', () {
    final random = Random(5);
    final keys = <String>[];
    var longest = 0;
    for (var i = 0; i < 10000; i++) {
      final at = random.nextInt(keys.length + 1);
      final k = FractionalIndex.between(
        at == 0 ? null : keys[at - 1],
        at == keys.length ? null : keys[at],
      );
      keys.insert(at, k);
      longest = max(longest, k.length);
    }
    _expectStrictlyAscendingValid(keys);
    expect(longest, lessThan(40));
  });

  test('prepend, append and "always after the same item" stay short', () {
    for (final mode in ['start', 'end', 'afterFirst', 'beforeLast']) {
      final keys = <String>['V'];
      for (var i = 0; i < 10000; i++) {
        switch (mode) {
          case 'start':
            keys.insert(0, FractionalIndex.between(null, keys.first));
          case 'end':
            keys.add(FractionalIndex.between(keys.last, null));
          case 'afterFirst':
            keys.insert(
              1,
              FractionalIndex.between(
                keys.first,
                keys.length > 1 ? keys[1] : null,
              ),
            );
          default:
            keys.insert(
              keys.length - 1,
              FractionalIndex.between(
                keys.length > 1 ? keys[keys.length - 2] : null,
                keys.last,
              ),
            );
        }
      }
      _expectStrictlyAscendingValid(keys);
      final longest = keys.map((k) => k.length).reduce(max);
      expect(longest, lessThan(40), reason: mode);
    }
  });

  test('between every pair of awkward keys', () {
    const awkward = [
      '01',
      '0V',
      '0z',
      '1',
      '10V',
      '1z',
      'U',
      'Uz',
      'V',
      'V1',
      'V01',
      'VV',
      'W',
      'y',
      'yz',
      'z',
      'z1',
      'zz',
      'zzz',
      'zzzzzzzzz1',
      '00001',
      '0000z',
    ];
    final sorted = [...awkward]..sort();
    for (var i = 0; i < sorted.length; i++) {
      for (var j = i + 1; j < sorted.length; j++) {
        final k = FractionalIndex.between(sorted[i], sorted[j]);
        expect(FractionalIndex.isValid(k), isTrue, reason: k);
        expect(
          sorted[i].compareTo(k) < 0 && k.compareTo(sorted[j]) < 0,
          isTrue,
          reason: '${sorted[i]} < $k < ${sorted[j]}',
        );
      }
      for (final k in [
        FractionalIndex.between(null, sorted[i]),
        FractionalIndex.between(sorted[i], null),
      ]) {
        expect(FractionalIndex.isValid(k), isTrue, reason: k);
      }
      expect(
        FractionalIndex.between(null, sorted[i]).compareTo(sorted[i]),
        lessThan(0),
      );
      expect(
        FractionalIndex.between(sorted[i], null).compareTo(sorted[i]),
        greaterThan(0),
      );
    }
  });

  test('nBetween: counts, bounds, order; edge cases', () {
    final random = Random(6);
    for (var i = 0; i < 300; i++) {
      final a = random.nextBool() ? null : FractionalIndex.between(null, null);
      final b = a == null
          ? (random.nextBool() ? null : 'a')
          : (random.nextBool() ? null : FractionalIndex.between(a, null));
      final n = random.nextInt(200);
      final keys = FractionalIndex.nBetween(a, b, n);
      expect(keys, hasLength(n));
      _expectStrictlyAscendingValid([?a, ...keys, ?b]);
    }
    expect(FractionalIndex.nBetween(null, null, 0), isEmpty);
    expect(() => FractionalIndex.nBetween('V', 'V', 0), throwsArgumentError);
    expect(() => FractionalIndex.nBetween('V', 'V', 1), throwsArgumentError);
    expect(() => FractionalIndex.nBetween(null, null, -1), throwsArgumentError);
    expect(() => FractionalIndex.between('V0', null), throwsArgumentError);
    expect(() => FractionalIndex.between('', null), throwsArgumentError);
    expect(() => FractionalIndex.between('é', null), throwsArgumentError);
    final many = FractionalIndex.nBetween('V', 'W', 50000);
    _expectStrictlyAscendingValid(['V', ...many, 'W']);
    expect(many.map((k) => k.length).reduce(max), lessThan(10));
  });
}
