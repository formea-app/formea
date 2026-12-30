library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const double _eps = 1e-6;

bool _finite(Vec2 p) => p.x.isFinite && p.y.isFinite;

Iterable<Vec2> _points(PathData p) sync* {
  for (final c in p.commands) {
    switch (c) {
      case MoveTo(:final p) || LineTo(:final p):
        yield p;
      case QuadTo(:final c, :final p):
        yield c;
        yield p;
      case CubicTo(:final c1, :final c2, :final p):
        yield c1;
        yield c2;
        yield p;
      case ClosePath():
        break;
    }
  }
}

double _distance(PathData outline, Vec2 p) {
  final d = outline.nearestPoint(p).distance;
  if (d.isFinite) return d;
  final b = outline.bounds;
  final dx = p.x < b.left ? b.left - p.x : (p.x > b.right ? p.x - b.right : 0);
  final dy = p.y < b.top ? b.top - p.y : (p.y > b.bottom ? p.y - b.bottom : 0);
  return Vec2(dx.toDouble(), dy.toDouble()).length;
}

void main() {
  final shapes = StandardShapes.registry().shapes.toList();

  for (final def in shapes) {
    test('${def.id} honours the geometry contract', () {
      final sizes = <(double, double)>[
        (0, 0),
        (1, 1),
        (def.defaultWidth, def.defaultHeight),
        (10, 400),
        (400, 10),
        (2000, 2000),
      ];
      final paramSets = <Map<String, Object?>>[
        const {},
        {for (final p in def.params) p.key: p.min},
        {for (final p in def.params) p.key: p.max},
      ];
      for (final (w, h) in sizes) {
        for (final stored in paramSets) {
          final at = '${def.id} at $w×$h with $stored';
          final g = def.build(
            ShapeBuildContext(w, h, def.resolveParams(stored)),
          );

          expect(g.outline.isEmpty, isFalse, reason: at);
          for (final p in _points(g.outline)) {
            expect(_finite(p), isTrue, reason: '$at: outline $p');
          }
          for (final d in g.details) {
            for (final p in _points(d.path)) {
              expect(_finite(p), isTrue, reason: '$at: detail $p');
            }
          }

          final ob = g.outline.bounds;
          final slack = _eps + 1e-9 * (w > h ? w : h);
          expect(
            ob.left >= -slack &&
                ob.top >= -slack &&
                ob.right <= w + slack &&
                ob.bottom <= h + slack,
            isTrue,
            reason: '$at: outline $ob outside the box',
          );

          final t = g.textBox;
          expect(
            [t.left, t.top, t.right, t.bottom].every((v) => v.isFinite),
            isTrue,
            reason: '$at: text box $t',
          );
          expect(
            t.left >= -_eps &&
                t.top >= -_eps &&
                t.right <= w + _eps &&
                t.bottom <= h + _eps &&
                t.left <= t.right + _eps &&
                t.top <= t.bottom + _eps,
            isTrue,
            reason: '$at: text box $t outside the box',
          );

          expect(g.ports.length, greaterThanOrEqualTo(4), reason: at);
          final ids = g.ports.map((p) => p.id).toList();
          expect(ids.toSet().length, ids.length, reason: '$at: port ids');
          expect(ids.take(4), ['n', 'e', 's', 'w'], reason: at);
          for (final port in g.ports) {
            final pa = '$at: port ${port.id}';
            expect(port.u.isFinite && port.v.isFinite, isTrue, reason: pa);
            expect(port.u, inInclusiveRange(-_eps, 1 + _eps), reason: pa);
            expect(port.v, inInclusiveRange(-_eps, 1 + _eps), reason: pa);
            expect(port.direction.length, closeTo(1, 1e-9), reason: pa);
            final local = Vec2(port.u * w, port.v * h);
            expect(
              _distance(g.outline, local),
              lessThanOrEqualTo(1.5),
              reason: '$pa at $local is off the outline',
            );
          }
        }
      }
    });
  }

  test('handleAt and valueAt are inverse within every param range', () {
    for (final def in shapes) {
      for (final p in def.params) {
        for (final (w, h) in [
          (def.defaultWidth, def.defaultHeight),
          (37.0, 211.0),
          (500.0, 120.0),
        ]) {
          for (var i = 0; i <= 8; i++) {
            final v = p.min + (p.max - p.min) * i / 8;
            final handle = p.handleAt(w, h, v);
            expect(_finite(handle), isTrue, reason: '${def.id}.${p.key}');
            expect(
              p.valueAt(w, h, handle),
              closeTo(v, 1e-9 * (1 + v.abs())),
              reason: '${def.id}.${p.key} at $w×$h, value $v',
            );
          }
        }
      }
    }
  });

  test('builds with a context that has no resolved params use defaults', () {
    for (final def in shapes) {
      final bare = def.build(
        ShapeBuildContext(def.defaultWidth, def.defaultHeight),
      );
      final resolved = def.build(
        ShapeBuildContext(
          def.defaultWidth,
          def.defaultHeight,
          def.resolveParams(const {}),
        ),
      );
      expect(bare.outline, resolved.outline, reason: def.id);
    }
  });

  test('builds are pure: the same input gives the same geometry', () {
    for (final def in shapes) {
      final c = ShapeBuildContext(
        def.defaultWidth * 1.3,
        def.defaultHeight * 0.7,
        def.resolveParams(const {}),
      );
      final a = def.build(c), b = def.build(c);
      expect(a.outline, b.outline, reason: def.id);
      expect(a.textBox, b.textBox, reason: def.id);
      expect(
        [for (final d in a.details) d.path],
        [for (final d in b.details) d.path],
        reason: def.id,
      );
    }
  });

  test('definitions without text are the ones the catalogue marks so', () {
    final noText = shapes.where((d) => !d.hasText).map((d) => d.id).toSet();
    expect(noText, {
      'basic.bracketLeft',
      'basic.bracketRight',
      'basic.braceLeft',
      'basic.braceRight',
      'flow.or',
      'flow.summing',
      'uml.activation',
      'uml.initial',
      'uml.final',
      'uml.fork',
      'ui.slider',
      'ui.image',
      'ui.icon',
      'ui.tabBar',
      'elec.junction',
      'plan.wall',
      'plan.column',
      'plan.door',
      'plan.doubleDoor',
      'plan.slidingDoor',
      'plan.window',
      'plan.stairs',
      'plan.chair',
      'plan.bed',
      'plan.sofa',
      'plan.toilet',
      'plan.sink',
      'plan.bathtub',
    });
  });
}
