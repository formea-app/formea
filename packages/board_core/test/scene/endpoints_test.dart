import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/scene_fixtures.dart';

void main() {
  late Document doc;
  late StraightRouter router;
  late SceneGeometry scene;

  setUp(() {
    doc = blankDoc();
    router = StraightRouter();
    scene = sceneOf(doc, router: router);
  });
  tearDown(() => scene.dispose());

  NodeId id(String s) => NodeId(s);

  BoundEndpoint bound(
    String node, {
    Anchor anchor = const AutoAnchor(),
    Vec2 fallback = Vec2.zero,
  }) => BoundEndpoint(id(node), anchor: anchor, fallback: fallback);

  RouteRequest lastRequest() {
    scene.routeOf(id('c'));
    return router.requests.last;
  }

  group('endpoint resolution', () {
    test('free ends are their points', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(1, 2)),
          to: const FreeEndpoint(Vec2(3, 4)),
        ),
      ]);
      final r = lastRequest();
      expect(r.from.point, const Vec2(1, 2));
      expect(r.from.isBound, isFalse);
      expect(r.to.point, const Vec2(3, 4));
      expect(scene.endpointPosition(id('c'), start: true), const Vec2(1, 2));
      expect(scene.endpointPosition(id('c'), start: false), const Vec2(3, 4));
    });

    test('an auto anchor aims from the centre, with outline and bounds', () {
      run(doc, [
        shapeOp('a', x: 10, y: 20, w: 100, h: 50),
        connectorOp(
          'c',
          from: bound('a'),
          to: const FreeEndpoint(Vec2(500, 0)),
        ),
      ]);
      final from = lastRequest().from;
      expect(from.isAuto, isTrue);
      expect(from.point, const Vec2(60, 45));
      expect(from.bounds, const Rect2.fromLTRB(10, 20, 110, 70));
      expect(from.outline!.bounds, const Rect2.fromLTRB(10, 20, 110, 70));
      expect(from.direction, isNull);
    });

    test('a fixed anchor on a port takes the port direction', () {
      run(doc, [
        shapeOp('a', x: 0, y: 0, w: 100, h: 50),
        connectorOp(
          'c',
          from: bound('a', anchor: const FixedAnchor(0.51, 0.01)),
          to: const FreeEndpoint(Vec2(500, 0)),
        ),
      ]);
      final from = lastRequest().from;
      expect(from.isAuto, isFalse);
      expect(from.point, const Vec2(51, 0.5));
      expect(from.direction, const Vec2(0, -1));
      expect(from.outline, isNotNull);
    });

    test('a fixed anchor off the ports takes the nearest side normal', () {
      run(doc, [
        shapeOp('a', x: 0, y: 0, w: 100, h: 50),
        connectorOp(
          'c',
          from: bound('a', anchor: const FixedAnchor(0.1, 0.5)),
          to: bound('a', anchor: const FixedAnchor(0.3, 0.98)),
        ),
      ]);
      final r = lastRequest();
      expect(r.from.point, const Vec2(10, 25));
      expect(r.from.direction, const Vec2(-1, 0));
      expect(r.to.direction, const Vec2(0, 1));
    });

    test('directions rotate with the node', () {
      run(doc, [
        shapeOp('a', x: 0, y: 0, w: 100, h: 50, rotation: 90),
        connectorOp(
          'c',
          from: bound('a', anchor: const FixedAnchor(0.5, 0)),
          to: bound('a', anchor: const FixedAnchor(0.1, 0.5)),
        ),
      ]);
      final r = lastRequest();
      final node = doc.nodeAs<ShapeNode>(id('a'))!;
      expect(
        vecClose(r.from.point, node.toPage.apply(const Vec2(50, 0))),
        isTrue,
      );
      expect(vecClose(r.from.direction!, const Vec2(1, 0)), isTrue);
      expect(vecClose(r.to.direction!, const Vec2(0, -1)), isTrue);
    });

    test('directions and points flip with the node', () {
      run(doc, [
        shapeOp('a', x: 0, y: 0, w: 100, h: 50, flipV: true),
        connectorOp(
          'c',
          from: bound('a', anchor: const FixedAnchor(0.5, 0)),
          to: bound('a', anchor: const FixedAnchor(0.1, 0.5)),
        ),
      ]);
      final r = lastRequest();
      expect(r.from.point, const Vec2(50, 50));
      expect(r.from.direction, const Vec2(0, 1));
      expect(scene.anchorPosition(id('a'), 0.5, 0), const Vec2(50, 50));
    });

    test('missing, detached and unboxed targets resolve to the fallback', () {
      doc.apply(
        Transaction([
          groupOp('g'),
          shapeOp('orphan', parent: id('ghost')),
          connectorOp(
            'other',
            from: const FreeEndpoint(Vec2.zero),
            to: const FreeEndpoint(Vec2(1, 1)),
          ),
          connectorOp(
            'c',
            from: bound('nope', fallback: const Vec2(5, 6)),
            to: bound('orphan', fallback: const Vec2(7, 8)),
          ),
          connectorOp(
            'c2',
            from: bound('g', fallback: const Vec2(1, 1)),
            to: bound('other', fallback: const Vec2(2, 2)),
          ),
        ], origin: TxOrigin.remote),
      );
      final r = lastRequest();
      expect(r.from.isBound, isFalse);
      expect(r.from.point, const Vec2(5, 6));
      expect(r.to.isBound, isFalse);
      expect(r.to.point, const Vec2(7, 8));
      scene.routeOf(id('c2'));
      final r2 = router.requests.last;
      expect(r2.from.point, const Vec2(1, 1));
      expect(r2.to.point, const Vec2(2, 2));
      expect(r2.from.isBound || r2.to.isBound, isFalse);
    });

    test('non-connectors and non-boxed nodes are rejected', () {
      run(doc, [shapeOp('a'), groupOp('g')]);
      expect(() => scene.routeOf(id('a')), throwsArgumentError);
      expect(
        () => scene.endpointPosition(id('zz'), start: true),
        throwsArgumentError,
      );
      expect(() => scene.anchorPosition(id('g'), 0, 0), throwsArgumentError);
      expect(() => scene.labelsOf(id('a')), throwsArgumentError);
    });
  });

  group('re-routing', () {
    setUp(() {
      run(doc, [
        shapeOp('a', x: 0, y: 0, w: 100, h: 100),
        shapeOp('b', x: 300, y: 0, w: 100, h: 100),
        shapeOp('far', x: 900, y: 900, w: 10, h: 10),
        connectorOp('c', from: bound('a'), to: bound('b')),
      ]);
    });

    test('moving a bound node re-routes and reports the connector', () {
      expect(
        scene.endpointPosition(id('c'), start: false),
        const Vec2(350, 50),
      );
      final changed = <Set<NodeId>>[];
      scene.geometryChanged.listen(changed.add);
      patch(doc, 'b', {K.y: 200});
      expect(changed.single, containsAll([id('b'), id('c')]));
      expect(
        scene.endpointPosition(id('c'), start: false),
        const Vec2(350, 250),
      );
      expect(scene.boundsOf(id('c')).bottom, 250.75);
    });

    test('unrelated and paint-only changes do not re-route', () {
      scene.routeOf(id('c'));
      final before = router.requests.length;
      final changed = <Set<NodeId>>[];
      scene.geometryChanged.listen(changed.add);
      patch(doc, 'far', {K.x: 950});
      patch(doc, 'b', {K.fill: '#123456'});
      scene.routeOf(id('c'));
      expect(router.requests.length, before);
      expect(changed.single, {id('far')});
    });

    test('a route is computed once until something invalidates it', () {
      final r1 = scene.routeOf(id('c'));
      final count = router.requests.length;
      scene.boundsOf(id('c'));
      scene.endpointPosition(id('c'), start: true);
      expect(identical(scene.routeOf(id('c')), r1), isTrue);
      expect(router.requests.length, count);
    });

    test('deleting the target falls back; undo binds it again', () {
      final history = History(doc);
      final changed = <Set<NodeId>>[];
      scene.geometryChanged.listen(changed.add);
      run(doc, [DeleteOp(id('b'))]);
      expect(changed.last, containsAll([id('b'), id('c')]));
      expect(scene.endpointPosition(id('c'), start: false), Vec2.zero);
      history.undo();
      expect(changed.last, contains(id('c')));
      expect(
        scene.endpointPosition(id('c'), start: false),
        const Vec2(350, 50),
      );
      history.dispose();
    });

    test('re-parenting the target to nowhere detaches it, back re-binds', () {
      doc.apply(
        Transaction([
          UpdateOp(id('b'), {K.parent: 'ghost'}),
        ], origin: TxOrigin.remote),
      );
      expect(scene.endpointPosition(id('c'), start: false), Vec2.zero);
      doc.apply(
        Transaction([
          UpdateOp(id('b'), {K.parent: layer1.value}),
        ], origin: TxOrigin.remote),
      );
      expect(
        scene.endpointPosition(id('c'), start: false),
        const Vec2(350, 50),
      );
    });

    test('a target attaches when its missing parent arrives', () {
      doc.apply(
        Transaction([
          shapeOp(
            'late',
            parent: id('lateGroup'),
            x: 600,
            y: 0,
            w: 100,
            h: 100,
          ),
          connectorOp(
            'c3',
            from: bound('a'),
            to: bound('late', fallback: const Vec2(1, 1)),
          ),
        ], origin: TxOrigin.remote),
      );
      expect(scene.endpointPosition(id('c3'), start: false), const Vec2(1, 1));
      final changed = <Set<NodeId>>[];
      scene.geometryChanged.listen(changed.add);
      doc.apply(Transaction([groupOp('lateGroup')], origin: TxOrigin.remote));
      expect(
        changed.single,
        containsAll([id('lateGroup'), id('late'), id('c3')]),
      );
      expect(
        scene.endpointPosition(id('c3'), start: false),
        const Vec2(650, 50),
      );
    });

    test('geometryChanged fires once per transaction', () {
      final changed = <Set<NodeId>>[];
      scene.geometryChanged.listen(changed.add);
      run(doc, [
        UpdateOp(id('a'), {K.x: 10}),
        UpdateOp(id('b'), {K.x: 310}),
        UpdateOp(id('far'), {K.x: 0}),
      ]);
      expect(changed, hasLength(1));
      expect(changed.single, {id('a'), id('b'), id('far'), id('c')});
    });

    test('changing an endpoint of the connector re-routes it', () {
      scene.routeOf(id('c'));
      patch(doc, 'c', {K.to: const FreeEndpoint(Vec2(0, 500)).toJson()});
      expect(scene.endpointPosition(id('c'), start: false), const Vec2(0, 500));
      final changed = <Set<NodeId>>[];
      scene.geometryChanged.listen(changed.add);
      patch(doc, 'b', {K.x: 0});
      expect(changed.single, {id('b')});
    });
  });

  group('labels', () {
    test('middle at the halfway point; ends inset and left of travel', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(100, 0)),
          text: 'mid',
          textStart: 's',
          textEnd: 'e',
        ),
      ]);
      final labels = scene.labelsOf(id('c'));
      expect(labels.map((l) => l.slot), ConnectorLabelSlot.values);
      expect(labels[0].center, const Vec2(50, 0));
      expect(vecClose(labels[1].center, const Vec2(14, -11.8)), isTrue);
      expect(vecClose(labels[2].center, const Vec2(86, -11.8)), isTrue);
      expect(labels[0].textRect.width, closeTo(3 * 0.6 * 12, 1e-9));
      expect(
        labels[0].plate,
        labels[0].textRect.inflate(ConnectorLabel.platePadding),
      );
    });

    test('short routes put the end labels at the middle', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(0, 10)),
          textStart: 's',
        ),
      ]);
      expect(
        vecClose(scene.labelsOf(id('c')).single.center, const Vec2(10, 5)),
        isTrue,
      );
    });

    test('an end label beside a line going down lies clear of it', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(0, 200)),
          textEnd: '0..many',
        ),
      ]);
      final plate = scene.labelsOf(id('c')).single.plate;
      expect(plate.left, greaterThan(0));
      expect(plate.bottom, lessThan(200));
    });

    test('a long end label goes far enough in not to lie on the shape', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(300, 0)),
          textEnd: 'one or many',
        ),
      ]);
      expect(scene.labelsOf(id('c')).single.plate.right, lessThan(300));
    });

    test('no text, no labels', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(0, 10)),
        ),
      ]);
      expect(scene.labelsOf(id('c')), isEmpty);
    });
  });
}
