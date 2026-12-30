library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

void main() {
  late TestRig r;
  setUp(() => r = TestRig(profile: BoardProfile.notebook));

  NodeId symbol(double x, double y, {String id = 'elec.resistor'}) =>
      r.c.insertShape(id, center: Vec2(x, y), select: false);

  Endpoint on(NodeId id, int index) {
    final p = terminalsOf(r.c, r.shape(id))[index];
    return BoundEndpoint(
      id,
      anchor: FixedAnchor(p.u, p.v),
      fallback: r.c.scene.anchorPosition(id, p.u, p.v),
    );
  }

  Vec2 at(Endpoint e) => (e as BoundEndpoint).fallback;

  NodeId wire(
    Endpoint from,
    Endpoint to, {
    Map<String, Object?> props = wireProps,
    List<Vec2> through = const [],
  }) => r.c.insertConnector(
    from,
    to,
    props: {
      ...props,
      if (through.isNotEmpty)
        K.points: [
          for (final p in through) [p.x, p.y],
        ],
    },
    select: false,
  );

  final straight = {...wireProps, K.route: 'straight'};

  List<WireJoint> joints() => r.c.scene.wireJoints(r.c.pageId);

  test('two wires that leave a terminal together have a dot where they '
      'part, not on the terminal', () {
    final a = symbol(200, 300);
    final up = symbol(500, 200), down = symbol(500, 400);
    final w1 = wire(on(a, 1), on(up, 0));
    final w2 = wire(on(a, 1), on(down, 0));
    final j = joints().single;
    expect(j.wires, unorderedEquals([w1, w2]));
    expect(j.position.y, closeTo(at(on(a, 1)).y, 0.01));
    expect(j.position.x, greaterThan(at(on(a, 1)).x + 5));
    expect(j.position.x, lessThan(at(on(up, 0)).x - 5));
  });

  test('a parallel circuit has its two dots', () {
    final v = symbol(200, 300, id: 'elec.battery');
    final r1 = symbol(400, 200), r2 = symbol(400, 400);
    wire(on(v, 1), on(r1, 0));
    wire(on(v, 1), on(r2, 0));
    final end = symbol(620, 300);
    wire(on(r1, 1), on(end, 0));
    wire(on(r2, 1), on(end, 0));
    expect(joints(), hasLength(2));
  });

  test('one wire to a terminal, or one through a corner, has none', () {
    final a = symbol(200, 300), b = symbol(500, 200), c = symbol(800, 300);
    wire(on(a, 1), on(b, 0));
    wire(on(b, 1), on(c, 0));
    expect(joints(), isEmpty);
  });

  test('two straight wires from one terminal meet its lead there', () {
    final a = symbol(300, 300);
    final t = at(on(a, 1));
    for (final dy in const [-100.0, 100.0]) {
      wire(on(a, 1), FreeEndpoint(t + Vec2(0, dy)), props: straight);
    }
    expect(joints().single.position.distanceTo(t), lessThan(0.01));
  });

  test('wires that only cross have none, even over a corner', () {
    final a = symbol(200, 300), b = symbol(600, 300);
    final c = symbol(200, 600), d = symbol(600, 600);
    wire(on(a, 1), on(b, 0));
    wire(
      on(c, 1),
      on(d, 0),
      through: const [Vec2(400, 600), Vec2(400, 200), Vec2(450, 200)],
    );
    expect(joints(), isEmpty);
    final y = at(on(a, 1)).y;
    final e = symbol(200, 800), f = symbol(600, 800);
    wire(
      on(e, 1),
      on(f, 0),
      through: [const Vec2(350, 800), Vec2(350, y), Vec2(380, y)],
    );
    expect(joints(), isEmpty);
  });

  test('a loose end left on a wire joins it', () {
    final a = symbol(200, 300), b = symbol(600, 300), c = symbol(400, 500);
    wire(on(a, 1), on(b, 0));
    final y = at(on(a, 1)).y;
    wire(on(c, 0), FreeEndpoint(Vec2(400, y)), props: straight);
    expect(joints().single.position.distanceTo(Vec2(400, y)), lessThan(0.6));
  });

  test('arrows, curves and drawings without circuits have none', () {
    final box = r.addShape(const Vec2(200, 200));
    for (final to in const [Vec2(500, 100), Vec2(500, 200), Vec2(500, 300)]) {
      wire(
        BoundEndpoint(box, anchor: const FixedAnchor(1, 0.5)),
        FreeEndpoint(to),
      );
    }
    expect(joints(), isEmpty, reason: 'a mind map, with lines without tips');
    final a = symbol(200, 600);
    for (final to in const [Vec2(500, 500), Vec2(500, 700)]) {
      wire(
        on(a, 1),
        FreeEndpoint(to),
        props: {...wireProps, K.endMarker: 'arrow'},
      );
      wire(on(a, 1), FreeEndpoint(to), props: {...wireProps, K.route: 'curve'});
    }
    expect(joints(), isEmpty);
  });

  test('a dot follows the circuit and goes with the branch', () {
    final a = symbol(200, 300);
    final up = symbol(500, 200), down = symbol(500, 400);
    wire(on(a, 1), on(up, 0), props: {...wireProps, K.stroke: '#D92D20'});
    final w2 = wire(
      on(a, 1),
      on(down, 0),
      props: {...wireProps, K.stroke: '#D92D20', K.strokeW: 3},
    );
    final before = joints();
    expect(before.single.color, ColorValue.fromJson('#D92D20'));
    expect(before.single.radius, 6);
    expect(identical(joints(), before), isTrue);

    r.c.apply([
      UpdateOp(a, {K.y: r.shape(a).y + 40}),
    ], label: 'Move');
    expect(
      joints().single.position.y,
      closeTo(before.single.position.y + 40, 0.01),
    );
    r.c.apply([
      UpdateOp(w2, const {K.hidden: true}),
    ], label: 'Hide');
    expect(joints(), isEmpty);
    r.c.undo();
    expect(joints(), hasLength(1));
    r.c.apply([DeleteOp(w2)], label: 'Delete');
    expect(joints(), isEmpty);
  });

  test('it is drawn when two of its wires are', () {
    final a = symbol(200, 300);
    final w1 = wire(on(a, 1), on(symbol(500, 200), 0));
    final w2 = wire(on(a, 1), on(symbol(500, 400), 0));
    final j = joints().single;
    expect(j.showsWith({w1}.contains), isFalse);
    expect(j.showsWith({w1, w2}.contains), isTrue);
  });

  test('the stretch two wires share is left out of the later one, and only '
      'when their lines are the same', () {
    Map<NodeId, List<SharedRun>> shared() => r.c.scene.sharedRuns(r.c.pageId);
    final a = symbol(200, 300);
    final up = symbol(500, 200), down = symbol(500, 400);
    final w1 = wire(on(a, 1), on(up, 0));
    expect(shared(), isEmpty);
    final w2 = wire(on(a, 1), on(down, 0));
    final run = shared()[w2]!.single;
    expect(shared(), hasLength(1));
    expect(run.under, w1);
    final start = at(on(a, 1)), dot = joints().single.position;
    expect(run.area.left, inInclusiveRange(start.x - 3, start.x));
    expect(run.area.right, closeTo(dot.x, 0.01));
    expect(run.area.center.y, closeTo(start.y, 0.01));
    for (final change in const <Map<String, Object?>>[
      {K.stroke: '#D92D20'},
      {K.strokeW: 4},
      {K.dash: 'dashed'},
      {K.opacity: 0.5},
    ]) {
      r.c.apply([UpdateOp(w1, change)], label: 'Style');
      expect(shared(), isEmpty, reason: '$change');
      r.c.undo();
      expect(shared(), hasLength(1));
    }
    r.c.apply([DeleteOp(w1)], label: 'Delete');
    expect(shared(), isEmpty);
  });

  test('a big circuit answers at once', () {
    final symbols = [
      for (var i = 0; i < 400; i++)
        symbol(100.0 + 160 * (i % 20), 100.0 + 120 * (i ~/ 20)),
    ];
    for (var i = 0; i + 21 < symbols.length; i++) {
      wire(on(symbols[i], 1), on(symbols[i + 1], 0));
      wire(on(symbols[i], 1), on(symbols[i + 20], 0));
    }
    expect(joints(), isNotEmpty);
    final watch = Stopwatch()..start();
    const frames = 20;
    for (var k = 0; k < frames; k++) {
      r.c.apply([
        UpdateOp(symbols[210], {K.y: r.shape(symbols[210]).y + 1}),
      ], label: 'Move');
      joints();
    }
    final ms = watch.elapsedMicroseconds / 1000 / frames;
    // ignore: avoid_print, the
    print(
      '400 symbols, ${joints().length} joints: ${ms.toStringAsFixed(2)} ms',
    );
    expect(ms, lessThan(40));
  });
}
