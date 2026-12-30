import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/scene_fixtures.dart';

NodeId id(String s) => NodeId(s);

BoundEndpoint on(String node, [Anchor anchor = const AutoAnchor()]) =>
    BoundEndpoint(NodeId(node), anchor: anchor);

bool through(SceneGeometry scene, String connector, String node) {
  final box = scene.frameOf(id(node)).inflate(-0.5);
  final route = scene.routeOf(id(connector));
  for (var i = 0; i <= 400; i++) {
    if (box.contains(route.at(i / 400).point)) return true;
  }
  return false;
}

void main() {
  late Document doc;
  late SceneGeometry scene;
  setUp(() {
    doc = blankDoc();
    scene = sceneOf(doc, router: const StandardConnectorRouter());
  });

  List<Vec2> points(String c) => scene.routeOf(id(c)).points;

  void pair({double shift = 0, String text = '', Marker end = Marker.none}) =>
      run(doc, [
        shapeOp('a'),
        shapeOp('b', x: 400, y: shift),
        connectorOp(
          'c',
          from: on('a'),
          to: on('b'),
          route: RouteKind.elbow,
          text: text,
          endMarker: end,
        ),
      ]);

  group('level ends', () {
    test('a few units out of step: one straight line, halfway', () {
      pair(shift: 22);
      expect(points('c'), const [Vec2(100, 61), Vec2(400, 61)]);
    });

    test('far out of step the bend stays, from the middles', () {
      pair(shift: 60);
      expect(points('c'), hasLength(4));
      expect(points('c').first, const Vec2(100, 50));
      expect(points('c').last, const Vec2(400, 110));
    });

    test('a fixed end stays and the automatic one goes to its height', () {
      run(doc, [
        shapeOp('a'),
        shapeOp('b', x: 400, y: 20),
        connectorOp(
          'c',
          from: on('a'),
          to: on('b', const FixedAnchor(0, 0.5)),
          route: RouteKind.elbow,
        ),
        connectorOp(
          'f',
          from: on('a', const FixedAnchor(1, 0.5)),
          to: on('b', const FixedAnchor(0, 0.5)),
          route: RouteKind.elbow,
        ),
      ]);
      expect(points('c'), const [Vec2(100, 70), Vec2(400, 70)]);
      expect(points('f'), hasLength(4));
    });

    test('fixed ends a rounding apart are level', () {
      run(doc, [
        shapeOp('a'),
        shapeOp('b', x: 400, y: 12.5, h: 75.0001),
        connectorOp(
          'c',
          from: on('a', const FixedAnchor(1, 0.5)),
          to: on('b', const FixedAnchor(0, 0.5)),
          route: RouteKind.elbow,
        ),
      ]);
      expect(points('c'), hasLength(2));
      expect(points('c').first.y, points('c').last.y);
    });

    test('on a shape that is no box the line still ends on it', () {
      run(doc, [
        shapeOp('a', shape: 't.diamond'),
        shapeOp('b', x: 400, y: 20),
        connectorOp('c', from: on('a'), to: on('b'), route: RouteKind.elbow),
      ]);
      final p = points('c');
      expect(p, hasLength(2));
      expect(p.first.y, 60);
      expect(p.first.x, closeTo(90, 1e-6));
    });

    test('also downwards, and the same from either end', () {
      run(doc, [
        shapeOp('a'),
        shapeOp('b', x: 16, y: 300),
        connectorOp('c', from: on('a'), to: on('b'), route: RouteKind.elbow),
        connectorOp('d', from: on('b'), to: on('a'), route: RouteKind.elbow),
      ]);
      expect(points('c'), const [Vec2(58, 100), Vec2(58, 300)]);
      expect(points('d'), points('c').reversed);
    });
  });

  group('around the shapes in the way', () {
    test('a shape between two nodes is routed around, and back when it '
        'leaves', () {
      pair();
      expect(points('c'), hasLength(2));
      final reported = <NodeId>{};
      scene.geometryChanged.listen(reported.addAll);

      run(doc, [shapeOp('m', x: 200, y: 20, w: 80, h: 60)]);
      expect(through(scene, 'c', 'm'), isFalse);
      expect(points('c'), hasLength(greaterThan(2)));
      expect(points('c').first, const Vec2(100, 50));
      expect(points('c').last, const Vec2(400, 50));
      expect(reported, contains(id('c')));

      reported.clear();
      run(doc, [
        UpdateOp(id('m'), const {K.y: 400}),
      ]);
      expect(points('c'), const [Vec2(100, 50), Vec2(400, 50)]);
      expect(reported, contains(id('c')));

      run(doc, [
        UpdateOp(id('m'), const {K.y: 20}),
      ]);
      expect(points('c'), hasLength(greaterThan(2)));
      run(doc, [
        UpdateOp(id('m'), const {K.hidden: true}),
      ]);
      expect(points('c'), hasLength(2));
      run(doc, [
        UpdateOp(id('m'), const {K.hidden: false}),
      ]);
      expect(points('c'), hasLength(greaterThan(2)));
      run(doc, [DeleteOp(id('m'))]);
      expect(points('c'), hasLength(2));
    });

    test('the same line from either end, all of it right-angled', () {
      run(doc, [
        shapeOp('a'),
        shapeOp('b', x: 500, y: 240),
        shapeOp('m', x: 180, y: 10, w: 90, h: 200),
        shapeOp('n', x: 330, y: 120, w: 90, h: 200),
        connectorOp('c', from: on('a'), to: on('b'), route: RouteKind.elbow),
        connectorOp('d', from: on('b'), to: on('a'), route: RouteKind.elbow),
      ]);
      expect(points('d'), points('c').reversed.toList());
      for (final n in ['m', 'n']) {
        expect(through(scene, 'c', n), isFalse, reason: n);
      }
      final p = points('c');
      for (var i = 1; i < p.length; i++) {
        final d = p[i] - p[i - 1];
        expect(d.x == 0 || d.y == 0, isTrue);
      }
    });

    test('many shapes in a row: around all of them', () {
      run(doc, [
        shapeOp('a'),
        shapeOp('b', x: 1400),
        for (var i = 0; i < 9; i++)
          shapeOp('m$i', x: 160.0 + 130 * i, y: 10, w: 90, h: 80),
        connectorOp('c', from: on('a'), to: on('b'), route: RouteKind.elbow),
      ]);
      for (var i = 0; i < 9; i++) {
        expect(through(scene, 'c', 'm$i'), isFalse, reason: 'm$i');
      }
      expect(points('c'), hasLength(6));
    });

    test('an end walled in keeps the plain route', () {
      run(doc, [
        shapeOp('a'),
        shapeOp('b', x: 400),
        shapeOp('n', x: -60, y: -90, w: 220, h: 80),
        shapeOp('s', x: -60, y: 110, w: 220, h: 80),
        shapeOp('e', x: 101, y: -90, w: 60, h: 280),
        connectorOp('c', from: on('a'), to: on('b'), route: RouteKind.elbow),
      ]);
      expect(points('c'), const [Vec2(100, 50), Vec2(400, 50)]);
    });

    test('waypoints, straight lines and curves are left alone', () {
      run(doc, [
        shapeOp('a'),
        shapeOp('b', x: 400),
        shapeOp('m', x: 200, y: 20, w: 80, h: 60),
        connectorOp(
          'w',
          from: on('a'),
          to: on('b'),
          route: RouteKind.elbow,
          points: const [Vec2(150, 50)],
        ),
        connectorOp('s', from: on('a'), to: on('b')),
      ]);
      expect(through(scene, 'w', 'm'), isTrue);
      expect(through(scene, 's', 'm'), isTrue);
    });

    test('not in its way: containers, areas with shapes on them, what holds '
        'an end, free marks', () {
      pair();
      for (final op in [
        shapeOp('zone', shape: 't.container', x: 180, y: 0, w: 120, h: 100),
        shapeOp('page', x: -50, y: -50, w: 600, h: 300),
        shapeOp('around', x: -20, y: -20, w: 240, h: 200),
        shapeOp('badge', x: 235, y: 35, w: 30, h: 30),
      ]) {
        run(doc, [op]);
        expect(points('c'), hasLength(2), reason: op.id.value);
        run(doc, [DeleteOp(op.id)]);
      }
      run(doc, [
        shapeOp('lane', x: 180, y: -100, w: 140, h: 300),
        shapeOp('inside', x: 210, y: 100, w: 80, h: 60),
      ]);
      expect(points('c'), hasLength(2), reason: 'an area with shapes on it');
    });

    test('the connector being drawn takes the same way', () {
      pair();
      run(doc, [shapeOp('m', x: 200, y: 20, w: 80, h: 60)]);
      final preview = scene.router.route(
        RouteRequest(
          from: RouteEnd(
            point: const Vec2(50, 50),
            outline: scene.outlineOf(id('a')),
            bounds: scene.frameOf(id('a')),
            isAuto: true,
          ),
          to: RouteEnd(
            point: const Vec2(450, 50),
            outline: scene.outlineOf(id('b')),
            bounds: scene.frameOf(id('b')),
            isAuto: true,
          ),
          kind: RouteKind.elbow,
          obstacles: scene.obstaclesBetween(page1, on('a'), on('b')),
        ),
      );
      expect(preview.points, points('c'));
    });

    test('a shape moved with a hundred others reaches the lines it '
        'leaves', () {
      pair();
      run(doc, [
        shapeOp('m', x: 200, y: 20, w: 80, h: 60),
        for (var i = 0; i < 100; i++) shapeOp('o$i', x: 2000.0 + i, y: 900),
      ]);
      expect(points('c'), hasLength(greaterThan(2)));
      run(doc, [
        UpdateOp(id('m'), const {K.y: 700}),
        for (var i = 0; i < 100; i++) UpdateOp(id('o$i'), const {K.y: 1000}),
      ]);
      expect(points('c'), hasLength(2));
    });
  });

  test('dragging a shape through a big diagram stays smooth', () {
    const n = 20;
    run(doc, [
      for (var i = 0; i < n * n; i++)
        shapeOp('s$i', x: 160.0 * (i % n), y: 140.0 * (i ~/ n), w: 100, h: 70),
      for (var i = 0; i < n * n; i++) ...[
        if (i % n < n - 2)
          connectorOp(
            'r$i',
            from: on('s$i'),
            to: on('s${i + 2}'),
            route: RouteKind.elbow,
            text: 'label',
          ),
        if (i < n * (n - 1))
          connectorOp(
            'd$i',
            from: on('s$i'),
            to: on('s${i + n}'),
            route: RouteKind.elbow,
          ),
      ],
      shapeOp('m', y: 30, w: 100, h: 70),
    ]);
    const all = Rect2.fromLTRB(-100, -100, 3400, 3000);
    final watch = Stopwatch()..start();
    scene.nodesInRect(page1, all);
    final first = watch.elapsedMicroseconds / 1000;
    final frames = <double>[];
    for (var i = 1; i <= 120; i++) {
      watch.reset();
      run(doc, [
        UpdateOp(id('m'), {K.x: 25.0 * i, K.y: 30 + 20.0 * i}),
      ]);
      scene.nodesInRect(page1, all);
      frames.add(watch.elapsedMicroseconds / 1000);
    }
    frames.sort();
    final p95 = frames[(frames.length * 0.95).floor()];
    // ignore: avoid_print
    print(
      '${n * n} shapes: first ${first.toStringAsFixed(1)} ms, '
      'a frame of the drag ${p95.toStringAsFixed(2)} ms',
    );
    expect(p95, lessThan(16));
  });

  group('the label', () {
    Rect2 plate(String c) => scene
        .labelsOf(id(c))
        .firstWhere((l) => l.slot == ConnectorLabelSlot.main)
        .plate;

    test('in the middle when nothing is there', () {
      pair(text: 'label');
      expect(plate('c').center, const Vec2(250, 50));
    });

    test('off the bends of its line', () {
      pair(shift: 60, text: 'one\ntwo\nsix\nten');
      final corners = points('c').sublist(1, 3);
      expect(corners, hasLength(2));
      for (final p in corners) {
        expect(plate('c').contains(p), isFalse);
      }
      final route = scene.routeOf(id('c'));
      expect(
        [
          for (var i = 0; i <= 200; i++) route.at(i / 200).point,
        ].any((p) => p.distanceTo(plate('c').center) < 3),
        isTrue,
      );
    });

    test('off the border of a frame the line crosses, and back when the '
        'frame goes', () {
      pair(text: 'label');
      run(doc, [
        shapeOp('zone', shape: 't.container', x: 252, y: -80, w: 400, h: 300),
      ]);
      const border = 252.0;
      final p = plate('c');
      expect(p.left > border || p.right < border, isTrue);
      expect(p.center.y, 50);
      run(doc, [DeleteOp(id('zone'))]);
      expect(plate('c').center, const Vec2(250, 50));
    });

    test('off a shape the straight line passes over', () {
      run(doc, [
        shapeOp('a'),
        shapeOp('b', x: 700),
        shapeOp('m', x: 380, y: 20, w: 60, h: 60),
        connectorOp('c', from: on('a'), to: on('b'), text: 'label'),
      ]);
      expect(plate('c').overlaps(scene.frameOf(id('m'))), isFalse);
    });

    test('off the labels of its ends', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(0, 90)),
          text: 'label',
          textStart: '1',
        ),
      ]);
      final l = scene.labelsOf(id('c'));
      expect(l[0].plate.overlaps(l[1].plate), isFalse);
    });

    test('a line too short for it keeps it in the middle', () {
      run(doc, [
        shapeOp('a'),
        shapeOp('b', x: 120),
        connectorOp('c', from: on('a'), to: on('b'), text: 'much too long'),
      ]);
      expect(plate('c').center.x, closeTo(110, 1e-6));
    });

    test('inside the frame its line goes into, clear of the border', () {
      pair(text: 'label');
      run(doc, [
        shapeOp('zone', shape: 't.container', x: 240, y: -80, w: 400, h: 300),
      ]);
      final zone = scene.frameOf(id('zone'));
      expect(zone.containsRect(plate('c')), isTrue);
    });
  });

  group('a second line', () {
    ConnectorLabel label(String c) => scene.labelsOf(id(c)).single;

    bool strikes(String connector, Rect2 plate) {
      final route = scene.routeOf(id(connector));
      return [
        for (var i = 0; i <= 400; i++) route.at(i / 400).point,
      ].any(plate.contains);
    }

    CreateOp across(double x) => connectorOp(
      'd',
      from: FreeEndpoint(Vec2(x, -200)),
      to: FreeEndpoint(Vec2(x, 300)),
    );

    test('the label makes way for it, and goes back when it leaves', () {
      pair(text: 'label');
      expect(label('c').center, const Vec2(250, 50));
      final reported = <NodeId>{};
      scene.geometryChanged.listen(reported.addAll);

      run(doc, [across(252)]);
      expect(strikes('d', label('c').plate), isFalse);
      expect(label('c').center.y, 50);
      expect(reported, contains(id('c')));
      expect(scene.struckLabels(doc.pages.first.id), isEmpty);

      final aside = label('c').center;
      run(doc, [
        UpdateOp(id('d'), {
          K.from: FreeEndpoint(Vec2(aside.x, -200)).toJson(),
          K.to: FreeEndpoint(Vec2(aside.x, 300)).toJson(),
        }),
      ]);
      expect(strikes('d', label('c').plate), isFalse);

      run(doc, [DeleteOp(id('d'))]);
      expect(label('c').center, const Vec2(250, 50));
    });

    test('a line that is not drawn is not in the way', () {
      pair(text: 'label');
      run(doc, [
        connectorOp(
          'd',
          from: const FreeEndpoint(Vec2(250, -200)),
          to: const FreeEndpoint(Vec2(250, 300)),
          stroke: StrokeSpec.none,
        ),
      ]);
      expect(label('c').center, const Vec2(250, 50));
    });

    test('a cardinality goes to the other side of its line', () {
      run(doc, [
        connectorOp(
          'c',
          from: const FreeEndpoint(Vec2(0, 0)),
          to: const FreeEndpoint(Vec2(300, 0)),
          textEnd: '1',
        ),
      ]);
      expect(label('c').center.y, isNegative);
      run(doc, [
        connectorOp(
          'd',
          from: const FreeEndpoint(Vec2(286, 0)),
          to: const FreeEndpoint(Vec2(286, -300)),
        ),
      ]);
      expect(label('c').center.y, isPositive);
    });

    test('with nowhere to go it is painted again over the line', () {
      final page = doc.pages.first.id;
      const from = FreeEndpoint(Vec2(0, 0)), to = FreeEndpoint(Vec2(300, 0));
      run(doc, [
        connectorOp('c', from: from, to: to, text: 'label', order: 'x'),
        connectorOp('d', from: from, to: to, order: 'z'),
      ]);
      final struck = scene.struckLabels(page).single;
      expect(struck.connector, id('c'));
      expect(struck.by, {id('d')});
      expect(struck.label.plate, label('c').plate);
      expect(struck.showsWith({id('c')}.contains), isFalse);
      expect(scene.struckLabels(page), same(scene.struckLabels(page)));

      run(doc, [shapeOp('lid', order: 'zz', y: -40, w: 300, h: 80)]);
      expect(scene.struckLabels(page), isEmpty);
      run(doc, [
        DeleteOp(id('lid')),
        UpdateOp(id('d'), {K.order: 'a'}),
      ]);
      expect(scene.struckLabels(page), isEmpty, reason: 'painted before');
    });
  });

  group('the name under an icon', () {
    void icon({RouteKind route = RouteKind.straight, String text = 'Cache'}) =>
        run(doc, [
          shapeOp('a', shape: 't.art', text: text, vAlign: VAlign.top),
          shapeOp('b', y: 400),
          connectorOp('c', from: on('a'), to: on('b'), route: route),
          connectorOp(
            'f',
            from: on('a', const FixedAnchor(0.5, 1)),
            to: on('b'),
            route: route,
          ),
        ]);

    for (final route in RouteKind.values) {
      test('${route.name}: the line starts on its far side', () {
        icon(route: route);
        final name = scene.nameBeside(id('a'))!;
        expect(name.top, greaterThan(90));
        for (final c in ['c', 'f']) {
          expect(points(c).first.y, closeTo(name.bottom, 1e-6), reason: c);
          expect(points(c).last.y, 400, reason: c);
        }
      });
    }

    test('it follows the text, and none leaves the line on the icon', () {
      icon();
      final before = points('c').first.y;
      run(doc, [
        UpdateOp(id('a'), {
          K.text: RichText.plain('Cache\nof orders').toJson(),
        }),
      ]);
      expect(points('c').first.y, greaterThan(before));
      run(doc, [
        UpdateOp(id('a'), {K.text: null}),
      ]);
      expect(points('c').first.y, 100);
    });

    test('a line that leaves by the side goes on touching the icon', () {
      run(doc, [
        shapeOp('a', shape: 't.art', text: 'Cache', vAlign: VAlign.top),
        shapeOp('b', x: 400),
        connectorOp('c', from: on('a'), to: on('b')),
      ]);
      expect(points('c').first.x, 100);
    });
  });
}
