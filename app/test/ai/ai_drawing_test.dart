import 'package:board_app/ai/ai_drawing.dart';
import 'package:board_app/ai/ai_fill.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  EditorController editor() => EditorController(
    document: Document.blank(profile: BoardProfile.board),
    shapes: StandardShapes.registry(),
  );

  final heart = <String, Object?>{
    'title': 'Heart',
    'drawing': [
      {
        'd':
            'M 500 820 C 300 680 160 560 160 380 C 160 240 270 160 380 160 '
            'C 440 160 480 190 500 240 C 520 190 560 160 620 160 '
            'C 730 160 840 240 840 380 C 840 560 700 680 500 820 Z',
        'color': 'red',
        'width': 'thick',
      },
      {'d': 'M 300 300 Q 280 340 300 380', 'color': 'pink', 'width': 'thin'},
      {'d': 'not a path at all', 'color': 'blue', 'width': 'medium'},
      {'d': 'M 10 10', 'color': 'green', 'width': 'medium'},
      {'d': 'M 0 0 L 9 9', 'color': 'chartreuse', 'width': 'enormous'},
    ],
    'nodes': <Object?>[],
    'edges': <Object?>[],
  };

  test('parsing keeps drawable strokes, skips the rest, maps colours and '
      'widths to the fixed lists', () {
    final strokes = parseAiStrokes(heart);
    expect(strokes, hasLength(3), reason: 'nonsense and a lone move dropped');
    expect(strokes[0].color, aiStrokeColors['red']);
    expect(strokes[0].lines.single.points.length, greaterThan(20));
    expect(
      strokes[0].lines.single.points.first,
      strokes[0].lines.single.points.last,
      reason: 'a closed outline ends where it started',
    );
    expect(strokes[2].color, ColorValue.ink, reason: 'unknown colour → ink');
    expect(parseAiStrokes(<String, Object?>{'nodes': <Object?>[]}), isEmpty);
    expect(parseAiStrokes('nonsense'), isEmpty);
  });

  test('bounds: too many strokes and too long a path are cut', () {
    final many = {
      'drawing': [
        for (var i = 0; i < 200; i++)
          {'d': 'M 0 $i L 100 $i', 'color': 'black', 'width': 'thin'},
        {'d': 'M 0 0 ${'L 1 1 ' * 2000}', 'color': 'black', 'width': 'thin'},
      ],
    };
    expect(parseAiStrokes(many), hasLength(maxAiStrokes));
  });

  test('inserted as ink, in one transaction, selected, sized to the view; one '
      'undo removes it all', () {
    final c = editor();
    final before = c.document.nodeCount;
    final revision = c.document.revision;
    final ids = insertAiDrawing(c, parseAiStrokes(heart));

    expect(c.document.revision, revision + 1, reason: 'one transaction');
    expect(ids, hasLength(3));
    final inks = [for (final id in ids) c.document.node(id)! as InkNode];
    expect(inks.first.color, aiStrokeColors['red']);
    expect(inks.first.brush, InkBrush.marker);
    expect(c.selection.ids.toSet(), ids.toSet());

    final b = c.scene.boundsOfAll(ids)!;
    expect(b.width, closeTo(aiDrawingSide, aiDrawingSide * 0.1));

    c.undo();
    expect(c.document.nodeCount, before);
  });

  test('a filled stroke paints its inside under its outline; absent or '
      'unknown fill means none, as older answers send', () {
    final strokes = parseAiStrokes({
      'drawing': [
        {
          'd': 'M 200 200 L 800 200 L 800 800 L 200 800 Z',
          'color': 'black',
          'width': 'medium',
          'fill': 'yellow',
        },
        {'d': 'M 0 0 L 1000 1000', 'color': 'blue', 'width': 'thin'},
        {
          'd': 'M 0 1000 L 1000 0',
          'color': 'blue',
          'width': 'thin',
          'fill': 'none',
        },
      ],
    });
    expect(strokes[0].fill, aiFillColors['yellow']);
    expect(strokes[1].fill, isNull);
    expect(strokes[2].fill, isNull);

    final c = editor();
    final revision = c.document.revision;
    final ids = insertAiDrawing(c, strokes);
    expect(c.document.revision, revision + 1, reason: 'one transaction');
    final inks = [for (final id in ids) c.document.node(id)! as InkNode];
    final fills = inks.where((n) => n.color == aiFillColors['yellow']);
    expect(fills, isNotEmpty);
    final firstOutline = inks.indexWhere(
      (n) => n.color == aiStrokeColors['black'],
    );
    expect(
      inks.lastIndexWhere((n) => n.color == aiFillColors['yellow']),
      lessThan(firstOutline),
    );
    final square = c.scene.boundsOf(ids[firstOutline]);
    final paint = c.scene.boundsOfAll([
      for (var i = 0; i < ids.length; i++)
        if (inks[i].color == aiFillColors['yellow']) ids[i],
    ])!;
    expect(paint.width, greaterThan(square.width * 0.9));
    expect(paint.height, greaterThan(square.height * 0.9));
  });

  test('pen widths are page sizes, whatever the size of the sketch', () {
    double widthOf(String d) {
      final c = editor();
      final ids = insertAiDrawing(
        c,
        parseAiStrokes({
          'drawing': [
            {'d': d, 'color': 'black', 'width': 'thick'},
          ],
        }),
      );
      return (c.document.node(ids.single)! as InkNode).size;
    }

    expect(widthOf('M 450 450 L 550 550'), widthOf('M 0 0 L 1000 1000'));
  });

  test('fill passes lie inside the shape and cover it', () {
    final square = [
      const Vec2(0, 0),
      const Vec2(100, 0),
      const Vec2(100, 100),
      const Vec2(0, 100),
      const Vec2(0, 0),
    ];
    final passes = fillStrokes([square], width: 6);
    expect(passes, isNotEmpty);
    var top = double.infinity, bottom = -double.infinity;
    for (final pass in passes) {
      for (final p in pass) {
        expect(p.x, inInclusiveRange(0, 100));
        expect(p.y, inInclusiveRange(0, 100));
        top = top < p.y ? top : p.y;
        bottom = bottom > p.y ? bottom : p.y;
      }
    }
    expect(top, lessThanOrEqualTo(3.01));
    expect(bottom, greaterThanOrEqualTo(96.99));
    final hole = [
      const Vec2(40, 40),
      const Vec2(60, 40),
      const Vec2(60, 60),
      const Vec2(40, 60),
      const Vec2(40, 40),
    ];
    for (final pass in fillStrokes([square, hole], width: 6)) {
      for (var i = 1; i < pass.length; i++) {
        final mid = (pass[i - 1] + pass[i]) * 0.5;
        final inHole = mid.x > 43 && mid.x < 57 && mid.y > 43 && mid.y < 57;
        expect(inHole, isFalse);
      }
    }
    expect(fillStrokes([square.sublist(0, 2)], width: 6), isEmpty);
  });

  test('corners are anchored: points crowd towards both ends of a segment, '
      'and the corners themselves are kept', () {
    final line = [const Vec2(0, 0), const Vec2(100, 0), const Vec2(100, 1)];
    final out = anchorCorners(line);
    expect(out.first, line.first);
    expect(out.last, line.last);
    expect(out, contains(const Vec2(100, 0)));
    expect(out, contains(const Vec2(1, 0)));
    expect(out, contains(const Vec2(99, 0)));
    expect(out.length, lessThan(30), reason: 'a long segment stays cheap');
  });
}
