import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import '../scene/support/scene_fixtures.dart';

void main() {
  late Document doc;
  late SceneGeometry scene;

  setUp(() {
    doc = blankDoc();
    scene = sceneOf(doc);
  });
  tearDown(() => scene.dispose());

  Endpoint at(double x, double y) => FreeEndpoint(Vec2(x, y));
  Rect2 boundsOf(List<Vec2> quad) => Rect2.fromPoints(quad);
  List<List<Vec2>> quads(String query, {int text = 0, int occurrence = 0}) =>
      matchQuads(
        scene,
        textsOnPage(doc, page1)[text],
        searchQuery(query),
      )[occurrence];

  group('textsOnPage', () {
    test('reads top to bottom, left to right, connectors after', () {
      run(doc, [
        shapeOp('low', y: 300, text: 'third'),
        shapeOp('right', x: 200, text: 'second'),
        shapeOp('left', text: 'first'),
        shapeOp('none', y: 500),
        connectorOp(
          'c',
          from: at(0, 0),
          to: at(400, 0),
          text: 'middle',
          textStart: '1',
          textEnd: 'n',
        ),
      ]);
      final texts = textsOnPage(doc, page1);
      expect(texts.map((t) => t.text), [
        'first',
        'second',
        'third',
        '1',
        'middle',
        'n',
      ]);
      expect(texts.last.slot, ConnectorLabelSlot.end);
    });

    test('leaves out what is hidden', () {
      run(doc, [
        shapeOp('a', text: 'seen'),
        shapeOp('b', text: 'hidden', hidden: true),
      ]);
      expect(textsOnPage(doc, page1).map((t) => t.text), ['seen']);
    });
  });

  group('matchQuads', () {
    test('covers the letters of the match and nothing else', () {
      run(doc, [shapeOp('a', x: 100, y: 50, w: 300, h: 100, text: 'one two')]);
      final layout = scene.textLayout(
        doc.nodeAs<ShapeNode>(const NodeId('a'))!,
      )!;
      final line = layout.result.lines.single;
      final q = quads('two').single;
      final advance = line.width / 'one two'.length;
      final left = 100 + layout.origin.x + line.x + 4 * advance;
      expect(boundsOf(q).left, closeTo(left, 0.01));
      expect(boundsOf(q).width, closeTo(3 * advance, 0.01));
      expect(boundsOf(q).height, closeTo(line.height, 0.01));
      expect(boundsOf(q).top, closeTo(50 + layout.origin.y + line.top, 0.01));
    });

    test('gives every match, in order', () {
      run(doc, [shapeOp('a', w: 400, text: 'ion ion ion')]);
      expect(
        matchQuads(scene, textsOnPage(doc, page1).single, 'ion'),
        hasLength(3),
      );
      final first = boundsOf(quads('ion').single);
      final third = boundsOf(quads('ion', occurrence: 2).single);
      expect(third.left - first.left, closeTo(first.width / 3 * 8, 0.01));
    });

    test('a phrase cut by the end of a line has a piece in each', () {
      run(doc, [shapeOp('a', w: 90, h: 200, text: 'heat engine')]);
      final layout = scene.textLayout(
        doc.nodeAs<ShapeNode>(const NodeId('a'))!,
      )!;
      expect(layout.result.lines, hasLength(2));
      final q = quads('heat engine');
      expect(q, hasLength(2));
      expect(
        boundsOf(q[1]).top,
        greaterThanOrEqualTo(boundsOf(q[0]).bottom - 0.01),
      );
    });

    test('turns with its shape', () {
      run(doc, [shapeOp('a', w: 300, h: 100, rotation: 90, text: 'one two')]);
      final b = boundsOf(quads('one').single);
      expect(b.height, greaterThan(b.width));
      expect(b.center.y, lessThan(50));
    });

    test('a mirrored shape keeps its words, and so does the mark', () {
      run(doc, [
        shapeOp('a', w: 300, h: 100, text: 'one two'),
        shapeOp('b', y: 200, w: 300, h: 100, flipH: true, text: 'one two'),
      ]);
      expect(
        boundsOf(quads('one', text: 1).single).left,
        closeTo(boundsOf(quads('one').single).left, 0.01),
      );
    });

    test('finds the label of a connector', () {
      run(doc, [
        connectorOp('c', from: at(0, 0), to: at(400, 0), text: 'yes or no'),
      ]);
      final label = scene.labelsOf(const NodeId('c')).single;
      final b = boundsOf(quads('or').single);
      expect(label.textRect.inflate(1).containsRect(b), isTrue);
      expect(b.center.x, greaterThan(150));
      expect(b.center.x, lessThan(250));
    });

    test('text that is not in the lines marks the whole text', () {
      run(doc, [shapeOp('a', w: 300, text: 'one two')]);
      final whole = boundsOf(quads('nowhere').single);
      expect(
        whole.width,
        closeTo(boundsOf(quads('one two').single).width, 0.01),
      );
    });
  });
}
