library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/notebook_rig.dart';
import 'support/test_rig.dart';
import 'support/touch_rig.dart';

NodeId _write(TestRig r, Vec2 a, Vec2 b) {
  r.c.setTool('pen');
  final before = r.content.toSet();
  r.drag(a, b, steps: 12);
  return r.content.firstWhere((id) => !before.contains(id));
}

List<Vec2> _loop(List<Vec2> corners) => [
  for (var i = 0; i < corners.length; i++)
    for (
      var d = 0.0;
      d < corners[i].distanceTo(corners[(i + 1) % corners.length]);
      d += 8
    )
      corners[i].lerp(
        corners[(i + 1) % corners.length],
        d / corners[i].distanceTo(corners[(i + 1) % corners.length]),
      ),
];

List<Vec2> _box(double l, double t, double r, double b) =>
    _loop([Vec2(l, t), Vec2(r, t), Vec2(r, b), Vec2(l, b)]);

void _follow(
  TestRig r,
  List<Vec2> path, {
  PointerKind kind = PointerKind.mouse,
  Modifiers modifiers = Modifiers.none,
  bool release = true,
}) {
  r.down(path.first, kind: kind, modifiers: modifiers);
  for (final p in path.skip(1)) {
    r.move(p, kind: kind, modifiers: modifiers);
  }
  if (release) r.up(path.last, kind: kind, modifiers: modifiers);
}

void main() {
  for (final kind in [
    PointerKind.mouse,
    PointerKind.touch,
    PointerKind.stylus,
  ]) {
    test('a loop selects the ink and the nodes inside it (${kind.name})', () {
      final r = TestRig();
      final word = _write(r, const Vec2(100, 100), const Vec2(200, 110));
      final under = _write(r, const Vec2(100, 130), const Vec2(200, 130));
      final other = _write(r, const Vec2(100, 220), const Vec2(200, 220));
      final shape = r.addShape(const Vec2(300, 115), w: 60, h: 40);
      r.c.run('tool.lasso');
      final count = r.content.length;
      _follow(r, _box(80, 80, 350, 150), kind: kind);
      expect(r.c.selection.ids, unorderedEquals([word, under, shape]));
      expect(r.c.selection.contains(other), isFalse);
      expect(r.content, hasLength(count), reason: 'it writes nothing');
      expect(r.c.lassoArmed, isTrue, reason: 'ready for the next loop');
    });
  }

  test('it separates handwriting that no rectangle can', () {
    final r = TestRig();
    final first = _write(r, const Vec2(100, 100), const Vec2(300, 200));
    final second = _write(r, const Vec2(100, 140), const Vec2(300, 240));
    r.c.run('tool.lasso');
    _follow(
      r,
      _loop(const [
        Vec2(90, 80),
        Vec2(320, 195),
        Vec2(310, 215),
        Vec2(80, 105),
      ]),
    );
    expect(r.c.selection.ids, [first]);
    expect(r.c.selection.contains(second), isFalse);
  });

  test('two thirds of a node have to be inside', () {
    final r = TestRig();
    final line = _write(r, const Vec2(100, 100), const Vec2(300, 100));
    final shape = r.addShape(const Vec2(200, 200), w: 200, h: 40);
    r.c.run('tool.lasso');
    _follow(r, _box(80, 80, 220, 230));
    expect(r.c.selection.ids, isEmpty, reason: 'six tenths');
    _follow(r, _box(80, 80, 245, 230));
    expect(r.c.selection.ids, unorderedEquals([line, shape]));
  });

  test('a ruled line is measured along itself, not by its two ends', () {
    final r = TestRig();
    final word = _write(r, const Vec2(100, 100), const Vec2(160, 104));
    final ops = <Op>[];
    final layer = r.c.ensureLayer(ops);
    ops.add(
      CreateOp(
        const NodeId('ruled'),
        NodeKind.ink,
        Props(
          InkNode.createProps(
            parent: layer,
            order: 'z',
            x: 150,
            y: 110,
            w: 300,
            h: 0,
            size: 2,
            samples: const [InkSample(0, 0), InkSample(300, 0, timeMs: 8)],
          ),
        ),
      ),
    );
    r.c.apply(ops);
    final wire = r.c.insertConnector(
      const FreeEndpoint(Vec2(150, 90)),
      const FreeEndpoint(Vec2(450, 90)),
    );
    r.c
      ..clearSelection()
      ..run('tool.lasso');
    _follow(r, _box(90, 80, 180, 125));
    expect(r.c.selection.ids, [word]);
    _follow(r, _box(90, 80, 460, 125));
    expect(
      r.c.selection.ids,
      unorderedEquals([word, const NodeId('ruled'), wire]),
    );
  });

  test('a loop around a word leaves the lines above and below it', () {
    final r = TestRig();
    final ops = <Op>[];
    final layer = r.c.ensureLayer(ops);
    for (var line = 0; line < 3; line++) {
      for (var w = 0; w < 3; w++) {
        ops.add(
          CreateOp(
            NodeId('w$line$w'),
            NodeKind.ink,
            Props(
              InkNode.createProps(
                parent: layer,
                order: 'V$line${w}V',
                x: 100 + w * 70,
                y: 100 + line * 24,
                w: 60,
                h: 26,
                size: 2,
                samples: [
                  for (var k = 0; k <= 60; k++)
                    InkSample(
                      k * 0.9 + 4 * math.sin(k / 2),
                      7 + 7 * math.cos(k / 2),
                      timeMs: k * 8,
                    ),
                  for (var k = 1; k <= 8; k++)
                    InkSample(56, 7 + k * 2.4, timeMs: 480 + k * 8),
                ],
              ),
            ),
          ),
        );
      }
    }
    r.c.apply(ops);
    r.c.run('tool.lasso');
    _follow(r, [
      for (var i = 0; i < 90; i++)
        Vec2(
          200 + 40 * math.cos(i * math.pi / 45),
          133 + 19 * math.sin(i * math.pi / 45),
        ),
    ]);
    expect(r.c.selection.ids, [const NodeId('w11')]);
  });

  test('a loop around a word does not take the picture it is on', () {
    final r = TestRig();
    r.addShape(const Vec2(300, 300), w: 500, h: 400);
    final word = _write(r, const Vec2(200, 200), const Vec2(260, 205));
    r.c.run('tool.lasso');
    _follow(r, _box(190, 190, 270, 215));
    expect(r.c.selection.ids, [word]);
  });

  test('it takes groups whole and leaves locked nodes', () {
    final r = TestRig();
    final a = r.addShape(const Vec2(150, 150), w: 40, h: 40);
    final b = r.addShape(const Vec2(210, 150), w: 40, h: 40);
    r.c
      ..select([a, b])
      ..run('arrange.group');
    final group = r.c.selection.single;
    final locked = r.addShape(const Vec2(180, 220), w: 40, h: 40);
    r.c
      ..select([locked])
      ..run('arrange.lock')
      ..run('tool.lasso');
    _follow(r, _box(110, 110, 260, 260));
    expect(r.c.selection.ids, [group]);
  });

  test('a connector counts by its line', () {
    final r = TestRig();
    final id = r.c.insertConnector(
      const FreeEndpoint(Vec2(100, 100)),
      const FreeEndpoint(Vec2(200, 100)),
    );
    r.c
      ..clearSelection()
      ..run('tool.lasso');
    _follow(r, _box(80, 80, 220, 120));
    expect(r.c.selection.ids, [id]);
  });

  test('what it took moves from anywhere inside its frame, the lasso still '
      'armed', () {
    final r = TestRig();
    final top = _write(r, const Vec2(100, 100), const Vec2(200, 100));
    final bottom = _write(r, const Vec2(100, 160), const Vec2(200, 160));
    r.c.run('tool.lasso');
    _follow(r, _box(80, 80, 220, 180));
    expect(r.c.selection.length, 2);
    expect(r.c.overlay.handles, isNotEmpty);
    double y(NodeId id) => r.c.scene.frameOf(id).center.y;
    final was = (y(top), y(bottom));
    r.drag(const Vec2(150, 130), const Vec2(150, 330));
    expect(y(top) - was.$1, closeTo(200, 0.01));
    expect(y(bottom) - was.$2, closeTo(200, 0.01));
    expect(r.c.selection.length, 2);
    expect(r.c.lassoArmed, isTrue);
  });

  test('a loop may begin on top of a node without moving it', () {
    final r = TestRig();
    final shape = r.addShape(const Vec2(150, 150));
    r.c.run('tool.lasso');
    final before = r.c.scene.frameOf(shape);
    final path = _box(150, 150, 400, 400);
    _follow(r, path);
    expect(r.c.scene.frameOf(shape), before);
    expect(r.c.selection.ids, isEmpty);
  });

  test('a click selects one node and a click outside clears', () {
    for (final kind in [PointerKind.mouse, PointerKind.touch]) {
      final r = TestRig();
      final shape = r.addShape(const Vec2(150, 150));
      r.c.run('tool.lasso');
      r.click(const Vec2(150, 150), kind: kind);
      expect(r.c.selection.ids, [shape], reason: kind.name);
      r.click(const Vec2(500, 500), kind: kind);
      expect(r.c.selection.ids, isEmpty, reason: kind.name);
    }
  });

  test('with Shift a loop adds to the selection', () {
    final r = TestRig();
    final a = _write(r, const Vec2(100, 100), const Vec2(200, 100));
    final b = _write(r, const Vec2(100, 300), const Vec2(200, 300));
    r.c.run('tool.lasso');
    _follow(r, _box(80, 80, 220, 120));
    _follow(r, _box(80, 280, 220, 320), modifiers: shift);
    expect(r.c.selection.ids, unorderedEquals([a, b]));
  });

  test('the loop is shown while it is drawn and gone after', () {
    final r = TestRig();
    r.c.run('tool.lasso');
    _follow(r, _box(80, 80, 220, 120), release: false);
    expect(r.c.overlay.loop.length, greaterThan(20));
    expect(r.c.overlay.loop.first, const Vec2(80, 80));
    r.up(const Vec2(80, 90));
    expect(r.c.overlay.loop, isEmpty);
  });

  test('Escape and a second finger give back the old selection', () {
    final r = TestRig();
    final a = _write(r, const Vec2(100, 100), const Vec2(200, 100));
    r.c
      ..run('tool.lasso')
      ..select([a]);
    _follow(r, _box(300, 300, 400, 400), release: false);
    expect(r.c.selection.ids, isEmpty);
    r.key('Escape');
    expect(r.c.selection.ids, [a]);
    expect(r.c.overlay.loop, isEmpty);

    final f = Fingers(r.c)..time = r.time;
    f
      ..drag(const Vec2(300, 300), const Vec2(380, 300), release: false)
      ..down(const Vec2(500, 300), pointer: 2);
    expect(r.c.selection.ids, [a]);
    expect(r.c.overlay.loop, isEmpty);
  });

  test('its command is checked instead of the select tool, and L arms it', () {
    final r = TestRig();
    bool checked(String id) => r.c.commands[id]!.isChecked!(r.c);
    expect(checked('tool.select'), isTrue);
    expect(checked('tool.lasso'), isFalse);
    r.key('l');
    expect(checked('tool.select'), isFalse);
    expect(checked('tool.lasso'), isTrue);
    expect(r.c.toolId, 'select');
    r.key('v');
    expect(checked('tool.select'), isTrue);
    expect(checked('tool.lasso'), isFalse);
  });

  test('notebooks and sketches have it beside the eraser', () {
    for (final p in [ProfileSpec.notebook, ProfileSpec.sketch]) {
      final at = p.toolbar.indexOf('tool.eraser');
      expect(p.toolbar[at + 1], 'tool.lasso', reason: '${p.id}');
    }
  });

  group('in a notebook with a pen', () {
    late TestRig rig;
    late EditorController c;
    late Fingers f;

    setUp(() {
      rig = notebookRig();
      c = rig.c;
      f = Fingers(c);
      c.setTool('pen');
      f.drag(
        const Vec2(400, 185),
        const Vec2(500, 245),
        pointer: 7,
        kind: PointerKind.stylus,
      );
      f.wait(1000);
      c.run('tool.lasso');
    });

    test('the pen draws the loop instead of writing', () {
      final ink = rig.content;
      final path = _box(380, 170, 520, 260);
      f.down(path.first, pointer: 7, kind: PointerKind.stylus);
      for (final p in path.skip(1)) {
        f.move(p, pointer: 7, kind: PointerKind.stylus);
      }
      f.up(path.last, pointer: 7, kind: PointerKind.stylus);
      expect(rig.content, ink);
      expect(c.selection.ids, ink);
    });

    test('the finger moves the page', () {
      final camera = c.camera;
      f.drag(const Vec2(650, 400), const Vec2(650, 380), release: false);
      expect(c.overlay.loop, isEmpty);
      expect(c.camera, isNot(camera));
      f.up(const Vec2(650, 380));
      expect(c.selection.ids, isEmpty);
    });

    test('the finger moves the selection when it is on it', () {
      final camera = c.camera;
      final id = rig.content.single;
      c.select([id]);
      final was = c.scene.frameOf(id).center;
      final from = camera.toScreen(was);
      f.drag(from, from + const Vec2(0, 100));
      expect(c.camera, camera);
      expect(c.scene.frameOf(id).center.y - was.y, closeTo(100, 0.01));
    });
  });

  test('a dense page answers a loop at once', () {
    final r = TestRig();
    final ops = <Op>[];
    final layer = r.c.ensureLayer(ops);
    for (var i = 0; i < 3000; i++) {
      ops.add(
        CreateOp(
          NodeId('s$i'),
          NodeKind.ink,
          Props(
            InkNode.createProps(
              parent: layer,
              order: 'V${i.toString().padLeft(6, '0')}V',
              x: (i % 60) * 16.0,
              y: (i ~/ 60) * 16.0,
              w: 12,
              h: 10,
              size: 2,
              samples: [
                for (var k = 0; k < 40; k++)
                  InkSample(k * 0.3, 5 + 5 * math.sin(k / 3), timeMs: k * 8),
              ],
            ),
          ),
        ),
      );
    }
    r.c.apply(ops, label: 'page');
    final loop = [
      for (var i = 0; i < 600; i++)
        Vec2(
          480 + 400 * math.cos(i * math.pi / 300),
          400 + 300 * math.sin(i * math.pi / 300),
        ),
    ];
    nodesInLoop(r.c, loop);
    final watch = Stopwatch()..start();
    final picked = nodesInLoop(r.c, loop);
    watch.stop();
    expect(picked.length, inInclusiveRange(1200, 1800));
    expect(watch.elapsedMilliseconds, lessThan(250));
    // ignore: avoid_print, the
    print('lasso over 3000 strokes: ${watch.elapsedMicroseconds / 1000} ms');
  });
}
