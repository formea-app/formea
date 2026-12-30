library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

List<Vec2> _along(List<Vec2> corners) => [
  for (var i = 0; i < corners.length; i++)
    for (
      var d = 0.0;
      d < corners[i].distanceTo(corners[(i + 1) % corners.length]);
      d += 2
    )
      corners[i].lerp(
        corners[(i + 1) % corners.length],
        d / corners[i].distanceTo(corners[(i + 1) % corners.length]),
      ),
];

List<Vec2> _ellipse(double w, double h) => [
  for (var i = 0; i < 240; i++)
    Vec2(
      w / 2 * math.cos(i * math.pi / 120),
      h / 2 * math.sin(i * math.pi / 120),
    ),
];

List<Vec2> _turn(List<Vec2> p, double degrees) {
  final c = math.cos(degrees * math.pi / 180);
  final s = math.sin(degrees * math.pi / 180);
  return [for (final q in p) Vec2(q.x * c - q.y * s, q.x * s + q.y * c)];
}

List<Vec2> _byHand(List<Vec2> ring, math.Random r, {double tilt = 7}) {
  final n = ring.length;
  final start = r.nextInt(n);
  final back = r.nextBool();
  final over = (n * (r.nextDouble() * 0.12 - 0.04)).round();
  var p = [
    for (var i = 0; i < n + over; i++) ring[(start + (back ? -i : i)) % n],
  ];
  final reach = math.max(1, n ~/ 60);
  p = [
    for (var i = 0; i < p.length; i++)
      () {
        var sum = Vec2.zero;
        var count = 0;
        for (var k = i - reach; k <= i + reach; k++) {
          if (k < 0 || k >= p.length) continue;
          sum += p[k];
          count++;
        }
        return sum / count.toDouble();
      }(),
  ];
  final size = Rect2.fromPoints(ring);
  final wobble = 0.018 * math.min(size.width, size.height);
  final a = r.nextDouble() * 7, b = r.nextDouble() * 7;
  final at = Vec2(r.nextDouble() * 900, r.nextDouble() * 900);
  p = [
    for (var i = 0; i < p.length; i++)
      p[i] +
          Vec2(
            wobble * (math.sin(a + i * 9 / n) + math.sin(b + i * 17 / n)) +
                (r.nextDouble() - 0.5),
            wobble * (math.cos(b + i * 11 / n) + math.sin(a + i * 23 / n)) +
                (r.nextDouble() - 0.5),
          ),
  ];
  return [for (final q in _turn(p, (r.nextDouble() * 2 - 1) * tilt)) q + at];
}

InkOutline _read(List<Vec2> stroke, String why) {
  final f = readInkFigure(stroke);
  expect(f, isA<InkOutline>(), reason: why);
  return f! as InkOutline;
}

void main() {
  final ring = <InkOutlineKind, List<Vec2> Function(double w, double h)>{
    InkOutlineKind.rect: (w, h) => _along([
      Vec2(-w / 2, -h / 2),
      Vec2(w / 2, -h / 2),
      Vec2(w / 2, h / 2),
      Vec2(-w / 2, h / 2),
    ]),
    InkOutlineKind.ellipse: _ellipse,
    InkOutlineKind.diamond: (w, h) => _along([
      Vec2(0, -h / 2),
      Vec2(w / 2, 0),
      Vec2(0, h / 2),
      Vec2(-w / 2, 0),
    ]),
    InkOutlineKind.triangle: (w, h) =>
        _along([Vec2(0, -h / 2), Vec2(w / 2, h / 2), Vec2(-w / 2, h / 2)]),
  };

  for (final MapEntry(key: kind, value: draw) in ring.entries) {
    test('a rough ${kind.name} is read as one, whatever its proportions', () {
      final r = math.Random(kind.index + 1);
      var missed = 0;
      const tries = 400;
      for (var i = 0; i < tries; i++) {
        final w = 80 + r.nextDouble() * 220;
        final h = w * (0.5 + r.nextDouble());
        final stroke = _byHand(draw(w, h), r);
        final f = readInkFigure(stroke);
        if (f == null) {
          missed++;
          continue;
        }
        final why = 'try $i: ${w.round()} × ${h.round()} read as $f';
        expect(f, isA<InkOutline>(), reason: why);
        final o = f as InkOutline;
        expect(o.kind, kind, reason: why);
        expect(o.rotation, 0, reason: why);
        expect(o.w, closeTo(w, 0.16 * w), reason: why);
        expect(o.h, closeTo(h, 0.16 * h), reason: why);
        final drawn = Rect2.fromPoints(stroke);
        expect(o.center.distanceTo(drawn.center), lessThan(0.1 * w + 4));
      }
      expect(missed / tries, lessThan(0.04), reason: 'missed $missed');
    });
  }

  test('nearly square and nearly round come out square and round', () {
    final r = math.Random(5);
    final square = _read(
      _byHand(ring[InkOutlineKind.rect]!(150, 146), r, tilt: 3),
      'square',
    );
    expect(square.w, square.h);
    final round = _read(_byHand(_ellipse(150, 144), r, tilt: 3), 'round');
    expect(round.w, round.h);
  });

  test('a figure drawn at an angle keeps its angle', () {
    final r = math.Random(6);
    final rect = _read(
      _byHand(_turn(ring[InkOutlineKind.rect]!(220, 100), 28), r, tilt: 0),
      'rect at 28°',
    );
    expect(rect.kind, InkOutlineKind.rect);
    expect(rect.rotation, closeTo(28, 4));
    expect(rect.w, closeTo(220, 20));
    final oval = _read(
      _byHand(_turn(_ellipse(220, 100), -35), r, tilt: 0),
      'ellipse at -35°',
    );
    expect(oval.kind, InkOutlineKind.ellipse);
    expect(oval.rotation, closeTo(-35, 4));
  });

  group('triangles', () {
    InkOutline triangle(List<Vec2> corners, [int seed = 7]) {
      final f = _read(
        _byHand(_along(corners), math.Random(seed), tilt: 2),
        '$corners',
      );
      expect(f.kind, InkOutlineKind.triangle);
      return f;
    }

    test('standing on the tip', () {
      final f = triangle(const [Vec2(0, 0), Vec2(200, 0), Vec2(100, 160)]);
      expect(f.pointsDown, isTrue);
      expect(f.rotation, 0);
      expect(f.apex, 0.5);
    });

    test('with a right angle', () {
      final f = triangle(const [Vec2(0, 0), Vec2(200, 160), Vec2(0, 160)]);
      expect(f.pointsDown, isFalse);
      expect(f.rotation, 0);
      expect(f.apex, 0);
    });

    test('leaning to a side', () {
      final f = triangle(const [Vec2(60, 0), Vec2(220, 150), Vec2(0, 150)]);
      expect(f.rotation, 0);
      expect(f.apex, closeTo(60 / 220, 0.08));
    });

    test('pointing right stands on its upright side', () {
      final f = triangle(const [Vec2(0, 0), Vec2(170, 100), Vec2(0, 200)]);
      expect(f.rotation.abs(), 90);
      final tip = outlinePointsOf(f).reduce((a, b) => a.x > b.x ? a : b);
      final others = outlinePointsOf(f).where((p) => p != tip).toList();
      expect(tip.x - others[0].x, closeTo(170, 20));
      expect(tip.y, closeTo((others[0].y + others[1].y) / 2, 15));
    });
  });

  group('lines', () {
    List<Vec2> rough(Vec2 a, Vec2 b, int seed) {
      final r = math.Random(seed);
      final phase = r.nextDouble() * 7;
      final n = (b - a) / a.distanceTo(b);
      return [
        for (var i = 0; i <= 60; i++)
          a.lerp(b, i / 60) +
              Vec2(-n.y, n.x) *
                  (0.018 * a.distanceTo(b) * math.sin(phase + i / 11) +
                      r.nextDouble() -
                      0.5),
      ];
    }

    test('a rough one is straight between its ends', () {
      for (var seed = 0; seed < 100; seed++) {
        final angle = seed * 0.37;
        final b = Vec2(200 * math.cos(angle), 200 * math.sin(angle));
        final f = readInkFigure(rough(Vec2.zero, b, seed));
        expect(f, isA<InkLine>(), reason: 'seed $seed');
        final l = f! as InkLine;
        expect(l.from.distanceTo(Vec2.zero), lessThan(12));
        expect(l.to.distanceTo(b), lessThan(12));
      }
    });

    test('nearly level is level, nearly upright is upright', () {
      final level = readInkFigure(rough(Vec2.zero, const Vec2(240, 8), 1));
      expect((level! as InkLine).from.y, (level as InkLine).to.y);
      final up = readInkFigure(rough(Vec2.zero, const Vec2(6, -240), 2));
      expect((up! as InkLine).from.x, (up as InkLine).to.x);
      final slope = readInkFigure(rough(Vec2.zero, const Vec2(240, 60), 3));
      expect((slope! as InkLine).to.y, greaterThan(40));
    });
  });

  group('what is not a figure stays ink', () {
    List<Vec2> curve(
      Vec2 Function(double t) at, {
      double from = 0,
      double to = 1,
    }) => [for (var i = 0; i <= 120; i++) at(from + (to - from) * i / 120)];
    const tau = 2 * math.pi;
    final drawings = <String, List<Vec2>>{
      'an arc': curve(
        (t) => Vec2(100 * math.cos(t * tau), 100 * math.sin(t * tau)),
        to: 0.4,
      ),
      'a c': curve(
        (t) => Vec2(100 * math.cos(t * tau), 100 * math.sin(t * tau)),
        from: 0.12,
        to: 0.88,
      ),
      'an s': curve((t) => Vec2(60 * math.sin(t * tau), 200 * t)),
      'a wave': curve((t) => Vec2(300 * t, 14 * math.sin(3 * t * tau))),
      'an eight': curve(
        (t) => Vec2(60 * math.sin(2 * t * tau), 100 * math.cos(t * tau)),
      ),
      'a spiral': curve(
        (t) => Vec2(
          100 * t * math.cos(3 * t * tau),
          100 * t * math.sin(3 * t * tau),
        ),
      ),
      'a six': curve(
        (t) => t < 0.35
            ? Vec2(40 - 200 * t, -180 + 480 * t)
            : Vec2(
                20 + 50 * math.cos(math.pi + (t - 0.35) / 0.65 * tau),
                -5 + 50 * math.sin(math.pi - (t - 0.35) / 0.65 * tau),
              ),
      ),
      'a star': [
        for (var i = 0; i <= 5; i++)
          Vec2(
            100 * math.sin(i * 0.8 * math.pi),
            -100 * math.cos(i * 0.8 * math.pi),
          ),
      ],
      'a tick': const [Vec2(0, 60), Vec2(40, 100), Vec2(120, 0)],
      'an l shape': const [Vec2(0, 0), Vec2(0, 150), Vec2(110, 150)],
      'an arrow in one stroke': const [
        Vec2(0, 0),
        Vec2(200, 0),
        Vec2(170, -25),
        Vec2(200, 0),
        Vec2(170, 25),
      ],
      'a scribble': curve(
        (t) => Vec2(200 * t, 50 * (((t * 16) % 2) - 1).abs()),
      ),
      'a narrow loop': curve(
        (t) => Vec2(8 * math.cos(t * tau), 100 * math.sin(t * tau)),
      ),
      'a heart': curve((t) {
        final a = t * tau;
        return Vec2(
          96 * math.pow(math.sin(a), 3).toDouble(),
          -(78 * math.cos(a) -
              30 * math.cos(2 * a) -
              12 * math.cos(3 * a) -
              6 * math.cos(4 * a)),
        );
      }),
      'a dot': const [Vec2(3, 3)],
      'nothing': const [],
    };
    for (final MapEntry(key: name, value: stroke) in drawings.entries) {
      test(name, () => expect(readInkFigure(stroke), isNull));
    }
  });

  test('broken points do not break it', () {
    expect(
      readInkFigure(const [
        Vec2(double.nan, 0),
        Vec2(0, double.infinity),
        Vec2(5, 5),
        Vec2(5, 5),
      ]),
      isNull,
    );
  });
}
