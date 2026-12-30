import 'dart:math';

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

const p1 = NodeId('p1');
const p2 = NodeId('p2');
NodeId n(int i) => NodeId('n$i');

Set<NodeId> q(
  SpatialIndex index,
  Rect2 r, {
  NodeId page = p1,
  bool full = false,
}) {
  final out = index.query(page, r, fullyContained: full);
  final set = out.toSet();
  expect(set.length, out.length, reason: 'duplicates in $out');
  return set;
}

void main() {
  test('overlap is edge-inclusive; fully contained is stricter', () {
    final index = SpatialIndex()
      ..insert(n(1), p1, const Rect2.fromLTRB(0, 0, 10, 10))
      ..insert(n(2), p1, const Rect2.fromLTRB(20, 0, 30, 10));
    expect(q(index, const Rect2.fromLTRB(10, 10, 15, 15)), {n(1)});
    expect(q(index, const Rect2.fromLTRB(-5, -5, 25, 15)), {n(1), n(2)});
    expect(q(index, const Rect2.fromLTRB(-5, -5, 25, 15), full: true), {n(1)});
    expect(q(index, const Rect2.fromLTRB(11, 0, 19, 10)), isEmpty);
  });

  test('pages are separate', () {
    final index = SpatialIndex()
      ..insert(n(1), p1, const Rect2.fromLTRB(0, 0, 10, 10))
      ..insert(n(2), p2, const Rect2.fromLTRB(0, 0, 10, 10));
    expect(q(index, const Rect2.fromLTRB(0, 0, 5, 5)), {n(1)});
    expect(q(index, const Rect2.fromLTRB(0, 0, 5, 5), page: p2), {n(2)});
    expect(index.pageOf(n(2)), p2);
    index.removePage(p2);
    expect(index.contains(n(2)), isFalse);
    expect(index.length, 1);
  });

  test('an item spanning several cells is found once, also with negatives', () {
    final index = SpatialIndex(cellSize: 10)
      ..insert(n(1), p1, const Rect2.fromLTRB(-25, -25, 25, 25));
    expect(q(index, const Rect2.fromLTRB(-30, -30, 30, 30)), {n(1)});
    expect(q(index, const Rect2.fromLTRB(-24, -24, -23, -23)), {n(1)});
  });

  test('items over the cell limit and non-finite items overflow', () {
    final index = SpatialIndex(cellSize: 10, maxCellsPerEntry: 4)
      ..insert(n(1), p1, const Rect2.fromLTRB(0, 0, 100, 100))
      ..insert(n(2), p1, const Rect2.fromLTRB(0, 0, double.infinity, 5))
      ..insert(n(3), p1, const Rect2.fromLTRB(1e12, 1e12, 1e12 + 1, 1e12 + 1));
    expect(q(index, const Rect2.fromLTRB(50, 50, 51, 51)), {n(1)});
    expect(q(index, const Rect2.fromLTRB(500, 0, 501, 1)), {n(2)});
    expect(q(index, const Rect2.fromLTRB(1e12, 1e12, 1e12, 1e12)), {n(3)});
    expect(index.idsOn(p1).toSet(), {n(1), n(2), n(3)});
  });

  test('re-inserting moves the item; remove and clear', () {
    final index = SpatialIndex(cellSize: 10)
      ..insert(n(1), p1, const Rect2.fromLTRB(0, 0, 5, 5));
    index.insert(n(1), p1, const Rect2.fromLTRB(1, 1, 6, 6));
    expect(index.boundsOf(n(1)), const Rect2.fromLTRB(1, 1, 6, 6));
    index.insert(n(1), p1, const Rect2.fromLTRB(100, 100, 105, 105));
    expect(q(index, const Rect2.fromLTRB(0, 0, 9, 9)), isEmpty);
    expect(q(index, const Rect2.fromLTRB(100, 100, 101, 101)), {n(1)});
    index.insert(n(1), p2, const Rect2.fromLTRB(100, 100, 105, 105));
    expect(q(index, const Rect2.fromLTRB(100, 100, 101, 101)), isEmpty);
    expect(index.remove(n(1)), isTrue);
    expect(index.remove(n(1)), isFalse);
    index
      ..insert(n(2), p1, Rect2.zero)
      ..clear();
    expect(index.length, 0);
    expect(q(index, const Rect2.fromLTRB(-1, -1, 1, 1)), isEmpty);
  });

  test('an infinite query scans the page', () {
    final index = SpatialIndex()
      ..insert(n(1), p1, const Rect2.fromLTRB(0, 0, 5, 5))
      ..insert(n(2), p1, const Rect2.fromLTRB(1e6, 1e6, 1e6 + 5, 1e6 + 5));
    const all = Rect2.fromLTRB(
      double.negativeInfinity,
      double.negativeInfinity,
      double.infinity,
      double.infinity,
    );
    expect(q(index, all), {n(1), n(2)});
    expect(q(index, const Rect2.fromLTRB(-1e9, -1e9, 1e9, 1e9)), {n(1), n(2)});
  });

  test('random inserts, moves and removals match a brute-force scan', () {
    final rnd = Random(7);
    final index = SpatialIndex(cellSize: 64, maxCellsPerEntry: 16);
    final truth = <NodeId, (NodeId, Rect2)>{};
    Rect2 randomRect() {
      final x = rnd.nextDouble() * 4000 - 2000;
      final y = rnd.nextDouble() * 4000 - 2000;
      final big = rnd.nextInt(20) == 0;
      final w = rnd.nextDouble() * (big ? 2000 : 100);
      final h = rnd.nextDouble() * (big ? 2000 : 100);
      return Rect2.fromLTWH(x, y, w, h);
    }

    for (var step = 0; step < 3000; step++) {
      final id = n(rnd.nextInt(300));
      if (rnd.nextInt(5) == 0) {
        index.remove(id);
        truth.remove(id);
      } else {
        final page = rnd.nextBool() ? p1 : p2;
        final r = randomRect();
        index.insert(id, page, r);
        truth[id] = (page, r);
      }
      if (step % 50 == 0) {
        for (var k = 0; k < 10; k++) {
          final probe = randomRect();
          final full = rnd.nextBool();
          for (final page in [p1, p2]) {
            final expected = {
              for (final e in truth.entries)
                if (e.value.$1 == page &&
                    (full
                        ? probe.containsRect(e.value.$2)
                        : probe.overlaps(e.value.$2)))
                  e.key,
            };
            expect(q(index, probe, page: page, full: full), expected);
          }
        }
      }
    }
    expect(index.length, truth.length);
  });
}
