import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

Matcher near(Vec2 v, [double eps = 1e-9]) => predicate<Vec2>(
  (p) => (p.x - v.x).abs() <= eps && (p.y - v.y).abs() <= eps,
  'near $v',
);

void main() {
  const x = 10.0, y = 20.0, w = 100.0, h = 50.0;
  const corners = [Vec2(0, 0), Vec2(100, 0), Vec2(100, 50), Vec2(0, 50)];

  List<Vec2> mapped(Affine2 m) => [for (final c in corners) m.apply(c)];

  group('Affine2.forBox', () {
    test('rotation 0 is a translation', () {
      final m = Affine2.forBox(x: x, y: y, w: w, h: h);
      expect(mapped(m), [
        near(const Vec2(10, 20)),
        near(const Vec2(110, 20)),
        near(const Vec2(110, 70)),
        near(const Vec2(10, 70)),
      ]);
    });

    test('rotation 90 turns clockwise about the centre (exact)', () {
      final m = Affine2.forBox(x: x, y: y, w: w, h: h, rotationDegrees: 90);
      expect(mapped(m), [
        const Vec2(85, -5),
        const Vec2(85, 95),
        const Vec2(35, 95),
        const Vec2(35, -5),
      ]);
    });

    test('rotation 37', () {
      final m = Affine2.forBox(x: x, y: y, w: w, h: h, rotationDegrees: 37);
      const c = 0.7986355100472928, s = 0.6018150231520483;
      expect(mapped(m), [
        near(const Vec2(60 + (-50 * c - -25 * s), 45 + (-50 * s + -25 * c))),
        near(const Vec2(60 + (50 * c - -25 * s), 45 + (50 * s + -25 * c))),
        near(const Vec2(60 + (50 * c - 25 * s), 45 + (50 * s + 25 * c))),
        near(const Vec2(60 + (-50 * c - 25 * s), 45 + (-50 * s + 25 * c))),
      ]);
      expect(m.apply(const Vec2(50, 25)), near(const Vec2(60, 45)));
    });

    test('flipH mirrors about the vertical centre line', () {
      final m = Affine2.forBox(x: x, y: y, w: w, h: h, flipH: true);
      expect(mapped(m), [
        near(const Vec2(110, 20)),
        near(const Vec2(10, 20)),
        near(const Vec2(10, 70)),
        near(const Vec2(110, 70)),
      ]);
    });

    test('flipV mirrors about the horizontal centre line', () {
      final m = Affine2.forBox(x: x, y: y, w: w, h: h, flipV: true);
      expect(mapped(m), [
        near(const Vec2(10, 70)),
        near(const Vec2(110, 70)),
        near(const Vec2(110, 20)),
        near(const Vec2(10, 20)),
      ]);
    });

    test('flip is applied before rotation', () {
      final m = Affine2.forBox(
        x: x,
        y: y,
        w: w,
        h: h,
        rotationDegrees: 90,
        flipH: true,
      );
      expect(m.apply(Vec2.zero), near(const Vec2(85, 95)));
    });
  });

  group('Affine2', () {
    test('then applies this first', () {
      final t = Affine2.translation(10, 0);
      final r = Affine2.rotationRadians(math.pi / 2);
      expect(t.then(r).apply(Vec2.zero), near(const Vec2(0, 10)));
      expect(r.then(t).apply(Vec2.zero), near(const Vec2(10, 0)));
    });

    test('inverted round trip', () {
      final m = Affine2.forBox(
        x: -7,
        y: 3,
        w: 40,
        h: 13,
        rotationDegrees: 23,
        flipV: true,
      ).then(Affine2.scale(2, 0.5));
      final inv = m.inverted()!;
      for (final p in const [Vec2(0, 0), Vec2(3, -9), Vec2(100, 42)]) {
        expect(inv.apply(m.apply(p)), near(p, 1e-9));
        expect(m.apply(inv.apply(p)), near(p, 1e-9));
      }
      final id = m.then(inv);
      expect(id.apply(const Vec2(5, 6)), near(const Vec2(5, 6), 1e-9));
    });

    test('singular has no inverse', () {
      expect(Affine2.scale(0, 1).inverted(), isNull);
    });

    test('applyVector ignores translation; applyToRect bounds', () {
      final m = Affine2.translation(5, 5);
      expect(m.applyVector(const Vec2(1, 2)), const Vec2(1, 2));
      final r = Affine2.rotationRadians(
        math.pi / 4,
      ).applyToRect(const Rect2.fromLTWH(0, 0, 10, 10));
      expect(r.width, closeTo(10 * math.sqrt2, 1e-9));
      expect(r.height, closeTo(10 * math.sqrt2, 1e-9));
    });
  });

  group('Vec2 and Rect2', () {
    test('vector basics', () {
      const a = Vec2(3, 4);
      expect(a.length, 5);
      expect(a.normalized(), near(const Vec2(0.6, 0.8)));
      expect(Vec2.zero.normalized(), Vec2.zero);
      expect(a.perpendicular(), const Vec2(-4, 3));
      expect(a.dot(const Vec2(1, 0)), 3);
      expect(const Vec2(1, 0).cross(const Vec2(0, 1)), 1);
      expect(
        const Vec2(1, 0).rotatedRadians(math.pi / 2),
        near(const Vec2(0, 1)),
      );
      expect(a.lerp(Vec2.zero, 0.5), const Vec2(1.5, 2));
      expect(-a + a * 2 - a / 1, Vec2.zero);
    });

    test('rect basics', () {
      const r = Rect2.fromLTWH(0, 0, 10, 20);
      expect(r.contains(const Vec2(10, 20)), isTrue);
      expect(r.contains(const Vec2(10.01, 20)), isFalse);
      expect(r.center, const Vec2(5, 10));
      expect(r.size, const Vec2(10, 20));
      expect(r.isEmpty, isFalse);
      expect(const Rect2.fromLTWH(0, 0, 0, 5).isEmpty, isTrue);
      expect(r.containsRect(const Rect2.fromLTWH(1, 1, 2, 2)), isTrue);
      expect(r.overlaps(const Rect2.fromLTWH(10, 20, 5, 5)), isTrue);
      expect(r.overlaps(const Rect2.fromLTWH(11, 0, 5, 5)), isFalse);
      expect(
        r.union(const Rect2.fromLTWH(-5, 5, 1, 1)),
        const Rect2.fromLTRB(-5, 0, 10, 20),
      );
      expect(
        r.intersection(const Rect2.fromLTWH(5, 5, 100, 100)),
        const Rect2.fromLTRB(5, 5, 10, 20),
      );
      expect(r.intersection(const Rect2.fromLTWH(50, 50, 1, 1)), isNull);
      expect(r.inflate(1), const Rect2.fromLTRB(-1, -1, 11, 21));
      expect(r.translate(const Vec2(1, 2)), const Rect2.fromLTRB(1, 2, 11, 22));
      expect(
        Rect2.fromPoints(const [Vec2(3, 1), Vec2(-1, 4)]),
        const Rect2.fromLTRB(-1, 1, 3, 4),
      );
      expect(() => Rect2.fromPoints(const []), throwsArgumentError);
      expect(
        Rect2.fromCenter(const Vec2(5, 5), 4, 2),
        const Rect2.fromLTRB(3, 4, 7, 6),
      );
    });
  });
}
