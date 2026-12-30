import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'route_test_support.dart';

void main() {
  const router = StandardConnectorRouter();
  const a = Rect2.fromLTWH(0, 0, 100, 100);
  const b = Rect2.fromLTWH(300, 0, 100, 100);

  group('straight', () {
    test('free ends through waypoints', () {
      final r = router.route(
        const RouteRequest(
          from: RouteEnd.free(Vec2(0, 0)),
          to: RouteEnd.free(Vec2(100, 100)),
          waypoints: [Vec2(100, 0)],
        ),
      );
      expect(r.points, [Vec2.zero, const Vec2(100, 0), const Vec2(100, 100)]);
      expect(r.length, closeTo(200, 1e-9));
      expect(r.startDirection, near(const Vec2(-1, 0)));
      expect(r.endDirection, near(const Vec2(0, 1)));
      expect(r.path.toSvg(), 'M0 0 L100 0 L100 100');
      expectWellFormed(r);
    });

    test('auto ends attach where the centre line leaves each outline', () {
      final r = router.route(RouteRequest(from: autoRect(a), to: autoRect(b)));
      expect(r.start, near(const Vec2(100, 50)));
      expect(r.end, near(const Vec2(300, 50)));
      expect(r.startDirection, near(const Vec2(-1, 0)));
      expect(r.endDirection, near(const Vec2(1, 0)));
    });

    test('auto end aims at the nearest waypoint', () {
      final r = router.route(
        RouteRequest(
          from: autoRect(a),
          to: autoRect(b),
          waypoints: const [Vec2(50, 300), Vec2(350, 300)],
        ),
      );
      expect(r.start, near(const Vec2(50, 100)));
      expect(r.end, near(const Vec2(350, 100)));
    });

    test('auto end on an ellipse lands on the ellipse', () {
      const e = Rect2.fromLTWH(0, 0, 200, 100);
      final r = router.route(
        RouteRequest(
          from: autoEllipse(e),
          to: const RouteEnd.free(Vec2(400, 300)),
        ),
      );
      final p = r.start - e.center;
      expect(
        (p.x / 100) * (p.x / 100) + (p.y / 50) * (p.y / 50),
        closeTo(1, 0.01),
      );
      expect(p.normalized(), near((const Vec2(300, 250)).normalized(), 1e-9));
    });

    test('reference inside the outline attaches at the centre', () {
      const big = Rect2.fromLTWH(0, 0, 400, 400);
      final r = router.route(
        RouteRequest(
          from: autoRect(big),
          to: const RouteEnd.free(Vec2(100, 120)),
        ),
      );
      expect(r.start, near(const Vec2(200, 200)));
      expectWellFormed(r);
    });

    test('fixed anchor keeps its point', () {
      final r = router.route(
        RouteRequest(
          from: fixedOn(a, const Vec2(100, 20), const Vec2(1, 0)),
          to: autoRect(b),
        ),
      );
      expect(r.start, near(const Vec2(100, 20)));
      expect(r.end.x, closeTo(300, 1e-9));
      expect(r.end.y, closeTo(20 + (50 - 20) * 200 / 250, 1e-9));
    });
  });

  group('markers', () {
    test('path stops short of each end by the marker inset', () {
      final r = router.route(
        const RouteRequest(
          from: RouteEnd.free(Vec2(0, 0)),
          to: RouteEnd.free(Vec2(200, 0)),
          strokeWidth: 2,
          startMarker: Marker.diamondOpen,
          endMarker: Marker.arrow,
        ),
      );
      final startInset = markerGeometry(
        Marker.diamondOpen,
        Vec2.zero,
        const Vec2(-1, 0),
        2,
      )!.inset;
      final endInset = markerGeometry(
        Marker.arrow,
        Vec2.zero,
        const Vec2(1, 0),
        2,
      )!.inset;
      expect(startInset, closeTo(13, 1e-12));
      expect(endInset, closeTo(6.4, 1e-12));
      expect(r.start, Vec2.zero);
      expect(r.end, const Vec2(200, 0));
      expect(r.path.toSvg(), 'M13 0 L193.6 0');
      expect(r.length, closeTo(200 - 13 - 6.4, 1e-9));
    });

    test('bounds cover path, markers and half the stroke', () {
      final r = router.route(
        const RouteRequest(
          from: RouteEnd.free(Vec2(0, 0)),
          to: RouteEnd.free(Vec2(200, 0)),
          strokeWidth: 4,
          endMarker: Marker.triangle,
        ),
      );
      expect(r.bounds.left, closeTo(-2, 1e-9));
      expect(r.bounds.right, closeTo(202, 1e-9));
      expect(r.bounds.top, closeTo(-10, 1e-9));
      expect(r.bounds.bottom, closeTo(10, 1e-9));
    });

    test('markers that do not fit meet in the middle', () {
      final r = router.route(
        const RouteRequest(
          from: RouteEnd.free(Vec2(0, 0)),
          to: RouteEnd.free(Vec2(10, 0)),
          startMarker: Marker.triangle,
          endMarker: Marker.triangle,
        ),
      );
      expect(r.path.flatten(), isEmpty);
      expect(r.path.bounds, const Rect2.fromLTRB(5, 0, 5, 0));
      expectWellFormed(r);
    });

    test('curve markers follow the curve end tangent', () {
      final r = router.route(
        RouteRequest(
          from: fixedOn(a, const Vec2(100, 50), const Vec2(1, 0)),
          to: fixedOn(b, const Vec2(350, 0), const Vec2(0, -1)),
          kind: RouteKind.curve,
          endMarker: Marker.arrow,
        ),
      );
      expect(r.endDirection, near(const Vec2(0, 1)));
      final end = r.at(1).point;
      expect(end.x, closeTo(350, 0.3));
      expect(end.y, closeTo(-6.4, 0.05));
    });
  });

  group('curve', () {
    test('one cubic leaving along each exit direction (hand-checked)', () {
      final r = router.route(
        const RouteRequest(
          from: RouteEnd(point: Vec2(0, 0), direction: Vec2(1, 0)),
          to: RouteEnd(point: Vec2(200, 100), direction: Vec2(-1, 0)),
          kind: RouteKind.curve,
        ),
      );
      final k = 0.4 * math.sqrt(200 * 200 + 100 * 100);
      final cubic = r.path.commands[1] as CubicTo;
      expect(cubic.c1, near(Vec2(k, 0), 1e-9));
      expect(cubic.c2, near(Vec2(200 - k, 100), 1e-9));
      expect(cubic.p, const Vec2(200, 100));
      expect(r.points, [Vec2.zero, const Vec2(200, 100)]);
      expectWellFormed(r);
    });

    test('control distance is clamped to 24..240', () {
      double handle(double dist) {
        final r = router.route(
          RouteRequest(
            from: const RouteEnd(point: Vec2(0, 0), direction: Vec2(0, 1)),
            to: RouteEnd(point: Vec2(dist, 0), direction: const Vec2(0, 1)),
            kind: RouteKind.curve,
          ),
        );
        return (r.path.commands[1] as CubicTo).c1.y;
      }

      expect(handle(20), closeTo(24, 1e-9));
      expect(handle(100), closeTo(40, 1e-9));
      expect(handle(1000), closeTo(240, 1e-9));
    });

    test('without any known direction it is a straight line', () {
      final r = router.route(
        const RouteRequest(
          from: RouteEnd.free(Vec2(0, 0)),
          to: RouteEnd.free(Vec2(30, 40)),
          kind: RouteKind.curve,
        ),
      );
      expect(r.path.toSvg(), 'M0 0 L30 40');
      expect(r.length, closeTo(50, 1e-9));
    });

    test(
      'auto ends leave along the outline normal (an S between offset boxes)',
      () {
        const lower = Rect2.fromLTWH(300, 60, 100, 100);
        final r = router.route(
          RouteRequest(
            from: autoRect(a),
            to: autoRect(lower),
            kind: RouteKind.curve,
          ),
        );
        expect(r.startDirection, near(const Vec2(-1, 0), 1e-9));
        expect(r.endDirection, near(const Vec2(1, 0), 1e-9));
        expectWellFormed(r);
      },
    );

    test('Catmull-Rom passes through every waypoint, smoothly', () {
      const wps = [Vec2(60, -80), Vec2(140, 90), Vec2(180, 0)];
      final r = router.route(
        const RouteRequest(
          from: RouteEnd.free(Vec2(0, 0)),
          to: RouteEnd.free(Vec2(260, 40)),
          kind: RouteKind.curve,
          waypoints: wps,
        ),
      );
      expect(r.points, [Vec2.zero, ...wps, const Vec2(260, 40)]);
      final cubics = r.path.commands.whereType<CubicTo>().toList();
      expect(cubics, hasLength(4));
      for (var i = 0; i < 3; i++) {
        expect(cubics[i].p, wps[i]);
        final inH = cubics[i].p - cubics[i].c2;
        final outH = cubics[i + 1].c1 - cubics[i].p;
        expect(inH.normalized().dot(outH.normalized()), closeTo(1, 1e-9));
      }
      expectWellFormed(r);
    });

    test('a known exit direction is honoured through waypoints', () {
      final r = router.route(
        RouteRequest(
          from: fixedOn(a, const Vec2(50, 100), const Vec2(0, 1)),
          to: const RouteEnd.free(Vec2(300, 300)),
          kind: RouteKind.curve,
          waypoints: const [Vec2(200, 250)],
        ),
      );
      expect(r.startDirection, near(const Vec2(0, -1), 1e-9));
    });
  });

  group('degenerate input never throws and stays finite', () {
    const zero = Rect2.fromLTWH(50, 50, 0, 0);
    final ends = <String, RouteEnd>{
      'free': const RouteEnd.free(Vec2(50, 50)),
      'auto': autoRect(a),
      'autoEllipse': autoEllipse(a),
      'zeroBounds': RouteEnd(
        point: zero.center,
        outline: PathData.rect(zero),
        bounds: zero,
        isAuto: true,
      ),
      'emptyOutline': const RouteEnd(
        point: Vec2(50, 50),
        outline: PathData.empty,
        isAuto: true,
      ),
      'fixedNoDir': RouteEnd(
        point: const Vec2(50, 50),
        outline: PathData.rect(a),
        bounds: a,
      ),
      'nan': const RouteEnd.free(Vec2(double.nan, double.infinity)),
    };
    final others = <String, RouteEnd>{
      'same point': const RouteEnd.free(Vec2(50, 50)),
      'inside': autoRect(const Rect2.fromLTWH(40, 40, 20, 20)),
      'overlapping': autoRect(const Rect2.fromLTWH(60, 60, 100, 100)),
      'identical': autoRect(a),
      'far': autoRect(b),
    };
    for (final kind in RouteKind.values) {
      for (final e1 in ends.entries) {
        for (final e2 in others.entries) {
          for (final wps in [
            const <Vec2>[],
            const [Vec2(50, 50)],
            const [Vec2(50, 50), Vec2(50, 50), Vec2(350, 50)],
          ]) {
            test(
              '${kind.id}: ${e1.key} → ${e2.key}, ${wps.length} waypoints',
              () {
                for (final (from, to) in [
                  (e1.value, e2.value),
                  (e2.value, e1.value),
                ]) {
                  final r = router.route(
                    RouteRequest(
                      from: from,
                      to: to,
                      kind: kind,
                      waypoints: wps,
                      strokeWidth: 3,
                      startMarker: Marker.crowZeroOrMany,
                      endMarker: Marker.diamond,
                      cornerRadius: 12,
                    ),
                  );
                  expectWellFormed(r);
                }
              },
            );
          }
        }
      }
    }

    test('non-finite stroke width and corner radius', () {
      final r = router.route(
        RouteRequest(
          from: autoRect(a),
          to: autoRect(b),
          kind: RouteKind.elbow,
          strokeWidth: double.nan,
          cornerRadius: double.infinity,
          endMarker: Marker.arrow,
        ),
      );
      expectWellFormed(r);
    });
  });

  test('at() is monotonic with unit tangents on every kind', () {
    for (final kind in RouteKind.values) {
      final r = router.route(
        RouteRequest(
          from: autoRect(a),
          to: autoRect(const Rect2.fromLTWH(300, 250, 100, 100)),
          kind: kind,
          cornerRadius: 20,
          waypoints: kind == RouteKind.curve
              ? const [Vec2(200, 40), Vec2(220, 300)]
              : const [],
          endMarker: Marker.arrow,
        ),
      );
      expectWellFormed(r);
    }
  });
}
