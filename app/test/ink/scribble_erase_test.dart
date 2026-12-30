import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/handwriting.dart';

final class _Page {
  _Page()
    : c = EditorController(
        document: Document.blank(
          profile: BoardProfile.notebook,
          ids: SequentialIdGenerator(),
        ),
        shapes: StandardShapes.registry(),
        textMeasurer: const FakeTextMeasurer(),
        ids: SequentialIdGenerator(prefix: 'e'),
      ) {
    c
      ..viewportSize = const Vec2(1200, 900)
      ..setTool('pen');
  }

  final EditorController c;
  int _time = 1000, _pointer = 0;

  void draw(HandStroke s) {
    _pointer++;
    for (var i = 0; i < s.points.length; i++) {
      c.pointer(
        PointerInput(
          pointer: _pointer,
          phase: i == 0 ? PointerPhase.down : PointerPhase.move,
          position: s.points[i],
          kind: PointerKind.stylus,
          pressure: s.pressure[i],
          hasPressure: true,
          timeMs: _time += 4,
        ),
      );
    }
    c.pointer(
      PointerInput(
        pointer: _pointer,
        phase: PointerPhase.up,
        position: s.points.last,
        kind: PointerKind.stylus,
        timeMs: _time += 4,
      ),
    );
  }

  ({List<NodeId> ids, Rect2 box}) write(
    String text, {
    double x = 60,
    double y = 200,
    double unit = 1.2,
    int seed = 1,
  }) {
    final before = ink.toSet();
    final line = Handwriting(
      seed: seed,
    ).line(text, x: x, baseline: y, unit: unit);
    line.strokes.forEach(draw);
    return (
      ids: [
        for (final id in ink)
          if (!before.contains(id)) id,
      ],
      box: Rect2.fromPoints([for (final s in line.strokes) ...s.points]),
    );
  }

  Set<NodeId> get ink => {
    for (final n in c.document.allNodes)
      if (n is InkNode) n.id,
  };
}

HandStroke _scribble(
  Rect2 over, {
  double degrees = 65,
  double apart = 4,
  int seed = 1,
  double careless = 0.08,
}) {
  final r = math.Random(seed);
  double slip(double size) => (r.nextDouble() * 2 - 1) * careless * size;
  final lean = degrees * math.pi / 180;
  final n = (over.width * math.sin(lean) / apart).round();
  final reach = over.height / math.tan(lean) / 2;
  return Handwriting(seed: seed).freehand([
    for (var i = 0; i <= n; i++)
      Vec2(
        over.left +
            over.width * i / n +
            (i.isEven ? reach : -reach) +
            slip(over.height),
        (i.isEven ? over.top : over.bottom) + slip(over.height),
      ),
  ]);
}

HandStroke _sideways(Rect2 over, {double apart = 4, int seed = 1}) {
  final turned = _scribble(
    Rect2.fromLTWH(0, 0, over.height, over.width),
    degrees: 85,
    apart: apart,
    seed: seed,
    careless: 0.03,
  );
  return (
    points: [
      for (final p in turned.points) Vec2(over.left + p.y, over.top + p.x),
    ],
    pressure: turned.pressure,
  );
}

HandStroke _line(Vec2 a, Vec2 b, [int seed = 1]) =>
    Handwriting(seed: seed).freehand([a, b]);

HandStroke _ring(Vec2 center, double radius) => Handwriting().freehand([
  for (var i = 0; i <= 24; i++)
    center +
        Vec2(
          radius * math.cos(i * math.pi / 12),
          radius * math.sin(i * math.pi / 12),
        ),
]);

void main() {
  group('it takes what it goes over', () {
    test('words and letters, whichever way the hand goes', () {
      for (final text in ['fuerza', 'x', 'mm', '1', '12.5', 'v0', 'no', 'o']) {
        for (var seed = 1; seed <= 6; seed++) {
          for (final how in [
            (Rect2 b) => _scribble(b, seed: seed),
            (Rect2 b) => _scribble(b, degrees: 85, apart: 3, seed: seed),
            (Rect2 b) => _scribble(b, degrees: 115, apart: 3.5, seed: seed),
            (Rect2 b) => _sideways(b, seed: seed),
          ]) {
            final page = _Page();
            final word = page.write(text, seed: seed);
            page.draw(how(word.box.inflate(12)));
            expect(page.ink, isEmpty, reason: '$text, $seed');
          }
        }
      }
    });

    test('and leaves its neighbours, on the line and above it', () {
      final page = _Page();
      final kept = [
        ...page.write('la suma', x: 60).ids,
        ...page.write('es cero', x: 330).ids,
        ...page.write('velocidad y masa', x: 60, y: 160).ids,
        ...page.write('aceleracion', x: 60, y: 240).ids,
      ];
      final wrong = page.write('fuerza', x: 200);
      page.draw(_scribble(wrong.box.inflate(4)));
      expect(page.ink, kept.toSet());
    });

    test('one undo gives everything back as it was drawn, the scribble too; '
        'the next one takes the scribble', () {
      final page = _Page();
      final word = page.write('fuerza');
      final before = {for (final id in word.ids) id: page.c.document.node(id)};
      page.draw(_scribble(word.box.inflate(6)));
      expect(page.ink, isEmpty);
      page.c.history.undo();
      expect(page.ink, hasLength(word.ids.length + 1));
      expect(page.ink, containsAll(word.ids));
      page.c.history.undo();
      expect(page.ink, word.ids.toSet());
      for (final id in word.ids) {
        expect(page.c.document.node(id), before[id]);
      }
    });

    test('not what is locked, nor what is not ink', () {
      final page = _Page();
      final word = page.write('fuerza');
      page.c.apply([
        for (final id in word.ids) UpdateOp(id, const {K.locked: true}),
      ]);
      page.draw(_scribble(word.box.inflate(6)));
      expect(page.ink, hasLength(word.ids.length + 1));

      final other = _Page();
      final ops = <Op>[];
      final layer = other.c.ensureLayer(ops);
      other.c
        ..apply([
          ...ops,
          CreateOp(
            const NodeId('box'),
            NodeKind.shape,
            Props(
              other.c.shapeProps(
                'basic.rect',
                const Rect2.fromLTWH(100, 100, 30, 20),
                parent: layer,
              ),
            ),
          ),
        ])
        ..setTool('pen');
      other.draw(_scribble(const Rect2.fromLTWH(94, 94, 42, 32)));
      expect(other.c.document.node(const NodeId('box')), isNotNull);
      expect(other.ink, hasLength(1));
    });

    test(
      'nothing when it is turned off, nor with the brushes to shade with',
      () {
        final page = _Page();
        final word = page.write('fuerza');
        page.c.updateSettings((s) => s.copyWith(scribbleErases: false));
        page.draw(_scribble(word.box.inflate(6)));
        expect(page.ink, hasLength(word.ids.length + 1));

        for (final brush in ['highlighter', 'pencil']) {
          final marked = _Page();
          final text = marked.write('fuerza');
          marked.c.setTool('pen', args: {'brush': brush, 'size': 3});
          marked.draw(_scribble(text.box.inflate(6)));
          expect(marked.ink, hasLength(text.ids.length + 1), reason: brush);
        }
      },
    );
  });

  group('writing stays, however dense', () {
    test('lines so close together that their letters cross', () {
      final page = _Page();
      var strokes = 0;
      for (final (i, text) in [
        'The sum of the forces is zero, so v is constant.',
        'minimum summum illumination mmm uuu www lll 111 ###',
        'La suma de las fuerzas es cero: la velocidad no cambia.',
        'WWW MMM NNN XXX zzz eee ooo 888 333 %%% *** ===',
        'F = m a    v = v0 + a t    x = x0 + v t',
      ].indexed) {
        for (var pass = 0; pass < 2; pass++) {
          final line = Handwriting(
            seed: i * 7 + pass,
          ).line(text, x: 60, baseline: 100 + i * 14, unit: 1);
          strokes += line.strokes.length;
          line.strokes.forEach(page.draw);
        }
      }
      expect(page.ink, hasLength(strokes));
    });

    test('a whole word without lifting, over itself', () {
      for (final apart in [0.28, 0.34, 0.45]) {
        for (var seed = 1; seed <= 8; seed++) {
          final page = _Page();
          const word = Rect2.fromLTWH(100, 100, 90, 14);
          for (var i = 0; i < 3; i++) {
            page.draw(
              _scribble(word, degrees: 75, apart: 14 * apart, seed: seed + i),
            );
          }
          expect(page.ink, hasLength(3), reason: '$apart $seed');
        }
      }
    });

    test('a line gone over many times, to make it bolder', () {
      final page = _Page();
      page.draw(_line(const Vec2(100, 100), const Vec2(200, 101)));
      page.draw(
        Handwriting().freehand([
          for (var i = 0; i < 9; i++)
            Vec2(i.isEven ? 98 : 203, 100 + (i % 3) * 1.2),
        ]),
      );
      expect(page.ink, hasLength(2));
    });
  });

  group('shading stays', () {
    const area = Rect2.fromLTWH(200, 200, 120, 90);

    test('over shading, in any two directions', () {
      for (final (a, b) in [(60.0, 120.0), (60.0, 60.0), (85.0, 45.0)]) {
        for (final apart in [3.0, 6.0, 10.0]) {
          final page = _Page()
            ..draw(_scribble(area, degrees: a, apart: apart))
            ..draw(_scribble(area, degrees: b, apart: apart, seed: 2))
            ..draw(_sideways(area, apart: apart, seed: 3));
          expect(page.ink, hasLength(3), reason: '$a $b $apart');
        }
      }
    });

    test('over a hatching of separate lines', () {
      final page = _Page();
      for (var i = 0; i < 14; i++) {
        final x = area.left + 8 + i * 8;
        page.draw(
          _line(Vec2(x, area.top + 8), Vec2(x - 6, area.bottom - 8), i),
        );
      }
      page
        ..draw(_scribble(area.inflate(6), degrees: 40))
        ..draw(_sideways(area.inflate(6)));
      expect(page.ink, hasLength(16));
    });

    test('inside a figure drawn by hand, up to its edge and a little past', () {
      for (final past in [-3.0, 0.0, 2.0, 4.0]) {
        final page = _Page()
          ..draw(_ring(const Vec2(300, 300), 30))
          ..draw(
            _scribble(
              Rect2.fromCenter(const Vec2(300, 300), 60, 60).inflate(past),
              degrees: 80,
              careless: 0.03,
            ),
          );
        expect(page.ink, hasLength(2), reason: '$past');
      }
    });

    test('a bullet and an arrowhead filled in', () {
      final page = _Page()
        ..draw(_ring(const Vec2(100, 100), 7))
        ..draw(
          _scribble(
            const Rect2.fromLTWH(93, 93, 14, 14),
            degrees: 85,
            apart: 2,
            careless: 0.03,
          ),
        );
      expect(page.ink, hasLength(2));
    });

    test('a bar of a chart, between its axes', () {
      final page = _Page()
        ..draw(_line(const Vec2(100, 100), const Vec2(100, 300)))
        ..draw(_line(const Vec2(100, 300), const Vec2(400, 300)))
        ..draw(_line(const Vec2(150, 180), const Vec2(150, 300)))
        ..draw(_line(const Vec2(150, 180), const Vec2(190, 180)))
        ..draw(_line(const Vec2(190, 180), const Vec2(190, 300)))
        ..draw(
          _scribble(const Rect2.fromLTWH(151, 182, 38, 117), careless: 0.02),
        );
      expect(page.ink, hasLength(6));
    });

    test('a region with its label in it', () {
      final page = _Page()..write('A', x: 250, y: 260);
      final label = page.ink.length;
      page.draw(_scribble(area, apart: 5));
      expect(page.ink, hasLength(label + 1));
    });
  });
}
