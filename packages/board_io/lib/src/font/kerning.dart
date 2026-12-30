library;

import 'dart:typed_data';

import 'layout_table.dart';

const int maxKernPairs = 10000;

Map<int, int>? kerningOf(ByteData gpos, Set<int> glyphs) {
  final table = LayoutTable(gpos, extension: 9);
  final total = <int, int>{};
  for (final index in table.lookupsOf(const {'kern'})) {
    final l = table.lookup(index);
    if (l.type != 2) return null;
    final here = <int, int>{};
    for (final s in l.subtables) {
      if (s.getUint16(4) != _advance || s.getUint16(6) != 0) return null;
      _pairs(s, glyphs, here);
    }
    for (final MapEntry(:key, :value) in here.entries) {
      total.update(key, (v) => v + value, ifAbsent: () => value);
    }
  }
  final keys = [
    for (final e in total.entries)
      if (e.value != 0) e.key,
  ]..sort();
  if (keys.length > maxKernPairs) return null;
  return {for (final k in keys) k: total[k]!};
}

const int _advance = 4;

void _pairs(ByteData s, Set<int> glyphs, Map<int, int> out) {
  final covered = [
    for (final e in coverage(s, s.getUint16(2)))
      if (glyphs.contains(e.$1)) e,
  ];
  if (s.getUint16(0) == 1) {
    for (final (left, i) in covered) {
      final set = s.getUint16(10 + 2 * i);
      final count = s.getUint16(set);
      for (var k = 0; k < count; k++) {
        final at = set + 2 + 4 * k;
        final right = s.getUint16(at);
        if (glyphs.contains(right)) {
          out.putIfAbsent(left << 16 | right, () => s.getInt16(at + 2));
        }
      }
    }
    return;
  }
  final classOfLeft = glyphClasses(s, s.getUint16(8));
  final classOfRight = glyphClasses(s, s.getUint16(10));
  final columns = s.getUint16(14);
  for (final (left, _) in covered) {
    final row = 16 + 2 * columns * classOfLeft(left);
    for (final right in glyphs) {
      out.putIfAbsent(
        left << 16 | right,
        () => s.getInt16(row + 2 * classOfRight(right)),
      );
    }
  }
}

Uint8List kernTable(Map<int, int> pairs) {
  final n = pairs.length;
  final log = n.bitLength - 1;
  final search = 6 * (1 << (log < 0 ? 0 : log));
  final t = ByteData(4 + 14 + 6 * n)
    ..setUint16(2, 1)
    ..setUint16(6, 14 + 6 * n)
    ..setUint16(8, 1)
    ..setUint16(10, n)
    ..setUint16(12, search)
    ..setUint16(14, log < 0 ? 0 : log)
    ..setUint16(16, 6 * n - search);
  var at = 18;
  for (final MapEntry(:key, :value) in pairs.entries) {
    t
      ..setUint32(at, key)
      ..setInt16(at + 4, value);
    at += 6;
  }
  return Uint8List.sublistView(t);
}
