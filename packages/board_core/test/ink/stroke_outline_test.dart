import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

const _exact = StrokeOutlineOptions(
  size: 20,
  thinning: 0,
  smoothing: 0,
  streamline: 0,
  simulatePressure: false,
);

List<InkSample> _poly(List<Vec2> pts) => [
  for (final p in pts) InkSample(p.x, p.y),
];

double _distToPolyline(Vec2 p, List<InkSample> s) {
  var best = double.infinity;
  for (var i = 0; i < s.length; i++) {
    final a = Vec2(s[i].x, s[i].y);
    if (i == 0) {
      best = math.min(best, a.distanceTo(p));
      continue;
    }
    final b0 = Vec2(s[i - 1].x, s[i - 1].y);
    final e = a - b0;
    final l2 = e.lengthSquared;
    final t = l2 == 0 ? 0.0 : ((p - b0).dot(e) / l2).clamp(0.0, 1.0);
    best = math.min(best, (b0 + e * t).distanceTo(p));
  }
  return best;
}

void _expectTrueShape(
  List<InkSample> samples,
  double radius, {
  double margin = 0.5,
}) {
  final out = strokeOutline(samples, _exact);
  final box = Rect2.fromPoints([
    for (final s in samples) Vec2(s.x, s.y),
  ]).inflate(radius + 3);
  var checked = 0;
  for (var y = box.top; y <= box.bottom; y += 0.7) {
    for (var x = box.left; x <= box.right; x += 0.7) {
      final p = Vec2(x, y);
      final d = _distToPolyline(p, samples);
      if (d < radius - margin) {
        expect(out.contains(p), isTrue, reason: 'hole at $p (distance $d)');
        checked++;
      } else if (d > radius + margin) {
        expect(out.contains(p), isFalse, reason: 'spill at $p (distance $d)');
        checked++;
      }
    }
  }
  expect(checked, greaterThan(100));
}

void main() {
  group('degenerate input', () {
    test('no samples, bad size', () {
      expect(strokeOutline(const [], _exact), PathData.empty);
      final one = [const InkSample(1, 2)];
      expect(
        strokeOutline(one, const StrokeOutlineOptions(size: 0)),
        PathData.empty,
      );
      expect(
        strokeOutline(one, const StrokeOutlineOptions(size: double.nan)),
        PathData.empty,
      );
      expect(
        strokeOutline(one, const StrokeOutlineOptions(size: -3)),
        PathData.empty,
      );
    });

    test('non-finite samples are ignored', () {
      final out = strokeOutline(const [
        InkSample(double.nan, 0),
        InkSample(0, 0),
        InkSample(double.infinity, 4),
        InkSample(50, 0),
      ], _exact);
      expect(out.bounds, _near(const Rect2.fromLTRB(-10, -10, 60, 10)));
    });

    test('repeated samples and out-of-range options stay finite', () {
      final samples = [
        for (var i = 0; i < 50; i++)
          InkSample(i < 25 ? 0 : 30, 0, pressure: i.isEven ? 0 : 1.7),
      ];
      final out = strokeOutline(
        samples,
        const StrokeOutlineOptions(
          size: 6,
          thinning: 5,
          smoothing: -1,
          streamline: double.nan,
          taperStart: true,
          taperEnd: true,
        ),
      );
      for (final poly in out.flatten()) {
        for (final p in poly.points) {
          expect(p.x.isFinite && p.y.isFinite, isTrue);
        }
      }
      expect(out.isEmpty, isFalse);
    });
  });

  group('dot', () {
    test('a single sample is a circle of the width at its pressure', () {
      final full = strokeOutline(const [InkSample(10, 20)], _exact);
      expect(full.bounds, _near(const Rect2.fromLTRB(0, 10, 20, 30)));
      final light = strokeOutline(const [
        InkSample(10, 20, pressure: 0.5),
      ], const StrokeOutlineOptions(size: 20, thinning: 1));
      expect(light.bounds, _near(const Rect2.fromLTRB(5, 15, 15, 25)));
    });

    test(
      'samples that never leave the spot are a dot at the peak pressure',
      () {
        final out = strokeOutline(const [
          InkSample(10, 10, pressure: 0.2),
          InkSample(10.3, 10, pressure: 0.8),
          InkSample(10.1, 10.2, pressure: 0.4),
        ], const StrokeOutlineOptions(size: 20, thinning: 1));
        expect(out.bounds.width, closeTo(16, 1e-9));
      },
    );

    test('a mouse tap (no pressure, simulated) is a full-width dot', () {
      final out = strokeOutline(const [
        InkSample(0, 0),
      ], StrokeOutlineOptions.forBrush(InkBrush.pen, 4));
      expect(out.bounds.width, closeTo(4, 1e-9));
    });
  });

  group('shape', () {
    test('a straight stroke is a capsule with round caps', () {
      final s = _poly([for (var x = 0.0; x <= 200; x += 2) Vec2(x, 0)]);
      final out = strokeOutline(s, _exact);
      expect(out.bounds, _near(const Rect2.fromLTRB(-10, -10, 210, 10), 1e-6));
      expect(out.contains(const Vec2(209, 9)), isFalse);
      expect(out.contains(const Vec2(207, 6.5)), isTrue);
      _expectTrueShape(s, 10);
    });

    final shapes = <String, List<Vec2>>{
      'right angle': [
        for (var x = 0.0; x < 100; x += 2) Vec2(x, 0),
        for (var y = 0.0; y <= 100; y += 2) Vec2(100, y),
      ],
      'V of 30°': [
        for (var t = 0.0; t < 100; t += 2) Vec2(t * 0.2588, t * 0.9659),
        for (var t = 100.0; t >= 0; t -= 2)
          Vec2(51.76 + (100 - t) * 0.2588, t * 0.9659),
      ],
      'hairpin tighter than the brush': [
        for (var x = 0.0; x <= 100; x += 2) Vec2(x, 0),
        for (var a = 0.3; a < math.pi; a += 0.3)
          Vec2(100 + 4 * math.sin(a), 4 - 4 * math.cos(a)),
        for (var x = 100.0; x >= 0; x -= 2) Vec2(x, 8),
      ],
      'loop smaller than the brush, drawn twice': [
        for (var a = 0.0; a < 4 * math.pi; a += 0.35)
          Vec2(6 * math.cos(a) + a * 3, 6 * math.sin(a)),
      ],
      'tight arc of short segments, each turn under the split angle': [
        for (var x = -40.0; x < 0; x += 2) Vec2(x, 0),
        for (var a = 0.0; a < 2.6 * math.pi; a += 0.6)
          Vec2(3 * math.sin(a), 3 - 3 * math.cos(a)),
      ],
      'zigzag with short segments': [
        for (var i = 0; i < 60; i++) Vec2(i * 2.0, i.isEven ? 0 : 5),
      ],
      'gentle curve': [
        for (var a = 0.0; a < math.pi; a += 0.05)
          Vec2(120 * math.cos(a), 80 * math.sin(a)),
      ],
      'spiral': [
        for (var a = 0.0; a < 6 * math.pi; a += 0.12)
          Vec2((8 + 4 * a) * math.cos(a), (8 + 4 * a) * math.sin(a)),
      ],
    };
    for (final e in shapes.entries) {
      test(
        'no artefacts: ${e.key}',
        () => _expectTrueShape(_poly(e.value), 10),
      );
    }

    test('no artefacts: random scribbles', () {
      final rnd = math.Random(7);
      for (var k = 0; k < 6; k++) {
        var p = Vec2.zero;
        var angle = 0.0;
        final pts = <Vec2>[p];
        for (var i = 0; i < 120; i++) {
          angle += (rnd.nextDouble() - 0.5) * (k.isEven ? 1.2 : 3.5);
          p +=
              Vec2(math.cos(angle), math.sin(angle)) *
              (2 + rnd.nextDouble() * 4);
          pts.add(p);
        }
        _expectTrueShape(_poly(pts), 10);
      }
    });

    test('pressure changes the width; varying width has no holes', () {
      final s = [
        for (var x = 0.0; x <= 300; x += 1.5)
          InkSample(
            x,
            20 * math.sin(x / 40),
            pressure: 0.5 + 0.5 * math.sin(x / 30),
          ),
      ];
      const opts = StrokeOutlineOptions(
        size: 20,
        thinning: 0.6,
        smoothing: 0,
        streamline: 0,
      );
      final out = strokeOutline(s, opts);
      for (final smp in s) {
        final r = 10 * (1 - 0.6 * (1 - smp.pressure));
        final c = Vec2(smp.x, smp.y);
        for (var a = 0.0; a < 2 * math.pi; a += 0.5) {
          final p = c + Vec2(math.cos(a), math.sin(a)) * (r * 0.85);
          expect(out.contains(p), isTrue, reason: 'hole near $c');
        }
      }
      double halfWidthAt(double x) {
        final y = 20 * math.sin(x / 40);
        var h = 0.0;
        while (out.contains(Vec2(x, y + h + 0.1)) && h < 20) {
          h += 0.1;
        }
        return h;
      }

      expect(halfWidthAt(47), greaterThan(halfWidthAt(141) + 3));
    });
  });

  group('quick strokes, a few samples far apart', () {
    final pen = StrokeOutlineOptions.forBrush(InkBrush.pen, 3);

    for (final n in [12, 18, 36]) {
      test('a circle of $n samples is round and full size', () {
        const centre = Vec2(100, 100);
        final out = strokeOutline([
          for (var i = 0; i <= n; i++)
            InkSample(
              100 + 60 * math.cos(2 * math.pi * i / n),
              100 + 60 * math.sin(2 * math.pi * i / n),
              pressure: 0.6,
              timeMs: i * 16,
            ),
        ], pen);
        for (var d = 0; d < 360; d++) {
          final dir = const Vec2(1, 0).rotatedRadians(d * math.pi / 180);
          expect(out.contains(centre + dir * 60), isTrue, reason: '$d°');
          expect(out.contains(centre + dir * 58), isFalse, reason: '$d°');
          expect(out.contains(centre + dir * 62), isFalse, reason: '$d°');
        }
      });
    }

    test('a zigzag keeps its tips', () {
      final tips = [
        for (var i = 0; i < 5; i++) Vec2(i * 15.0, i.isEven ? 55 : 0),
      ];
      final out = strokeOutline(_poly(tips), pen);
      for (final t in tips) {
        expect(out.contains(t), isTrue, reason: '$t');
      }
      expect(out.contains(const Vec2(22.5, 27.5)), isTrue);
    });
  });

  group('live drawing', () {
    void expectStableWhileDrawing(
      List<InkSample> all,
      StrokeOutlineOptions o,
      double far,
    ) {
      for (final n in [10, 40, all.length - 1]) {
        final before = strokeOutline(all.sublist(0, n), o);
        final after = strokeOutline(all.sublist(0, n + 1), o);
        final end = Vec2(all[n - 1].x, all[n - 1].y);
        final box = before.bounds.inflate(2);
        for (var y = box.top; y <= box.bottom; y += 0.9) {
          for (var x = box.left; x <= box.right; x += 0.9) {
            final p = Vec2(x, y);
            if (p.distanceTo(end) < far) continue;
            expect(
              after.contains(p),
              before.contains(p),
              reason: '$p changed after sample ${n + 1}',
            );
          }
        }
      }
    }

    final wavy = [
      for (var i = 0; i < 80; i++)
        InkSample(
          i * 3.0,
          25 * math.sin(i / 6) + (i % 3) * 0.7,
          pressure: 0.4 + 0.3 * math.sin(i / 5),
          timeMs: i * 8,
        ),
    ];

    for (final brush in InkBrush.values) {
      test('appending a sample only changes the end (${brush.id})', () {
        final o = StrokeOutlineOptions.forBrush(brush, 8);
        expectStableWhileDrawing(wavy, o, (o.taperEnd ? 4 * 8 : 0) + 30);
      });
    }

    test('simulated pressure is causal too', () {
      final noPressure = [
        for (final s in wavy) InkSample(s.x, s.y, timeMs: s.timeMs),
      ];
      expectStableWhileDrawing(
        noPressure,
        StrokeOutlineOptions.forBrush(InkBrush.pen, 8),
        30,
      );
    });

    test('the stroke reaches the pen despite streamlining', () {
      final s = _poly([for (var x = 0.0; x <= 100; x += 5) Vec2(x, 0)]);
      final out = strokeOutline(
        s,
        const StrokeOutlineOptions(
          size: 4,
          streamline: 1,
          simulatePressure: false,
        ),
      );
      expect(out.bounds.right, closeTo(102, 1e-6));
    });
  });

  group('brushes', () {
    test('thinning per brush', () {
      expect(StrokeOutlineOptions.forBrush(InkBrush.pen, 3).thinning, 0.6);
      expect(StrokeOutlineOptions.forBrush(InkBrush.marker, 3).thinning, 0.1);
      expect(
        StrokeOutlineOptions.forBrush(InkBrush.highlighter, 3).thinning,
        0,
      );
      for (final b in InkBrush.values) {
        expect(StrokeOutlineOptions.forBrush(b, 7).size, 7);
      }
    });

    test('tapers narrow the ends to a point', () {
      final s = [for (var x = 0.0; x <= 200; x += 2) InkSample(x, 0)];
      const tapered = StrokeOutlineOptions(
        size: 10,
        thinning: 0,
        smoothing: 0,
        streamline: 0,
        simulatePressure: false,
        taperStart: true,
        taperEnd: true,
      );
      final out = strokeOutline(s, tapered);
      expect(out.contains(const Vec2(100, 4.8)), isTrue);
      expect(out.contains(const Vec2(2, 2)), isFalse);
      expect(out.contains(const Vec2(198, 2)), isFalse);
      expect(out.bounds.left, greaterThan(-1));
    });

    test('simulated pressure thins fast strokes', () {
      List<InkSample> stroke(double step) => [
        for (var i = 0; i < 60; i++) InkSample(i * step, 0, timeMs: i * 16),
      ];
      const o = StrokeOutlineOptions(
        size: 10,
        thinning: 0.6,
        smoothing: 0,
        streamline: 0,
      );
      final slow = strokeOutline(stroke(1), o);
      final fast = strokeOutline(stroke(60), o);
      expect(slow.bounds.height, greaterThan(fast.bounds.height + 2));
      final real = strokeOutline([
        for (final s in stroke(60))
          InkSample(s.x, s.y, pressure: 0.999, timeMs: s.timeMs),
      ], o);
      expect(real.bounds.height, greaterThan(fast.bounds.height + 2));
    });
  });
}

Matcher _near(Rect2 r, [double eps = 1e-9]) => predicate<Rect2>(
  (b) =>
      (b.left - r.left).abs() <= eps &&
      (b.top - r.top).abs() <= eps &&
      (b.right - r.right).abs() <= eps &&
      (b.bottom - r.bottom).abs() <= eps,
  'within $eps of $r',
);
