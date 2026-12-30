import 'dart:math';

import 'package:test/test.dart';

import 'support.dart';

Vec2 _forBoxReference(
  Vec2 p, {
  required double x,
  required double y,
  required double w,
  required double h,
  required double deg,
  required bool flipH,
  required bool flipV,
}) {
  var q = Vec2(p.x - w / 2, p.y - h / 2);
  q = Vec2(flipH ? -q.x : q.x, flipV ? -q.y : q.y);
  final r = deg * pi / 180;
  q = Vec2(q.x * cos(r) - q.y * sin(r), q.x * sin(r) + q.y * cos(r));
  return Vec2(q.x + w / 2 + x, q.y + h / 2 + y);
}

void _close(Vec2 a, Vec2 b, double eps, [String reason = '']) {
  expect((a - b).length, lessThan(eps), reason: '$a vs $b $reason');
}

String _num(Random r) {
  final v = (r.nextDouble() * 400 - 200).toStringAsFixed(r.nextInt(3));
  return r.nextInt(8) == 0 ? '${v}e${r.nextInt(2)}' : v;
}

void main() {
  test('Affine2.forBox is translate, rotate, scale; inverse round-trips', () {
    final random = Random(1);
    for (var i = 0; i < 2000; i++) {
      final x = random.nextDouble() * 1000 - 500;
      final y = random.nextDouble() * 1000 - 500;
      final w = random.nextDouble() * 300;
      final h = random.nextDouble() * 300;
      final deg = random.nextInt(5) == 0
          ? 90.0 * (random.nextInt(9) - 4)
          : random.nextDouble() * 1440 - 720;
      final fh = random.nextBool(), fv = random.nextBool();
      final m = Affine2.forBox(
        x: x,
        y: y,
        w: w,
        h: h,
        rotationDegrees: deg,
        flipH: fh,
        flipV: fv,
      );
      final p = Vec2(random.nextDouble() * w, random.nextDouble() * h);
      _close(
        m.apply(p),
        _forBoxReference(
          p,
          x: x,
          y: y,
          w: w,
          h: h,
          deg: deg,
          flipH: fh,
          flipV: fv,
        ),
        1e-9,
      );
      _close(m.apply(Vec2(w / 2, h / 2)), Vec2(x + w / 2, y + h / 2), 1e-9);
      final inv = m.inverted();
      if (w > 0 && h > 0) {
        expect(inv, isNotNull);
        _close(inv!.apply(m.apply(p)), p, 1e-9);
      }
      final r = m.applyToRect(Rect2.fromLTWH(0, 0, w, h));
      for (final c in [Vec2.zero, Vec2(w, 0), Vec2(0, h), Vec2(w, h)]) {
        final q = m.apply(c);
        expect(r.inflate(1e-9).contains(q), isTrue);
      }
      expect(m.determinant.sign, (fh == fv) ? 1 : -1);
    }
  });

  test('PathData.bounds contains the curve and is tight (dense sampling)', () {
    final random = Random(2);
    double c() => random.nextDouble() * 1000 - 500;
    for (var i = 0; i < 500; i++) {
      final p0 = Vec2(c(), c());
      final c1 = Vec2(c(), c());
      final c2 = Vec2(c(), c());
      final p1 = Vec2(c(), c());
      final cubic = random.nextBool();
      final path = PathData.build((b) {
        b.moveTo(p0.x, p0.y);
        if (cubic) {
          b.cubicTo(c1.x, c1.y, c2.x, c2.y, p1.x, p1.y);
        } else {
          b.quadTo(c1.x, c1.y, p1.x, p1.y);
        }
      });
      var l = double.infinity, t = double.infinity;
      var r = -double.infinity, bt = -double.infinity;
      for (var k = 0; k <= 4000; k++) {
        final s = k / 4000, m = 1 - s;
        final q = cubic
            ? p0 * (m * m * m) +
                  c1 * (3 * m * m * s) +
                  c2 * (3 * m * s * s) +
                  p1 * (s * s * s)
            : p0 * (m * m) + c1 * (2 * m * s) + p1 * (s * s);
        l = min(l, q.x);
        t = min(t, q.y);
        r = max(r, q.x);
        bt = max(bt, q.y);
      }
      final b = path.bounds;
      const eps = 1e-6;
      expect(b.left, lessThanOrEqualTo(l + eps));
      expect(b.top, lessThanOrEqualTo(t + eps));
      expect(b.right, greaterThanOrEqualTo(r - eps));
      expect(b.bottom, greaterThanOrEqualTo(bt - eps));
      expect(b.left, greaterThan(l - 0.05));
      expect(b.top, greaterThan(t - 0.05));
      expect(b.right, lessThan(r + 0.05));
      expect(b.bottom, lessThan(bt + 0.05));
      for (final poly in path.flatten()) {
        for (final v in poly.points) {
          expect(b.inflate(1e-9).contains(v), isTrue);
        }
      }
    }
  });

  test(
    'contains on ellipses and rotated rects matches the analytic answer',
    () {
      final random = Random(3);
      for (var i = 0; i < 200; i++) {
        final rect = Rect2.fromLTWH(
          random.nextDouble() * 100,
          random.nextDouble() * 100,
          20 + random.nextDouble() * 200,
          20 + random.nextDouble() * 200,
        );
        final ell = PathData.ellipse(rect);
        final m = Affine2.forBox(
          x: rect.left,
          y: rect.top,
          w: rect.width,
          h: rect.height,
          rotationDegrees: random.nextDouble() * 360,
        );
        final rotRect = PathData.rect(
          Rect2.fromLTWH(0, 0, rect.width, rect.height),
        ).transformed(m);
        final inv = m.inverted()!;
        for (var k = 0; k < 50; k++) {
          final p = Vec2(
            rect.left - 50 + random.nextDouble() * (rect.width + 100),
            rect.top - 50 + random.nextDouble() * (rect.height + 100),
          );
          final u = (p.x - rect.center.x) / (rect.width / 2);
          final v = (p.y - rect.center.y) / (rect.height / 2);
          final e = u * u + v * v;
          if ((e - 1).abs() > 0.05) {
            expect(ell.contains(p), e < 1, reason: '$p in $rect');
          }
          final lp = inv.apply(p);
          final margin = min(
            min(lp.x.abs(), (lp.x - rect.width).abs()),
            min(lp.y.abs(), (lp.y - rect.height).abs()),
          );
          if (margin > 1e-6) {
            final inside =
                lp.x > 0 && lp.x < rect.width && lp.y > 0 && lp.y < rect.height;
            expect(rotRect.contains(p), inside);
          }
        }
      }
    },
  );

  test('intersectSegment hits lie on both, ordered from a; convex parity', () {
    final random = Random(4);
    for (var i = 0; i < 300; i++) {
      final n = 3 + random.nextInt(6);
      final cx = random.nextDouble() * 100, cy = random.nextDouble() * 100;
      final poly = PathData.polygon([
        for (var k = 0; k < n; k++)
          Vec2(
            cx + 50 * cos(2 * pi * k / n + 0.1),
            cy + 50 * sin(2 * pi * k / n + 0.1),
          ),
      ]);
      final ang = random.nextDouble() * 2 * pi;
      final a = Vec2(cx + 120 * cos(ang), cy + 120 * sin(ang));
      final b = Vec2(
        cx + 120 * cos(ang + pi + random.nextDouble() - 0.5),
        cy + 120 * sin(ang + pi + random.nextDouble() - 0.5),
      );
      final hits = poly.intersectSegment(a, b);
      expect(hits.length, isNot(1), reason: 'convex polygon, ends outside');
      var last = -1.0;
      for (final h in hits) {
        expect(poly.nearestPoint(h).distance, lessThan(1e-6));
        final along = (h - a).length;
        expect(along, greaterThanOrEqualTo(last));
        last = along;
        final ab = b - a;
        expect(ab.cross(h - a).abs() / ab.length, lessThan(1e-6));
      }
    }
  });

  test('parseSvg on random (non-extreme) garbage never throws; toSvg round '
      'trip; measurements work', () {
    final random = Random(5);
    const letters = 'MmLlHhVvCcSsQqTtAaZz';
    for (var i = 0; i < 3000; i++) {
      final sb = StringBuffer();
      for (var k = 0; k < random.nextInt(25); k++) {
        switch (random.nextInt(6)) {
          case 0:
            sb.write(letters[random.nextInt(letters.length)]);
          case 1:
            sb.write(' ');
          case 2:
            sb.write(',');
          case 3:
            sb.write(random.nextBool() ? '0' : '1');
          default:
            sb.write(_num(random));
        }
        if (random.nextInt(5) == 0) sb.write(' ');
      }
      final d = sb.toString();
      late PathData p;
      expect(() => p = PathData.parseSvg(d), returnsNormally, reason: d);
      final back = PathData.parseSvg(p.toSvg(precision: 9));
      expect(back.commands.length, p.commands.length, reason: d);
      for (var k = 0; k < p.commands.length; k++) {
        final c1 = p.commands[k], c2 = back.commands[k];
        expect(c2.runtimeType, c1.runtimeType, reason: d);
        if (c1.end != null) _close(c1.end!, c2.end!, 1e-6, d);
      }
      expect(
        () {
          p.bounds;
          p.flatten();
          p.contains(const Vec2(1, 1));
          p.nearestPoint(const Vec2(3, -2));
          p.intersectSegment(const Vec2(-300, -300), const Vec2(300, 300));
        },
        returnsNormally,
        reason: d,
      );
    }
  });

  test('arcs: every flattened point lies on the circle; sweep and size flags '
      'pick the right arc', () {
    final h = sqrt(75);
    for (final large in [false, true]) {
      for (final sweep in [false, true]) {
        final path = PathData.parseSvg(
          'M0 0 A10 10 0 ${large ? 1 : 0} ${sweep ? 1 : 0} 10 0',
        );
        final pts = path.flatten(tolerance: 0.01).single.points;
        var area = 0.0;
        for (var k = 0; k + 1 < pts.length; k++) {
          area += pts[k].cross(pts[k + 1]);
        }
        area += pts.last.cross(pts.first);
        expect(area > 0, sweep, reason: 'large $large sweep $sweep');
        final centreY = (large == sweep) ? -h : h;
        for (final q in pts) {
          expect(
            q.distanceTo(Vec2(5, centreY)),
            closeTo(10, 0.02),
            reason: 'large $large sweep $sweep',
          );
        }
        final span = path.bounds.height;
        expect(span > 10, large, reason: 'large $large sweep $sweep');
      }
    }
  });
}
