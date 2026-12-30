import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

Matcher near(Vec2 v, [double eps = 1e-9]) => predicate<Vec2>(
  (p) => (p.x - v.x).abs() <= eps && (p.y - v.y).abs() <= eps,
  'near $v',
);

void main() {
  group('bounds', () {
    test('exact for a cubic with interior extrema', () {
      final p = PathData.build((b) {
        b.moveTo(0, 0);
        b.cubicTo(0, 100, 100, 100, 100, 0);
      });
      expect(p.bounds, const Rect2.fromLTRB(0, 0, 100, 75));
      final q = PathData.build((b) {
        b.moveTo(0, 0);
        b.cubicTo(100, 0, 100, 100, 0, 100);
      });
      expect(q.bounds, const Rect2.fromLTRB(0, 0, 75, 100));
    });

    test('exact for a quadratic and ignores control points', () {
      final p = PathData.build((b) {
        b.moveTo(0, 0);
        b.quadTo(50, 100, 100, 0);
      });
      expect(p.bounds, const Rect2.fromLTRB(0, 0, 100, 50));
    });

    test('empty and lone moveTo', () {
      expect(PathData.empty.bounds, Rect2.zero);
      final p = PathData.build((b) {
        b.moveTo(-100, -100);
        b.moveTo(0, 0);
        b.lineTo(10, 10);
      });
      expect(p.bounds, const Rect2.fromLTRB(0, 0, 10, 10));
    });

    test('ellipse bounds are its rect', () {
      final e = PathData.ellipse(const Rect2.fromLTWH(10, 20, 40, 30));
      final b = e.bounds;
      expect(b.left, closeTo(10, 1e-9));
      expect(b.top, closeTo(20, 1e-9));
      expect(b.right, closeTo(50, 1e-9));
      expect(b.bottom, closeTo(50, 1e-9));
    });
  });

  group('contains', () {
    test('rect', () {
      final r = PathData.rect(const Rect2.fromLTWH(0, 0, 100, 50));
      expect(r.contains(const Vec2(50, 25)), isTrue);
      expect(r.contains(const Vec2(1, 1)), isTrue);
      expect(r.contains(const Vec2(150, 25)), isFalse);
      expect(r.contains(const Vec2(50, -1)), isFalse);
    });

    test('ellipse', () {
      final e = PathData.ellipse(const Rect2.fromLTWH(0, 0, 100, 50));
      expect(e.contains(const Vec2(50, 25)), isTrue);
      expect(e.contains(const Vec2(97, 25)), isTrue);
      expect(e.contains(const Vec2(3, 3)), isFalse);
      expect(e.contains(const Vec2(95, 45)), isFalse);
    });

    test('self-overlapping polygon uses non-zero winding', () {
      final pts = [
        for (var i = 0; i < 5; i++)
          Vec2(
            100 + 100 * math.cos(-math.pi / 2 + i * 4 * math.pi / 5),
            100 + 100 * math.sin(-math.pi / 2 + i * 4 * math.pi / 5),
          ),
      ];
      final star = PathData.polygon(pts);
      expect(star.contains(const Vec2(100, 100)), isTrue);
      expect(star.contains(const Vec2(100, 20)), isTrue);
      expect(star.contains(const Vec2(10, 10)), isFalse);
      expect(star.contains(const Vec2(100, 195)), isFalse);
    });

    test('open subpaths are closed implicitly', () {
      final tri = PathData.polygon(const [
        Vec2(0, 0),
        Vec2(100, 0),
        Vec2(0, 100),
      ], closed: false);
      expect(tri.contains(const Vec2(10, 10)), isTrue);
    });
  });

  group('intersectSegment', () {
    final rect = PathData.rect(const Rect2.fromLTWH(0, 0, 100, 100));

    test('ordered from a', () {
      expect(rect.intersectSegment(const Vec2(-50, 50), const Vec2(150, 50)), [
        near(const Vec2(0, 50)),
        near(const Vec2(100, 50)),
      ]);
      expect(rect.intersectSegment(const Vec2(150, 50), const Vec2(-50, 50)), [
        near(const Vec2(100, 50)),
        near(const Vec2(0, 50)),
      ]);
    });

    test('a shared vertex is reported once; misses are empty', () {
      expect(rect.intersectSegment(const Vec2(-10, -10), const Vec2(50, 50)), [
        near(Vec2.zero),
      ]);
      expect(
        rect.intersectSegment(const Vec2(200, 0), const Vec2(300, 0)),
        isEmpty,
      );
    });

    test('curves (within the flattening tolerance)', () {
      final circle = PathData.ellipse(const Rect2.fromLTWH(-50, -50, 100, 100));
      final hits = circle.intersectSegment(
        const Vec2(-100, 0),
        const Vec2(100, 0),
      );
      expect(hits, hasLength(2));
      expect(hits[0], near(const Vec2(-50, 0), 0.25));
      expect(hits[1], near(const Vec2(50, 0), 0.25));
    });

    test('open subpaths get no closing edge', () {
      final l = PathData.polygon(const [
        Vec2(0, 0),
        Vec2(100, 0),
        Vec2(100, 100),
      ], closed: false);
      expect(
        l.intersectSegment(const Vec2(0, 50), const Vec2(60, 50)),
        isEmpty,
      );
    });
  });

  group('nearestPoint and flatten', () {
    test('nearest point on a rect', () {
      final r = PathData.rect(const Rect2.fromLTWH(0, 0, 100, 100));
      final n = r.nearestPoint(const Vec2(50, -10));
      expect(n.point, near(const Vec2(50, 0)));
      expect(n.distance, closeTo(10, 1e-9));
      expect(PathData.empty.nearestPoint(Vec2.zero).distance, double.infinity);
    });

    test('flatten honours the tolerance and caches the default', () {
      final c = PathData.ellipse(const Rect2.fromLTWH(-100, -100, 200, 200));
      final lines = c.flatten();
      expect(identical(lines, c.flatten()), isTrue);
      expect(lines, hasLength(1));
      expect(lines.single.closed, isTrue);
      for (final p in lines.single.points) {
        expect(p.length, closeTo(100, 0.3));
      }
      final fine = c.flatten(tolerance: 0.01);
      expect(
        fine.single.points.length,
        greaterThan(lines.single.points.length),
      );
      expect(lines.single.length, closeTo(2 * math.pi * 100, 1));
    });

    test('rounded rect clamps the radius', () {
      final r = PathData.roundedRect(const Rect2.fromLTWH(0, 0, 100, 20), 50);
      expect(r.bounds.width, closeTo(100, 1e-9));
      expect(r.bounds.height, closeTo(20, 1e-9));
      expect(r.contains(const Vec2(50, 10)), isTrue);
      expect(r.contains(const Vec2(0.5, 0.5)), isFalse);
      expect(
        PathData.roundedRect(const Rect2.fromLTWH(0, 0, 10, 10), 0),
        PathData.rect(const Rect2.fromLTWH(0, 0, 10, 10)),
      );
    });

    test('transformed maps every point', () {
      final r = PathData.rect(const Rect2.fromLTWH(0, 0, 10, 10));
      final t = r.transformed(Affine2.translation(5, 5));
      expect(t.bounds, const Rect2.fromLTRB(5, 5, 15, 15));
    });
  });

  group('PathBuilder', () {
    test('drawing without moveTo starts at the origin; after close it '
        're-opens at the subpath start', () {
      final p = PathData.build((b) {
        b.lineTo(10, 0);
        b.lineTo(10, 10);
        b.close();
        b.lineTo(5, 5);
      });
      expect(p.commands, const [
        MoveTo(Vec2.zero),
        LineTo(Vec2(10, 0)),
        LineTo(Vec2(10, 10)),
        ClosePath(),
        MoveTo(Vec2.zero),
        LineTo(Vec2(5, 5)),
      ]);
    });

    test('addPath copies commands', () {
      final a = PathData.rect(const Rect2.fromLTWH(0, 0, 1, 1));
      expect(PathData.build((b) => b.addPath(a)), a);
    });
  });

  group('extreme data never throws', () {
    const inf = double.infinity;
    final broken = PathData(
      List.unmodifiable(<PathCommand>[
        const MoveTo(Vec2(0, 0)),
        const LineTo(Vec2(10, 0)),
        const LineTo(Vec2(inf, 5)),
        const CubicTo(Vec2(double.nan, 0), Vec2(0, 0), Vec2(10, 10)),
        const LineTo(Vec2(0, 10)),
        const ClosePath(),
      ]),
    );

    test('non-finite commands are ignored by every measurement', () {
      expect(broken.bounds, const Rect2.fromLTRB(0, 0, 10, 10));
      expect(broken.flatten().single.points, const [
        Vec2(0, 0),
        Vec2(10, 0),
        Vec2(0, 10),
      ]);
      expect(broken.contains(const Vec2(2, 2)), isTrue);
      expect(
        broken.nearestPoint(const Vec2(5, -1)).point,
        near(const Vec2(5, 0)),
      );
      expect(
        broken.intersectSegment(const Vec2(-1, 5), const Vec2(20, 5)),
        hasLength(2),
      );
    });

    test('nothing finite left: empty answers', () {
      final none = PathData(
        List.unmodifiable(<PathCommand>[
          const MoveTo(Vec2(inf, 0)),
          const LineTo(Vec2(0, inf)),
        ]),
      );
      expect(none.bounds, Rect2.zero);
      expect(none.contains(Vec2.zero), isFalse);
      final nearest = none.nearestPoint(const Vec2(1, 1));
      expect(nearest.point, const Vec2(1, 1));
      expect(nearest.distance, inf);
      expect(none.intersectSegment(Vec2.zero, const Vec2(1, 1)), isEmpty);
    });

    test('huge finite curves are capped and measurable', () {
      final huge = PathData.parseSvg('M0 0 Q1e300 1e300 10 10 Z');
      expect(huge.flatten().single.points.length, lessThanOrEqualTo(4098));
      expect(() => huge.contains(const Vec2(1, 1)), returnsNormally);
      expect(() => huge.bounds, returnsNormally);
      for (final hit in huge.intersectSegment(
        const Vec2(-5, 5),
        const Vec2(20, 5),
      )) {
        expect(hit.x.isFinite && hit.y.isFinite, isTrue);
      }
    });

    test('parseSvg stops at a number out of range', () {
      expect(PathData.parseSvg('M0 0 L5 5 L1e999 0').commands, hasLength(2));
      expect(PathData.parseSvg('M1e308 0 l1e308 0').commands, hasLength(1));
    });

    test('toSvg never prints exponents', () {
      for (final v in [1e21, -2.5e30, 1.7976931348623157e308, 123456.5]) {
        final svg = PathData.polygon([Vec2.zero, Vec2(v, 1)]).toSvg();
        expect(svg, isNot(contains('e')), reason: svg);
        final back = PathData.parseSvg(svg).commands[1] as LineTo;
        expect(back.p.x, v);
      }
    });
  });
}
