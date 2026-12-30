library;

import 'dart:typed_data';

import 'layout_table.dart';

const Set<String> _byDefault = {
  'ccmp',
  'locl',
  'rlig',
  'rclt',
  'rvrn',
  'calt',
  'clig',
  'liga',
};

final class SubstitutionClosure {
  SubstitutionClosure(ByteData gsub, this.glyphs)
    : _table = LayoutTable(gsub, extension: 7);

  final LayoutTable _table;

  final Set<int> glyphs;

  final Set<int> _reached = {};
  final Map<int, FontLookup> _lookups = {};
  bool _changes = false;

  bool run() {
    _reached.addAll(_table.lookupsOf(_byDefault));
    var before = -1;
    while (before != glyphs.length + _reached.length) {
      before = glyphs.length + _reached.length;
      for (final i in _reached.toList()) {
        final l = _lookups[i] ??= _table.lookup(i);
        for (final s in l.subtables) {
          _apply(l.type, s);
        }
      }
    }
    return _changes;
  }

  void _give(Iterable<int> out) {
    _changes = true;
    glyphs.addAll(out);
  }

  Iterable<(int, int)> _covered(ByteData s, int offset) => coverage(
    s,
    offset,
  ).where((e) => glyphs.contains(e.$1)).toList(growable: false);

  bool _any(ByteData s, int offset) =>
      coverage(s, offset).any((e) => glyphs.contains(e.$1));

  void _apply(int type, ByteData s) {
    switch (type) {
      case 1:
        for (final (g, i) in _covered(s, s.getUint16(2))) {
          _give([
            s.getUint16(0) == 1
                ? (g + s.getInt16(4)) & 0xFFFF
                : s.getUint16(6 + 2 * i),
          ]);
        }
      case 2 || 3:
        for (final (_, i) in _covered(s, s.getUint16(2))) {
          final at = s.getUint16(6 + 2 * i);
          _give(numbers(s, at + 2, s.getUint16(at)));
        }
      case 4:
        _ligatures(s);
      case 5 || 6:
        _contexts(s, chained: type == 6);
      case 8:
        final back = s.getUint16(4), ahead = s.getUint16(6 + 2 * back);
        final around = [
          ...numbers(s, 6, back),
          ...numbers(s, 8 + 2 * back, ahead),
        ];
        if (!around.every((o) => _any(s, o))) return;
        final to = 10 + 2 * back + 2 * ahead;
        for (final (_, i) in _covered(s, s.getUint16(2))) {
          _give([s.getUint16(to + 2 * i)]);
        }
    }
  }

  void _ligatures(ByteData s) {
    for (final (_, i) in _covered(s, s.getUint16(2))) {
      final set = s.getUint16(6 + 2 * i);
      for (final o in numbers(s, set + 2, s.getUint16(set))) {
        final at = set + o;
        final parts = numbers(s, at + 4, s.getUint16(at + 2) - 1);
        if (parts.every(glyphs.contains)) _give([s.getUint16(at)]);
      }
    }
  }

  void _contexts(ByteData s, {required bool chained}) {
    switch (s.getUint16(0)) {
      case 3:
        var at = 2;
        List<int> places() {
          final n = s.getUint16(at);
          final out = numbers(s, at + 2, n);
          at += 2 + 2 * n;
          return out;
        }
        if (chained) {
          final all = [...places(), ...places(), ...places()];
          final records = s.getUint16(at);
          if (all.every((o) => _any(s, o))) _reach(s, at + 2, records);
        } else {
          final n = s.getUint16(2), records = s.getUint16(4);
          final all = numbers(s, 6, n);
          if (all.every((o) => _any(s, o))) _reach(s, 6 + 2 * n, records);
        }
      case 1:
        for (final (_, i) in _covered(s, s.getUint16(2))) {
          _rules(
            s,
            s.getUint16(6 + 2 * i),
            chained,
            glyphs.contains,
            glyphs.contains,
            glyphs.contains,
          );
        }
      case 2:
        if (!_any(s, s.getUint16(2))) return;
        bool Function(int) present(int offset) {
          final classOf = offset == 0 ? (int _) => 0 : glyphClasses(s, offset);
          final here = {for (final g in glyphs) classOf(g)};
          return here.contains;
        }
        final back = chained ? present(s.getUint16(4)) : (int _) => true;
        final input = present(s.getUint16(chained ? 6 : 4));
        final ahead = chained ? present(s.getUint16(8)) : (int _) => true;
        final sets = chained ? 10 : 6;
        final count = s.getUint16(sets);
        for (var c = 0; c < count; c++) {
          final set = s.getUint16(sets + 2 + 2 * c);
          if (set != 0 && input(c)) _rules(s, set, chained, back, input, ahead);
        }
    }
  }

  void _rules(
    ByteData s,
    int set,
    bool chained,
    bool Function(int) back,
    bool Function(int) input,
    bool Function(int) ahead,
  ) {
    if (set == 0) return;
    for (final o in numbers(s, set + 2, s.getUint16(set))) {
      var at = set + o;
      bool part(bool Function(int) test, {int less = 0}) {
        final n = s.getUint16(at) - less;
        final ok = numbers(s, at + 2, n).every(test);
        at += 2 + 2 * n;
        return ok;
      }

      if (chained) {
        final a = part(back), b = part(input, less: 1), c = part(ahead);
        if (a && b && c) _reach(s, at + 2, s.getUint16(at));
      } else {
        final n = s.getUint16(at) - 1, records = s.getUint16(at + 2);
        if (numbers(s, at + 4, n).every(input)) {
          _reach(s, at + 4 + 2 * n, records);
        }
      }
    }
  }

  void _reach(ByteData s, int at, int records) {
    for (var i = 0; i < records; i++) {
      _reached.add(s.getUint16(at + 4 * i + 2));
    }
  }
}
