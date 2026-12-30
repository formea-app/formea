import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/scene_fixtures.dart';

void main() {
  late Document doc;
  late SceneGeometry scene;

  setUp(() {
    doc = blankDoc();
    scene = sceneOf(doc);
  });
  tearDown(() => scene.dispose());

  NodeId id(String s) => NodeId(s);
  HitResult? hit(double x, double y, {double tolerance = 4}) =>
      scene.hitTest(page1, Vec2(x, y), tolerance: tolerance);

  group('shapes', () {
    test('inside is body, near the edge is stroke, far is nothing', () {
      run(doc, [shapeOp('a', x: 0, y: 0, w: 100, h: 100)]);
      expect(hit(50, 50), HitResult(id('a'), HitPart.body, 0));
      final edge = hit(103, 50)!;
      expect(edge.part, HitPart.stroke);
      expect(edge.distance, closeTo(3, 1e-9));
      expect(hit(105, 50), isNull);
    });

    test('a thick stroke reaches beyond the tolerance', () {
      run(doc, [
        shapeOp('a', w: 100, h: 100, stroke: const StrokeSpec(width: 20)),
      ]);
      expect(hit(109, 50)!.part, HitPart.stroke);
      expect(hit(111, 50), isNull);
    });

    test('a shape rotated 30° hits through its rotated outline', () {
      run(doc, [shapeOp('a', x: 0, y: 0, w: 100, h: 20, rotation: 30)]);
      final node = doc.nodeAs<ShapeNode>(id('a'))!;
      final inside = node.toPage.apply(const Vec2(95, 10));
      expect(hit(inside.x, inside.y)!.part, HitPart.body);
      expect(hit(100, 0, tolerance: 0), isNull);
    });

    test('a flipped stroke-only shape hits on its mirrored line', () {
      run(doc, [
        shapeOp(
          'b',
          shape: 't.bracket',
          x: 0,
          y: 0,
          w: 20,
          h: 100,
          flipH: true,
        ),
      ]);
      expect(hit(20, 50)!.part, HitPart.stroke);
      expect(hit(1, 50, tolerance: 0), isNull);
    });

    test('a hollow shape: no body; its text hits as text', () {
      run(doc, [shapeOp('b', shape: 't.bracket', w: 100, h: 100, text: 'hi')]);
      expect(hit(50, 25), isNull);
      expect(hit(0, 50)!.part, HitPart.stroke);
      expect(hit(50, 50), HitResult(id('b'), HitPart.text, 0));
    });

    test('artwork hits like a filled shape', () {
      run(doc, [shapeOp('a', shape: 't.art', w: 40, h: 40)]);
      expect(hit(20, 20)!.part, HitPart.body);
    });

    test('a click inside a container reaches its child or the canvas', () {
      run(doc, [
        shapeOp(
          'box',
          shape: 't.container',
          w: 200,
          h: 200,
          text: 'Title',
          vAlign: VAlign.top,
        ),
        shapeOp('kid', parent: id('box'), x: 50, y: 50, w: 50, h: 50),
      ]);
      expect(hit(75, 75)!.id, id('kid'));
      expect(hit(150, 150), isNull);
      expect(hit(1, 150), HitResult(id('box'), HitPart.stroke, 1));
      expect(hit(100, 15), HitResult(id('box'), HitPart.text, 0));
      expect(
        scene.hitTestAll(page1, const Vec2(52, 75)).map((h) => (h.id, h.part)),
        [(id('kid'), HitPart.body)],
      );
    });
  });

  group('stacking and visibility', () {
    setUp(() {
      run(doc, [
        shapeOp('back', order: 'A', w: 100, h: 100),
        shapeOp('front', order: 'B', x: 50, y: 50, w: 100, h: 100),
      ]);
    });

    test('the front node wins; hitTestAll lists front to back', () {
      expect(hit(75, 75)!.id, id('front'));
      expect(scene.hitTestAll(page1, const Vec2(75, 75)).map((h) => h.id), [
        id('front'),
        id('back'),
      ]);
      patch(doc, 'back', {K.order: 'C'});
      expect(hit(75, 75)!.id, id('back'));
    });

    test('where filters candidates', () {
      expect(scene.hitTestAll(page1, const Vec2(75, 75)).length, 2);
      final h = scene.hitTest(
        page1,
        const Vec2(75, 75),
        where: (n) => n.id != id('front'),
      );
      expect(h!.id, id('back'));
    });

    test('hidden nodes never hit, their own flag or a layer\'s', () {
      patch(doc, 'front', {K.hidden: true});
      expect(hit(75, 75)!.id, id('back'));
      patch(doc, layer1.value, {K.hidden: true});
      expect(hit(75, 75), isNull);
    });

    test('locked nodes still hit', () {
      patch(doc, 'front', {K.locked: true});
      expect(hit(75, 75)!.id, id('front'));
    });
  });

  group('other kinds', () {
    test('connector: stroke within tolerance, markers, labels', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(200, 0)),
          stroke: const StrokeSpec(width: 12),
          text: 'mid',
        ),
      ]);
      expect(hit(30, 3)!.part, HitPart.stroke);
      expect(hit(30, 6)!.part, HitPart.stroke);
      expect(hit(30, 7), isNull);
      expect(hit(100, 2), HitResult(id('c'), HitPart.label, 0));
    });

    test('connector: the stretch covered by a marker hits', () {
      final doc2 = blankDoc();
      final scene2 = sceneOf(doc2, router: _InsetRouter());
      run(doc2, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(100, 0)),
        ),
      ]);
      expect(scene2.hitTest(page1, const Vec2(98, 1))!.part, HitPart.stroke);
      expect(scene2.hitTest(page1, const Vec2(2, 1))!.part, HitPart.stroke);
      scene2.dispose();
    });

    test('ink: near the sample polyline, wider for a bigger stroke', () {
      run(doc, [
        CreateOp(
          id('i'),
          NodeKind.ink,
          Props(
            InkNode.createProps(
              parent: layer1,
              order: 'V',
              w: 100,
              h: 100,
              size: 20,
              samples: const [InkSample(0, 0), InkSample(100, 0)],
            ),
          ),
        ),
      ]);
      expect(hit(50, 9)!.part, HitPart.stroke);
      expect(hit(50, 11), isNull);
    });

    test('image: inside the rotated box', () {
      run(doc, [
        CreateOp(
          id('m'),
          NodeKind.image,
          Props(
            ImageNode.createProps(
              parent: layer1,
              order: 'V',
              w: 100,
              h: 20,
              rotation: 90,
            ),
          ),
        ),
      ]);
      expect(hit(50, 50, tolerance: 0)!.part, HitPart.body);
      expect(hit(10, 10, tolerance: 0), isNull);
    });

    test('groups and layers are never hit themselves', () {
      run(doc, [groupOp('g'), shapeOp('a', parent: id('g'), w: 10, h: 10)]);
      expect(hit(5, 5)!.id, id('a'));
    });
  });

  group('nodesInRect', () {
    test('paint order across layers, groups and containers', () {
      run(doc, [
        CreateOp(
          id('L2'),
          NodeKind.layer,
          Props(LayerNode.createProps(parent: page1, order: 'A')),
        ),
        shapeOp('top', order: 'Z', w: 10, h: 10),
        groupOp('g', order: 'M'),
        shapeOp('g2', parent: id('g'), order: 'b', w: 10, h: 10),
        shapeOp('g1', parent: id('g'), order: 'a', w: 10, h: 10),
        shapeOp('box', shape: 't.container', order: 'A', w: 50, h: 50),
        shapeOp('inBox', parent: id('box'), w: 10, h: 10),
        shapeOp('under', parent: id('L2'), w: 10, h: 10),
      ]);
      final ids = scene.nodesInRect(page1, const Rect2.fromLTRB(0, 0, 5, 5));
      expect(ids.map((i) => i.value), [
        'under',
        'box',
        'inBox',
        'g1',
        'g2',
        'top',
      ]);
      final sorted = [...ids]..sort(doc.compareZ);
      expect(ids, sorted);
    });

    test('fullyContained, hidden, locked and structural nodes', () {
      run(doc, [
        shapeOp('in', x: 10, y: 10, w: 10, h: 10, locked: true),
        shapeOp('across', x: 90, y: 10, w: 20, h: 10),
        shapeOp('hidden', x: 10, y: 10, w: 10, h: 10, hidden: true),
        groupOp('g'),
        CreateOp(
          id('sc'),
          NodeKind.scene,
          Props(SceneNode.createProps(parent: page1, order: 'z', w: 50, h: 50)),
        ),
      ]);
      const r = Rect2.fromLTRB(0, 0, 100, 100);
      expect(scene.nodesInRect(page1, r).toSet(), {id('in'), id('across')});
      expect(scene.nodesInRect(page1, r, fullyContained: true), [id('in')]);
      expect(scene.nodesInRect(layer1, r), isEmpty);
    });

    test('another page has its own content', () {
      run(doc, [
        CreateOp(
          id('P2'),
          NodeKind.page,
          Props(PageNode.createProps(order: 'z')),
        ),
        CreateOp(
          id('L'),
          NodeKind.layer,
          Props(LayerNode.createProps(parent: id('P2'), order: 'V')),
        ),
        shapeOp('on2', parent: id('L'), w: 10, h: 10),
        shapeOp('on1', w: 10, h: 10),
      ]);
      const r = Rect2.fromLTRB(0, 0, 100, 100);
      expect(scene.nodesInRect(id('P2'), r), [id('on2')]);
      expect(scene.nodesInRect(page1, r), [id('on1')]);
      patch(doc, 'on1', {K.parent: 'L'});
      expect(scene.nodesInRect(page1, r), isEmpty);
      expect(scene.nodesInRect(id('P2'), r).toSet(), {id('on1'), id('on2')});
      run(doc, [DeleteOp(id('P2'))]);
      expect(scene.nodesInRect(id('P2'), r), isEmpty);
    });
  });
}

final class _InsetRouter implements ConnectorRouter {
  @override
  ConnectorRoute route(RouteRequest request) {
    final a = request.from.point, b = request.to.point;
    final d = (b - a).normalized();
    final path = PathData.polygon([a + d * 10, b - d * 10], closed: false);
    return ConnectorRoute(
      points: [a, b],
      path: path,
      start: a,
      end: b,
      startDirection: -d,
      endDirection: d,
      bounds: Rect2.fromPoints([a, b]),
    );
  }
}
