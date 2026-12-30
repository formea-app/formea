library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

CreateOp _stroke(TestRig r, int i, List<Vec2> points, List<Op> before) {
  final box = Rect2.fromPoints(points);
  return CreateOp(
    NodeId('s$i'),
    NodeKind.ink,
    Props(
      InkNode.createProps(
        parent: r.c.ensureLayer(before),
        order: 'V${i.toString().padLeft(6, '0')}V',
        x: box.left,
        y: box.top,
        w: math.max(box.width, 1),
        h: math.max(box.height, 1),
        size: 2,
        samples: [
          for (final (k, p) in points.indexed)
            InkSample(p.x - box.left, p.y - box.top, timeMs: k * 8),
        ],
      ),
    ),
  );
}

List<double> _rub(TestRig r, List<Vec2> path) {
  r.down(path.first);
  final out = <double>[];
  for (final p in path.skip(1)) {
    final w = Stopwatch()..start();
    r.move(p);
    r.c.scene.nodesInRect(r.c.pageId, const Rect2.fromLTWH(0, 0, 1000, 800));
    out.add(w.elapsedMicroseconds / 1000);
  }
  r.up(path.last);
  return out..sort();
}

void _report(String what, List<double> ms) {
  String f(double v) => v.toStringAsFixed(2);
  // ignore: avoid_print, the
  print(
    '$what: median ${f(ms[ms.length ~/ 2])} ms, '
    'p95 ${f(ms[(ms.length * 0.95).floor()])} ms, worst ${f(ms.last)} ms',
  );
}

void main() {
  test('a scribble of 6000 samples rubbed all over', () {
    final r = TestRig();
    final ops = <Op>[];
    ops.add(
      _stroke(r, 0, [
        for (var i = 0; i < 6000; i++)
          Vec2(
            500 + 400 * math.sin(i / 15),
            100 + i * 0.1 + 8 * math.cos(i / 4),
          ),
      ], ops),
    );
    r.c.apply(ops, label: 'x');
    r.c.setTool('eraser');
    final ms = _rub(r, [
      for (var i = 0; i <= 200; i++) Vec2(300 + i * 2, 120 + i * 2.5),
    ]);
    _report('long stroke (${r.content.length} pieces)', ms);
    expect(r.content.length, greaterThan(20));
    expect(ms[ms.length ~/ 2], lessThan(50));
    final undo = Stopwatch()..start();
    r.c.undo();
    expect(r.content, hasLength(1));
    expect(undo.elapsedMilliseconds, lessThan(500));
  });

  for (final whole in [false, true]) {
    test('a page of 4000 strokes (whole strokes: $whole)', () {
      final r = TestRig(
        settings: quietSettings.copyWith(
          eraser: EraserChoice(size: EraserSize.large, wholeStrokes: whole),
        ),
      );
      final ops = <Op>[];
      for (var i = 0; i < 4000; i++) {
        final x = 10.0 + (i % 100) * 9.5, y = 10.0 + (i ~/ 100) * 19;
        ops.add(
          _stroke(r, i, [
            for (var k = 0; k < 30; k++)
              Vec2(x + 4 * math.sin(k / 3), y + k * 0.4),
          ], ops),
        );
      }
      r.c.apply(ops, label: 'x');
      r.c.setTool('eraser');
      final ms = _rub(r, [
        for (var i = 0; i <= 150; i++)
          Vec2(20 + i * 6, 380 + 200 * math.sin(i / 12)),
      ]);
      _report('dense page, whole strokes $whole', ms);
      expect(ms[ms.length ~/ 2], lessThan(50));
      final undo = Stopwatch()..start();
      r.c.undo();
      expect(r.content, hasLength(4000));
      expect(undo.elapsedMilliseconds, lessThan(1000));
    });
  }
}
