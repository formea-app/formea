import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

RevealPlan _plan(int n, {double seconds = 3, double hold = 2}) {
  const lead = 0.5;
  return RevealPlan(
    duration: lead + n * seconds + hold,
    lead: lead,
    hold: hold,
    steps: [
      for (var i = 0; i < n; i++)
        RevealStep(
          id: NodeId('s$i'),
          target: RevealTarget.node,
          weight: 100,
          phases: [
            RevealPhase(
              RevealPhaseKind.trace,
              lead + i * seconds,
              lead + (i + 1) * seconds,
            ),
          ],
        ),
    ],
  );
}

const _vertical = VideoFrameSpec(width: 720, height: 1280);

bool _inside(Rect2 inner, Rect2 outer, [double slack = 1e-6]) =>
    inner.left >= outer.left - slack &&
    inner.top >= outer.top - slack &&
    inner.right <= outer.right + slack &&
    inner.bottom <= outer.bottom + slack;

void main() {
  group('VideoFrameSpec.viewOf', () {
    test('wide content sits in the middle of a vertical frame', () {
      const content = Rect2.fromLTRB(100, 200, 900, 500);
      final view = _vertical.viewOf(content);
      expect(view.width / view.height, closeTo(720 / 1280, 1e-9));
      expect(view.center.x, closeTo(content.center.x, 1e-9));
      expect(view.center.y, closeTo(content.center.y, 1e-9));
      expect(
        content.top - view.top,
        closeTo(view.bottom - content.bottom, 1e-9),
      );
      final scale = 720 / view.width;
      expect((content.left - view.left) * scale, closeTo(0.06 * 720, 1e-6));
    });

    test('tall content fills the height, centred across', () {
      const content = Rect2.fromLTRB(0, 0, 100, 1000);
      final view = _vertical.viewOf(content);
      final scale = 720 / view.width;
      expect((content.top - view.top) * scale, closeTo(0.06 * 720, 1e-6));
      expect(view.center.x, closeTo(50, 1e-9));
    });

    test('the band of the mark lifts the content off the bottom', () {
      const spec = VideoFrameSpec(width: 720, height: 1280, bottomExtra: 0.05);
      const content = Rect2.fromLTRB(0, 0, 100, 1000);
      final view = spec.viewOf(content);
      final scale = 720 / view.width;
      expect((content.top - view.top) * scale, closeTo(0.06 * 720, 1e-6));
      expect((view.bottom - content.bottom) * scale, closeTo(0.11 * 720, 1e-6));
    });

    test('a point still gives a finite view', () {
      final view = _vertical.viewOf(const Rect2.fromLTWH(5, 5, 0, 0));
      expect(view.width.isFinite && view.width > 0, isTrue);
      expect(view.center.x, closeTo(5, 1e-9));
    });
  });

  group('RevealCamera', () {
    final bounds = <Rect2?>[
      for (var i = 0; i < 4; i++) Rect2.fromLTWH(i * 1000.0, 0, 200, 150),
    ];
    final content = bounds.whereType<Rect2>().reduce((a, b) => a.union(b));
    final whole = _vertical.viewOf(content);

    RevealCamera follow([RevealPlan? plan]) => RevealCamera.follow(
      plan: plan ?? _plan(4),
      bounds: bounds,
      frame: _vertical,
      whole: whole,
    );

    test('a page much larger than what is drawn: the camera follows', () {
      final plan = _plan(4);
      final camera = follow(plan);
      expect(camera.isMoving, isTrue);
      for (var i = 0; i < 4; i++) {
        final s = plan.steps[i];
        final view = camera.viewAt((s.start + s.end) / 2);
        expect(_inside(bounds[i]!, view), isTrue, reason: 'step $i in view');
        expect(whole.width / view.width, greaterThan(1.4));
        expect(whole.width / view.width, lessThanOrEqualTo(3 + 1e-9));
      }
    });

    test('the finished page is held whole', () {
      final plan = _plan(4);
      final camera = follow(plan);
      expect(camera.viewAt(plan.duration), whole);
      expect(camera.settledAt, lessThan(plan.duration));
      expect(camera.settledAt, greaterThan(plan.drawEnd));
    });

    test('no view leaves the whole page and none is distorted', () {
      final plan = _plan(4);
      final camera = follow(plan);
      for (var f = 0; f <= plan.frameCount(30); f++) {
        final view = camera.viewAt(f / 30);
        expect(_inside(view, whole, 1e-6), isTrue, reason: 'frame $f');
        expect(view.width / view.height, closeTo(720 / 1280, 1e-9));
      }
    });

    test('moves are eased: no jump from one frame to the next', () {
      final plan = _plan(4);
      final camera = follow(plan);
      var previous = camera.viewAt(0);
      var largest = 0.0;
      for (var f = 1; f <= plan.frameCount(30); f++) {
        final view = camera.viewAt(f / 30);
        final step = math.max(
          (view.center.x - previous.center.x).abs(),
          (view.center.y - previous.center.y).abs(),
        );
        largest = math.max(largest, step / previous.width);
        previous = view;
      }
      expect(largest, lessThan(0.1));
      expect(largest, greaterThan(0));
    });

    test('a move starts and ends at rest', () {
      final camera = follow();
      final m = camera.moves.first;
      final a = camera.viewAt(m.start + 1 / 300);
      final b = camera.viewAt(m.end - 1 / 300);
      expect(
        (a.center.x - m.from.center.x).abs() / m.from.width,
        lessThan(1e-3),
      );
      expect((b.center.x - m.to.center.x).abs() / m.to.width, lessThan(1e-3));
    });

    test('the same plan always gives the same camera', () {
      final a = follow(), b = follow();
      expect(a.moves.length, b.moves.length);
      for (var f = 0; f < 500; f++) {
        expect(a.viewAt(f / 30), b.viewAt(f / 30));
      }
    });

    test('a page that reads well whole is not moved over', () {
      final near = <Rect2?>[
        for (var i = 0; i < 4; i++)
          Rect2.fromLTWH((i % 2) * 320.0, (i ~/ 2) * 520.0, 300, 500),
      ];
      final all = near.whereType<Rect2>().reduce((a, b) => a.union(b));
      final camera = RevealCamera.follow(
        plan: _plan(4),
        bounds: near,
        frame: _vertical,
        whole: _vertical.viewOf(all),
      );
      expect(camera.isMoving, isFalse);
      expect(camera.viewAt(3), _vertical.viewOf(all));
    });

    test('groups too short to rest on are framed with a neighbour', () {
      final plan = _plan(4, seconds: 0.3);
      final camera = follow(plan);
      const o = CameraOptions();
      var previousEnd = 0.0;
      for (final m in camera.moves) {
        expect(m.start, greaterThanOrEqualTo(previousEnd));
        previousEnd = m.end;
      }
      expect(camera.moves.length, lessThanOrEqualTo(1));
      expect(o.minDwell, greaterThan(4 * 0.3));
    });

    test('steps without bounds stay with the group before them', () {
      final camera = RevealCamera.follow(
        plan: _plan(4),
        bounds: [bounds[0], null, bounds[2], null],
        frame: _vertical,
        whole: whole,
      );
      final plan = _plan(4);
      expect(
        camera.viewAt(plan.steps[1].start + 2),
        camera.viewAt(plan.steps[0].start + 1.5),
      );
    });

    test('nothing to draw: a still camera', () {
      final camera = RevealCamera.follow(
        plan: RevealPlan(duration: 5, lead: 0, hold: 5, steps: const []),
        bounds: const [],
        frame: _vertical,
        whole: whole,
      );
      expect(camera.isMoving, isFalse);
      expect(camera.viewAt(2), whole);
    });
  });
}
