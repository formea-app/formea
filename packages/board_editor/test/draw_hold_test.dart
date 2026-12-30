library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/notebook_rig.dart';
import 'support/test_rig.dart';
import 'support/touch_rig.dart';

List<Vec2> _rough(List<Vec2> corners, {bool closed = true}) {
  final stops = [...corners, if (closed) corners.first];
  final out = <Vec2>[];
  for (var i = 1; i < stops.length; i++) {
    final a = stops[i - 1], b = stops[i];
    final n = (a.distanceTo(b) / 6).ceil();
    for (var k = 0; k < n; k++) {
      final s = out.length;
      out.add(
        a.lerp(b, k / n) +
            Vec2(1.6 * math.sin(s / 5), 1.6 * math.cos(s / 7 + 1)),
      );
    }
  }
  return out;
}

List<Vec2> _box(double l, double t, double w, double h) =>
    _rough([Vec2(l, t), Vec2(l + w, t), Vec2(l + w, t + h), Vec2(l, t + h)]);

List<Vec2> _oval(Vec2 c, double w, double h) => [
  for (var i = 0; i <= 62; i++)
    c +
        Vec2(
          w / 2 * math.cos(i / 10) + math.sin(i / 4),
          h / 2 * math.sin(i / 10) + math.cos(i / 5),
        ),
];

void _draw(
  Fingers f,
  List<Vec2> path, {
  PointerKind kind = PointerKind.stylus,
  int restMs = 700,
  bool lift = true,
}) {
  f.down(path.first, kind: kind);
  for (final p in path.skip(1)) {
    f.move(p, kind: kind);
  }
  var tremble = 0;
  for (var t = 0; t < restMs; t += 48) {
    f.wait(32);
    tremble++;
    f.move(
      path.last + Vec2(math.sin(tremble * 2.0), math.cos(tremble * 3.0)),
      kind: kind,
    );
  }
  if (lift) f.up(path.last, kind: kind);
}

final _figures = <String, List<Vec2>>{
  'basic.rect': _box(200, 200, 180, 110),
  'basic.ellipse': _oval(const Vec2(300, 300), 200, 120),
  'basic.diamond': _rough(const [
    Vec2(300, 200),
    Vec2(400, 270),
    Vec2(300, 340),
    Vec2(200, 270),
  ]),
  'basic.triangle': _rough(const [
    Vec2(300, 200),
    Vec2(400, 350),
    Vec2(200, 350),
  ]),
};

void main() {
  late TestRig r;
  late Fingers f;

  void open({BoardProfile profile = BoardProfile.board}) {
    r = TestRig(profile: profile);
    f = Fingers(r.c);
    r.c.setTool('pen');
  }

  setUp(open);

  Node only() => r.doc.node(r.content.single)!;

  for (final MapEntry(key: shape, value: path) in _figures.entries) {
    for (final kind in [
      PointerKind.stylus,
      PointerKind.touch,
      PointerKind.mouse,
    ]) {
      test('a held rough stroke becomes a $shape (${kind.name})', () {
        _draw(f, path, kind: kind);
        final n = only() as ShapeNode;
        expect(n.shape, shape);
        final drawn = Rect2.fromPoints(path);
        expect(n.box.center.distanceTo(drawn.center), lessThan(12));
        expect(n.w, closeTo(drawn.width, 0.12 * drawn.width));
        expect(n.h, closeTo(drawn.height, 0.12 * drawn.height));
        expect(r.c.toolId, 'pen', reason: 'the pen goes on');
        expect(r.c.selection.isEmpty, isTrue);
      });
    }
  }

  group('the eraser', () {
    void stroke(Vec2 a, Vec2 b, int steps) {
      f.down(a, kind: PointerKind.stylus);
      for (var i = 1; i <= steps; i++) {
        f.move(a.lerp(b, i / steps), kind: PointerKind.stylus);
      }
      f.up(b, kind: PointerKind.stylus);
    }

    void rub(Vec2 a, Vec2 b) {
      r.c.setTool('eraser');
      stroke(a, b, 10);
    }

    for (final MapEntry(key: shape, value: path) in _figures.entries) {
      test('takes a held $shape where it is drawn, and one undo brings it '
          'back', () {
        _draw(f, path);
        final box = r.doc.toNodeList().map((n) => n.toJson()).toList();
        final at = path[path.length ~/ 3];
        rub(at - const Vec2(5, 5), at + const Vec2(5, 5));
        expect(r.content, isEmpty);
        r.c.undo();
        expect(r.doc.toNodeList().map((n) => n.toJson()).toList(), box);
      });
    }

    test('crosses the line of a figure in one quick move', () {
      _draw(f, _box(200, 200, 180, 110));
      r.c.setTool('eraser');
      stroke(const Vec2(20, 250), const Vec2(600, 250), 1);
      expect(r.content, isEmpty);
    });

    test('inside a box takes the writing and leaves the box', () {
      _draw(f, _box(200, 200, 180, 110));
      final box = r.content.single;
      r.c.setTool('pen');
      stroke(const Vec2(250, 255), const Vec2(300, 255), 10);
      expect(r.content, hasLength(2));
      rub(const Vec2(240, 255), const Vec2(310, 255));
      expect(r.content, [box]);
    });

    test('leaves what was placed: a shape, a sticky note, a connector', () {
      final a = r.c.insertShape('basic.rect', center: const Vec2(200, 200));
      r.c.insertShape('note.sticky', center: const Vec2(600, 200));
      r.c.insertConnector(BoundEndpoint(a), const FreeEndpoint(Vec2(400, 400)));
      final before = r.content.toList();
      expect(before, hasLength(3));
      rub(const Vec2(0, 200), const Vec2(800, 200));
      rub(const Vec2(300, 450), const Vec2(330, 200));
      expect(r.content, before);
    });

    test('leaves a locked figure, and everything when it only takes the '
        'highlighter', () {
      _draw(f, _box(200, 200, 180, 110));
      final id = r.content.single;
      r.c.apply([
        UpdateOp(id, const {K.locked: true}),
      ], label: 'Lock');
      rub(const Vec2(100, 250), const Vec2(500, 250));
      expect(r.content, [id]);
      r.c.apply([
        UpdateOp(id, const {K.locked: null}),
      ], label: 'Unlock');
      r.c.updateSettings(
        (s) => s.copyWith(eraser: const EraserChoice(highlighterOnly: true)),
      );
      rub(const Vec2(100, 250), const Vec2(500, 250));
      expect(r.content, [id]);
    });

    test('takes a held line that joins two boxes; taking a box leaves the '
        'line where it was', () {
      _draw(f, _box(100, 200, 120, 100));
      _draw(f, _box(400, 200, 120, 100));
      _draw(f, _rough(const [Vec2(220, 250), Vec2(400, 250)], closed: false));
      ConnectorNode? line() =>
          r.doc.allNodes.whereType<ConnectorNode>().firstOrNull;
      final start = r.c.scene.endpointPosition(line()!.id, start: true);
      rub(const Vec2(90, 220), const Vec2(110, 220));
      expect(r.content, hasLength(2));
      expect(line()!.from, isA<FreeEndpoint>());
      expect(
        r.c.scene.endpointPosition(line()!.id, start: true).distanceTo(start),
        lessThan(0.01),
      );
      rub(const Vec2(310, 230), const Vec2(310, 270));
      expect(line(), isNull);
      expect(r.content, hasLength(1));
    });
  });

  group('a held line', () {
    void line(Vec2 a, Vec2 b, {PointerKind kind = PointerKind.stylus}) =>
        _draw(f, _rough([a, b], closed: false), kind: kind);

    NodeId box(
      double l,
      double t,
      double w,
      double h, {
      PointerKind kind = PointerKind.stylus,
    }) {
      final before = r.content.toSet();
      _draw(f, _box(l, t, w, h), kind: kind);
      return r.content.singleWhere((id) => !before.contains(id));
    }

    Iterable<ConnectorNode> connectors() =>
        r.doc.allNodes.whereType<ConnectorNode>();

    NodeId? end(Endpoint e) => e is BoundEndpoint ? e.node : null;

    test('becomes a straight stroke, of the same colour and weight', () {
      r.c.setTool('pen', args: {'color': '#D92D20', 'size': 5.0});
      line(const Vec2(100, 200), const Vec2(420, 206));
      final n = only() as InkNode;
      final [from, to] = [
        for (final s in n.samples) n.toPage.apply(Vec2(s.x, s.y)),
      ];
      expect(from.y, to.y, reason: 'nearly level is level');
      expect(from.x, closeTo(100, 4));
      expect(to.x, closeTo(420, 8));
      expect(n.brush, InkBrush.pen);
      expect(n.color.toHex(), '#D92D20');
      expect(n.size, 5);
      expect(n.samples.first.pressure, n.samples.last.pressure);
      r.c.undo();
      final drawn = only() as InkNode;
      final options = StrokeOutlineOptions.forBrush(n.brush, n.size);
      double weight(InkNode n) {
        final p = strokePressures(n.samples, options);
        return p.reduce((a, b) => a + b) / p.length;
      }

      r.c.redo();
      expect(weight(only() as InkNode), closeTo(weight(drawn), 0.03));
    });

    test('is rubbed out like any other ink', () {
      line(const Vec2(100, 200), const Vec2(420, 206));
      r.c.setTool('eraser');
      void rub(double x) =>
          f.drag(Vec2(x, 150), Vec2(x, 250), kind: PointerKind.stylus);
      rub(260);
      final pieces = [for (final id in r.content) r.doc.node(id)! as InkNode]
        ..sort((a, b) => a.x.compareTo(b.x));
      expect(pieces, hasLength(2), reason: 'both ends stay');
      expect(pieces.first.box.right, lessThan(255));
      expect(pieces.last.box.left, greaterThan(265));
      r.c.updateSettings(
        (s) => s.copyWith(eraser: const EraserChoice(wholeStrokes: true)),
      );
      rub(150);
      rub(380);
      expect(r.content, isEmpty);
    });

    test('three boxes joined by two lines are a flow that holds together', () {
      final a = box(60, 200, 120, 70);
      final b = box(260, 200, 120, 70);
      final z = box(460, 200, 120, 70);
      line(const Vec2(184, 236), const Vec2(252, 233));
      line(const Vec2(376, 240), const Vec2(466, 236));
      expect(
        [for (final n in connectors()) (end(n.from), end(n.to))],
        [(a, b), (b, z)],
      );
      for (final n in connectors()) {
        expect(n.route, RouteKind.straight);
        expect(n.startMarker, Marker.none);
        expect(n.endMarker, Marker.none);
      }
      expect(r.doc.allNodes.whereType<InkNode>(), isEmpty);
      final [first, second] = [for (final n in connectors()) n.id];
      final before = r.c.scene.routeOf(first).points.last;
      r.c
        ..setTool('select')
        ..select([b])
        ..moveSelectionBy(const Vec2(0, 150));
      expect(
        r.c.scene.routeOf(first).points.last.y,
        greaterThan(before.y + 90),
      );
      expect(
        r.c.scene.routeOf(second).points.first.y,
        greaterThan(before.y + 90),
      );
    });

    for (final kind in [PointerKind.touch, PointerKind.mouse]) {
      test('joins what it reaches (${kind.name})', () {
        final a = box(60, 200, 120, 70, kind: kind);
        final b = box(260, 200, 120, 70, kind: kind);
        line(const Vec2(186, 236), const Vec2(254, 233), kind: kind);
        final n = connectors().single;
        expect((end(n.from), end(n.to)), (a, b));
      });
    }

    test('between two boxes may be shorter than any other figure', () {
      final a = box(60, 200, 120, 70);
      final b = box(210, 200, 120, 70);
      line(const Vec2(182, 236), const Vec2(207, 234));
      final n = connectors().single;
      expect((end(n.from), end(n.to)), (a, b));
      r.c.undo();
      r.c.undo();
      line(const Vec2(182, 436), const Vec2(207, 434));
      expect(connectors(), isEmpty);
      expect(
        r.doc.allNodes.whereType<InkNode>().single.samples.length,
        greaterThan(2),
      );
    });

    test('that only starts at a shape hangs from it', () {
      final a = box(60, 200, 120, 70);
      line(const Vec2(176, 236), const Vec2(420, 240));
      final n = connectors().single;
      expect(end(n.from), a);
      expect((n.to as FreeEndpoint).point.x, closeTo(420, 8));
    });

    test('that stops short of a shape is a line beside it', () {
      box(60, 200, 120, 70);
      line(const Vec2(230, 236), const Vec2(420, 240));
      expect(connectors(), isEmpty);
    });

    test('drawn on a shape is written on it', () {
      r.addShape(const Vec2(210, 250), shapeId: 'basic.sticky', w: 300, h: 300);
      line(const Vec2(90, 200), const Vec2(300, 204));
      expect(connectors(), isEmpty);
      final ink = r.doc.allNodes.whereType<InkNode>().single;
      expect(ink.samples, hasLength(2));
    });

    test('that ends on a symbol of a circuit takes its terminal', () {
      final one = r.addShape(const Vec2(140, 215), shapeId: 'elec.resistor');
      final box = r.shape(one).box;
      line(Vec2(box.right - 12, box.top + 9), Vec2(420, box.top + 11));
      final n = connectors().single;
      expect(end(n.from), one);
      final anchor = (n.from as BoundEndpoint).anchor as FixedAnchor;
      final terminal = terminalsOf(
        r.c,
        r.shape(one),
      ).singleWhere((p) => p.u == anchor.u);
      expect(terminal.u, 1, reason: 'the one the line comes from');
      expect(anchor.v, closeTo(terminal.v, 0.001));
    });
  });

  test('it happens while the pen rests, not when it lifts', () {
    final path = _figures['basic.rect']!;
    _draw(f, path, restMs: 480, lift: false);
    expect(r.content, isEmpty, reason: 'still being drawn');
    expect(r.c.overlay.liveStroke, isNotNull);
    f.wait(200);
    expect(only(), isA<ShapeNode>());
    expect(r.c.overlay.liveStroke, isNull);
    f
      ..move(const Vec2(500, 500), kind: PointerKind.stylus)
      ..move(const Vec2(600, 400), kind: PointerKind.stylus)
      ..up(const Vec2(600, 400), kind: PointerKind.stylus);
    expect(r.content, hasLength(1));
    f.drag(
      const Vec2(500, 500),
      const Vec2(540, 520),
      kind: PointerKind.stylus,
    );
    expect(r.content, hasLength(2));
  });

  test('a pen that lifts at once, or goes on, leaves ink', () {
    final path = _figures['basic.rect']!;
    _draw(f, path, restMs: 0);
    expect(only(), isA<InkNode>());
    r.c.undo();
    f.down(path.first, kind: PointerKind.stylus);
    for (var i = 1; i < path.length; i++) {
      f.move(path[i], kind: PointerKind.stylus);
      if (i % 20 == 0) f.wait(500);
    }
    f.up(path.last, kind: PointerKind.stylus);
    expect(only(), isA<InkNode>());
  });

  test('a stop on the way that is no figure does not spend the hold', () {
    final path = _figures['basic.rect']!;
    final half = path.length * 2 ~/ 3;
    f.down(path.first, kind: PointerKind.stylus);
    for (var i = 1; i < path.length; i++) {
      f.move(path[i], kind: PointerKind.stylus);
      if (i == half) {
        f.wait(900);
        expect(r.content, isEmpty);
      }
    }
    f.wait(700);
    expect(only(), isA<ShapeNode>());
  });

  group('undo', () {
    for (final entry in {
      ..._figures,
      'line': _rough(const [Vec2(100, 200), Vec2(420, 260)], closed: false),
    }.entries) {
      test('once gives back the ink of a ${entry.key}, as it was drawn', () {
        final figure = entry.key == 'line'
            ? isA<InkNode>().having((n) => n.samples.length, 'samples', 2)
            : isA<ShapeNode>();
        _draw(f, entry.value);
        expect(only(), figure);
        r.c.undo();
        final ink = only() as InkNode;
        expect(ink.samples.length, greaterThanOrEqualTo(entry.value.length));
        for (var i = 0; i < entry.value.length; i += 9) {
          final s = ink.samples[i];
          final at = ink.toPage.apply(Vec2(s.x, s.y));
          expect(at.distanceTo(entry.value[i]), lessThan(0.1));
        }
        r.c.redo();
        expect(only(), figure);
        r.c
          ..undo()
          ..undo();
        expect(r.content, isEmpty);
      });
    }
  });

  test('it looks like what was drawn, on a board that fills its shapes', () {
    r.c.setTool('pen', args: {'color': '#D92D20', 'size': 5.0});
    _draw(f, _figures['basic.ellipse']!);
    final p = only().props;
    expect(p[K.fill], 'none');
    expect(p[K.stroke], '#D92D20');
    expect(p[K.strokeW], 5);
    expect(p[K.tColor], isNot('#FFFFFF'), reason: 'text on the paper');
  });

  test('connectors attach to it', () {
    _draw(f, _figures['basic.rect']!);
    final shape = r.content.single;
    r.c.setTool('connector');
    f.drag(
      const Vec2(700, 260),
      const Vec2(290, 255),
      kind: PointerKind.stylus,
    );
    final arrow = r.doc.allNodes.whereType<ConnectorNode>().single;
    expect((arrow.to as BoundEndpoint).node, shape);
  });

  test('turned off, nothing changes, however long the pen rests', () {
    r.c.updateSettings((s) => s.copyWith(drawAndHold: false));
    for (final path in _figures.values) {
      _draw(f, path, restMs: 3000);
      expect(only(), isA<InkNode>());
      r.c.undo();
    }
    f
      ..down(const Vec2(100, 100), kind: PointerKind.stylus)
      ..move(const Vec2(300, 100), kind: PointerKind.stylus);
    expect(r.c.wantsTicks, isFalse);
  });

  test('the hand feels it', () {
    _draw(f, _figures['basic.rect']!);
    expect(r.requests.whereType<HapticRequest>().map((h) => h.kind), [
      HapticKind.snap,
    ]);
  });

  test('the hand that comes down beside a finger drawing does not end it', () {
    final path = _figures['basic.rect']!;
    _draw(f, path, kind: PointerKind.touch, restMs: 300, lift: false);
    f
      ..down(const Vec2(700, 600), pointer: 2)
      ..move(const Vec2(740, 640), pointer: 2)
      ..wait(1000);
    expect(only(), isA<ShapeNode>());
  });

  group('the highlighter', () {
    setUp(() => r.c.setTool('pen', args: {'brush': 'highlighter'}));

    test('straightens a line and leaves it ink', () {
      _draw(f, _rough(const [Vec2(100, 200), Vec2(420, 206)], closed: false));
      final n = only() as InkNode;
      expect(n.brush, InkBrush.highlighter);
      expect(n.samples, hasLength(2));
      expect(n.h, 1, reason: 'level');
      r.c.undo();
      expect((only() as InkNode).samples.length, greaterThan(40));
    });

    test('draws no shapes', () {
      _draw(f, _figures['basic.rect']!);
      expect((only() as InkNode).samples.length, greaterThan(40));
    });
  });

  group('the clock', () {
    test('runs only while a drawing could become a figure', () {
      expect(r.c.wantsTicks, isFalse);
      f
        ..down(const Vec2(100, 100), kind: PointerKind.stylus)
        ..move(const Vec2(130, 100), kind: PointerKind.stylus);
      expect(r.c.wantsTicks, isFalse, reason: 'a letter');
      f.move(const Vec2(200, 100), kind: PointerKind.stylus);
      expect(r.c.wantsTicks, isTrue);
      f.wait(700);
      expect(r.c.wantsTicks, isFalse, reason: 'it was answered');
      f.up(const Vec2(200, 100), kind: PointerKind.stylus);
      expect(r.c.wantsTicks, isFalse);
    });

    test('a stroke that is no figure is asked about once per rest', () {
      f.down(const Vec2(100, 100), kind: PointerKind.stylus);
      for (var i = 1; i <= 40; i++) {
        f.move(
          Vec2(100 + 6.0 * i, 100 + 30 * math.sin(i / 3)),
          kind: PointerKind.stylus,
        );
      }
      f.wait(700);
      expect(r.c.wantsTicks, isFalse);
      f.move(const Vec2(360, 100), kind: PointerKind.stylus);
      expect(r.c.wantsTicks, isTrue);
    });
  });

  test('on a notebook it lands on the sheet it was drawn on', () {
    final n = notebookRig();
    n.c.setTool('pen');
    final path = _box(360, 40, 160, 100);
    _draw(Fingers(n.c), path);
    final shape = n.doc.allNodes.whereType<ShapeNode>().single;
    expect(shape.shape, 'basic.rect');
    expect(shape.x, closeTo(60, 6));
    expect(shape.y, closeTo(190, 6));
  });

  test('the size that counts is the one on the screen', () {
    final small = _box(100, 100, 40, 40);
    _draw(f, small);
    expect(only(), isA<InkNode>());
    open();
    r.c.camera = const Camera(zoom: 4);
    _draw(f, [for (final p in small) p * 4.0]);
    final n = only() as ShapeNode;
    expect(n.w, closeTo(40, 4));
  });

  test('joined-up writing with a rest after every word stays ink', () {
    final random = math.Random(3);
    for (var word = 0; word < 40; word++) {
      final path = <Vec2>[];
      final letters = 2 + random.nextInt(6);
      final high = [for (var i = 0; i < letters; i++) 20 + random.nextInt(70)];
      for (var i = 0; i < letters * 16; i++) {
        final t = i / 16;
        final h = high[t.floor()];
        path.add(
          Vec2(
            60 + t * 34 + 12 * math.sin(t * 2 * math.pi),
            300 - h / 2 + h / 2 * math.cos(t * 2 * math.pi),
          ),
        );
      }
      open();
      _draw(f, path, restMs: 1500);
      expect(only(), isA<InkNode>(), reason: 'word $word');
    }
  });
}
