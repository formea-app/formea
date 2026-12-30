library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

List<Vec2> _zigzag(
  int passes, {
  double height = 40,
  double apart = 6,
  Vec2 at = Vec2.zero,
}) => [
  for (var i = 0; i <= passes; i++)
    for (var k = 0; k < 10; k++)
      if (i < passes || k == 0)
        at +
            Vec2(
              (i + k / 10) * apart,
              (i.isEven ? k / 10 : 1 - k / 10) * height,
            ),
];

void main() {
  test('a scribble is six passes or more, close together, any way round', () {
    expect(readInkScribble(_zigzag(6)), isNotNull);
    expect(readInkScribble(_zigzag(30)), isNotNull);
    expect(readInkScribble(_zigzag(5)), isNull);
    expect(readInkScribble(_zigzag(12, apart: 24)), isNull);
    for (var turn = 0.0; turn < math.pi; turn += 0.3) {
      final turned = [
        for (final p in _zigzag(9))
          Vec2(
            p.x * math.cos(turn) - p.y * math.sin(turn),
            p.x * math.sin(turn) + p.y * math.cos(turn),
          ),
      ];
      expect(readInkScribble(turned), isNotNull, reason: '$turn');
      expect(readInkScribble([...turned.reversed]), isNotNull);
    }
  });

  test('loops, lines and nothing at all are not', () {
    expect(
      readInkScribble([
        for (var i = 0; i < 400; i++)
          Vec2(i * 0.2 + 15 * math.cos(i / 6), 15 * math.sin(i / 6)),
      ]),
      isNull,
    );
    expect(
      readInkScribble([for (var i = 0; i < 50; i++) Vec2(i * 3, 1)]),
      isNull,
    );
    expect(readInkScribble(const []), isNull);
    expect(readInkScribble(List.filled(40, const Vec2(3, 3))), isNull);
    expect(readInkScribble(List.filled(40, const Vec2(double.nan, 3))), isNull);
  });

  test('it takes what it went over and says which', () {
    final s = readInkScribble(_zigzag(12))!;
    final inside = [const Vec2(20, 20), const Vec2(50, 24)];
    final past = [const Vec2(20, 20), const Vec2(300, 24)];
    final away = [const Vec2(20, 120), const Vec2(50, 124)];
    expect(s.takes([past, inside, away]), [1]);
    expect(s.takes([past, away]), isEmpty);
    expect(s.takes(const []), isEmpty);
    const dot = [Vec2(35, 12)];
    expect(s.takes([dot]), isEmpty);
    expect(s.takes([dot, inside]), [0, 1]);
  });

  test('over a scribble or five parallel lines it is shading', () {
    final s = readInkScribble(_zigzag(20))!;
    expect(
      s.takes([_zigzag(8, height: 20, apart: 4, at: const Vec2(40, 10))]),
      isEmpty,
    );
    List<List<Vec2>> lines(int n) => [
      for (var i = 0; i < n; i++) [Vec2(20 + i * 15, 6), Vec2(24 + i * 15, 34)],
    ];
    expect(s.takes(lines(4)), hasLength(4));
    expect(s.takes(lines(5)), isEmpty);
  });
}
