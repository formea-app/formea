import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

RouteEnd autoRect(Rect2 r) => RouteEnd(
  point: r.center,
  outline: PathData.rect(r),
  bounds: r,
  isAuto: true,
);

RouteEnd autoEllipse(Rect2 r) => RouteEnd(
  point: r.center,
  outline: PathData.ellipse(r),
  bounds: r,
  isAuto: true,
);

List<(String, Vec2, Vec2)> sidesOf(Rect2 r) => [
  ('left', Vec2(r.left, r.center.y), const Vec2(-1, 0)),
  ('right', Vec2(r.right, r.center.y), const Vec2(1, 0)),
  ('top', Vec2(r.center.x, r.top), const Vec2(0, -1)),
  ('bottom', Vec2(r.center.x, r.bottom), const Vec2(0, 1)),
];

RouteEnd fixedOn(Rect2 r, Vec2 p, Vec2 dir) =>
    RouteEnd(point: p, outline: PathData.rect(r), bounds: r, direction: dir);

Matcher near(Vec2 v, [double eps = 1e-9]) => predicate<Vec2>(
  (p) => (p.x - v.x).abs() <= eps && (p.y - v.y).abs() <= eps,
  'within $eps of $v',
);

bool _finite(Vec2 v) => v.x.isFinite && v.y.isFinite;

void expectWellFormed(ConnectorRoute r) {
  for (final p in r.points) {
    expect(_finite(p), isTrue, reason: 'point $p');
  }
  expect(_finite(r.start) && _finite(r.end), isTrue);
  expect(r.startDirection.length, closeTo(1, 1e-9));
  expect(r.endDirection.length, closeTo(1, 1e-9));
  expect(r.length.isFinite, isTrue);
  final b = r.bounds;
  expect(
    [b.left, b.top, b.right, b.bottom].every((x) => x.isFinite),
    isTrue,
    reason: 'bounds $b',
  );
  for (final poly in r.path.flatten()) {
    for (final p in poly.points) {
      expect(_finite(p), isTrue);
      expect(b.inflate(1e-6).contains(p), isTrue, reason: '$p outside $b');
    }
  }
  expectMonotonicAt(r);
}

void expectMonotonicAt(ConnectorRoute r) {
  var prev = r.at(0);
  var travelled = 0.0;
  const steps = 400;
  final ds = r.length / steps;
  for (var i = 1; i <= steps; i++) {
    final cur = r.at(i / steps);
    expect(_finite(cur.point), isTrue);
    expect(cur.tangent.length, closeTo(1, 1e-9));
    final step = cur.point - prev.point;
    expect(step.length, lessThanOrEqualTo(ds + 1e-6));
    if (ds > 1e-6 && (step.length - ds).abs() <= 1e-9 * (1 + ds)) {
      expect(step.dot(cur.tangent), closeTo(ds, 1e-6 * (1 + ds)));
    }
    travelled += step.length;
    prev = cur;
  }
  expect(travelled, lessThanOrEqualTo(r.length + 1e-6));
  expect(travelled, greaterThanOrEqualTo(r.length * 0.95 - 1e-6));
}
