import 'package:board_app/ai/ai_organize.dart';
import 'package:board_app/recognition/text_recognizer.dart';
import 'package:board_app/templates/template_builder.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EditorController c;
  late Rect2 paper;
  final ids = <String, NodeId>{};

  NodeId text(String t, double y) => ids[t] = c.insertShape(
    'basic.text',
    center: Vec2(paper.left + 200, paper.top + y),
    props: {K.text: RichText.plain(t).toJson()},
    select: false,
  );

  setUp(() {
    c = EditorController(
      document: notebookDocument(),
      shapes: StandardShapes.registry(),
    );
    paper = (c.document.node(c.pageId)! as PageNode).paperRect!;
    ids.clear();
    text('Buy milk', 100);
    text('Chapter one notes', 180);
    text('Call mom', 260);
    text('Chapter two notes', 340);
  });
  tearDown(() => c.dispose());

  double top(String t) => c.scene.boundsOf(ids[t]!).top;

  test('blocks are numbered in reading order', () {
    final blocks = pageBlocks(c);
    final numbers = <int>[];
    final prompt = organizePrompt(blocks, numbers);
    expect(prompt.split('\n'), [
      '[1] Buy milk',
      '[2] Chapter one notes',
      '[3] Call mom',
      '[4] Chapter two notes',
    ]);
    expect(numbers, [0, 1, 2, 3]);
  });

  test('sections reorder under titles, omitted blocks go last, nothing is '
      'deleted, one undo puts it all back', () {
    final blocks = pageBlocks(c);
    final numbers = <int>[];
    organizePrompt(blocks, numbers);
    final before = {for (final e in ids.entries) e.key: top(e.key)};
    final count = c.document.nodeCount;
    final revision = c.document.revision;

    final applied = applyOrganize(c, blocks, numbers, [
      (title: 'Study', blocks: [4, 2]),
      (title: 'Errands', blocks: [3, 99, 4]),
    ]);
    expect(applied, isTrue);
    expect(c.document.revision, revision + 1, reason: 'one transaction');

    for (final id in ids.values) {
      expect(c.document.node(id), isNotNull);
    }
    expect(c.document.nodeCount, count + 2);
    final titles = [
      for (final n in c.document.allNodes)
        if (n is ShapeNode && !ids.containsValue(n.id)) n,
    ];
    expect(titles.map((n) => n.text.plainText).toSet(), {'Study', 'Errands'});

    expect(top('Chapter two notes'), lessThan(top('Chapter one notes')));
    expect(top('Chapter one notes'), lessThan(top('Call mom')));
    expect(top('Call mom'), lessThan(top('Buy milk')));
    final errands = titles.firstWhere((n) => n.text.plainText == 'Errands');
    expect(
      c.scene.boundsOf(errands.id).top,
      allOf(greaterThan(top('Chapter one notes')), lessThan(top('Call mom'))),
    );

    c.undo();
    expect(c.document.nodeCount, count);
    for (final e in before.entries) {
      expect(top(e.key), closeTo(e.value, 0.01), reason: e.key);
    }
  });

  test('an answer that places no block changes nothing', () {
    final blocks = pageBlocks(c);
    final numbers = <int>[];
    organizePrompt(blocks, numbers);
    final revision = c.document.revision;
    expect(
      applyOrganize(c, blocks, numbers, [
        (title: 'Empty', blocks: [42]),
      ]),
      isFalse,
    );
    expect(c.document.revision, revision);
  });

  test('a page too long for one sheet carries on onto a new sheet', () {
    for (var i = 0; i < 30; i++) {
      text('Line $i ${'word ' * 30}', 400 + i * 4.0);
    }
    final blocks = pageBlocks(c);
    final numbers = <int>[];
    organizePrompt(blocks, numbers);
    final pages = c.document.childrenOf(NodeId.root).length;
    expect(
      applyOrganize(c, blocks, numbers, [
        (title: 'All', blocks: [for (var n = 1; n <= numbers.length; n++) n]),
      ]),
      isTrue,
    );
    expect(c.document.childrenOf(NodeId.root).length, greaterThan(pages));
    for (final id in ids.values) {
      expect(c.document.node(id), isNotNull);
    }
    c.undo();
    expect(c.document.childrenOf(NodeId.root).length, pages);
  });

  test('recognized handwriting becomes a block holding its strokes', () {
    final b = TemplateBuilder(c);
    final y = paper.top + paper.height * 0.8;
    final x0 = paper.left + paper.width * 0.1;
    final strokes = [
      b.ink([Vec2(x0, y), Vec2(x0 + 60, y + 8)]),
      b.ink([Vec2(x0 + 80, y), Vec2(x0 + 140, y + 6)]),
    ];
    final blocks = pageBlocks(
      c,
      handwriting: [
        RecognizedLine(
          text: 'handwritten idea',
          left: 0.08,
          top: (y - paper.top) / paper.height - 0.02,
          width: 0.4,
          height: 0.05,
        ),
      ],
    );
    final hand = blocks.firstWhere((b) => b.text == 'handwritten idea');
    expect(hand.nodes.toSet(), strokes.toSet());
    expect(hand.hasText, isTrue);
  });

  test('two columns of handwriting side by side stay two paragraphs', () {
    RecognizedLine line(String t, double left, double top) => RecognizedLine(
      text: t,
      left: left,
      top: top,
      width: 0.42,
      height: 0.02,
    );
    final b = TemplateBuilder(c);
    final strokes = <String, NodeId>{};
    for (final (t, left, top) in [
      ('notes one', 0.05, 0.50),
      ('todo one', 0.52, 0.52),
      ('notes two', 0.05, 0.53),
      ('todo two', 0.52, 0.55),
    ]) {
      final x = paper.left + (left + 0.1) * paper.width;
      final y = paper.top + (top + 0.01) * paper.height;
      strokes[t] = b.ink([Vec2(x, y), Vec2(x + 40, y + 2)]);
    }
    final blocks = pageBlocks(
      c,
      handwriting: [
        line('notes one', 0.05, 0.50),
        line('todo one', 0.52, 0.52),
        line('notes two', 0.05, 0.53),
        line('todo two', 0.52, 0.55),
      ],
    );
    final texts = blocks.map((b) => b.text).toSet();
    expect(texts, containsAll(['notes one notes two', 'todo one todo two']));
  });

  test(
    'a drawing right next to a note travels with it; one apart does not',
    () {
      final b = TemplateBuilder(c);
      final note = c.scene.boundsOf(ids['Call mom']!);
      final arrow = b.ink([
        Vec2(note.right + 8, note.center.y),
        Vec2(note.right + 60, note.center.y),
      ]);
      final far = b.ink([
        Vec2(paper.right - 80, paper.bottom - 120),
        Vec2(paper.right - 40, paper.bottom - 100),
      ]);
      final blocks = pageBlocks(c);
      final mom = blocks.firstWhere((b) => b.text == 'Call mom');
      expect(mom.nodes, contains(arrow));
      final alone = blocks.firstWhere((b) => b.nodes.contains(far));
      expect(alone.hasText, isFalse);
    },
  );
}
