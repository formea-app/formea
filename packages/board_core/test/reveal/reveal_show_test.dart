import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import '../scene/support/scene_fixtures.dart';
import '../scene/support/test_shapes.dart';

const _line = StrokeSpec(color: ColorValue.black, width: 2);

void main() {
  late Document doc;
  late SceneGeometry scene;
  late NodeId page2, layer2, page3;

  setUp(() {
    doc = blankDoc();
    scene = sceneOf(doc, shapes: TestShapes());
    page2 = const NodeId('p2');
    layer2 = const NodeId('l2');
    page3 = const NodeId('p3');
    run(doc, [
      CreateOp(page2, NodeKind.page, Props(PageNode.createProps(order: 'b'))),
      CreateOp(
        layer2,
        NodeKind.layer,
        Props(LayerNode.createProps(parent: page2, order: 'V')),
      ),
      CreateOp(page3, NodeKind.page, Props(PageNode.createProps(order: 'c'))),
      shapeOp('a', order: 'a', w: 100, h: 100, stroke: _line),
      shapeOp('b', parent: layer2, order: 'a', w: 100, h: 100, stroke: _line),
      shapeOp(
        'c',
        parent: layer2,
        order: 'b',
        x: 300,
        w: 100,
        h: 100,
        stroke: _line,
      ),
    ]);
  });
  tearDown(() => scene.dispose());

  test('one page is one scene with the plan of that page', () {
    final show = planRevealShow(scene, [page1], duration: 15);
    final plan = planReveal(scene, page1, duration: 15);
    expect(show.scenes, hasLength(1));
    expect(show.duration, 15);
    expect(show.scenes.single.start, 0);
    expect(show.scenes.single.fade, 0);
    expect(show.scenes.single.plan.hold, plan.hold);
    expect(show.scenes.single.plan.steps.length, plan.steps.length);
    expect(show.drawEnd, plan.drawEnd);
    expect(show.fadeAt(14), 0);
  });

  test('pages are scenes in order, back to back, adding up exactly', () {
    for (final seconds in [15.0, 30.0, 60.0, 180.0]) {
      final show = planRevealShow(scene, [page1, page2], duration: seconds);
      expect([for (final s in show.scenes) s.page], [page1, page2]);
      expect(show.scenes[0].start, 0);
      expect(show.scenes[1].start, closeTo(show.scenes[0].end, 1e-9));
      expect(show.duration, closeTo(seconds, 1e-9));
      expect(show.frameCount(30), (seconds * 30).round());
    }
  });

  test('each page draws for a time in proportion to its content', () {
    final show = planRevealShow(scene, [page1, page2], duration: 60);
    final one = show.scenes[0].plan, two = show.scenes[1].plan;
    expect(
      revealWeight(scene, page2),
      closeTo(2 * revealWeight(scene, page1), 1e-9),
    );
    expect(two.drawEnd, closeTo(2 * one.drawEnd, 1e-6));
    expect(one.hold, revealSceneHold);
    expect(two.hold, const RevealTiming().holdOf(60));
  });

  test('a finished page fades into the next at the end of its hold', () {
    final show = planRevealShow(scene, [page1, page2], duration: 60);
    final first = show.scenes[0];
    expect(first.fade, revealSceneFade);
    expect(show.scenes[1].fade, 0);
    expect(show.fadeAt(first.end - revealSceneFade - 0.01), 0);
    expect(show.fadeAt(first.end - revealSceneFade / 2), closeTo(0.5, 1e-9));
    expect(show.sceneIndexAt(first.end - 0.001), 0);
    expect(show.sceneIndexAt(first.end), 1);
    expect(show.fadeAt(first.end + 0.1), 0);
    expect(
      first.start + first.plan.drawEnd,
      lessThanOrEqualTo(first.end - first.fade),
    );
  });

  test('pages with nothing to draw are left out', () {
    final show = planRevealShow(scene, [page1, page3, page2], duration: 30);
    expect([for (final s in show.scenes) s.page], [page1, page2]);
    final empty = planRevealShow(scene, [page3], duration: 30);
    expect(empty.isEmpty, isTrue);
    expect(empty.scenes.single.page, page3);
    expect(revealWeight(scene, page3), 0);
  });

  test('a very short video of several pages still adds up', () {
    final show = planRevealShow(scene, [page1, page2], duration: 2);
    expect(show.duration, closeTo(2, 1e-9));
    for (final s in show.scenes) {
      expect(s.plan.duration, greaterThan(0));
      expect(s.fade, lessThanOrEqualTo(s.plan.hold + 1e-9));
    }
  });

  group('a narrated video', () {
    const timing = RevealTiming();

    test('draws for exactly as long as the voice, then holds', () {
      for (final voice in [4.0, 22.5, 47.0, 170.0]) {
        final hold = timing.holdAfterNarration(voice);
        final total = timing.durationForNarration(voice);
        expect(total, voice + hold);
        expect(hold, inInclusiveRange(1.5, 4));
        final plan = planReveal(scene, page1, duration: total, hold: hold);
        expect(plan.duration, total);
        expect(plan.drawEnd, closeTo(voice, 1e-9));
        expect(plan.steps.last.end, closeTo(voice, 1e-9));
        final show = planRevealShow(
          scene,
          [page1, page2],
          duration: total,
          hold: hold,
        );
        expect(show.duration, closeTo(total, 1e-9));
        expect(show.drawEnd, closeTo(voice, 1e-9));
      }
    });

    test('no voice at all is still a video', () {
      expect(timing.durationForNarration(0), 1.5);
      expect(timing.durationForNarration(-3), 1.5);
    });

    test('a hold longer than the video is the whole video', () {
      final plan = planReveal(scene, page1, duration: 2, hold: 9);
      expect(plan.hold, 2);
      expect(plan.drawEnd, 0);
    });
  });

  group('what the frame shows of a sheet', () {
    setUp(() => patch(doc, 'n1', {K.paperW: 600, K.paperH: 800}));

    test(
      'a small drawing on a large sheet is shown close, inside the paper',
      () {
        final plan = planReveal(scene, page1, duration: 15);
        final bounds = revealContentBounds(scene, page1, plan)!;
        expect(bounds.left, 0);
        expect(bounds.top, 0);
        expect(bounds.right, lessThan(200));
        expect(bounds.bottom, lessThan(200));
      },
    );

    test('content across most of the sheet shows the sheet', () {
      run(doc, [
        shapeOp(
          'wide',
          order: 'b',
          x: 20,
          y: 300,
          w: 560,
          h: 60,
          stroke: _line,
        ),
        shapeOp('low', order: 'c', x: 20, y: 700, w: 60, h: 60, stroke: _line),
      ]);
      final plan = planReveal(scene, page1, duration: 15);
      expect(
        revealContentBounds(scene, page1, plan),
        const Rect2.fromLTRB(0, 0, 600, 800),
      );
    });

    test('wide but short content keeps the width of the sheet only', () {
      run(doc, [
        shapeOp('wide', order: 'b', x: 20, y: 0, w: 560, h: 60, stroke: _line),
      ]);
      final plan = planReveal(scene, page1, duration: 15);
      final bounds = revealContentBounds(scene, page1, plan)!;
      expect(bounds.left, 0);
      expect(bounds.right, 600);
      expect(bounds.bottom, lessThan(200));
    });

    test('an empty sheet is the sheet', () {
      run(doc, [const DeleteOp(NodeId('a'))]);
      final plan = planReveal(scene, page1, duration: 15);
      expect(
        revealContentBounds(scene, page1, plan),
        const Rect2.fromLTRB(0, 0, 600, 800),
      );
    });
  });

  test('on an infinite page the frame shows what is drawn', () {
    final plan = planReveal(scene, page2, duration: 15);
    final bounds = revealContentBounds(scene, page2, plan)!;
    expect(bounds.left, lessThanOrEqualTo(0));
    expect(bounds.right, greaterThanOrEqualTo(400));
  });
}
