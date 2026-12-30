import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

List<Vec2> _vertices(PathData path) => [
  for (final poly in path.flatten(tolerance: 0.05)) ...poly.points,
];

const _closed = {
  Marker.arrow,
  Marker.triangle,
  Marker.triangleOpen,
  Marker.diamond,
  Marker.diamondOpen,
  Marker.circle,
  Marker.circleOpen,
};

const _filled = {Marker.arrow, Marker.triangle, Marker.diamond, Marker.circle};

const _setBack = {Marker.crowOne, Marker.crowZeroOrOne, Marker.slash};

const _leaning = {Marker.slash};

const _round = {Marker.circle, Marker.circleOpen};

const _hollow = {
  Marker.triangleOpen,
  Marker.diamondOpen,
  Marker.circleOpen,
  Marker.crowZeroOrOne,
  Marker.crowZeroOrMany,
};

void main() {
  final directions = [
    for (var k = 0; k < 8; k++)
      Vec2(math.cos(k * math.pi / 4 + 0.3), math.sin(k * math.pi / 4 + 0.3)),
  ];
  const tip = Vec2(120, -40);
  final markers = Marker.values.where((m) => m != Marker.none);

  test('none has no geometry', () {
    expect(markerGeometry(Marker.none, tip, const Vec2(1, 0), 2), isNull);
  });

  test('base length is max(8, 4 × stroke width)', () {
    expect(markerLength(1), 8);
    expect(markerLength(2), 8);
    expect(markerLength(3), 12);
    expect(markerLength(double.nan), 8);
    expect(markerLength(-5), 8);
  });

  for (final m in markers) {
    group(m.id, () {
      test('flags', () {
        final g = markerGeometry(m, tip, const Vec2(1, 0), 1.5)!;
        expect(g.filled, _filled.contains(m));
        expect(g.hollow, _hollow.contains(m));
        expect(g.filled && g.hollow, isFalse);
      });

      for (final sw in [0.5, 1.5, 4.0]) {
        test('behind the tip, reaching it, symmetric (stroke $sw)', () {
          final s = sw / 2;
          for (final d in directions) {
            final g = markerGeometry(m, tip, d, sw)!;
            final pts = _vertices(g.path);
            expect(pts, isNotEmpty);
            var front = double.negativeInfinity;
            final slack = _round.contains(m)
                ? 0.05 + 2e-3 * markerLength(sw)
                : 1e-9;
            for (final p in pts) {
              final along = (p - tip).dot(d);
              expect(along, lessThanOrEqualTo(slack));
              front = math.max(front, along);
              if (_leaning.contains(m)) continue;
              final side = d.perpendicular();
              final mirror = p - side * (2 * (p - tip).dot(side));
              expect(g.path.nearestPoint(mirror).distance, lessThan(0.3));
            }
            if (_setBack.contains(m)) {
              expect(front, lessThan(-s));
            } else {
              expect(front, closeTo(_filled.contains(m) ? 0 : -s, slack));
            }
          }
        });

        test('inset (stroke $sw)', () {
          final s = sw / 2;
          final l = markerLength(sw);
          for (final d in directions) {
            final g = markerGeometry(m, tip, d, sw)!;
            expect(g.inset, greaterThanOrEqualTo(0));
            if (_closed.contains(m)) {
              final stop = tip - d * g.inset;
              expect(g.path.nearestPoint(stop).distance, lessThan(0.3));
              expect(g.inset, greaterThan(l * 0.7));
            } else {
              expect(g.inset, closeTo(s, 1e-12));
            }
          }
        });
      }

      test('scales with stroke width', () {
        final thin = markerGeometry(m, Vec2.zero, const Vec2(1, 0), 1)!;
        final thick = markerGeometry(m, Vec2.zero, const Vec2(1, 0), 6)!;
        expect(
          thick.path.bounds.width,
          closeTo(3 * thin.path.bounds.width, 3.5),
        );
      });

      test('degenerate direction and tip stay finite', () {
        for (final d in [
          Vec2.zero,
          const Vec2(double.nan, 1),
          const Vec2(double.infinity, 0),
        ]) {
          final g = markerGeometry(
            m,
            const Vec2(double.nan, 3),
            d,
            double.nan,
          )!;
          for (final p in _vertices(g.path)) {
            expect(p.x.isFinite && p.y.isFinite, isTrue);
          }
          expect(g.inset.isFinite, isTrue);
          expect(g.path.bounds.right, lessThanOrEqualTo(1e-9));
        }
      });
    });
  }

  test('hand-checked filled arrow and hollow triangle', () {
    final arrow = markerGeometry(Marker.arrow, Vec2.zero, const Vec2(1, 0), 1)!;
    expect(arrow.path.bounds.left, closeTo(-8, 1e-12));
    expect(arrow.path.bounds.right, closeTo(0, 1e-12));
    expect(arrow.path.bounds.height, closeTo(6.4, 1e-12));
    expect(arrow.inset, closeTo(6.4, 1e-12));

    final tri = markerGeometry(
      Marker.triangleOpen,
      Vec2.zero,
      const Vec2(0, 1),
      2,
    )!;
    expect(tri.path.bounds.bottom, closeTo(-1, 1e-12));
    expect(tri.path.bounds.top, closeTo(-9, 1e-12));
    expect(tri.path.bounds.width, closeTo(8, 1e-12));
    expect(tri.inset, closeTo(9, 1e-12));
  });

  test('the slash is one tick leaning across the line, clear of the shape', () {
    final g = markerGeometry(Marker.slash, Vec2.zero, const Vec2(1, 0), 1)!;
    final polys = g.path.flatten();
    expect(polys, hasLength(1));
    expect(polys.single.closed, isFalse);
    final a = polys.single.points.first;
    final b = polys.single.points.last;
    expect(((a + b) * 0.5).x, closeTo(-7.7, 1e-12));
    expect(((a + b) * 0.5).y, closeTo(0, 1e-12));
    expect((a.y - b.y).abs(), closeTo(8, 1e-12));
    expect((a.x - b.x).abs(), closeTo(4, 1e-12));
    expect(g.filled || g.hollow, isFalse);
  });

  test('dash patterns: one table, in stroke widths', () {
    expect(Dash.solid.intervals, isEmpty);
    for (final d in Dash.values.where((d) => d != Dash.solid)) {
      expect(d.intervals.length.isEven, isTrue, reason: d.id);
      expect(d.intervals.every((v) => v > 0), isTrue, reason: d.id);
    }
    expect(Dash.fromId('dashDot'), Dash.dashDot);
    expect(Dash.fromId('somethingNewer'), Dash.solid);
  });

  test("crow's feet spread onto the shape and keep prongs open", () {
    final g = markerGeometry(
      Marker.crowZeroOrMany,
      Vec2.zero,
      const Vec2(1, 0),
      1,
    )!;
    final polys = g.path.flatten();
    expect(polys.where((p) => !p.closed && p.points.length == 2), hasLength(2));
    expect(polys.where((p) => p.closed), hasLength(1));
    final ends = [for (final p in polys.where((p) => !p.closed)) p.points.last];
    expect(ends.map((e) => e.x), everyElement(closeTo(-0.5, 1e-12)));
    expect(ends.map((e) => e.y.abs()), everyElement(closeTo(4, 1e-12)));
  });
}
