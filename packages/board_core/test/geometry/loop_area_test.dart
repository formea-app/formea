import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

List<Vec2> _circle(
  Vec2 centre,
  double r, {
  double turns = 1,
  bool clockwise = true,
}) => [
  for (var i = 0; i <= 60 * turns; i++)
    centre +
        Vec2(
              math.cos(i * math.pi / 30),
              math.sin(i * math.pi / 30) * (clockwise ? 1 : -1),
            ) *
            r,
];

void main() {
  test('a loop goes around its inside, whatever its direction', () {
    for (final clockwise in [true, false]) {
      final area = LoopArea(
        _circle(const Vec2(50, 40), 30, clockwise: clockwise),
      );
      expect(area.contains(const Vec2(50, 40)), isTrue);
      expect(area.contains(const Vec2(78, 40)), isTrue);
      expect(area.contains(const Vec2(82, 40)), isFalse);
      expect(area.contains(const Vec2(74, 64)), isFalse);
    }
  });

  test('an open loop is closed with a straight line', () {
    final area = LoopArea(const [
      Vec2(0, 0),
      Vec2(100, 0),
      Vec2(100, 100),
      Vec2(0, 100),
    ]);
    expect(area.contains(const Vec2(2, 50)), isTrue);
    expect(area.contains(const Vec2(-2, 50)), isFalse);
  });

  test('going around twice leaves no hole', () {
    final area = LoopArea(_circle(Vec2.zero, 40, turns: 1.6));
    for (final p in const [
      Vec2(0, 0),
      Vec2(20, 20),
      Vec2(-20, 20),
      Vec2(20, -20),
    ]) {
      expect(area.contains(p), isTrue, reason: '$p');
    }
  });

  test('a concave loop leaves its bay out', () {
    final area = LoopArea(const [
      Vec2(0, 0),
      Vec2(100, 0),
      Vec2(100, 20),
      Vec2(20, 20),
      Vec2(20, 80),
      Vec2(100, 80),
      Vec2(100, 100),
      Vec2(0, 100),
    ]);
    expect(area.contains(const Vec2(10, 50)), isTrue);
    expect(area.contains(const Vec2(60, 50)), isFalse);
    expect(area.contains(const Vec2(60, 90)), isTrue);
  });

  test('less than a triangle encloses nothing', () {
    expect(LoopArea(const []).contains(Vec2.zero), isFalse);
    expect(
      LoopArea(const [Vec2.zero, Vec2(10, 0)]).contains(const Vec2(5, 0)),
      isFalse,
    );
    expect(
      LoopArea(const [
        Vec2.zero,
        Vec2(10, 0),
        Vec2(20, 0),
      ]).contains(const Vec2(5, 0)),
      isFalse,
    );
  });

  test('agrees with testing every edge on random loops', () {
    final random = math.Random(7);
    for (var round = 0; round < 40; round++) {
      final loop = [
        for (var i = 0; i < 3 + random.nextInt(60); i++)
          Vec2(random.nextDouble() * 100, random.nextDouble() * 100),
      ];
      final area = LoopArea(loop);
      for (var k = 0; k < 60; k++) {
        final p = Vec2(random.nextDouble() * 110, random.nextDouble() * 110);
        var turns = 0;
        for (var i = 0; i < loop.length; i++) {
          final a = loop[i], b = loop[(i + 1) % loop.length];
          final side = (b - a).cross(p - a);
          if (a.y <= p.y && b.y > p.y && side > 0) turns++;
          if (a.y > p.y && b.y <= p.y && side < 0) turns--;
        }
        expect(area.contains(p), turns != 0, reason: 'round $round, $p');
      }
    }
  });
}
