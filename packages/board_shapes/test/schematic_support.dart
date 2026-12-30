library;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

void expectTerminals(ShapeDef def, List<String> terminals) {
  final g = def.build(
    ShapeBuildContext(
      def.defaultWidth,
      def.defaultHeight,
      def.resolveParams(const {}),
    ),
  );
  final ids = [for (final p in g.ports) p.id];
  expect(ids, ['n', 'e', 's', 'w', ...terminals], reason: def.id);
  final b = g.outline.bounds;
  for (final p in g.ports) {
    final at = '${def.id} port ${p.id}';
    expect(p.direction.length, closeTo(1, 1e-9), reason: at);
    final x = p.u * def.defaultWidth, y = p.v * def.defaultHeight;
    final onEdge = switch ((p.direction.x, p.direction.y)) {
      (> 0, _) => (x - b.right).abs(),
      (< 0, _) => (x - b.left).abs(),
      (_, > 0) => (y - b.bottom).abs(),
      _ => (y - b.top).abs(),
    };
    expect(onEdge, lessThan(1e-6), reason: '$at is not on its edge');
    expect(x, inInclusiveRange(b.left - 1e-6, b.right + 1e-6), reason: at);
    expect(y, inInclusiveRange(b.top - 1e-6, b.bottom + 1e-6), reason: at);
  }
}

Vec2 portAt(ShapeDef def, String id) {
  final g = def.build(ShapeBuildContext(def.defaultWidth, def.defaultHeight));
  final p = g.ports.firstWhere((p) => p.id == id);
  return Vec2(p.u * def.defaultWidth, p.v * def.defaultHeight);
}

void expectSamePoint(Vec2 actual, Vec2 expected, {String? reason}) {
  expect((actual - expected).length, lessThan(1e-6), reason: reason);
}
