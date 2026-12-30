import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

List<InkSample> _line({double step = 10}) => [
  for (var x = 0.0; x <= 100; x += step)
    InkSample(
      x,
      0,
      pressure: 0.3 + x / 200,
      altitude: 60,
      azimuth: 30,
      timeMs: x.round(),
    ),
];

const _pen = StrokeOutlineOptions(size: 2, thinning: 0);

List<List<InkSample>>? _rub(
  List<InkSample> s,
  Vec2 from, {
  Vec2? to,
  double radius = 5,
  StrokeOutlineOptions options = _pen,
}) => rubInk(s, options: options, from: from, to: to ?? from, radius: radius);

void main() {
  group('rubInk', () {
    test('rubbing the middle leaves both ends with their samples', () {
      final pieces = _rub(_line(), const Vec2(50, 0))!;
      expect(pieces, hasLength(2));
      final [left, right] = pieces;
      expect(left.last.x, closeTo(44, 1e-6));
      expect(right.first.x, closeTo(56, 1e-6));
      expect(left.take(5), _line().take(5));
      expect(right.skip(1), _line().skip(6));
      expect(left.last.pressure, closeTo(0.3 + 44 / 200, 1e-6));
      expect(left.last.timeMs, 44);
      expect(left.last.altitude, 60);
      expect(right.first.timeMs, 56);
    });

    test('rubbing an end shortens the stroke; nothing near is null', () {
      final one = _rub(_line(), const Vec2(100, 0))!;
      expect(one, hasLength(1));
      expect(one.single.last.x, closeTo(94, 1e-6));
      expect(_rub(_line(), const Vec2(50, 6.5)), isNull);
      expect(_rub(_line(), const Vec2(50, 5.5)), hasLength(2));
    });

    test('a rub along the stroke, or over a dot, leaves nothing', () {
      expect(_rub(_line(), const Vec2(0, 0), to: const Vec2(100, 0)), isEmpty);
      const dot = [InkSample(10, 10)];
      expect(_rub(dot, const Vec2(14, 10)), isEmpty);
      expect(_rub(dot, const Vec2(20, 10)), isNull);
    });

    test('a crumb left at an end goes too', () {
      final s = _rub(_line(), const Vec2(94.5, 0))!;
      expect(s, hasLength(1), reason: 'half a unit past the disc');
      expect(s.single.last.x, closeTo(88.5, 1e-6));
    });

    test('one sweep that crosses a zigzag leaves every stretch between', () {
      final zigzag = [
        for (var i = 0; i <= 8; i++)
          InkSample(i * 20, i.isEven ? 0 : 60, timeMs: i * 16),
      ];
      final pieces = _rub(
        zigzag,
        const Vec2(-20, 30),
        to: const Vec2(180, 30),
      )!;
      expect(pieces, hasLength(9));
      for (final p in pieces) {
        for (final s in p) {
          expect((s.y - 30).abs(), greaterThan(5.5));
        }
      }
    });

    test('a fast stroke is cut where it is seen, not on its chords', () {
      final circle = [
        for (var i = 0; i <= 8; i++)
          InkSample(
            100 * math.cos(i * math.pi / 4),
            100 * math.sin(i * math.pi / 4),
            timeMs: i * 16,
          ),
      ];
      final between = Vec2(
        100 * math.cos(math.pi * 5 / 8),
        100 * math.sin(math.pi * 5 / 8),
      );
      final pieces = _rub(circle, between, radius: 3)!;
      expect(pieces, hasLength(2));
      for (final s in [...pieces.first, ...pieces.last]) {
        expect(math.sqrt(s.x * s.x + s.y * s.y), closeTo(100, 2.5));
      }
      final mid = strokeOutline(
        pieces.first,
        const StrokeOutlineOptions(size: 2, streamline: 0, smoothing: 0),
      );
      expect(mid.isEmpty, isFalse);
    });

    test('strokes without pressure keep the width they were drawn with', () {
      final fast = [
        for (var i = 0; i <= 20; i++) InkSample(i * 30, 0, timeMs: i * 8),
      ];
      final options = StrokeOutlineOptions.forBrush(InkBrush.pen, 2);
      final before = strokePressures(fast, options);
      final right = _rub(fast, const Vec2(300, 0), options: options)!.last;
      final after = strokePressures(right, options);
      expect(after.last, closeTo(before.last, 1e-9));
      final eleventh = right.indexWhere((s) => s.timeMs == 88);
      expect(after[eleventh], closeTo(before[11], 1e-9));
      final slow = [
        for (var i = 0; i <= 200; i++) InkSample(i * 0.5, 0, timeMs: i * 60),
      ];
      final piece = _rub(slow, const Vec2(50, 0), options: options)!.last;
      final node = InkNode(
        const NodeId('a'),
        Props(InkNode.createProps(samples: piece)),
      );
      expect(
        strokePressures(node.samples, options).skip(1),
        everyElement(greaterThan(0.97)),
      );
    });

    test('a cut is settled: rubbing again beside it changes nothing', () {
      final left = _rub(_line(), const Vec2(50, 0))!.first;
      expect(_rub(left, const Vec2(50, 0)), isNull);
      expect(_rub(left, const Vec2(50.1, 0)), isNull);
    });

    test('bad input never throws', () {
      expect(_rub(const [], Vec2.zero), isNull);
      expect(_rub(_line(), Vec2.zero, radius: 0), isNull);
      const nan = InkSample(double.nan, 0);
      expect(_rub([nan, ..._line(), nan], const Vec2(50, 0)), hasLength(2));
      final still = List.filled(5, const InkSample(3, 3));
      expect(_rub(still, const Vec2(3, 3)), isEmpty);
    });
  });

  group('rubInkNode', () {
    InkNode node({double rotation = 0, bool flipH = false, double w = 100}) =>
        InkNode(
          const NodeId('a'),
          Props(
            InkNode.createProps(
              x: 200,
              y: 300,
              w: w,
              h: 40,
              bw: 100,
              bh: 40,
              rotation: rotation,
              flipH: flipH,
              size: 2,
              samples: [
                for (var x = 0.0; x <= 100; x += 10)
                  InkSample(x, x * 0.4, timeMs: x.round()),
              ],
            ),
          ),
        );

    List<Vec2> onPage(InkNode n) => [
      for (final s in inkNodeLocalSamples(n)) n.toPage.apply(Vec2(s.x, s.y)),
    ];

    for (final (what, n) in [
      ('as drawn', node()),
      ('turned', node(rotation: 30)),
      ('mirrored and turned', node(rotation: -70, flipH: true)),
      ('stretched', node(w: 250)),
    ]) {
      test('$what: what is left stays exactly where it was', () {
        final before = onPage(n);
        final patches = rubInkNode(
          n,
          from: before[7],
          to: before[7],
          radius: 4,
        )!;
        expect(patches, hasLength(2));
        final pieces = [
          for (final p in patches) InkNode(n.id, n.props.merged(p)),
        ];
        expect(pieces.first.samples.length, greaterThan(6), reason: 'longest');
        for (final (i, at) in before.indexed) {
          if (i == 7) continue;
          final piece = i < 7 ? pieces.first : pieces.last;
          final nearest = onPage(
            piece,
          ).map((p) => p.distanceTo(at)).reduce(math.min);
          expect(nearest, lessThan(0.08), reason: 'sample $i');
        }
        expect(pieces.first.rotation, n.rotation);
        expect(pieces.first.samples.first.timeMs, 0);
      });
    }
  });
}
