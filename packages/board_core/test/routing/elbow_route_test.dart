import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'route_test_support.dart';

const _router = StandardConnectorRouter();

ConnectorRoute _elbow(
  RouteEnd from,
  RouteEnd to, {
  List<Vec2> waypoints = const [],
  double cornerRadius = 0,
}) => _router.route(
  RouteRequest(
    from: from,
    to: to,
    kind: RouteKind.elbow,
    waypoints: waypoints,
    cornerRadius: cornerRadius,
  ),
);

bool _crosses(Vec2 p, Vec2 q, Rect2 r) {
  const e = 1e-6;
  if (p.y == q.y) {
    final lo = p.x < q.x ? p.x : q.x, hi = p.x < q.x ? q.x : p.x;
    return p.y > r.top + e &&
        p.y < r.bottom - e &&
        hi > r.left + e &&
        lo < r.right - e;
  }
  final lo = p.y < q.y ? p.y : q.y, hi = p.y < q.y ? q.y : p.y;
  return p.x > r.left + e &&
      p.x < r.right - e &&
      hi > r.top + e &&
      lo < r.bottom - e;
}

void _expectOrthogonal(List<Vec2> pts) {
  for (var i = 1; i < pts.length; i++) {
    final d = pts[i] - pts[i - 1];
    expect(
      d.x == 0 || d.y == 0,
      isTrue,
      reason: 'diagonal ${pts[i - 1]}→${pts[i]}',
    );
    expect(d.length, greaterThan(0), reason: 'zero-length segment at $i');
    if (i >= 2) {
      final prev = pts[i - 1] - pts[i - 2];
      expect(
        prev.cross(d),
        isNot(0),
        reason: 'collinear segments at ${pts[i - 1]}',
      );
    }
  }
}

void _expectSymmetric(
  RouteEnd a,
  RouteEnd b, {
  List<Vec2> waypoints = const [],
}) {
  final fwd = _elbow(a, b, waypoints: waypoints).points;
  final back = _elbow(b, a, waypoints: waypoints.reversed.toList()).points;
  expect(back.length, fwd.length, reason: '$fwd vs $back');
  for (var i = 0; i < fwd.length; i++) {
    expect(
      back[back.length - 1 - i],
      near(fwd[i], 1e-9),
      reason: '$fwd vs $back',
    );
  }
}

void main() {
  const a = Rect2.fromLTWH(0, 0, 100, 100);

  group('hand-checked', () {
    test('Z through the middle of the gap', () {
      const b = Rect2.fromLTWH(300, 150, 100, 100);
      final r = _elbow(
        fixedOn(a, const Vec2(100, 50), const Vec2(1, 0)),
        fixedOn(b, const Vec2(300, 200), const Vec2(-1, 0)),
      );
      expect(r.points, [
        const Vec2(100, 50),
        const Vec2(200, 50),
        const Vec2(200, 200),
        const Vec2(300, 200),
      ]);
      expect(r.startDirection, const Vec2(-1, 0));
      expect(r.endDirection, const Vec2(1, 0));
      expect(r.length, closeTo(350, 1e-9));
    });

    test('L into a perpendicular side', () {
      const b = Rect2.fromLTWH(300, 150, 100, 100);
      final r = _elbow(
        fixedOn(a, const Vec2(100, 50), const Vec2(1, 0)),
        fixedOn(b, const Vec2(350, 150), const Vec2(0, -1)),
      );
      expect(r.points, [
        const Vec2(100, 50),
        const Vec2(350, 50),
        const Vec2(350, 150),
      ]);
    });

    test('U over two boxes that both face up', () {
      const b = Rect2.fromLTWH(300, 0, 100, 100);
      final r = _elbow(
        fixedOn(a, const Vec2(50, 0), const Vec2(0, -1)),
        fixedOn(b, const Vec2(350, 0), const Vec2(0, -1)),
      );
      expect(r.points, [
        const Vec2(50, 0),
        const Vec2(50, -16),
        const Vec2(350, -16),
        const Vec2(350, 0),
      ]);
    });

    test('facing sides closer than two stubs still meet in the middle', () {
      const b = Rect2.fromLTWH(120, 60, 100, 100);
      final r = _elbow(
        fixedOn(a, const Vec2(100, 50), const Vec2(1, 0)),
        fixedOn(b, const Vec2(120, 110), const Vec2(-1, 0)),
      );
      expect(r.points, [
        const Vec2(100, 50),
        const Vec2(110, 50),
        const Vec2(110, 110),
        const Vec2(120, 110),
      ]);
    });

    test('straight when the anchors line up', () {
      const b = Rect2.fromLTWH(300, 0, 100, 100);
      final r = _elbow(autoRect(a), autoRect(b));
      expect(r.points, [const Vec2(100, 50), const Vec2(300, 50)]);
    });
  });

  group('auto anchors pick the side facing the other end', () {
    test('dominant axis', () {
      final right = _elbow(
        autoRect(a),
        autoRect(const Rect2.fromLTWH(300, 120, 100, 100)),
      );
      expect(right.start, const Vec2(100, 50));
      expect(right.end, const Vec2(300, 170));
      final below = _elbow(
        autoRect(a),
        autoRect(const Rect2.fromLTWH(120, 300, 100, 100)),
      );
      expect(below.start, const Vec2(50, 100));
      expect(below.end, const Vec2(170, 300));
    });

    test('ties prefer horizontal', () {
      final r = _elbow(
        autoRect(a),
        autoRect(const Rect2.fromLTWH(200, 200, 100, 100)),
      );
      expect(r.start, const Vec2(100, 50));
      expect(r.end, const Vec2(200, 250));
      _expectOrthogonal(r.points);
    });

    test('a shape that does not fill its box attaches on its outline', () {
      const box = Rect2.fromLTWH(0, 0, 100, 60);
      final diamond = RouteEnd(
        point: box.center,
        outline: PathData.polygon(const [
          Vec2(50, 0),
          Vec2(100, 30),
          Vec2(50, 60),
          Vec2(0, 30),
        ]),
        bounds: box,
        isAuto: true,
      );
      final r = _elbow(diamond, const RouteEnd.free(Vec2(300, 30)));
      expect(r.start, near(const Vec2(100, 30)));
      final tri = RouteEnd(
        point: box.center,
        outline: PathData.polygon(const [
          Vec2(50, 0),
          Vec2(100, 60),
          Vec2(0, 60),
        ]),
        bounds: box,
        isAuto: true,
      );
      final t = _elbow(tri, const RouteEnd.free(Vec2(-300, 30)));
      expect(t.start, near(const Vec2(25, 30), 1e-9));
      expect(t.startDirection, const Vec2(1, 0));
    });
  });

  group('sixteen side combinations', () {
    const offsets = [
      Vec2(300, 0),
      Vec2(300, 260),
      Vec2(0, 300),
      Vec2(-260, 300),
      Vec2(-300, 0),
      Vec2(-300, -280),
      Vec2(0, -300),
      Vec2(270, -300),
    ];
    for (final o in offsets) {
      final b = Rect2.fromLTWH(o.x, o.y, 100, 100);
      for (final (sa, pa, da) in sidesOf(a)) {
        for (final (sb, pb, db) in sidesOf(b)) {
          test('B at $o: $sa → $sb', () {
            final from = fixedOn(a, pa, da);
            final to = fixedOn(b, pb, db);
            final r = _elbow(from, to);
            final pts = r.points;
            expectWellFormed(r);
            _expectOrthogonal(pts);
            expect(pts.first, pa);
            expect(pts.last, pb);
            expect((pts[1] - pts[0]).normalized(), da);
            expect((pts.last - pts[pts.length - 2]).normalized(), -db);
            final ia = a.inflate(8), ib = b.inflate(8);
            for (var k = 0; k + 1 < pts.length; k++) {
              if (k != 0) {
                expect(
                  _crosses(pts[k], pts[k + 1], ia),
                  isFalse,
                  reason: '$pts',
                );
              }
              if (k != pts.length - 2) {
                expect(
                  _crosses(pts[k], pts[k + 1], ib),
                  isFalse,
                  reason: '$pts',
                );
              }
            }
            expect(pts.length, lessThanOrEqualTo(6));
            _expectSymmetric(from, to);
          });
        }
      }
    }
  });

  group('overlapping and touching boxes', () {
    final cases = {
      'overlapping': const Rect2.fromLTWH(60, 40, 100, 100),
      'contained': const Rect2.fromLTWH(30, 30, 40, 40),
      'identical': a,
      'touching': const Rect2.fromLTWH(100, 0, 100, 100),
      'close': const Rect2.fromLTWH(110, 20, 100, 100),
    };
    for (final e in cases.entries) {
      test('${e.key}: auto and every fixed side', () {
        final b = e.value;
        final froms = [
          autoRect(a),
          for (final (_, p, d) in sidesOf(a)) fixedOn(a, p, d),
        ];
        final tos = [
          autoRect(b),
          for (final (_, p, d) in sidesOf(b)) fixedOn(b, p, d),
        ];
        for (final from in froms) {
          for (final to in tos) {
            final r = _elbow(from, to, cornerRadius: 6);
            expectWellFormed(r);
            if (r.points.length > 1) _expectOrthogonal(r.points);
            _expectSymmetric(from, to);
          }
        }
      });
    }
  });

  group('free ends', () {
    test('an L between two free points, symmetric', () {
      const p = RouteEnd.free(Vec2(0, 0));
      const q = RouteEnd.free(Vec2(200, 80));
      final r = _elbow(p, q);
      expect(r.points, hasLength(3));
      _expectOrthogonal(r.points);
      _expectSymmetric(p, q);
    });

    test('free to bound enters along the side normal', () {
      const b = Rect2.fromLTWH(300, 150, 100, 100);
      final r = _elbow(
        const RouteEnd.free(Vec2(0, 0)),
        fixedOn(b, const Vec2(300, 200), const Vec2(-1, 0)),
      );
      expect(r.points, [
        const Vec2(0, 0),
        const Vec2(0, 200),
        const Vec2(300, 200),
      ]);
    });
  });

  group('waypoints', () {
    test(
      'passes through each, first leg continuing the incoming direction',
      () {
        const b = Rect2.fromLTWH(400, 300, 100, 100);
        final r = _elbow(
          fixedOn(a, const Vec2(100, 50), const Vec2(1, 0)),
          fixedOn(b, const Vec2(450, 300), const Vec2(0, -1)),
          waypoints: const [Vec2(200, 150), Vec2(300, 250)],
        );
        expect(r.points, [
          const Vec2(100, 50),
          const Vec2(200, 50),
          const Vec2(200, 250),
          const Vec2(450, 250),
          const Vec2(450, 300),
        ]);
        _expectOrthogonal(r.points);
      },
    );

    test('a waypoint on an end point is harmless', () {
      const b = Rect2.fromLTWH(300, 0, 100, 100);
      final r = _elbow(
        autoRect(a),
        autoRect(b),
        waypoints: const [Vec2(100, 50), Vec2(300, 50)],
      );
      expectWellFormed(r);
      _expectOrthogonal(r.points);
    });
  });

  group('rounded corners', () {
    test('arcs replace corners, clamped to half the shorter segment', () {
      const b = Rect2.fromLTWH(300, 150, 100, 100);
      final r = _elbow(
        fixedOn(a, const Vec2(100, 50), const Vec2(1, 0)),
        fixedOn(b, const Vec2(300, 200), const Vec2(-1, 0)),
        cornerRadius: 500,
      );
      final cmds = r.path.commands;
      expect(cmds.whereType<CubicTo>(), hasLength(2));
      expect(cmds[0], const MoveTo(Vec2(100, 50)));
      expect((cmds[1] as LineTo).p, near(const Vec2(150, 50)));
      expect((cmds[2] as CubicTo).p, near(const Vec2(200, 100)));
      expect((cmds[3] as LineTo).p, near(const Vec2(200, 150)));
      expect((cmds[4] as CubicTo).p, near(const Vec2(250, 200)));
      final mid = r.path.nearestPoint(
        const Vec2(150, 100) + const Vec2(50, -50) * 0.7071067811865476,
      );
      expect(mid.distance, lessThan(0.3));
      final c = r.path.commands[2] as CubicTo;
      final m = (const Vec2(150, 50) + c.c1 * 3 + c.c2 * 3 + c.p) / 8;
      expect(m.distanceTo(const Vec2(150, 100)), closeTo(50, 0.02));
      expect(r.points, hasLength(4));
      expectWellFormed(r);
    });
  });
}
