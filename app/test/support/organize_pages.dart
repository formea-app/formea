import 'dart:math' as math;

import 'package:board_app/ai/ai_organize.dart';
import 'package:board_app/recognition/text_recognizer.dart';
import 'package:board_app/templates/template_builder.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart' show FlutterTextMeasurer;

import 'handwriting.dart';

final class EditorPage {
  EditorPage(this.c);

  final EditorController c;

  final List<RecognizedLine> handwriting = [];

  Rect2 get _paper => (c.document.node(c.pageId)! as PageNode).paperRect!;

  NodeId text(String t, double x, double y, {double w = 220}) =>
      TemplateBuilder(c).shape('basic.text', x, y, w: w, h: 24, text: t);

  NodeId sticky(
    String t,
    double x,
    double y, {
    double size = 120,
    String? fill,
  }) => TemplateBuilder(c).sticky(x, y, text: t, size: size, fill: fill);

  void hand(
    Handwriting h,
    String t,
    double x,
    double baseline, {
    double unit = 0.8,
    bool read = true,
  }) {
    final line = h.line(t, x: x, baseline: baseline, unit: unit);
    addInk(c, line.strokes, size: 1.6);
    if (!read) return;
    var box = Rect2.fromPoints(line.strokes.first.points);
    for (final s in line.strokes) {
      box = box.union(Rect2.fromPoints(s.points));
    }
    final p = _paper;
    box = box.inflate(-1);
    handwriting.add(
      RecognizedLine(
        text: t,
        left: (box.left - p.left) / p.width,
        top: (box.top - p.top) / p.height,
        width: box.width / p.width,
        height: box.height / p.height,
      ),
    );
  }

  void doodle(Handwriting h, List<List<Vec2>> strokes, {ColorValue? color}) =>
      addInk(
        c,
        [for (final s in strokes) h.freehand(s)],
        size: 2,
        color: color ?? ColorValue.ink,
      );
}

List<Vec2> circle(Vec2 c, double r, {int n = 28}) => [
  for (var i = 0; i <= n; i++)
    c + Vec2(math.cos(i / n * 2 * math.pi), math.sin(i / n * 2 * math.pi)) * r,
];

typedef OrganizeSample = ({
  String name,
  EditorPage Function(ShapeRegistry shapes) build,
  List<AiSection> Function(String prompt) answer,
});

EditorPage _page(ShapeRegistry shapes, {String paper = 'ruled.wide'}) {
  final c = EditorController(
    document: notebookDocument(title: 'Notes', paper: paper),
    shapes: shapes,
    textMeasurer: FlutterTextMeasurer(),
  );
  return EditorPage(c);
}

List<AiSection> answerOf(String prompt, List<(String, List<String>)> plan) {
  final lines = prompt.split('\n');
  int number(String start) {
    final i = lines.indexWhere(
      (l) => l.replaceFirst(RegExp(r'^\[\d+\] '), '').contains(start),
    );
    if (i < 0) throw StateError('no block holds "$start"');
    return i + 1;
  }

  return [
    for (final (title, starts) in plan)
      (title: title, blocks: {for (final s in starts) number(s)}.toList()),
  ];
}

final List<OrganizeSample> organizeSamples = [
  (
    name: 'mixed',
    build: (shapes) {
      final p = _page(shapes);
      final h = Handwriting(seed: 5);
      p
        ..text('Biology test on Friday: chapters 3 to 5', 40, 70, w: 250)
        ..text(
          'Photosynthesis: light energy becomes chemical energy in the '
          'chloroplasts',
          330,
          96,
          w: 230,
        )
        ..text('Buy milk, eggs, bread and coffee', 60, 190)
        ..sticky('Call the dentist before 10', 420, 230, size: 110)
        ..text(
          'Chlorophyll absorbs red and blue light and reflects green',
          200,
          300,
          w: 200,
        )
        ..hand(h, 'Calvin cycle makes glucose', 40, 400)
        ..hand(h, 'Gift for mom: flowers?', 330, 430)
        ..text(
          'Science fair idea: plants growing under coloured lights',
          60,
          480,
          w: 260,
        )
        ..sticky("Mom's birthday on Sunday", 380, 520, fill: '#FFB3C1')
        ..sticky('Ask about the lab report', 70, 590)
        ..text('Read pages 80 to 95', 240, 700, w: 160);
      const sun = Vec2(480, 730);
      p.doodle(h, [
        circle(sun, 22),
        for (var i = 0; i < 8; i++)
          [
            sun +
                Vec2(math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)) * 28,
            sun +
                Vec2(math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)) * 40,
          ],
      ], color: const ColorValue(0xFFF5A623));
      return p;
    },
    answer: (prompt) => answerOf(prompt, [
      (
        'Biology',
        [
          'Biology test',
          'Photosynthesis',
          'Chlorophyll',
          'Calvin',
          'Read pages',
          'Ask about',
        ],
      ),
      ('Science fair', ['Science fair']),
      ('Errands', ['Buy milk', 'Call the dentist', "Mom's", 'Gift']),
    ]),
  ),
  (
    name: 'handwritten',
    build: (shapes) {
      final p = _page(shapes);
      final h = Handwriting(seed: 11);
      double rule(int k) => 75.8 + k * 25.5 - 4;
      p
        ..hand(h, 'History: the French Revolution', 30, rule(1), unit: 1)
        ..hand(h, 'Started in 1789 with the Estates General', 30, rule(2))
        ..hand(h, 'To do: return library books', 330, rule(4))
        ..hand(h, 'Storming of the Bastille, July 14', 30, rule(5))
        ..hand(h, 'Causes: debt, hunger, new ideas', 30, rule(6))
        ..hand(h, 'Email Ana about the trip', 330, rule(8))
        ..hand(h, 'Math: derivatives', 30, rule(10), unit: 1)
        ..hand(h, 'd/dx of x squared is 2x', 30, rule(11))
        ..hand(h, 'Chain rule: f(g(x)) = f(g) g', 30, rule(12))
        ..hand(h, 'Napoleon takes power in 1799', 30, rule(15))
        ..hand(h, 'Pay the gym on Monday', 330, rule(17));
      p.doodle(h, [
        [const Vec2(300, 170), const Vec2(320, 190), const Vec2(300, 215)],
        [
          for (var i = -10; i <= 10; i++)
            Vec2(420 + i * 6.0, 330 - 0.6 * i * i * 1.0 + 40),
        ],
        [const Vec2(350, 372), const Vec2(490, 372)],
      ]);
      return p;
    },
    answer: (prompt) => answerOf(prompt, [
      (
        'History',
        ['History', 'Started in 1789', 'Storming', 'Causes', 'Napoleon'],
      ),
      ('Math', ['Math', 'd/dx', 'Chain rule']),
      ('To do', ['To do', 'Email Ana', 'Pay the gym']),
    ]),
  ),
  (
    name: 'stickies',
    build: (shapes) {
      final p = _page(shapes, paper: 'dots');
      const notes = [
        ('Logo in green', 40, 60, '#B8E986'),
        ('Launch in March', 300, 80, null),
        ('Interview 5 users', 180, 210, '#9AD0FF'),
        ('Price: 4 dollars a month', 420, 200, null),
        ('Dark mode', 60, 340, '#B8E986'),
        ('Landing page copy', 320, 360, null),
        ('Survey on Instagram', 150, 500, '#9AD0FF'),
        ('Fonts: rounded', 420, 520, '#B8E986'),
        ('Beta with 20 friends', 40, 660, '#9AD0FF'),
        ('Press kit', 300, 680, null),
      ];
      for (final (t, x, y, fill) in notes) {
        p.sticky(t, x.toDouble(), y.toDouble(), fill: fill);
      }
      return p;
    },
    answer: (prompt) => answerOf(prompt, [
      ('Research', ['Interview', 'Survey', 'Beta']),
      ('Design', ['Logo', 'Dark mode', 'Fonts']),
      ('Launch', ['Launch in', 'Price', 'Landing', 'Press kit']),
    ]),
  ),
];
