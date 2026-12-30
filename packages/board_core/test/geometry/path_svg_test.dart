import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

Matcher near(Vec2 v, [double eps = 1e-9]) => predicate<Vec2>(
  (p) => (p.x - v.x).abs() <= eps && (p.y - v.y).abs() <= eps,
  'near $v',
);

List<Vec2> flat(PathData p) => [
  for (final l in p.flatten(tolerance: 0.05)) ...l.points,
];

void main() {
  group('parseSvg', () {
    test('M L H V Z, absolute', () {
      final p = PathData.parseSvg('M10 10 L20 10 H30 V20 Z');
      expect(p.commands, const [
        MoveTo(Vec2(10, 10)),
        LineTo(Vec2(20, 10)),
        LineTo(Vec2(30, 10)),
        LineTo(Vec2(30, 20)),
        ClosePath(),
      ]);
    });

    test('relative commands and implicit repeats', () {
      expect(
        PathData.parseSvg('m10 10 l10 0 h10 v10 z'),
        PathData.parseSvg('M10 10 L20 10 L30 10 L30 20 Z'),
      );
      expect(
        PathData.parseSvg('M0 0 10 0 10 10'),
        PathData.parseSvg('M0 0 L10 0 L10 10'),
      );
      expect(
        PathData.parseSvg('m5 5 10 0 0 10'),
        PathData.parseSvg('M5 5 L15 5 L15 15'),
      );
      expect(
        PathData.parseSvg('M0 0 L1 2 3 4'),
        PathData.parseSvg('M0 0 L1 2 L3 4'),
      );
    });

    test('number syntax: commas, signs, exponents, packed decimals', () {
      expect(
        PathData.parseSvg('M1e1,-.5L1.5.5-2-3'),
        PathData.parseSvg('M10 -0.5 L1.5 0.5 L-2 -3'),
      );
    });

    test('C and S (reflected control)', () {
      final p = PathData.parseSvg('M0 0 C10 0 20 10 20 20 S30 40 40 40');
      expect(
        p.commands[2],
        const CubicTo(Vec2(20, 30), Vec2(30, 40), Vec2(40, 40)),
      );
      final s = PathData.parseSvg('M0 0 S10 10 20 0');
      expect(
        s.commands[1],
        const CubicTo(Vec2.zero, Vec2(10, 10), Vec2(20, 0)),
      );
      expect(
        PathData.parseSvg('M10 10 c0 10 10 10 10 0 s10 -10 10 0'),
        PathData.parseSvg('M10 10 C10 20 20 20 20 10 S30 0 30 10'),
      );
    });

    test('Q and T (reflected control)', () {
      final p = PathData.parseSvg('M0 0 Q10 0 10 10 T20 20');
      expect(p.commands[2], const QuadTo(Vec2(10, 20), Vec2(20, 20)));
      expect(
        PathData.parseSvg('M0 0 q10 0 10 10 t10 10'),
        PathData.parseSvg('M0 0 Q10 0 10 10 T20 20'),
      );
    });

    test('A: small sweep arc matches the reference circle', () {
      final p = PathData.parseSvg('M0 0 A100 100 0 0 1 100 0');
      const c = Vec2(50, 86.60254037844386);
      final pts = flat(p);
      for (final q in pts) {
        expect(q.distanceTo(c), closeTo(100, 0.1));
        expect(q.y, lessThanOrEqualTo(1e-6));
      }
      final top = pts.map((q) => q.y).reduce(math.min);
      expect(top, closeTo(86.60254037844386 - 100, 0.06));
      expect(p.commands.last.end, near(const Vec2(100, 0)));
    });

    test('A: large arc and the other sweep', () {
      const cUp = Vec2(50, -86.60254037844386);
      final large = flat(PathData.parseSvg('M0 0 A100 100 0 1 1 100 0'));
      for (final q in large) {
        expect(q.distanceTo(cUp), closeTo(100, 0.1));
      }
      expect(large.map((q) => q.y).reduce(math.min), closeTo(-186.6, 0.1));

      final down = flat(PathData.parseSvg('M0 0 A100 100 0 0 0 100 0'));
      for (final q in down) {
        expect(q.distanceTo(cUp), closeTo(100, 0.1));
        expect(q.y, greaterThanOrEqualTo(-1e-6));
      }
    });

    test(
      'A: relative, compact flags, rotation, radius scaling, degenerate',
      () {
        expect(
          PathData.parseSvg('M0 0 a100 100 0 0 1 100 0'),
          PathData.parseSvg('M0 0 A100 100 0 0 1 100 0'),
        );
        expect(
          PathData.parseSvg('M0 0 A100,100,0,0110,0'),
          PathData.parseSvg('M0 0 A100 100 0 0 1 10 0'),
        );
        final half = flat(PathData.parseSvg('M0 0 A1 1 0 0 1 100 0'));
        for (final q in half) {
          expect(q.distanceTo(const Vec2(50, 0)), closeTo(50, 0.1));
        }
        final rot = flat(PathData.parseSvg('M0 0 A60 30 45 0 1 50 50'));
        expect(rot.first, near(Vec2.zero, 1e-9));
        expect(rot.last, near(const Vec2(50, 50), 1e-9));
        expect(
          PathData.parseSvg('M0 0 A0 10 0 0 1 10 10'),
          PathData.parseSvg('M0 0 L10 10'),
        );
        expect(
          PathData.parseSvg('M5 5 A10 10 0 0 1 5 5').commands,
          hasLength(1),
        );
      },
    );

    test('keeps what parsed before a syntax error', () {
      expect(
        PathData.parseSvg('M0 0 L10 10 L20 x 30 30'),
        PathData.parseSvg('M0 0 L10 10'),
      );
      expect(PathData.parseSvg('garbage'), PathData.empty);
      expect(PathData.parseSvg(''), PathData.empty);
    });
  });

  group('toSvg', () {
    test('formats compactly', () {
      final p = PathData.parseSvg('M0 0 L10.5 -0.001 Q1 2 3 4 C1 2 3 4 5 6 Z');
      expect(p.toSvg(), 'M0 0 L10.5 0 Q1 2 3 4 C1 2 3 4 5 6 Z');
    });

    test('parseSvg(toSvg()) round trip within the print precision', () {
      final random = math.Random(3);
      double r() => (random.nextDouble() - 0.5) * 2000;
      for (var i = 0; i < 50; i++) {
        final p = PathData.build((b) {
          b.moveTo(r(), r());
          b.lineTo(r(), r());
          b.quadTo(r(), r(), r(), r());
          b.cubicTo(r(), r(), r(), r(), r(), r());
          b.arcTo(50, 30, 10, true, false, r(), r());
          b.close();
          b.lineTo(r(), r());
        });
        final back = PathData.parseSvg(p.toSvg());
        expect(back.commands.length, p.commands.length);
        for (var k = 0; k < p.commands.length; k++) {
          final a = p.commands[k], b = back.commands[k];
          expect(b.runtimeType, a.runtimeType);
          final pa = _points(a), pb = _points(b);
          for (var j = 0; j < pa.length; j++) {
            expect(pb[j], near(pa[j], 0.005 + 1e-9));
          }
        }
      }
    });
  });
}

List<Vec2> _points(PathCommand c) => switch (c) {
  MoveTo(:final p) => [p],
  LineTo(:final p) => [p],
  QuadTo(:final c, :final p) => [c, p],
  CubicTo(:final c1, :final c2, :final p) => [c1, c2, p],
  ClosePath() => [],
};
