import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/scene_fixtures.dart';
import 'support/test_shapes.dart';

void main() {
  late Document doc;
  late TestShapes shapes;
  late SceneGeometry scene;

  setUp(() {
    doc = blankDoc();
    shapes = TestShapes();
    scene = sceneOf(doc, shapes: shapes);
  });
  tearDown(() => scene.dispose());

  NodeId id(String s) => NodeId(s);

  group('bounds and frames of shapes', () {
    test(
      'an unrotated shape: frame is the box, bounds add half the stroke',
      () {
        run(doc, [
          shapeOp(
            'a',
            x: 10,
            y: 20,
            w: 100,
            h: 50,
            stroke: const StrokeSpec(width: 2),
          ),
        ]);
        expect(scene.frameOf(id('a')), const Rect2.fromLTRB(10, 20, 110, 70));
        expect(scene.boundsOf(id('a')), const Rect2.fromLTRB(9, 19, 111, 71));
      },
    );

    test('an invisible stroke adds nothing', () {
      run(doc, [shapeOp('a', x: 10, y: 20, w: 100, h: 50)]);
      expect(scene.boundsOf(id('a')), const Rect2.fromLTRB(10, 20, 110, 70));
    });

    test('a rectangle rotated 30°: the box corners through the transform', () {
      run(doc, [shapeOp('a', w: 100, h: 50, rotation: 30)]);
      final c = math.cos(math.pi / 6), s = math.sin(math.pi / 6);
      final hx = 50 * c + 25 * s, hy = 50 * s + 25 * c;
      expect(
        rectClose(
          scene.frameOf(id('a')),
          Rect2.fromLTRB(50 - hx, 25 - hy, 50 + hx, 25 + hy),
        ),
        isTrue,
        reason: '${scene.frameOf(id('a'))}',
      );
      final node = doc.nodeAs<ShapeNode>(id('a'))!;
      final corners = Rect2.fromPoints([
        for (final p in const [
          Vec2(0, 0),
          Vec2(100, 0),
          Vec2(0, 50),
          Vec2(100, 50),
        ])
          node.toPage.apply(p),
      ]);
      expect(rectClose(scene.frameOf(id('a')), corners), isTrue);
    });

    test('an ellipse rotated 30° gets its exact (tighter) bounds', () {
      run(doc, [shapeOp('a', shape: 't.ellipse', w: 100, h: 50, rotation: 30)]);
      const c2 = 0.75, s2 = 0.25;
      final hx = math.sqrt(2500 * c2 + 625 * s2);
      final hy = math.sqrt(2500 * s2 + 625 * c2);
      final f = scene.frameOf(id('a'));
      expect(f.left, closeTo(50 - hx, 0.05));
      expect(f.right, closeTo(50 + hx, 0.05));
      expect(f.top, closeTo(25 - hy, 0.05));
      expect(f.bottom, closeTo(25 + hy, 0.05));
    });

    test('a flipped shape mirrors its outline about the box centre', () {
      run(doc, [
        shapeOp(
          'b',
          shape: 't.bracket',
          x: 100,
          y: 0,
          w: 20,
          h: 100,
          flipH: true,
        ),
      ]);
      final outline = scene.outlineOf(id('b'));
      expect(
        outline.nearestPoint(const Vec2(120, 50)).distance,
        closeTo(0, 1e-9),
      );
      expect(
        outline.nearestPoint(const Vec2(100, 50)).distance,
        closeTo(20, 1e-9),
      );
      expect(scene.frameOf(id('b')), const Rect2.fromLTRB(100, 0, 120, 100));
    });

    test('artwork: an unpainted outline adds no stroke; art strokes do', () {
      run(doc, [
        shapeOp(
          'a',
          shape: 't.art',
          w: 40,
          h: 40,
          stroke: const StrokeSpec(width: 10),
        ),
      ]);
      expect(scene.frameOf(id('a')), const Rect2.fromLTRB(0, 0, 40, 40));
      expect(scene.boundsOf(id('a')), const Rect2.fromLTRB(-2, -2, 42, 42));
    });

    test('text overflowing its shape is part of the bounds, not the frame', () {
      run(doc, [
        shapeOp('a', w: 100, h: 20, text: 'a\nb\nc\nd', vAlign: VAlign.bottom),
      ]);
      expect(scene.frameOf(id('a')), const Rect2.fromLTRB(0, 0, 100, 20));
      expect(scene.boundsOf(id('a')).top, closeTo(12 - 4 * 18.2, 1e-9));
    });
  });

  group('bounds of other kinds', () {
    test('connector: route and markers, then half the stroke', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(100, 0)),
          endMarker: Marker.arrow,
          stroke: const StrokeSpec(width: 2),
        ),
      ]);
      expect(scene.frameOf(id('c')), const Rect2.fromLTRB(0, 0, 100, 0));
      expect(scene.boundsOf(id('c')), const Rect2.fromLTRB(-1, -9, 109, 9));
    });

    test('connector labels widen the bounds by their plates', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(100, 0)),
          stroke: StrokeSpec.none,
          text: 'label',
        ),
      ]);
      expect(
        rectClose(
          scene.boundsOf(id('c')),
          const Rect2.fromLTRB(0, -10.8, 100, 10.8),
        ),
        isTrue,
        reason: '${scene.boundsOf(id('c'))}',
      );
    });

    test('ink: scaled samples, half the scaled stroke width', () {
      run(doc, [
        CreateOp(
          id('i'),
          NodeKind.ink,
          Props(
            InkNode.createProps(
              parent: layer1,
              order: 'V',
              x: 10,
              y: 10,
              w: 100,
              h: 50,
              bw: 50,
              bh: 50,
              size: 4,
              samples: const [InkSample(0, 0), InkSample(50, 50)],
            ),
          ),
        ),
      ]);
      expect(scene.frameOf(id('i')), const Rect2.fromLTRB(10, 10, 110, 60));
      expect(scene.boundsOf(id('i')), const Rect2.fromLTRB(6, 6, 114, 64));
    });

    test('image rotated 90°: exact rotated box', () {
      run(doc, [
        CreateOp(
          id('m'),
          NodeKind.image,
          Props(
            ImageNode.createProps(
              parent: layer1,
              order: 'V',
              w: 100,
              h: 50,
              rotation: 90,
            ),
          ),
        ),
      ]);
      expect(scene.boundsOf(id('m')), const Rect2.fromLTRB(25, -25, 75, 75));
      expect(
        scene.outlineOf(id('m')).bounds,
        const Rect2.fromLTRB(25, -25, 75, 75),
      );
    });

    test('groups: union of descendants, nested and hidden ones included', () {
      run(doc, [
        groupOp('g'),
        shapeOp('a', parent: id('g'), x: 0, y: 0, w: 10, h: 10),
        groupOp('h', parent: id('g'), order: 'W', hidden: true),
        shapeOp('b', parent: id('h'), x: 100, y: 50, w: 10, h: 10),
        groupOp('empty'),
      ]);
      expect(scene.boundsOf(id('g')), const Rect2.fromLTRB(0, 0, 110, 60));
      expect(scene.frameOf(id('g')), const Rect2.fromLTRB(0, 0, 110, 60));
      expect(scene.boundsOf(id('h')), const Rect2.fromLTRB(100, 50, 110, 60));
      expect(scene.boundsOf(id('empty')), Rect2.zero);
      expect(scene.boundsOf(layer1), const Rect2.fromLTRB(0, 0, 110, 60));
      expect(scene.boundsOf(page1), const Rect2.fromLTRB(0, 0, 110, 60));
    });

    test('a group follows its members as they move', () {
      run(doc, [
        groupOp('g'),
        shapeOp('a', parent: id('g'), w: 10, h: 10),
        shapeOp('b', parent: id('g'), order: 'W', x: 20, w: 10, h: 10),
      ]);
      expect(scene.boundsOf(id('g')), const Rect2.fromLTRB(0, 0, 30, 10));
      final changed = <Set<NodeId>>[];
      scene.geometryChanged.listen(changed.add);
      patch(doc, 'b', {K.y: 40});
      expect(scene.boundsOf(id('g')), const Rect2.fromLTRB(0, 0, 30, 50));
      expect(changed.single, containsAll([id('b'), id('g')]));
      expect(changed.single, isNot(contains(layer1)));
      run(doc, [DeleteOp(id('b'))]);
      expect(scene.boundsOf(id('g')), const Rect2.fromLTRB(0, 0, 10, 10));
    });

    test('a container: bounds include its children, frame is its own', () {
      run(doc, [
        shapeOp('box', shape: 't.container', w: 100, h: 100),
        shapeOp('kid', parent: id('box'), x: 80, y: 80, w: 50, h: 50),
      ]);
      expect(scene.frameOf(id('box')), const Rect2.fromLTRB(0, 0, 100, 100));
      expect(scene.boundsOf(id('box')), const Rect2.fromLTRB(0, 0, 130, 130));
    });

    test('missing, detached and root nodes have empty bounds', () {
      doc.apply(
        Transaction([
          shapeOp('orphan', parent: id('ghost'), x: 50, y: 50),
        ], origin: TxOrigin.remote),
      );
      expect(scene.boundsOf(id('nope')), Rect2.zero);
      expect(scene.boundsOf(id('orphan')), Rect2.zero);
      expect(scene.frameOf(id('orphan')), Rect2.zero);
      expect(scene.outlineOf(id('orphan')).isEmpty, isTrue);
      expect(scene.boundsOf(NodeId.root), Rect2.zero);
      expect(scene.boundsOfAll([id('nope'), id('orphan')]), isNull);
    });

    test('boundsOfAll skips what has no bounds', () {
      run(doc, [
        shapeOp('a', w: 10, h: 10),
        shapeOp('b', x: 50, y: 50, w: 10, h: 10),
      ]);
      expect(
        scene.boundsOfAll([id('a'), id('b'), id('zzz')]),
        const Rect2.fromLTRB(0, 0, 60, 60),
      );
    });

    test('unknown kinds with a box are placed, others are not', () {
      run(doc, [
        CreateOp(
          id('u'),
          'future',
          Props({
            K.parent: layer1.value,
            K.order: 'V',
            K.x: 10,
            K.y: 10,
            K.w: 20,
            K.h: 30,
          }),
        ),
        CreateOp(
          id('v'),
          'future',
          Props({K.parent: layer1.value, K.order: 'W'}),
        ),
      ]);
      final box = scene.boxOf(id('u'))!;
      expect(box.toPage.apply(Vec2.zero), const Vec2(10, 10));
      expect(scene.boundsOf(id('u')), const Rect2.fromLTRB(10, 10, 30, 40));
      expect(scene.boxOf(id('v')), isNull);
      expect(scene.nodesInRect(page1, const Rect2.fromLTRB(0, 0, 100, 100)), [
        id('u'),
      ]);
    });
  });

  group('outlines', () {
    test('shape outline on the page; connector and ink centre lines', () {
      run(doc, [
        shapeOp('a', shape: 't.diamond', x: 10, y: 10, w: 20, h: 20),
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(30, 40)),
        ),
        groupOp('g'),
      ]);
      expect(
        scene.outlineOf(id('a')).bounds,
        const Rect2.fromLTRB(10, 10, 30, 30),
      );
      expect(scene.outlineOf(id('a')).contains(const Vec2(20, 20)), isTrue);
      expect(scene.outlineOf(id('a')).contains(const Vec2(11, 11)), isFalse);
      expect(scene.outlineOf(id('c')).flatten().single.points, const [
        Vec2(0, 0),
        Vec2(30, 40),
      ]);
      expect(scene.outlineOf(id('g')).isEmpty, isTrue);
    });
  });

  group('caching', () {
    test('moving a shape keeps its geometry; resizing rebuilds it', () {
      run(doc, [shapeOp('a', shape: 't.round', w: 50, h: 50)]);
      ShapeNode node() => doc.nodeAs<ShapeNode>(id('a'))!;
      final g1 = scene.shapeGeometry(node());
      expect(shapes.round.builds, 1);
      patch(doc, 'a', {K.x: 30, K.y: 40});
      expect(identical(scene.shapeGeometry(node()), g1), isTrue);
      expect(scene.frameOf(id('a')), const Rect2.fromLTRB(30, 40, 80, 90));
      expect(shapes.round.builds, 1);
      patch(doc, 'a', {K.w: 60});
      scene.shapeGeometry(node());
      expect(shapes.round.builds, 2);
    });

    test('params: a change rebuilds; an equivalent value does not', () {
      run(doc, [
        shapeOp('a', shape: 't.round', params: {'r': 5}),
      ]);
      ShapeNode node() => doc.nodeAs<ShapeNode>(id('a'))!;
      scene.shapeGeometry(node());
      patch(doc, 'a', {
        K.params: {'r': 5, 'unknown': 1},
      });
      scene.shapeGeometry(node());
      expect(shapes.round.builds, 1);
      patch(doc, 'a', {
        K.params: {'r': 7},
      });
      scene.shapeGeometry(node());
      expect(shapes.round.builds, 2);
      patch(doc, 'a', {
        K.params: {'r': 80},
      });
      scene.shapeGeometry(node());
      patch(doc, 'a', {
        K.params: {'r': 90},
      });
      scene.shapeGeometry(node());
      expect(shapes.round.builds, 3);
    });

    test('a paint-only change is not reported; a geometric one is', () {
      run(doc, [shapeOp('a')]);
      final changed = <Set<NodeId>>[];
      scene.geometryChanged.listen(changed.add);
      patch(doc, 'a', {K.fill: '#FF0000', K.name: 'x', K.locked: true});
      expect(changed, isEmpty);
      patch(doc, 'a', {K.strokeW: 4});
      expect(changed.single, {id('a')});
    });

    test('invalidateAll drops caches and reports every content node', () {
      run(doc, [shapeOp('a'), groupOp('g')]);
      scene.boundsOf(id('a'));
      final changed = <Set<NodeId>>[];
      scene.geometryChanged.listen(changed.add);
      scene.invalidateAll();
      expect(changed.single, {id('a')});
      expect(scene.boundsOf(id('a')), const Rect2.fromLTRB(0, 0, 100, 100));
    });

    test('a disposed scene stops listening and refuses to be used', () {
      scene.dispose();
      run(doc, [shapeOp('a')]);
      expect(() => scene.boundsOf(id('a')), throwsStateError);
      scene.dispose();
    });
  });
}
