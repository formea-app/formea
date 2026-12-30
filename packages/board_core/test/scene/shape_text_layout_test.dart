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
  ShapeTextLayout? layoutOf(String id) => scene.textLayout(node(id));

  group('placement', () {
    test('no text, or a definition without text: no layout', () {
      run(doc, [shapeOp('empty'), shapeOp('dot', shape: 't.dot', text: 'x')]);
      expect(layoutOf('empty'), isNull);
      expect(layoutOf('dot'), isNull);
    });

    test('box is the text box minus the padding; request mirrors the node', () {
      run(doc, [
        shapeOp(
          'a',
          w: 100,
          h: 50,
          text: 'hi',
          extra: {K.tAlign: HAlign.right.id},
        ),
      ]);
      final l = layoutOf('a')!;
      expect(l.box, const Rect2.fromLTRB(8, 8, 92, 42));
      expect(l.request.maxWidth, 84);
      expect(l.request.align, HAlign.right);
      expect(l.request.style, node('a').textStyle);
      expect(l.origin.x, 8);
      expect(l.contentRect.left, closeTo(8 + 84 - 16.8, 1e-9));
    });

    test('vertical alignment: top, middle, bottom', () {
      run(doc, [
        shapeOp('t', w: 100, h: 50, text: 'hi', vAlign: VAlign.top),
        shapeOp('m', w: 100, h: 50, text: 'hi'),
        shapeOp('b', w: 100, h: 50, text: 'hi', vAlign: VAlign.bottom),
      ]);
      expect(layoutOf('t')!.origin.y, 8);
      expect(layoutOf('m')!.origin.y, closeTo(8 + (34 - 18.2) / 2, 1e-9));
      expect(layoutOf('b')!.origin.y, closeTo(42 - 18.2, 1e-9));
    });

    test('a box smaller than its padding collapses to its centre', () {
      run(doc, [shapeOp('a', w: 10, h: 12, text: 'x')]);
      final l = layoutOf('a')!;
      expect(l.box, const Rect2.fromLTWH(5, 6, 0, 0));
      expect(l.request.maxWidth, 1);
      expect(
        paddedTextBox(const Rect2.fromLTWH(0, 0, 30, 10), 8),
        const Rect2.fromLTWH(8, 5, 14, 0),
      );
    });

    test('sections come from the definition', () {
      run(doc, [
        shapeOp(
          'c',
          shape: 't.class',
          w: 200,
          h: 200,
          text: 'Name\n---\nfield',
        ),
      ]);
      final l = layoutOf('c')!;
      expect(l.request.sectionStyles, shapes.klass.sectionStyles);
      expect(l.result.ruleOffsets, hasLength(1));
      expect(l.result.lines.first.runs.single.style.bold, isTrue);
    });

    test('text stays in the local box of a rotated shape', () {
      run(doc, [
        shapeOp('a', w: 100, h: 50, text: 'hi'),
        shapeOp('r', x: 300, w: 100, h: 50, text: 'hi', rotation: 45),
      ]);
      expect(layoutOf('r')!.origin, layoutOf('a')!.origin);
    });
  });

  group('a word stays whole', () {
    List<String> lines(ShapeTextLayout l) => [
      for (final line in l.result.lines) line.runs.map((r) => r.text).join(),
    ];
    ShapeTextLayout of(
      String text, {
      double w = 100,
      double h = 60,
      TextFit fit = TextFit.none,
      HAlign align = HAlign.center,
      Map<String, Object?> extra = const {},
    }) {
      final id = 'w${doc.allNodes.length}';
      run(doc, [
        shapeOp(
          id,
          w: w,
          h: h,
          text: text,
          fit: fit,
          extra: {K.tAlign: align.id, ...extra},
        ),
      ]);
      return layoutOf(id)!;
    }

    test('it takes the room from side to side of the shape', () {
      final l = of('associative entity');
      expect(lines(l), ['associative', 'entity']);
      expect(l.request.style.fontSize, 14);
      expect(l.box.width, closeTo(92.65, 1e-9));
      expect(l.box.center.x, closeTo(50, 1e-9));
      expect(l.box.height, 44);
    });

    test('and starts where the text starts, when it is not centred', () {
      expect(
        of('associative', align: HAlign.left).box.left,
        closeTo(5.35, 1e-9),
      );
      expect(of('associativ', align: HAlign.left).box.left, 8);
      expect(
        of('associative', align: HAlign.right).box.right,
        closeTo(94.65, 1e-9),
      );
    });

    test('then the text is a little smaller', () {
      final l = of('relationships');
      expect(l.request.style.fontSize, 12);
      expect(lines(l), ['relationships']);
      expect(l.contentRect.left, greaterThanOrEqualTo(2));
      expect(l.contentRect.right, lessThanOrEqualTo(98));
    });

    test('and only then it is cut, at its own size and in its own box', () {
      final l = of('electroencephalography');
      expect(l.request.style.fontSize, 14);
      expect(l.request.maxWidth, 84);
      expect(l.result.lines.length, greaterThan(1));
    });

    test('a text that cuts no word is laid out as ever', () {
      for (final text in ['associate entity', 'a b c d e f g h i j k l m']) {
        final l = of(text);
        expect(l.request.maxWidth, 84);
        expect(l.request.style.fontSize, 14);
        expect(l.box, const Rect2.fromLTRB(8, 8, 92, 52));
      }
    });

    test('a text that shrinks to fit still fits', () {
      final l = of('associative entity here', h: 40, fit: TextFit.shrink);
      expect(l.result.height, lessThanOrEqualTo(l.box.height));
      expect(l.result.cutsWord, isFalse);
      final before = of('associative entity', h: 30, fit: TextFit.shrink);
      expect(before.request.maxWidth, 84, reason: 'its own box');
      expect(before.request.style.fontSize, lessThan(14));
    });

    test('a box that grows is as tall as the lines shown', () {
      final l = of('associative', fit: TextFit.grow);
      final size = scene.sizeForText(doc.allNodes.whereType<ShapeNode>().last);
      expect(size.w, 100);
      expect(size.h, closeTo(l.result.height + 16, 1e-6));
    });

    test('letters with a size of their own that do not shrink are cut', () {
      const id = 'r';
      run(doc, [
        shapeOp(
          id,
          w: 100,
          h: 60,
          text: 'x',
          extra: {
            K.text: RichText(const [
              TextRun('relationships', size: 14),
            ]).toJson(),
          },
        ),
      ]);
      expect(layoutOf(id)!.request.maxWidth, 84);
    });
  });

  group('fit', () {
    test('shrink steps the font down by 1 until the text fits', () {
      run(doc, [
        shapeOp(
          'a',
          w: 60,
          h: 30,
          text: 'hello world',
          fit: TextFit.shrink,
          extra: {K.tPad: 0},
        ),
      ]);
      final l = layoutOf('a')!;
      expect(l.request.style.fontSize, 11);
      expect(l.result.height, closeTo(28.6, 1e-9));
    });

    test('shrink keeps the node size when it already fits', () {
      run(doc, [shapeOp('a', w: 200, h: 100, text: 'hi', fit: TextFit.shrink)]);
      expect(layoutOf('a')!.request.style.fontSize, 14);
    });

    test('shrink stops at the floor of 8', () {
      run(doc, [
        shapeOp(
          'a',
          w: 40,
          h: 20,
          text: 'a b c d e f g h i j k l',
          fit: TextFit.shrink,
        ),
      ]);
      expect(layoutOf('a')!.request.style.fontSize, shrinkFloorFontSize);
    });

    group('a text that may fill its box', () {
      ShapeTextLayout note(String text, {Object? max = 40, double w = 200}) {
        final id = 'n${doc.allNodes.length}';
        run(doc, [
          shapeOp(
            id,
            w: w,
            h: w,
            text: text,
            fit: TextFit.shrink,
            extra: {K.tFitMax: ?max},
          ),
        ]);
        return layoutOf(id)!;
      }

      test('a word takes the largest size', () {
        expect(note('Milk').request.style.fontSize, 40);
      });

      test('a sentence takes the largest size at which it fits', () {
        final l = note('Buy milk and bread before the shop closes tonight');
        final size = l.request.style.fontSize;
        expect(size, inExclusiveRange(14, 40));
        expect(l.result.height, lessThanOrEqualTo(l.box.height));
      });

      test('no word is cut in two to make it larger', () {
        expect(note('Extraordinary').request.style.fontSize, 23);
        expect(note('Extraordinary').result.lines, hasLength(1));
      });

      test('Chinese and Japanese break between any two characters', () {
        expect(note('明日の会議の資料を準備する').request.style.fontSize, greaterThan(23));
      });

      test('a long text still shrinks', () {
        final words = List.filled(90, 'word').join(' ');
        expect(note(words).request.style.fontSize, lessThan(14));
        expect(
          note(words).request.style.fontSize,
          note(words, max: null).request.style.fontSize,
        );
      });

      test('without the key, or with a useless one, the size is its own', () {
        for (final max in [null, 10, 'big', double.nan, 14]) {
          expect(
            note('Milk', max: max).request.style.fontSize,
            14,
            reason: '$max',
          );
        }
      });

      test('only a text that fits its box fills it', () {
        run(doc, [
          shapeOp(
            'g',
            w: 200,
            h: 200,
            text: 'Milk',
            fit: TextFit.grow,
            extra: {K.tFitMax: 40},
          ),
        ]);
        expect(layoutOf('g')!.request.style.fontSize, 14);
      });
    });

    test('grow never changes the font; the text may overflow', () {
      run(doc, [shapeOp('a', w: 100, h: 20, text: 'a\nb', fit: TextFit.grow)]);
      final l = layoutOf('a')!;
      expect(l.request.style.fontSize, 14);
      expect(l.result.height, greaterThan(l.box.height));
    });

    test('sizeForText: height of the text plus the padding', () {
      run(doc, [
        shapeOp('a', w: 100, h: 50, text: 'a\nb\nc', fit: TextFit.grow),
        shapeOp('wrap', w: 100, h: 50, text: 'hello world'),
      ]);
      final s = scene.sizeForText(node('a'));
      expect(s.w, 100);
      expect(s.h, closeTo(3 * 18.2 + 16, 1e-9));
      final w = scene.sizeForText(node('wrap'), width: 60);
      expect(w.w, 60);
      expect(w.h, closeTo(2 * 18.2 + 16, 1e-9));
      expect(
        scene.sizeForText(node('wrap'), width: 200).h,
        closeTo(18.2 + 16, 1e-9),
      );
    });

    test('sizeForText solves text boxes that scale with the height', () {
      run(doc, [shapeOp('e', shape: 't.ellipse', w: 100, h: 100, text: 'a')]);
      final s = scene.sizeForText(node('e'));
      expect(s.h, closeTo((18.2 + 16) / 0.7, 1e-6));
      patch(doc, 'e', {K.h: s.h});
      final l = layoutOf('e')!;
      expect(l.box.height, closeTo(l.result.height, 1e-6));
    });

    test('sizeForText respects minHeight; no text keeps one line', () {
      run(doc, [
        shapeOp(
          'tiny',
          w: 100,
          h: 50,
          text: 'x',
          extra: {K.tPad: 0, K.fontSize: 2},
        ),
        shapeOp('none', w: 100, h: 50),
        shapeOp('dot', shape: 't.dot', w: 10, h: 13),
      ]);
      expect(scene.sizeForText(node('tiny')).h, shapes.rect.minHeight);
      expect(scene.sizeForText(node('none')).h, closeTo(18.2 + 16, 1e-9));
      expect(scene.sizeForText(node('dot')).h, 13);
    });
  });

  group('caching', () {
    test('kept across moves and paint changes, dropped by text keys', () {
      run(doc, [shapeOp('a', w: 100, h: 50, text: 'hi')]);
      final l1 = layoutOf('a');
      patch(doc, 'a', {K.x: 40, K.rot: 10, K.fill: '#FFFFFF'});
      expect(identical(layoutOf('a'), l1), isTrue);
      for (final change in <Map<String, Object?>>[
        {K.text: 'ho'},
        {K.w: 120},
        {K.tPad: 4},
        {K.fontSize: 20},
        {K.bold: true},
        {K.tVAlign: VAlign.top.id},
        {K.tFit: TextFit.shrink.id},
        {K.tFitMax: 30},
        {K.shape: 't.class'},
        {K.tColor: '#000000'},
      ]) {
        final before = layoutOf('a');
        patch(doc, 'a', change);
        expect(identical(layoutOf('a'), before), isFalse, reason: '$change');
      }
    });
  });
}
