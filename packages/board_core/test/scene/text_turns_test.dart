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

  ShapeNode node(String id) => doc.nodeAs<ShapeNode>(NodeId(id))!;
  ShapeTextLayout layoutOf(String id) => scene.textLayout(node(id))!;

  group('turned text', () {
    test('unturned text: the text frame is the local frame', () {
      run(doc, [shapeOp('a', w: 100, h: 50, text: 'hi')]);
      final l = layoutOf('a');
      expect(l.turns, 0);
      expect(l.frame, Affine2.identity);
      expect(l.box, l.localBox);
      expect(l.localContentRect, l.contentRect);
    });

    test('odd turns lay the text out along the long side of the band', () {
      run(doc, [shapeOp('p', shape: 't.band', w: 300, h: 200, text: 'Pool')]);
      final l = layoutOf('p');
      expect(l.turns, 3);
      expect(l.localBox, const Rect2.fromLTRB(8, 8, 22, 192));
      expect(l.box.width, 184);
      expect(l.box.height, 14);
      expect(vecClose(l.box.center, l.localBox.center), isTrue);
      expect(l.request.maxWidth, 184);
      expect(l.result.lines, hasLength(1));
    });

    test('frame maps the text frame onto the local box, corner by corner', () {
      run(doc, [
        shapeOp('up', shape: 't.band', w: 300, h: 200, text: 'x'),
        shapeOp('down', shape: 't.bandDown', w: 300, h: 200, text: 'x'),
        shapeOp('flip', shape: 't.bandFlipped', w: 300, h: 200, text: 'x'),
      ]);
      final up = layoutOf('up');
      expect(
        vecClose(up.frame.apply(up.box.topLeft), up.localBox.bottomLeft),
        isTrue,
      );
      expect(
        vecClose(up.frame.apply(up.box.topRight), up.localBox.topLeft),
        isTrue,
      );
      final down = layoutOf('down');
      expect(
        vecClose(down.frame.apply(down.box.topLeft), down.localBox.topRight),
        isTrue,
      );
      expect(
        vecClose(
          down.frame.apply(down.box.topRight),
          down.localBox.bottomRight,
        ),
        isTrue,
      );
      final flip = layoutOf('flip');
      expect(flip.box, flip.localBox);
      expect(
        vecClose(flip.frame.apply(flip.box.topLeft), flip.localBox.bottomRight),
        isTrue,
      );
      for (final l in [up, down, flip]) {
        expect(rectClose(l.frame.applyToRect(l.box), l.localBox), isTrue);
      }
    });

    test('the covered area is reported in local coordinates', () {
      run(doc, [shapeOp('p', shape: 't.band', w: 300, h: 200, text: 'Pool')]);
      final l = layoutOf('p');
      final local = l.localContentRect;
      expect(local.width, closeTo(l.contentRect.height, 1e-9));
      expect(local.height, closeTo(l.contentRect.width, 1e-9));
      expect(vecClose(local.center, l.localBox.center), isTrue);
      final bounds = scene.boundsOf(const NodeId('p'));
      expect(bounds.contains(local.topLeft), isTrue);
      expect(bounds.contains(local.bottomRight), isTrue);
    });

    test('shrink fits the turned box, not the local one', () {
      run(doc, [
        shapeOp(
          'p',
          shape: 't.band',
          w: 300,
          h: 60,
          text: 'Pool',
          fit: TextFit.shrink,
        ),
      ]);
      final l = layoutOf('p');
      expect(l.request.style.fontSize, lessThan(14));
      expect(l.result.height, lessThanOrEqualTo(l.box.height + 1e-6));
    });

    test('grow keeps the size of a shape whose text runs sideways', () {
      run(doc, [
        shapeOp(
          'p',
          shape: 't.band',
          w: 300,
          h: 200,
          text: 'A long title that would wrap',
          fit: TextFit.grow,
        ),
      ]);
      expect(scene.sizeForText(node('p')), (w: 300.0, h: 200.0));
      expect(scene.sizeForText(node('p'), width: 120), (w: 120.0, h: 200.0));
    });

    test('hit testing a container finds its turned title', () {
      run(doc, [shapeOp('p', shape: 't.band', w: 300, h: 200, text: 'Pool')]);
      final local = layoutOf('p').localContentRect;
      final hit = scene.hitTest(page1, local.center);
      expect(hit?.id, const NodeId('p'));
      expect(hit?.part, HitPart.text);
      expect(scene.hitTest(page1, const Vec2(60, 100)), isNull);
    });
  });

  group('flipped nodes', () {
    Affine2 toPageOf(String id) => layoutOf(id).frame.then(node(id).toPage);

    test('a flip never mirrors the words, whatever the turn and rotation', () {
      var i = 0;
      for (final shape in ['t.rect', 't.band']) {
        for (final rotation in [0.0, 30.0]) {
          for (final (flipH, flipV) in [
            (true, false),
            (false, true),
            (true, true),
          ]) {
            final plain = 'plain${i++}';
            final flipped = 'flipped$i';
            run(doc, [
              shapeOp(
                plain,
                shape: shape,
                w: 300,
                h: 200,
                rotation: rotation,
                text: 'Pool',
              ),
              shapeOp(
                flipped,
                shape: shape,
                w: 300,
                h: 200,
                rotation: rotation,
                flipH: flipH,
                flipV: flipV,
                text: 'Pool',
              ),
            ]);
            final reason = '$shape rot $rotation flipH $flipH flipV $flipV';
            final a = toPageOf(plain);
            final b = toPageOf(flipped);
            expect(b.determinant, closeTo(1, 1e-9), reason: reason);
            expect(b.a, closeTo(a.a, 1e-9), reason: reason);
            expect(b.b, closeTo(a.b, 1e-9), reason: reason);
            expect(b.c, closeTo(a.c, 1e-9), reason: reason);
            expect(b.d, closeTo(a.d, 1e-9), reason: reason);
            final l = layoutOf(flipped);
            expect(
              vecClose(
                b.apply(l.box.center),
                node(flipped).toPage.apply(l.localBox.center),
              ),
              isTrue,
              reason: reason,
            );
            expect(l.mirrorX, flipH);
            expect(l.mirrorY, flipV);
          }
        }
      }
    });

    test('in a symmetric shape the text does not move when the node flips', () {
      const left = {K.tAlign: 'left'};
      run(doc, [
        shapeOp(
          'a',
          w: 200,
          h: 120,
          text: 'hi',
          vAlign: VAlign.top,
          extra: left,
        ),
        shapeOp(
          'h',
          w: 200,
          h: 120,
          flipH: true,
          text: 'hi',
          vAlign: VAlign.top,
          extra: left,
        ),
        shapeOp(
          'v',
          w: 200,
          h: 120,
          flipV: true,
          text: 'hi',
          vAlign: VAlign.top,
          extra: left,
        ),
        shapeOp(
          'hv',
          w: 200,
          h: 120,
          flipH: true,
          flipV: true,
          text: 'hi',
          vAlign: VAlign.top,
          extra: left,
        ),
      ]);
      Rect2 onPage(String id) =>
          node(id).toPage.applyToRect(layoutOf(id).localContentRect);
      final plain = onPage('a');
      expect(plain.left, lessThan(50));
      expect(plain.top, lessThan(30));
      for (final id in ['h', 'v', 'hv']) {
        expect(rectClose(onPage(id), plain), isTrue, reason: id);
      }
    });

    test(
      'flipping re-derives the layout; the frame of an unflipped one is plain',
      () {
        run(doc, [shapeOp('a', w: 100, h: 50, text: 'hi')]);
        final before = layoutOf('a');
        expect(before.isPlainFrame, isTrue);
        patch(doc, 'a', {K.flipH: true});
        final after = layoutOf('a');
        expect(identical(after, before), isFalse);
        expect(after.mirrorX, isTrue);
        expect(after.isPlainFrame, isFalse);
        final at = node('a').toPage.apply(after.localContentRect.center);
        expect(scene.hitTest(page1, at)?.id, const NodeId('a'));
      },
    );
  });

  group('connector corner radius', () {
    Document twoBoxes() {
      run(doc, [
        shapeOp('a', x: 0, y: 0, w: 100, h: 60),
        shapeOp('b', x: 300, y: 200, w: 100, h: 60),
      ]);
      return doc;
    }

    test('the stored radius reaches the router and re-routes on change', () {
      scene.dispose();
      scene = sceneOf(
        doc,
        shapes: shapes,
        router: const StandardConnectorRouter(),
      );
      twoBoxes();
      run(doc, [
        connectorOp(
          'c',
          from: const BoundEndpoint(NodeId('a')),
          to: const BoundEndpoint(NodeId('b')),
          route: RouteKind.elbow,
        ),
      ]);
      final sharp = scene.routeOf(const NodeId('c')).path.toSvg();
      expect(
        sharp.contains('C') || sharp.contains('Q') || sharp.contains('A'),
        isFalse,
      );

      final changed = <Set<NodeId>>[];
      final stop = scene.geometryChanged.listen(changed.add);
      patch(doc, 'c', {K.corner: 12});
      stop();
      expect(changed.single, contains(const NodeId('c')));
      final round = scene.routeOf(const NodeId('c')).path.toSvg();
      expect(round, isNot(sharp));
      expect(
        round.contains('C') || round.contains('Q') || round.contains('A'),
        isTrue,
      );
    });
  });
}
