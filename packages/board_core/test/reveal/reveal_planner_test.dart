import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import '../scene/support/scene_fixtures.dart';
import '../scene/support/test_shapes.dart';

CreateOp inkOp(
  String id, {
  String order = 'V',
  required List<Vec2> points,
  double x = 0,
  double y = 0,
  double w = 100,
  double h = 100,
  bool hidden = false,
}) => CreateOp(
  NodeId(id),
  NodeKind.ink,
  Props(
    InkNode.createProps(
      parent: layer1,
      order: order,
      x: x,
      y: y,
      w: w,
      h: h,
      hidden: hidden,
      samples: [for (final p in points) InkSample(p.x, p.y)],
    ),
  ),
);

CreateOp imageOp(String id, {String order = 'V'}) => CreateOp(
  NodeId(id),
  NodeKind.image,
  Props(
    ImageNode.createProps(
      parent: layer1,
      order: order,
      w: 200,
      h: 100,
      asset: 'abc',
    ),
  ),
);

const _line = StrokeSpec(color: ColorValue.black, width: 2);
final _fill = {K.fill: const SolidFill(ColorValue(0xFFFFEE88)).toJson()};

List<String> keys(int n) => FractionalIndex.nBetween(null, null, n);

double sumOf(Iterable<double> v) => v.fold(0, (a, b) => a + b);

void main() {
  late Document doc;
  late SceneGeometry scene;

  setUp(() {
    doc = blankDoc();
    scene = sceneOf(doc, shapes: TestShapes());
  });
  tearDown(() => scene.dispose());

  List<String> ids(RevealPlan plan) => [for (final s in plan.steps) s.id.value];

  group('order', () {
    test('paint order, which is creation order on an untouched page', () {
      run(doc, [
        shapeOp('a', order: 'a', stroke: _line),
        inkOp('b', order: 'b', points: const [Vec2(0, 0), Vec2(50, 50)]),
        shapeOp('c', order: 'c', x: 200, stroke: _line),
      ]);
      expect(ids(planReveal(scene, page1, duration: 15)), ['a', 'b', 'c']);
    });

    test('restacked nodes follow what is behind first', () {
      run(doc, [
        shapeOp('a', order: 'b', stroke: _line),
        shapeOp('b', order: 'a', x: 200, stroke: _line),
      ]);
      expect(ids(planReveal(scene, page1, duration: 15)), ['b', 'a']);
    });

    test('a connector waits for the nodes it is attached to', () {
      run(doc, [
        connectorOp(
          'link',
          order: 'a',
          from: const BoundEndpoint(NodeId('x')),
          to: const BoundEndpoint(NodeId('y')),
        ),
        shapeOp('x', order: 'b', stroke: _line),
        shapeOp('free', order: 'c', x: 500, stroke: _line),
        shapeOp('y', order: 'd', x: 300, stroke: _line),
        shapeOp('last', order: 'e', x: 700, stroke: _line),
      ]);
      expect(ids(planReveal(scene, page1, duration: 15)), [
        'x',
        'free',
        'y',
        'link',
        'last',
      ]);
    });

    test('a connector whose ends are already drawn keeps its place', () {
      run(doc, [
        shapeOp('x', order: 'a', stroke: _line),
        shapeOp('y', order: 'b', x: 300, stroke: _line),
        connectorOp(
          'link',
          order: 'c',
          from: const BoundEndpoint(NodeId('x')),
          to: const BoundEndpoint(NodeId('y')),
        ),
        shapeOp('z', order: 'd', x: 600, stroke: _line),
      ]);
      expect(ids(planReveal(scene, page1, duration: 15)), [
        'x',
        'y',
        'link',
        'z',
      ]);
    });

    test('hidden nodes and nodes that paint nothing are left out', () {
      run(doc, [
        shapeOp('a', order: 'a', stroke: _line),
        shapeOp('hidden', order: 'b', hidden: true, stroke: _line),
        inkOp('empty', order: 'c', points: const []),
        shapeOp(
          'clear',
          order: 'd',
          x: 300,
          stroke: _line,
          extra: {K.opacity: 0},
        ),
      ]);
      expect(ids(planReveal(scene, page1, duration: 15)), ['a']);
    });

    test('on a sheet: the backdrop first, nothing off the paper', () {
      patch(doc, 'n1', {K.paperW: 600, K.paperH: 800, K.paperAsset: 'pdf1'});
      run(doc, [
        shapeOp('on', order: 'a', x: 10, y: 10, stroke: _line),
        shapeOp('off', order: 'b', x: 2000, y: 10, stroke: _line),
      ]);
      final plan = planReveal(scene, page1, duration: 15);
      expect(ids(plan), ['n1', 'on']);
      expect(plan.steps.first.target, RevealTarget.backdrop);
      expect(plan.steps.first.phases.last.kind, RevealPhaseKind.fade);
      expect(
        revealContentBounds(scene, page1, plan),
        const Rect2.fromLTRB(0, 0, 600, 800),
      );
    });
  });

  group('phases', () {
    List<RevealPhaseKind> kinds(RevealPlan plan, String id) => [
      for (final p in plan.steps.firstWhere((s) => s.id.value == id).phases)
        p.kind,
    ];

    test('each kind of node is revealed its own way', () {
      run(doc, [
        inkOp('ink', order: 'a', points: const [Vec2(0, 0), Vec2(80, 0)]),
        shapeOp(
          'box',
          order: 'b',
          x: 200,
          stroke: _line,
          text: 'Hi',
          extra: _fill,
        ),
        shapeOp('note', order: 'c', x: 400, text: 'Note', extra: _fill),
        shapeOp('label', order: 'd', x: 600, text: 'Just text'),
        shapeOp('ghost', order: 'e', x: 800),
        connectorOp(
          'arrow',
          order: 'f',
          from: const FreeEndpoint(Vec2(0, 300)),
          to: const FreeEndpoint(Vec2(200, 300)),
          endMarker: Marker.arrow,
        ),
        connectorOp(
          'plain',
          order: 'g',
          from: const FreeEndpoint(Vec2(0, 400)),
          to: const FreeEndpoint(Vec2(200, 400)),
        ),
        imageOp('pic', order: 'h'),
      ]);
      final plan = planReveal(scene, page1, duration: 30);
      const travel = RevealPhaseKind.travel;
      expect(kinds(plan, 'ink'), [travel, RevealPhaseKind.trace]);
      expect(kinds(plan, 'box'), [
        travel,
        RevealPhaseKind.trace,
        RevealPhaseKind.body,
        RevealPhaseKind.text,
      ]);
      expect(kinds(plan, 'note'), [
        travel,
        RevealPhaseKind.body,
        RevealPhaseKind.text,
      ]);
      expect(kinds(plan, 'label'), [travel, RevealPhaseKind.text]);
      expect(kinds(plan, 'ghost'), [travel, RevealPhaseKind.fade]);
      expect(kinds(plan, 'arrow'), [
        travel,
        RevealPhaseKind.trace,
        RevealPhaseKind.body,
      ]);
      expect(kinds(plan, 'plain'), [travel, RevealPhaseKind.trace]);
      expect(kinds(plan, 'pic'), [travel, RevealPhaseKind.fade]);
    });

    test('phases are back to back and the travel is short', () {
      run(doc, [
        for (var i = 0; i < 6; i++)
          shapeOp(
            's$i',
            order: keys(6)[i],
            x: i * 150.0,
            stroke: _line,
            text: 'T$i',
            extra: _fill,
          ),
      ]);
      final plan = planReveal(scene, page1, duration: 30);
      for (final s in plan.steps) {
        for (var i = 1; i < s.phases.length; i++) {
          expect(s.phases[i].start, s.phases[i - 1].end);
        }
        final travel = s.phaseOf(RevealPhaseKind.travel)!;
        expect(
          travel.duration,
          lessThanOrEqualTo(const RevealTiming().travelMax + 1e-12),
        );
        expect(travel.duration, lessThanOrEqualTo(s.duration * 0.25 + 1e-12));
      }
    });
  });

  group('time', () {
    void fill(int count) => run(doc, [
      for (final (i, key) in keys(count).indexed)
        inkOp(
          'k$i',
          order: key,
          x: (i % 40) * 20.0,
          y: (i ~/ 40) * 20.0,
          points: [const Vec2(0, 0), Vec2(10 + (i * 37 % 90).toDouble(), 5)],
        ),
    ]);

    for (final seconds in [15.0, 30.0, 60.0, 180.0]) {
      test('lead, steps and hold add up to $seconds s exactly', () {
        fill(25);
        final plan = planReveal(scene, page1, duration: seconds);
        expect(plan.duration, seconds);
        expect(plan.steps.first.start, closeTo(plan.lead, 1e-9));
        for (var i = 1; i < plan.steps.length; i++) {
          expect(plan.steps[i].start, plan.steps[i - 1].end);
        }
        expect(plan.steps.last.end, closeTo(plan.drawEnd, 1e-9));
        expect(
          plan.lead + sumOf(plan.steps.map((s) => s.duration)) + plan.hold,
          closeTo(seconds, 1e-9),
        );
        expect(plan.frameCount(30), (seconds * 30).round());
      });
    }

    test('time follows the length of what is drawn', () {
      run(doc, [
        inkOp('short', order: 'a', points: const [Vec2(0, 0), Vec2(100, 0)]),
        inkOp('long', order: 'b', points: const [Vec2(0, 0), Vec2(300, 0)]),
        for (var i = 0; i < 8; i++)
          inkOp(
            'f$i',
            order: 'c${keys(8)[i]}',
            y: 200,
            points: const [Vec2(0, 0), Vec2(200, 0)],
          ),
      ]);
      final plan = planReveal(scene, page1, duration: 30);
      final short = plan.steps[0].duration, long = plan.steps[1].duration;
      expect(long / short, closeTo(3, 1e-9));
    });

    test('one huge stroke is capped; tiny ones get a minimum', () {
      run(doc, [
        inkOp('huge', order: 'a', points: const [Vec2(0, 0), Vec2(100000, 0)]),
        for (var i = 0; i < 9; i++)
          inkOp(
            'dot$i',
            order: 'b${keys(9)[i]}',
            points: const [Vec2(0, 0), Vec2(0.1, 0)],
          ),
      ]);
      final plan = planReveal(scene, page1, duration: 30);
      final drawing = plan.drawEnd - plan.lead;
      expect(plan.steps.first.duration, closeTo(drawing * 0.2, 1e-9));
      for (final s in plan.steps.skip(1)) {
        expect(s.duration, greaterThanOrEqualTo(0.15 - 1e-9));
      }
      expect(sumOf(plan.steps.map((s) => s.duration)), closeTo(drawing, 1e-9));
    });

    test('more steps than the floor allows: equal shares', () {
      fill(400);
      final plan = planReveal(scene, page1, duration: 15);
      final drawing = plan.drawEnd - plan.lead;
      for (final s in plan.steps) {
        expect(s.duration, closeTo(drawing / 400, 1e-9));
      }
    });

    test('a single step gets the whole drawing time', () {
      run(doc, [shapeOp('a', stroke: _line)]);
      final plan = planReveal(scene, page1, duration: 15);
      expect(
        plan.steps.single.duration,
        closeTo(plan.drawEnd - plan.lead, 1e-9),
      );
    });

    test('an empty page holds for the whole video', () {
      final plan = planReveal(scene, page1, duration: 15);
      expect(plan.isEmpty, isTrue);
      expect(plan.hold, 15);
      expect(plan.stepIndexAt(3), -1);
    });

    test('the same page always gives the same plan', () {
      fill(60);
      String dump(RevealPlan p) => [
        for (final s in p.steps)
          '${s.id}:${s.phases.map((ph) => '${ph.kind.name}@${ph.start}-${ph.end}').join(',')}',
      ].join('|');
      final first = dump(planReveal(scene, page1, duration: 60));
      final again = dump(planReveal(scene, page1, duration: 60));
      final other = sceneOf(
        Document.fromNodes(doc.allNodes),
        shapes: TestShapes(),
      );
      addTearDown(other.dispose);
      expect(again, first);
      expect(dump(planReveal(other, page1, duration: 60)), first);
    });
  });

  group('lookups', () {
    test('stepIndexAt and stateOf agree with the times', () {
      run(doc, [
        for (var i = 0; i < 5; i++)
          shapeOp('s$i', order: keys(5)[i], x: i * 150.0, stroke: _line),
      ]);
      final plan = planReveal(scene, page1, duration: 15);
      expect(plan.stepIndexAt(0), -1);
      expect(plan.stepIndexAt(plan.duration), plan.steps.length);
      for (var i = 0; i < plan.steps.length; i++) {
        final s = plan.steps[i];
        final mid = (s.start + s.end) / 2;
        expect(plan.stepIndexAt(mid), i);
        expect(plan.stepIndexAt(s.start), i);
        expect(plan.stateOf(i, mid), RevealState.partial);
        expect(plan.stateOf(i, s.end), RevealState.done);
        expect(plan.stateOf(i, s.start - 1e-6), RevealState.hidden);
        expect(s.phaseAt(mid), isNotNull);
      }
    });
  });

  group('allocateDurations', () {
    test('proportional when nothing hits a bound', () {
      expect(allocateDurations([1, 2, 3], 6, min: 0, max: 6), [1.0, 2.0, 3.0]);
    });

    test('ceilings and floors, still summing to the total', () {
      final rng = math.Random(7);
      for (var round = 0; round < 200; round++) {
        final n = 1 + rng.nextInt(40);
        final weights = [
          for (var i = 0; i < n; i++)
            rng.nextBool() ? rng.nextDouble() * 5 : rng.nextDouble() * 5000,
        ];
        const total = 20.0;
        final min = math.min(0.15, total / n);
        final max = math.max(total * 0.2, total / n);
        final d = allocateDurations(weights, total, min: min, max: max);
        expect(sumOf(d), closeTo(total, 1e-9));
        for (final v in d) {
          expect(v, greaterThanOrEqualTo(min - 1e-9));
          expect(v, lessThanOrEqualTo(max + 1e-9));
        }
      }
    });

    test('weights that are not positive still get time', () {
      final d = allocateDurations([0, -1, double.nan, 2], 10, min: 0, max: 10);
      expect(d.every((v) => v > 0), isTrue);
      expect(sumOf(d), closeTo(10, 1e-9));
    });
  });
}
