@Tags(['perf'])
library;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/scene_fixtures.dart';

void main() {
  test(
    '50 000 nodes: viewport query, hit test, moving 1 000 nodes',
    () {
      double ms(Stopwatch s) => s.elapsedMicroseconds / 1000;
      String stats(List<double> xs) {
        final s = [...xs]..sort();
        return 'best ${s.first.toStringAsFixed(3)} ms, '
            'median ${s[s.length ~/ 2].toStringAsFixed(3)} ms';
      }

      double median(List<double> xs) => ([...xs]..sort())[xs.length ~/ 2];

      const cols = 250, rows = 200, pitch = 40.0;
      final doc = blankDoc();
      final orders = FractionalIndex.nBetween(null, null, cols * rows);
      final build = Stopwatch()..start();
      doc.apply(
        Transaction([
          for (var r = 0; r < rows; r++)
            for (var c = 0; c < cols; c++)
              shapeOp(
                's${r}_$c',
                order: orders[r * cols + c],
                x: c * pitch,
                y: r * pitch,
                w: 30,
                h: 30,
              ),
        ]),
      );
      build.stop();
      expect(doc.nodeCount, greaterThanOrEqualTo(cols * rows));

      final scene = sceneOf(doc);
      const viewport = Rect2.fromLTWH(
        2000,
        2000,
        40 * pitch - 1,
        25 * pitch - 1,
      );
      final first = Stopwatch()..start();
      expect(scene.nodesInRect(page1, viewport), hasLength(1000));
      first.stop();

      final queries = <double>[];
      for (var i = 0; i < 30; i++) {
        final s = Stopwatch()..start();
        final ids = scene.nodesInRect(page1, viewport);
        s.stop();
        expect(ids, hasLength(1000));
        queries.add(ms(s));
      }

      final hits = <double>[];
      for (var i = 0; i < 30; i++) {
        final s = Stopwatch()..start();
        final h = scene.hitTest(page1, Vec2(2015.0 + i * pitch, 2015));
        s.stop();
        expect(h, isNotNull);
        hits.add(ms(s));
      }

      final moved = <String>{
        for (var k = 0; k < 1000; k++) 's${(k * 7) % rows}_${(k * 13) % cols}',
      }.toList();
      expect(moved, hasLength(1000));
      final updates = <double>[];
      final applies = <double>[];
      for (var round = 1; round <= 10; round++) {
        final ops = [
          for (final id in moved)
            UpdateOp(NodeId(id), {
              K.x: _baseX(id, pitch) + round * 7,
              K.y: _baseY(id, pitch) + round * 7,
            }),
        ];
        final s = Stopwatch()..start();
        doc.apply(Transaction(ops));
        applies.add(ms(s));
        scene.nodesInRect(page1, viewport);
        s.stop();
        updates.add(ms(s));
      }
      final probe = doc.nodeAs<ShapeNode>(NodeId(moved.first))!;
      expect(
        scene.nodesInRect(
          page1,
          Rect2.fromLTWH(probe.x + 1, probe.y + 1, 1, 1),
        ),
        contains(probe.id),
      );

      scene.dispose();
      final docOnly = <double>[];
      for (var round = 11; round <= 20; round++) {
        final ops = [
          for (final id in moved)
            UpdateOp(NodeId(id), {
              K.x: _baseX(id, pitch) + round * 7,
              K.y: _baseY(id, pitch) + round * 7,
            }),
        ];
        final s = Stopwatch()..start();
        doc.apply(Transaction(ops));
        s.stop();
        docOnly.add(ms(s));
      }

      // ignore: avoid_print
      print(
        'scene perf (${cols * rows} shapes):\n'
        '  build document: ${ms(build).toStringAsFixed(1)} ms\n'
        '  first query (builds the page index): '
        '${ms(first).toStringAsFixed(1)} ms\n'
        '  viewport query, 1 000 results: ${stats(queries)}\n'
        '  hit test: ${stats(hits)}\n'
        '  move 1 000 nodes (apply + flush + query): ${stats(updates)}\n'
        '    of which apply (document + scene listener): ${stats(applies)}\n'
        '  same apply without a scene: ${stats(docOnly)}',
      );

      expect(median(queries), lessThan(20));
      expect(median(hits), lessThan(5));
      expect(median(updates), lessThan(30 + median(docOnly)));
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}

double _baseX(String id, double pitch) =>
    int.parse(id.substring(id.indexOf('_') + 1)) * pitch;

double _baseY(String id, double pitch) =>
    int.parse(id.substring(1, id.indexOf('_'))) * pitch;
