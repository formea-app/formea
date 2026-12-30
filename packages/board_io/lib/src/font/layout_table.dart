library;

import 'dart:typed_data';

typedef FontLookup = ({int type, List<ByteData> subtables});

final class LayoutTable {
  LayoutTable(this.table, {required this.extension});

  final ByteData table;

  final int extension;

  List<int> lookupsOf(Set<String> tags) {
    final features = ByteData.sublistView(table, table.getUint16(6));
    final out = <int>{};
    final count = features.getUint16(0);
    for (var i = 0; i < count; i++) {
      final at = 2 + 6 * i;
      final tag = String.fromCharCodes([
        for (var k = 0; k < 4; k++) features.getUint8(at + k),
      ]);
      if (!tags.contains(tag)) continue;
      final f = features.getUint16(at + 4);
      final n = features.getUint16(f + 2);
      for (var k = 0; k < n; k++) {
        out.add(features.getUint16(f + 4 + 2 * k));
      }
    }
    return out.toList()..sort();
  }

  FontLookup lookup(int index) {
    final list = ByteData.sublistView(table, table.getUint16(8));
    final l = ByteData.sublistView(list, list.getUint16(2 + 2 * index));
    var type = l.getUint16(0);
    final subtables = <ByteData>[];
    final count = l.getUint16(4);
    for (var i = 0; i < count; i++) {
      var s = ByteData.sublistView(l, l.getUint16(6 + 2 * i));
      if (l.getUint16(0) == extension) {
        type = s.getUint16(2);
        s = ByteData.sublistView(s, s.getUint32(4));
      }
      subtables.add(s);
    }
    return (type: type, subtables: subtables);
  }
}

Iterable<(int glyph, int index)> coverage(ByteData parent, int offset) sync* {
  final t = ByteData.sublistView(parent, offset);
  final count = t.getUint16(2);
  if (t.getUint16(0) == 1) {
    for (var i = 0; i < count; i++) {
      yield (t.getUint16(4 + 2 * i), i);
    }
    return;
  }
  for (var i = 0; i < count; i++) {
    final at = 4 + 6 * i;
    final start = t.getUint16(at), end = t.getUint16(at + 2);
    final first = t.getUint16(at + 4);
    for (var g = start; g <= end; g++) {
      yield (g, first + g - start);
    }
  }
}

int Function(int glyph) glyphClasses(ByteData parent, int offset) {
  final t = ByteData.sublistView(parent, offset);
  final classes = <int, int>{};
  if (t.getUint16(0) == 1) {
    final first = t.getUint16(2), count = t.getUint16(4);
    for (var i = 0; i < count; i++) {
      classes[first + i] = t.getUint16(6 + 2 * i);
    }
  } else {
    final count = t.getUint16(2);
    for (var i = 0; i < count; i++) {
      final at = 4 + 6 * i;
      final end = t.getUint16(at + 2), c = t.getUint16(at + 4);
      for (var g = t.getUint16(at); g <= end; g++) {
        classes[g] = c;
      }
    }
  }
  return (g) => classes[g] ?? 0;
}

List<int> numbers(ByteData t, int at, int count) => [
  for (var i = 0; i < count; i++) t.getUint16(at + 2 * i),
];
