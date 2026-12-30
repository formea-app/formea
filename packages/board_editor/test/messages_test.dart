library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';
import 'support/touch_rig.dart';

const double _top = 60, _headEnd = 100, _end = 460;

const NodeId layer = NodeId('n2');

NodeId _lifeline(TestRig r, double middle, {double top = _top}) => r.addShape(
  Vec2(middle, top + 200),
  shapeId: 'uml.lifeline',
  w: 100,
  h: 400,
);

double _y(TestRig r, NodeId message, {required bool start}) =>
    r.c.scene.endpointPosition(message, start: start).y;

double _x(TestRig r, NodeId message, {required bool start}) =>
    r.c.scene.endpointPosition(message, start: start).x;

BoundEndpoint _end_(TestRig r, NodeId message, {required bool start}) {
  final c = r.connector(message);
  return (start ? c.from : c.to) as BoundEndpoint;
}

void main() {
  late TestRig r;
  late NodeId a, b, c;

  setUp(() {
    r = TestRig(profile: BoardProfile.diagram);
    a = _lifeline(r, 150);
    b = _lifeline(r, 450);
    c = _lifeline(r, 750);
    r.c.clearSelection();
  });

  NodeId draw(Vec2 from, Vec2 to, {PointerKind kind = PointerKind.mouse}) {
    r.c.setTool('connector');
    if (kind == PointerKind.touch) {
      Fingers(r.c)
        ..time = r.time + 5000
        ..drag(from, to);
    } else {
      r.drag(from, to);
    }
    return r.c.selection.single!;
  }

  List<NodeId> five(PointerKind kind) => [
    for (final (i, y) in [130.0, 190.0, 265.0, 330.0, 440.0].indexed)
      i.isEven
          ? draw(Vec2(150, y), Vec2(450, y + 3), kind: kind)
          : draw(Vec2(450, y), Vec2(150, y - 4), kind: kind),
  ];

  void expectLevel(NodeId m, double y) {
    expect(_y(r, m, start: true), closeTo(y, 1e-3));
    expect(_y(r, m, start: false), closeTo(y, 1e-3));
  }

  for (final kind in [PointerKind.mouse, PointerKind.touch]) {
    test('five messages at five heights stay attached and level when one '
        'lifeline is dragged (${kind.name})', () {
      final ms = five(kind);
      const ys = [130.0, 190.0, 265.0, 330.0, 440.0];
      for (final (i, m) in ms.indexed) {
        expectLevel(m, ys[i]);
        expect(
          {_end_(r, m, start: true).node, _end_(r, m, start: false).node},
          {a, b},
        );
        expect(r.connector(m).route, RouteKind.straight);
      }
      r.c.clearSelection();
      final before = r.snapshot();
      const from = Vec2(450, 80), to = Vec2(560, 90);
      if (kind == PointerKind.touch) {
        Fingers(r.c)
          ..time = r.time + 9000
          ..tap(from)
          ..drag(from, to);
      } else {
        r.drag(from, to);
      }
      expect(r.shape(b).x, 510);
      expect(r.shape(b).y, 70);
      for (final (i, m) in ms.indexed) {
        expectLevel(m, ys[i]);
        expect(_x(r, m, start: i.isEven), closeTo(150, .2));
        expect(_x(r, m, start: i.isOdd), closeTo(560, .2));
        expect(_end_(r, m, start: i.isOdd).node, b);
      }
      final after = r.snapshot();
      r.c.undo();
      expect(r.snapshot(), before);
      r.c.redo();
      expect(r.snapshot(), after);
    });
  }

  group('drawing', () {
    test('the end keeps the height it was let go at when it is far from '
        'level, and takes the other one when it is near', () {
      final slanted = draw(const Vec2(150, 200), const Vec2(450, 260));
      expect(_y(r, slanted, start: true), closeTo(200, 1e-3));
      expect(_y(r, slanted, start: false), closeTo(260, 1e-3));
      final level = draw(const Vec2(150, 300), const Vec2(450, 309));
      expectLevel(level, 300);
      r.c.setTool('connector');
      r.drag(
        const Vec2(150, 350),
        const Vec2(450, 359),
        modifiers: const Modifiers(primary: true),
      );
      expect(_y(r, r.c.selection.single!, start: false), closeTo(359, 1e-3));
    });

    test('the middle ports do not pull messages together', () {
      final m = draw(const Vec2(150, 252), const Vec2(450, 252));
      expectLevel(m, 252);
    });

    test('shows where it would end, and nothing is written', () {
      r.c.setTool('connector');
      r.drag(const Vec2(150, 200), const Vec2(445, 203), release: false);
      final hint = r.c.overlay.ports.singleWhere((p) => p.active);
      expect(hint.node, b);
      expect(hint.position.y, closeTo(200, 1e-3));
      expect(hint.direction.x, closeTo(-1, 1e-9));
      final preview = r.c.overlay.connectorPreview!;
      expect(preview.start.y, closeTo(preview.end.y, 1e-9));
      expect(r.content, [a, b, c]);
      r.up(const Vec2(445, 203));
    });

    test('leaves by the side the other end is on', () {
      final right = draw(const Vec2(450, 200), const Vec2(750, 200));
      expect(_x(r, right, start: true), greaterThan(450));
      final left = draw(const Vec2(450, 240), const Vec2(150, 240));
      expect(_x(r, left, start: true), lessThan(450));
      expect(_x(r, left, start: true), closeTo(450, .2));
    });

    test('on the head of a lifeline it ends at the side of the head: the '
        'message that creates it', () {
      final late = _lifeline(r, 950, top: 200);
      r.c.clearSelection();
      final m = draw(const Vec2(750, 222), const Vec2(930, 225));
      final to = _end_(r, m, start: false);
      expect(to.node, late);
      expect(to.anchor, const FixedAnchor(0, 22 / 400));
      expectLevel(m, 222);
    });

    test('a connector from a lifeline to a note is not a message', () {
      final note = r.addShape(const Vec2(300, 600));
      final m = draw(const Vec2(150, 200), const Vec2(300, 590));
      expect(_end_(r, m, start: false).node, note);
      expect(r.connector(m).route, RouteKind.elbow);
      expect(_y(r, m, start: true), closeTo(200, 1e-3));
    });

    test('a route the person chose for the tool is kept', () {
      r.c.setTool('connector', args: const {'route': 'curve'});
      r.drag(const Vec2(150, 200), const Vec2(450, 200));
      expect(r.connector(r.c.selection.single!).route, RouteKind.curve);
    });

    test('dropped elsewhere, an end keeps its own height again', () {
      final m = draw(const Vec2(150, 200), const Vec2(450, 200));
      r.drag(r.handle(HandleKind.connectorEnd).position, const Vec2(750, 330));
      expect(_end_(r, m, start: false).node, c);
      expect(_y(r, m, start: false), closeTo(330, 1e-3));
      r.drag(r.handle(HandleKind.connectorEnd).position, const Vec2(748, 206));
      expectLevel(m, 200);
    });
  });

  group('activations', () {
    late NodeId bar;

    setUp(() {
      bar = r.addShape(
        const Vec2(700, 240),
        shapeId: 'uml.activation',
        w: 16,
        h: 100,
      );
      r.drag(const Vec2(700, 240), const Vec2(452, 240));
    });

    test('dropped on a line it belongs to it and moves with it', () {
      expect(r.doc.node(bar)!.parent, b);
      final x = r.shape(bar).x;
      r.drag(const Vec2(450, 80), const Vec2(480, 80));
      expect(r.shape(bar).x, x + 30);
      r.c.undo();
      expect(r.shape(bar).x, x);
      r.drag(const Vec2(452, 240), const Vec2(600, 240));
      expect(r.doc.node(bar)!.parent, layer);
    });

    test('and a box over a lifeline does not', () {
      final box = r.addShape(const Vec2(600, 300), w: 30, h: 30);
      r.drag(const Vec2(600, 300), const Vec2(450, 300));
      expect(r.doc.node(box)!.parent, layer);
    });

    test('messages end on its sides at their own height and stay level with '
        'its lifeline', () {
      final call = draw(const Vec2(150, 200), const Vec2(452, 204));
      final answer = draw(const Vec2(452, 280), const Vec2(150, 280));
      expect(_end_(r, call, start: false).node, bar);
      expect(_x(r, call, start: false), closeTo(r.shape(bar).x, 1e-3));
      expect(_end_(r, answer, start: true).node, bar);
      r.drag(const Vec2(450, 80), const Vec2(500, 80));
      expectLevel(call, 200);
      expectLevel(answer, 280);
      expect(_x(r, call, start: false), closeTo(r.shape(bar).x, 1e-3));
    });

    test('a lifeline moved down takes its bar, and the messages the bar can '
        'no longer hold go with it, all by the same', () {
      final call = draw(const Vec2(150, 200), const Vec2(452, 200));
      final answer = draw(const Vec2(452, 280), const Vec2(150, 280));
      r.drag(const Vec2(450, 80), const Vec2(450, 110));
      expect(r.shape(bar).y, 220);
      expectLevel(call, 220);
      expectLevel(answer, 300);
    });

    test('one drawn before lifelines held them moves too, and belongs to it '
        'from then on', () {
      final old = r.addShape(
        const Vec2(750, 200),
        shapeId: 'uml.activation',
        w: 16,
        h: 60,
      );
      r.doc.apply(
        Transaction([
          UpdateOp(old, {K.parent: layer.value}),
        ]),
      );
      r.drag(const Vec2(750, 80), const Vec2(780, 80));
      expect(r.shape(old).box.center.x, 780);
      expect(r.doc.node(old)!.parent, c);
    });

    test('a wider lifeline keeps it on the line', () {
      r.c.select([b]);
      final x = r.shape(bar).box.center.x - 450;
      r.drag(r.handle(HandleKind.resizeE).position, const Vec2(560, 260));
      expect(r.shape(b).w, 160);
      expect(r.shape(bar).box.center.x, closeTo(480 + x, 1e-3));
    });
  });

  group('when lifelines change', () {
    test('a lifeline that crosses to the other side turns its messages '
        'round', () {
      final m = draw(const Vec2(150, 200), const Vec2(450, 200));
      expect(_x(r, m, start: true), greaterThan(150));
      r.drag(const Vec2(150, 80), const Vec2(600, 80));
      expect(_x(r, m, start: true), lessThan(600));
      expect(_x(r, m, start: false), greaterThan(450));
      expectLevel(m, 200);
    });

    test('moved together they take their messages along', () {
      final m = draw(const Vec2(150, 200), const Vec2(450, 200));
      r.c
        ..select([a, b])
        ..moveSelectionBy(const Vec2(10, 35));
      expectLevel(m, 235);
      final n = draw(const Vec2(450, 300), const Vec2(750, 300));
      r.c
        ..select([a, b])
        ..moveSelectionBy(const Vec2(0, 20));
      expectLevel(m, 235);
      expectLevel(n, 300);
    });

    test('a longer lifeline does not stretch its messages', () {
      final m = draw(const Vec2(150, 200), const Vec2(450, 200));
      final n = draw(const Vec2(150, 300), const Vec2(300, 520));
      r.c.select([a]);
      r.drag(r.handle(HandleKind.resizeS).position, const Vec2(150, 700));
      expect(r.shape(a).h, 640);
      expectLevel(m, 200);
      expect(_y(r, n, start: true), closeTo(300, 1e-3));
    });

    test('a shorter one keeps them all on both lines, in their order', () {
      final first = draw(const Vec2(150, 200), const Vec2(450, 200));
      final last = draw(const Vec2(450, 440), const Vec2(150, 440));
      r.c.select([a]);
      r.drag(r.handle(HandleKind.resizeS).position, const Vec2(150, 420));
      expectLevel(last, 420);
      expectLevel(first, 180);
      r.c.undo();
      expectLevel(last, 440);
    });

    test('scaling the whole diagram scales the messages with it', () {
      final m = draw(const Vec2(150, 260), const Vec2(450, 260));
      r.c.select([a, b]);
      final se = r.handle(HandleKind.resizeSE).position;
      r.drag(se, Vec2(se.x, se.y + 400));
      expect(r.shape(a).h, closeTo(800, 1));
      expect(_y(r, m, start: true), closeTo(_y(r, m, start: false), 1e-3));
      expect(_y(r, m, start: true), closeTo(460, 1));
    });

    test('aside and back leaves the file as it was', () {
      five(PointerKind.mouse);
      r.c.clearSelection();
      final before = r.snapshot();
      r.down(const Vec2(450, 80));
      for (final x in [500.0, 700.0, 100.0, 300.0, 450.0]) {
        r.move(Vec2(x, 80 + (x - 450) / 4));
      }
      r.up(const Vec2(450, 80));
      expect(r.snapshot(), before);
    });

    test('a message somebody bent or slanted is left as it is', () {
      final m = draw(const Vec2(150, 200), const Vec2(450, 260));
      r.drag(const Vec2(450, 80), const Vec2(480, 90));
      expect(_y(r, m, start: true), closeTo(200, 1e-3));
      expect(_y(r, m, start: false), closeTo(270, 1e-3));
    });

    test('other connectors of a lifeline keep the automatic ends they were '
        'drawn with', () {
      final id = r.c.insertConnector(
        BoundEndpoint(a, fallback: const Vec2(150, 200)),
        BoundEndpoint(b, fallback: const Vec2(450, 200)),
      );
      final before = r.connector(id).from;
      r.drag(const Vec2(450, 80), const Vec2(480, 120));
      expect(
        (r.connector(id).from as BoundEndpoint).anchor,
        (before as BoundEndpoint).anchor,
      );
    });
  });

  group('dragging a message', () {
    test('slides it up and down both lines, attached and level', () {
      final m = draw(const Vec2(150, 200), const Vec2(450, 200));
      r.c.clearSelection();
      final before = r.snapshot();
      r.drag(const Vec2(300, 200), const Vec2(320, 290));
      expectLevel(m, 290);
      expect(_end_(r, m, start: true).node, a);
      expect(_end_(r, m, start: false).node, b);
      r.c.undo();
      expect(r.snapshot(), before);
    });

    test('not past the end of a line, nor over a head', () {
      final m = draw(const Vec2(150, 200), const Vec2(450, 200));
      r.c.clearSelection();
      r.drag(const Vec2(300, 200), const Vec2(300, 780));
      expectLevel(m, _end);
      r.drag(const Vec2(300, _end), const Vec2(300, 5));
      expectLevel(m, _headEnd);
    });

    test('by its middle, also when it is selected: it has no corner to '
        'pull out', () {
      final m = draw(const Vec2(150, 200), const Vec2(450, 200));
      expect(r.c.selection.single, m);
      Fingers(r.c)
        ..time = r.time + 5000
        ..drag(const Vec2(300, 200), const Vec2(300, 240));
      expectLevel(m, 240);
      expect(r.connector(m).points, isEmpty);
    });

    test('the arrow keys move it too', () {
      final m = draw(const Vec2(150, 200), const Vec2(450, 200));
      r.c.select([m]);
      r.c.moveSelectionBy(const Vec2(0, 10));
      expectLevel(m, 210);
    });
  });

  test('quick connect from a lifeline makes another one and a message '
      'between them', () {
    r.c.run('edit.selectAll');
    r.c.run('edit.delete');
    final one = _lifeline(r, 150);
    final two = r.c.quickConnect(one, 'e')!;
    final m = r.doc.connectorsAttachedTo(two).single;
    expect(m.route, RouteKind.straight);
    expect(_y(r, m.id, start: true), closeTo(_y(r, m.id, start: false), 1e-3));
    r.drag(const Vec2(150, 80), const Vec2(150, 100));
    expect(_y(r, m.id, start: true), closeTo(_y(r, m.id, start: false), 1e-3));
  });

  test('a message is saved as an ordinary connector', () {
    final m = draw(const Vec2(150, 200), const Vec2(450, 200));
    final json = r.connector(m).props.toJson();
    expect(json[K.route], 'straight');
    final from = json[K.from]! as Map<String, Object?>;
    expect(from['node'], a.value);
    expect(from['anchor'], [
      closeTo(0.501, 1e-9),
      closeTo((200 - _top) / 400, 1e-9),
    ]);
  });
}
