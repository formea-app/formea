library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';
import 'support/touch_rig.dart';

const NodeId layer = NodeId('n2');

({NodeId vpc, List<NodeId> servers, List<NodeId> links}) vpcOf(TestRig r) {
  final servers = [
    for (var i = 0; i < 6; i++)
      r.addShape(
        Vec2(170.0 + 130 * (i % 3), 200.0 + 120 * (i ~/ 3)),
        w: 60,
        h: 40,
      ),
  ];
  final links = [
    for (var i = 0; i + 1 < 6; i++)
      r.c.insertConnector(
        BoundEndpoint(servers[i]),
        BoundEndpoint(servers[i + 1]),
        select: false,
      ),
  ];
  final vpc = r.addShape(
    const Vec2(300, 250),
    shapeId: 'net.zone',
    w: 400,
    h: 300,
  );
  return (vpc: vpc, servers: servers, links: links);
}

NodeId? parentOf(TestRig r, NodeId id) => r.doc.node(id)?.parent;

Vec2 topLeft(TestRig r, NodeId id) => Vec2(r.shape(id).x, r.shape(id).y);

void main() {
  test('opening a document drawn before containers held anything changes '
      'nothing in it', () {
    final r = TestRig();
    final d = vpcOf(r);
    final saved = r.snapshot();
    final again = Document.fromNodes([
      for (final j in saved) Node.tryFromJson(j)!,
    ]);
    final r2 = TestRig(document: again);
    r2.c.select([d.vpc]);
    r2.c.overlay;
    expect(r2.snapshot(), saved);
    expect(r2.c.history.canUndo, isFalse);
    for (final id in [...d.servers, ...d.links]) {
      expect(parentOf(r2, id), layer);
    }
  });

  group('dragging a VPC moves its six nodes and one undo restores them', () {
    for (final kind in [PointerKind.mouse, PointerKind.touch]) {
      for (final own in [false, true]) {
        test('${kind.name}, ${own ? 'its children' : 'beside it'}', () {
          final r = TestRig();
          final d = vpcOf(r);
          if (own) {
            r.c
              ..select([d.vpc])
              ..moveSelectionBy(const Vec2(1, 0))
              ..moveSelectionBy(const Vec2(-1, 0))
              ..clearSelection();
            expect(parentOf(r, d.servers.first), d.vpc);
          }
          final before = r.snapshot();
          final was = {
            for (final id in [d.vpc, ...d.servers]) id: topLeft(r, id),
          };
          const grab = Vec2(100, 180);
          if (kind == PointerKind.touch) {
            const inside = Vec2(470, 260);
            Fingers(r.c)
              ..tap(grab)
              ..drag(inside, inside + const Vec2(80, 50));
          } else {
            r.drag(grab, grab + const Vec2(80, 50));
          }
          for (final MapEntry(key: id, value: at) in was.entries) {
            expect(topLeft(r, id), at + const Vec2(80, 50));
          }
          for (final id in [...d.servers, ...d.links]) {
            expect(parentOf(r, id), d.vpc, reason: '$id belongs to the zone');
          }
          expect(r.c.selection.ids, [d.vpc]);
          expect(r.c.history.undo(), isTrue);
          expect(r.snapshot(), before);
        });
      }
    }

    test('and a finger inside one that is not selected still pans', () {
      final r = TestRig();
      final d = vpcOf(r);
      final before = r.snapshot();
      final f = Fingers(r.c)..drag(const Vec2(470, 260), const Vec2(470, 200));
      expect(r.snapshot(), before);
      expect(r.c.camera.origin.y, greaterThan(0));
      r.c.select([d.vpc]);
      f
        ..wait(2000)
        ..tap(r.c.camera.toScreen(const Vec2(470, 260)));
      expect(r.c.selection.isEmpty, isTrue);
      expect(r.snapshot(), before);
    });

    test('and a cancelled drag leaves them where they were', () {
      final r = TestRig();
      final d = vpcOf(r);
      final before = r.snapshot();
      r
        ..drag(const Vec2(100, 260), const Vec2(300, 300), release: false)
        ..key('Escape');
      expect(r.snapshot(), before);
      expect(parentOf(r, d.servers.first), layer);
    });

    test('and the arrow keys carry them too', () {
      final r = TestRig();
      final d = vpcOf(r);
      final before = r.snapshot();
      r.c.select([d.vpc]);
      for (var i = 0; i < 3; i++) {
        r.key('ArrowRight', modifiers: shift);
      }
      expect(topLeft(r, d.servers.first), const Vec2(170, 180));
      r.c.history.undo();
      expect(r.snapshot(), before);
    });
  });

  group('what a container takes along', () {
    test('only what lies wholly inside it', () {
      final r = TestRig();
      final d = vpcOf(r);
      final half = r.c.insertShape(
        'basic.rect',
        center: const Vec2(520, 300),
        select: false,
      );
      final outside = r.addShape(const Vec2(700, 300));
      r.c
        ..select([d.vpc])
        ..moveSelectionBy(const Vec2(0, 40));
      expect(r.shape(half).y + r.shape(half).h / 2, 300);
      expect(r.shape(outside).y + 30, 300);
      expect(parentOf(r, half), layer);
    });

    test('nothing that is locked, or of another layer', () {
      final r = TestRig();
      final d = vpcOf(r);
      r.doc.apply(
        Transaction([
          UpdateOp(d.servers[0], {K.locked: true}),
          CreateOp(
            const NodeId('other'),
            NodeKind.layer,
            Props(
              LayerNode.createProps(
                parent: r.c.pageId,
                order: r.doc.orderAtEnd(r.c.pageId),
                name: 'Notes',
              ),
            ),
          ),
          UpdateOp(d.servers[1], const {K.parent: 'other', K.order: 'V'}),
        ]),
      );
      final a = topLeft(r, d.servers[0]), b = topLeft(r, d.servers[1]);
      r.c
        ..select([d.vpc])
        ..moveSelectionBy(const Vec2(0, 40));
      expect(topLeft(r, d.servers[0]), a);
      expect(topLeft(r, d.servers[1]), b);
      expect(parentOf(r, d.servers[1]), const NodeId('other'));
      expect(parentOf(r, d.servers[2]), d.vpc);
    });

    test('handwriting, a group as one, and a line with loose ends', () {
      final r = TestRig();
      final d = vpcOf(r);
      r.c
        ..select([d.servers[0], d.servers[1]])
        ..run('arrange.group');
      final group = r.c.selection.single!;
      final line = r.c.insertConnector(
        const FreeEndpoint(Vec2(150, 380)),
        const FreeEndpoint(Vec2(250, 380)),
        select: false,
      );
      r.c.setTool('pen');
      r
        ..drag(const Vec2(300, 370), const Vec2(360, 385))
        ..c.setTool('select');
      final ink = r.doc.allNodes.whereType<InkNode>().single;
      r.c
        ..select([d.vpc])
        ..moveSelectionBy(const Vec2(30, 0));
      expect(parentOf(r, group), d.vpc);
      expect(parentOf(r, d.servers[0]), group);
      expect(parentOf(r, line), d.vpc);
      expect(
        (r.connector(line).from as FreeEndpoint).point,
        const Vec2(180, 380),
      );
      expect((r.doc.node(ink.id)! as InkNode).x, ink.x + 30);
      expect(parentOf(r, ink.id), d.vpc);
    });

    test('nested containers with all of theirs', () {
      final r = TestRig();
      final d = vpcOf(r);
      final region = r.addShape(
        const Vec2(320, 260),
        shapeId: 'net.zone',
        w: 560,
        h: 420,
      );
      final before = r.snapshot();
      r.drag(const Vec2(40, 260), const Vec2(60, 290));
      expect(topLeft(r, d.vpc), const Vec2(120, 130));
      expect(topLeft(r, d.servers[5]), const Vec2(420, 330));
      expect(parentOf(r, d.vpc), region);
      expect(parentOf(r, d.servers[5]), d.vpc);
      expect(parentOf(r, d.links[0]), d.vpc);
      r.c.history.undo();
      expect(r.snapshot(), before);
    });

    test('a turned container, by its own sides', () {
      final r = TestRig();
      final zone = r.addShape(
        const Vec2(300, 300),
        shapeId: 'net.zone',
        w: 400,
        h: 100,
        props: {K.rot: 90},
      );
      final inside = r.addShape(const Vec2(300, 420), w: 40, h: 40);
      final beside = r.addShape(const Vec2(420, 300), w: 40, h: 40);
      r.c
        ..select([zone])
        ..moveSelectionBy(const Vec2(10, 0));
      expect(topLeft(r, inside), const Vec2(290, 400));
      expect(topLeft(r, beside), const Vec2(400, 280));
    });
  });

  group('dropping', () {
    late TestRig r;
    late NodeId zone;
    late NodeId node;

    setUp(() {
      r = TestRig();
      zone = r.addShape(
        const Vec2(300, 250),
        shapeId: 'net.zone',
        w: 400,
        h: 300,
      );
      node = r.addShape(const Vec2(700, 250), w: 80, h: 40);
    });

    for (final kind in [PointerKind.mouse, PointerKind.touch]) {
      test('into a zone makes the node its child, and out again gives it '
          'back to the layer (${kind.name})', () {
        void drag(Vec2 a, Vec2 b) => kind == PointerKind.touch
            ? (Fingers(r.c)
                ..time = r.time + 5000
                ..tap(a)
                ..drag(a, b))
            : r.drag(a, b);
        final before = r.snapshot();
        drag(const Vec2(700, 250), const Vec2(300, 260));
        expect(parentOf(r, node), zone);
        expect(topLeft(r, node), const Vec2(260, 240));
        final dropped = r.snapshot();
        r.c.history.undo();
        expect(r.snapshot(), before);
        r.c.history.redo();
        expect(r.snapshot(), dropped);
      });
    }

    test('a finger takes a small rounded box by its middle, not by its '
        'corner radius', () {
      final small = r.addShape(
        const Vec2(700, 450),
        shapeId: 'basic.roundRect',
        w: 40,
        h: 22,
      );
      final params = r.shape(small).props[K.params];
      Fingers(r.c)
        ..time = r.time + 5000
        ..tap(const Vec2(700, 450))
        ..drag(const Vec2(700, 450), const Vec2(300, 260));
      expect(parentOf(r, small), zone);
      expect(r.shape(small).props[K.params], params);
    });

    test('back out of the zone', () {
      r
        ..drag(const Vec2(700, 250), const Vec2(300, 260))
        ..drag(const Vec2(300, 260), const Vec2(700, 260));
      expect(parentOf(r, node), layer);
    });

    test('the zone that would take it is outlined while it is dragged', () {
      r.drag(const Vec2(700, 250), const Vec2(300, 260), release: false);
      expect(r.c.overlay.hovered, zone);
      expect(r.c.overlay.hoverOutline, isNotNull);
      r.move(const Vec2(700, 260));
      expect(r.c.overlay.hovered, isNot(zone));
      r.up(const Vec2(700, 260));
      expect(parentOf(r, node), layer);
    });

    test('on a locked zone, or one of a group, changes nothing but the '
        'place', () {
      r.doc.apply(
        Transaction([
          UpdateOp(zone, {K.locked: true}),
        ]),
      );
      r.drag(const Vec2(700, 250), const Vec2(300, 260));
      expect(parentOf(r, node), layer);
    });

    test('a bigger node is not in a smaller container', () {
      final big = r.addShape(const Vec2(300, 700), w: 500, h: 320);
      r.drag(const Vec2(300, 700), const Vec2(300, 260));
      expect(parentOf(r, big), layer);
    });

    test('a node lies over its new neighbours', () {
      final first = r.addShape(const Vec2(200, 200), w: 60, h: 40);
      expect(parentOf(r, first), zone);
      r.drag(const Vec2(700, 250), const Vec2(220, 210));
      expect(r.doc.childrenOf(zone).map((n) => n.id), [first, node]);
    });

    test('a member of a group stays in its group', () {
      final other = r.addShape(const Vec2(700, 400), w: 80, h: 40);
      r.c
        ..select([node, other])
        ..run('arrange.group');
      final group = r.c.selection.single!;
      r.c
        ..enteredGroup = group
        ..select([node])
        ..moveSelectionBy(const Vec2(-400, 0));
      expect(parentOf(r, node), group);
    });

    test('a connector belongs where both its ends are', () {
      final a = r.addShape(const Vec2(200, 200), w: 60, h: 40);
      final b = r.addShape(const Vec2(400, 200), w: 60, h: 40);
      final inside = r.c.insertConnector(BoundEndpoint(a), BoundEndpoint(b));
      final across = r.c.insertConnector(BoundEndpoint(a), BoundEndpoint(node));
      expect(parentOf(r, inside), zone);
      expect(parentOf(r, across), layer);
      r.drag(const Vec2(700, 250), const Vec2(300, 340));
      expect(parentOf(r, across), zone);
      r.drag(const Vec2(400, 200), const Vec2(700, 200));
      expect(parentOf(r, b), layer);
      expect(parentOf(r, inside), layer);
      expect((r.connector(inside).to as BoundEndpoint).node, b);
    });
  });

  group('new nodes', () {
    late TestRig r;
    late NodeId zone;

    setUp(() {
      r = TestRig();
      zone = r.addShape(
        const Vec2(300, 250),
        shapeId: 'net.zone',
        w: 400,
        h: 300,
      );
    });

    test('put or drawn in a container are its children', () {
      expect(parentOf(r, r.addShape(const Vec2(300, 250))), zone);
      r.c.setTool('shape', args: const {'shape': 'basic.ellipse'});
      r.drag(const Vec2(150, 150), const Vec2(200, 190));
      expect(parentOf(r, r.c.selection.single!), zone);
      expect(parentOf(r, r.addShape(const Vec2(700, 250))), layer);
    });

    test('a text written in one is part of it, and one undo takes it '
        'away', () {
      final before = r.snapshot();
      final id = r.c.createTextAt(const Vec2(200, 250));
      r.c
        ..updateTextEdit(RichText.plain('web'))
        ..commitTextEdit();
      expect(parentOf(r, id), zone);
      r.c.history.undo();
      expect(r.snapshot(), before);
    });

    test('quick connect stays in the container only while it fits there', () {
      final a = r.addShape(const Vec2(200, 250), w: 80, h: 40);
      final b = r.c.quickConnect(a, 'e')!;
      expect(parentOf(r, b), zone);
      final c = r.c.quickConnect(b, 'e')!;
      expect(r.shape(c).x, 480);
      expect(parentOf(r, c), layer);
      final lines = r.doc.allNodes.whereType<ConnectorNode>().toList();
      expect(lines.map((l) => l.parent), unorderedEquals([zone, layer]));
    });
  });

  group('a container and its contents', () {
    late TestRig r;
    late ({NodeId vpc, List<NodeId> servers, List<NodeId> links}) d;

    setUp(() {
      r = TestRig();
      d = vpcOf(r);
      r.c
        ..select([d.vpc])
        ..moveSelectionBy(const Vec2(10, 0));
      expect(r.doc.childrenOf(d.vpc), hasLength(11));
    });

    test('resizing it does not scale them, and what is left outside is let '
        'go', () {
      final was = r.shape(d.servers[2]);
      r.drag(const Vec2(510, 400), const Vec2(360, 400));
      expect(r.shape(d.vpc).w, 250);
      expect(topLeft(r, d.servers[2]), Vec2(was.x, was.y));
      expect(r.shape(d.servers[2]).w, 60);
      expect(parentOf(r, d.servers[2]), layer);
      expect(parentOf(r, d.servers[0]), d.vpc);
      expect(parentOf(r, d.links[0]), d.vpc);
      expect(parentOf(r, d.links[1]), layer);
      r.c.history.undo();
      expect(r.doc.childrenOf(d.vpc), hasLength(11));
    });

    test('painting it does not paint them', () {
      r.c.styleSelection({K.fill: '#ffcc00'});
      expect(r.shape(d.vpc).props[K.fill], '#ffcc00');
      expect(r.shape(d.servers[0]).props[K.fill], isNot('#ffcc00'));
    });

    test('copying and duplicating it copies them with their lines', () {
      final n = r.content.length;
      r.c.run('edit.duplicate');
      expect(r.content, hasLength(2 * n));
      final copy = r.c.selection.single!;
      expect(r.doc.childrenOf(copy), hasLength(11));
      final line = r.doc.childrenOf(copy).whereType<ConnectorNode>().first;
      expect(parentOf(r, (line.from as BoundEndpoint).node), copy);
    });

    test('deleting it deletes them and leaves no line hanging', () {
      final before = r.snapshot();
      r.c.deleteSelection();
      expect(r.content, isEmpty);
      r.c.history.undo();
      expect(r.snapshot(), before);
    });

    test('and says how many went, so that nobody loses them unaware', () {
      final asked = <int>[];
      r.c.requests.listen((q) {
        if (q is ContentsDeletedRequest) asked.add(q.count);
      });
      r.c.deleteSelection();
      expect(asked, [12], reason: 'the zone and the eleven inside it');
      expect(r.c.history.undoLabel, deleteWithContentsLabel);
      r.c.history.undo();

      r.c.select([d.vpc]);
      r.c.run('edit.cut');
      r.c.history.undo();
      r.c.select([d.servers[0], d.links[0]]);
      r.c.run('edit.delete');
      expect(r.c.history.undoLabel, isNot(deleteWithContentsLabel));
      expect(asked, [12]);
    });

    test('an empty one, and a group, delete without a word', () {
      final asked = <int>[];
      r.c.requests.listen((q) {
        if (q is ContentsDeletedRequest) asked.add(q.count);
      });
      final empty = r.addShape(
        const Vec2(300, 700),
        shapeId: 'net.zone',
        w: 200,
        h: 100,
      );
      r.c.select([empty]);
      r.c.run('edit.delete');
      final a = r.addShape(const Vec2(800, 100));
      final b = r.addShape(const Vec2(900, 100));
      r.c.select([a, b]);
      r.c.run('arrange.group');
      r.c.run('edit.delete');
      expect(r.doc.contains(a), isFalse);
      expect(asked, isEmpty);
    });

    test('ungrouping it removes only the frame', () {
      final out = r.addShape(const Vec2(800, 250));
      final arrow = r.c.insertConnector(
        BoundEndpoint(out),
        BoundEndpoint(d.vpc),
      );
      final at = r.c.scene.endpointPosition(arrow, start: false);
      final before = r.snapshot();
      r.c.select([d.vpc]);
      expect(r.c.canRun('arrange.ungroup'), isTrue);
      r.c.run('arrange.ungroup');
      expect(r.doc.contains(d.vpc), isFalse);
      for (final id in [...d.servers, ...d.links]) {
        expect(parentOf(r, id), layer);
      }
      expect(r.connector(arrow).to, FreeEndpoint(at));
      r.c.history.undo();
      expect(r.snapshot(), before);
      final empty = r.addShape(
        const Vec2(300, 700),
        shapeId: 'net.zone',
        w: 200,
        h: 100,
      );
      r.c.select([empty]);
      expect(r.c.canRun('arrange.ungroup'), isFalse);
    });

    test('aligning it with something else carries them once', () {
      final other = r.addShape(const Vec2(800, 700), w: 100, h: 60);
      final was = topLeft(r, d.servers[0]);
      r.c
        ..select([d.vpc, other])
        ..run('arrange.alignTop');
      expect(topLeft(r, d.servers[0]), was);
      expect(r.shape(other).y, 100);
      r.c.run('arrange.alignRight');
      expect(r.shape(d.vpc).x, 450);
      expect(topLeft(r, d.servers[0]), was + const Vec2(340, 0));
    });

    test('aligning it with a node that is beside it in the tree moves that '
        'node on its own', () {
      final r = TestRig();
      final d = vpcOf(r);
      r.c
        ..select([d.vpc, d.servers[1]])
        ..run('arrange.alignLeft');
      expect(r.shape(d.servers[1]).x, 100);
      expect(r.shape(d.vpc).x, 100);
    });
  });

  test('every container of the libraries carries what is dropped in it', () {
    final registry = StandardShapes.registry();
    final frames = [
      for (final def in registry.shapes)
        if (def.isContainer) def.id,
    ];
    expect(
      frames,
      containsAll([
        'net.zone',
        'uml.package',
        'uml.frame',
        'c4.boundary',
        'bpmn.pool',
        'bpmn.lane',
        'ui.phone',
      ]),
    );
    for (final id in frames) {
      final r = TestRig(shapes: registry);
      final frame = r.addShape(
        const Vec2(300, 300),
        shapeId: id,
        w: 400,
        h: 400,
      );
      final box = r.shape(frame);
      final node = r.addShape(const Vec2(800, 700), w: 40, h: 30);
      r.c
        ..select([node])
        ..moveSelectionBy(
          Vec2(box.x + box.w / 2, box.y + box.h / 2) - const Vec2(800, 700),
        )
        ..select([frame])
        ..moveSelectionBy(const Vec2(25, 0));
      expect(parentOf(r, node), frame, reason: id);
      expect(r.shape(node).x + 20, box.x + box.w / 2 + 25, reason: id);
    }
  });
}
