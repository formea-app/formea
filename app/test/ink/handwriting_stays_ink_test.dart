import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/handwriting.dart';

const String _letters =
    'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

const List<String> _notes = [
  'The sum of the forces is zero, so v is constant.',
  'Look at the ball: only weight acts once it leaves the hand!',
  'La suma de las fuerzas es cero: la velocidad no cambia.',
  'F = m a    v = v0 + a t    x = x0 + v t',
  '1. Oxygen  2. Iodine  3. loop  4. Doodle  5. 100 000',
];

final class _Writer {
  _Writer()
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
  int _time = 1000;
  int _pointer = 0;

  void _send(PointerPhase phase, Vec2 at, double pressure) => c.pointer(
    PointerInput(
      pointer: _pointer,
      phase: phase,
      position: at,
      kind: PointerKind.stylus,
      pressure: pressure,
      hasPressure: true,
      timeMs: _time,
    ),
  );

  void _wait(int ms) {
    for (var t = 0; t < ms; t += 16) {
      _time += 16;
      c.tick(16);
    }
  }

  void write(List<HandStroke> strokes, {required int restMs}) {
    for (final s in strokes) {
      _pointer++;
      _send(PointerPhase.down, s.points.first, s.pressure.first);
      for (var i = 1; i < s.points.length; i++) {
        _wait(16);
        _send(PointerPhase.move, s.points[i], s.pressure[i]);
      }
      _wait(restMs);
      _send(PointerPhase.up, s.points.last, 0);
      _wait(120);
    }
  }

  List<Node> get figures => [
    for (final n in c.document.allNodes)
      if (n is ShapeNode ||
          n is ConnectorNode ||
          n is InkNode && n.samples.length == 2)
        n,
  ];

  int get strokes => c.document.allNodes.whereType<InkNode>().length;
}

void main() {
  test('at the size people write, resting as long as they like', () {
    for (final ch in _letters.split('')) {
      final w = _Writer();
      final line = Handwriting(
        seed: ch.codeUnitAt(0),
      ).line(ch, x: 300, baseline: 300, unit: 2.2);
      w.write(line.strokes, restMs: 3000);
      expect(w.figures, isEmpty, reason: 'the letter $ch');
      expect(w.strokes, line.strokes.length, reason: ch);
    }
  });

  test('zoomed in to write large, with the stops of writing', () {
    for (final ch in _letters.split('')) {
      final w = _Writer();
      final line = Handwriting(
        seed: ch.codeUnitAt(0),
      ).line(ch, x: 300, baseline: 300, unit: 8);
      w.write(line.strokes, restMs: 400);
      expect(w.figures, isEmpty, reason: 'the letter $ch');
    }
  });

  for (final (i, text) in _notes.indexed) {
    test('a line of notes, a second at the end of every stroke: $i', () {
      final w = _Writer();
      final line = Handwriting(
        seed: i,
      ).line(text, x: 40, baseline: 300, unit: 1.8);
      w.write(line.strokes, restMs: 1000);
      expect(w.figures, isEmpty);
      expect(w.strokes, line.strokes.length);
    });
  }

  test('written large and held on purpose, only lines and circles turn', () {
    final turned = <String>{};
    for (final ch in _letters.split('')) {
      final w = _Writer();
      final line = Handwriting(
        seed: ch.codeUnitAt(0),
      ).line(ch, x: 300, baseline: 300, unit: 8);
      w.write(line.strokes, restMs: 1000);
      if (w.figures.isEmpty) continue;
      turned.add(ch);
      expect(
        w.figures.whereType<ShapeNode>().map((n) => n.shape),
        everyElement('basic.ellipse'),
        reason: ch,
      );
    }
    expect(turned.length, lessThan(12), reason: turned.join(' '));
    expect(
      turned.intersection('abcdeghmnpqrsuwACDEGMNPQRSU2369'.split('').toSet()),
      isEmpty,
    );
  });
}
