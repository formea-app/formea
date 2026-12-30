library;

import 'dart:math' as math;

abstract final class FractionalIndex {
  static const String digits =
      '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

  static const int _base = 62;
  static const int _mid = 31;

  static String between(String? a, String? b) {
    if (a != null && !isValid(a)) {
      throw ArgumentError.value(a, 'a', 'not a valid fractional index');
    }
    if (b != null && !isValid(b)) {
      throw ArgumentError.value(b, 'b', 'not a valid fractional index');
    }
    if (a != null && b != null && a.compareTo(b) >= 0) {
      throw ArgumentError('FractionalIndex.between: "$a" is not below "$b"');
    }
    if (a == null) return b == null ? 'V' : _before(b);
    if (b == null) return _after(a);
    return _between(a, b);
  }

  static List<String> nBetween(String? a, String? b, int n) {
    if (n < 0) throw ArgumentError.value(n, 'n', 'must be >= 0');
    if (n == 0) {
      if (a != null || b != null) between(a, b);
      return const [];
    }
    final out = <String>[];
    _fill(a, b, n, out);
    return out;
  }

  static void _fill(String? a, String? b, int n, List<String> out) {
    if (n == 0) return;
    final mid = between(a, b);
    final left = (n - 1) ~/ 2;
    _fill(a, mid, left, out);
    out.add(mid);
    _fill(mid, b, n - 1 - left, out);
  }

  static bool isValid(String key) {
    if (key.isEmpty) return false;
    for (var i = 0; i < key.length; i++) {
      if (_digit(key.codeUnitAt(i)) < 0) return false;
    }
    return key.codeUnitAt(key.length - 1) != 0x30;
  }

  static String _between(String a, String b) {
    var i = 0;
    while (i < a.length && i < b.length && a.codeUnitAt(i) == b.codeUnitAt(i)) {
      i++;
    }
    if (i == a.length) return a + _before(b.substring(i));
    final da = _digit(a.codeUnitAt(i));
    final db = _digit(b.codeUnitAt(i));
    final prefix = a.substring(0, i);
    if (db - da >= 2) return prefix + digits[(da + db) >> 1];
    if (b.length > i + 1) return prefix + b[i];
    if (a.length == i + 1) return '$prefix${a[i]}V';
    return prefix + a[i] + _after(a.substring(i + 1));
  }

  static int _width(int d, int length) =>
      math.min(1 + (d - _mid).abs() ~/ 4, length + 1);

  static String _after(String a) {
    final w = _width(_digit(a.codeUnitAt(0)), a.length);
    if (w > a.length) return '${a}V';
    final ds = _digitsPadded(a, w);
    var i = w - 1;
    while (i >= 0) {
      if (ds[i] < _base - 1) {
        ds[i]++;
        break;
      }
      ds[i] = 0;
      i--;
    }
    if (i < 0) return '${a}V';
    return _encode(ds, i + 1);
  }

  static String _before(String b) {
    final w = _width(_digit(b.codeUnitAt(0)), b.length);
    if (w > b.length) {
      final last = _digit(b.codeUnitAt(b.length - 1));
      return '${b.substring(0, b.length - 1)}${digits[last - 1]}V';
    }
    final ds = _digitsPadded(b, w);
    var i = w - 1;
    while (i >= 0) {
      if (ds[i] > 0) {
        ds[i]--;
        break;
      }
      ds[i] = _base - 1;
      i--;
    }
    if (i >= 0) {
      var end = w;
      while (end > 0 && ds[end - 1] == 0) {
        end--;
      }
      if (end > 0) return _encode(ds, end);
    }
    var j = 0;
    while (_digit(b.codeUnitAt(j)) == 0) {
      j++;
    }
    final d = _digit(b.codeUnitAt(j));
    final zeros = '0' * j;
    return d >= 2 ? zeros + digits[d - 1] : '${zeros}0V';
  }

  static List<int> _digitsPadded(String s, int w) =>
      List<int>.generate(w, (i) => i < s.length ? _digit(s.codeUnitAt(i)) : 0);

  static String _encode(List<int> ds, int length) {
    var end = length;
    while (end > 0 && ds[end - 1] == 0) {
      end--;
    }
    return String.fromCharCodes([
      for (var i = 0; i < end; i++) digits.codeUnitAt(ds[i]),
    ]);
  }

  static int _digit(int c) {
    if (c >= 0x30 && c <= 0x39) return c - 0x30;
    if (c >= 0x41 && c <= 0x5A) return c - 0x41 + 10;
    if (c >= 0x61 && c <= 0x7A) return c - 0x61 + 36;
    return -1;
  }
}
