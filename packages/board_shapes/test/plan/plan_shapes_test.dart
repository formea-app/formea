library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const List<String> planIds = [
  'plan.wall',
  'plan.column',
  'plan.door',
  'plan.doubleDoor',
  'plan.slidingDoor',
  'plan.window',
  'plan.stairs',
  'plan.table',
  'plan.chair',
  'plan.bed',
  'plan.sofa',
  'plan.toilet',
  'plan.sink',
  'plan.bathtub',
  'plan.counter',
  'plan.dimension',
];

ShapeDef _def(String id) => planShapes.firstWhere((s) => s.id == id);

ShapeGeometry _geometry(ShapeDef d, double w, double h) =>
    d.build(ShapeBuildContext(w, h, d.resolveParams(const {})));

void main() {
  test('the library lists exactly the frozen ids, in order', () {
    expect(planShapes.map((d) => d.id).toList(), planIds);
    expect(StandardShapes.plan.shapes, same(planShapes));
    expect(StandardShapes.plan.group, 'Engineering');
  });

  test('every shape builds at its default size with n e s w first', () {
    for (final d in planShapes) {
      final g = _geometry(d, d.defaultWidth, d.defaultHeight);
      expect(g.outline.isEmpty, isFalse, reason: d.id);
      expect(g.ports.take(4).map((p) => p.id), ['n', 'e', 's', 'w']);
      expect(d.keywords, isNotEmpty, reason: d.id);
    }
  });

  test('only round fixtures and swinging doors keep their aspect', () {
    final locked = {
      for (final d in planShapes)
        if (d.lockAspect) d.id,
    };
    expect(locked, {
      'plan.door',
      'plan.doubleDoor',
      'plan.chair',
      'plan.toilet',
      'plan.sink',
    });
    expect(_def('plan.door').defaultWidth, _def('plan.door').defaultHeight);
  });

  test('text only where a plan writes it', () {
    final withText = {
      for (final d in planShapes)
        if (d.hasText) d.id,
    };
    expect(withText, {'plan.table', 'plan.counter', 'plan.dimension'});
    expect(planShapes.any((s) => s.isContainer), isFalse);
    expect(planShapes.every((s) => s.styleRole == StyleRole.outline), isTrue);
  });

  test('walls and columns are solid in the stroke colour', () {
    for (final id in ['plan.wall', 'plan.column']) {
      final g = _geometry(_def(id), 120, 12);
      expect(
        g.details.map((d) => d.paint),
        contains(DetailPaint.strokeFill),
        reason: id,
      );
    }
  });

  test('the dimension line writes above its line, whose ends are ports', () {
    final d = _def('plan.dimension');
    for (final (w, h) in [(200.0, 30.0), (480.0, 60.0), (40.0, 8.0)]) {
      final g = _geometry(d, w, h);
      final start = g.ports.firstWhere((p) => p.id == 'start');
      final end = g.ports.firstWhere((p) => p.id == 'end');
      expect(start.u, 0);
      expect(end.u, 1);
      expect(start.v, end.v);
      expect(start.direction, const Vec2(-1, 0));
      expect(end.direction, const Vec2(1, 0));
      expect(g.textBox.bottom, lessThanOrEqualTo(start.v * h));
    }
    expect(d.initialProps[K.tVAlign], 'bottom');
  });
}
