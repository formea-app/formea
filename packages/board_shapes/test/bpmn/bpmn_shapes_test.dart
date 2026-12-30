library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const List<String> bpmnIds = [
  'bpmn.startEvent',
  'bpmn.startMessage',
  'bpmn.startTimer',
  'bpmn.startError',
  'bpmn.intermediateEvent',
  'bpmn.intermediateMessageCatch',
  'bpmn.intermediateMessageThrow',
  'bpmn.intermediateTimer',
  'bpmn.intermediateError',
  'bpmn.endEvent',
  'bpmn.endMessage',
  'bpmn.endError',
  'bpmn.task',
  'bpmn.userTask',
  'bpmn.serviceTask',
  'bpmn.subProcess',
  'bpmn.exclusiveGateway',
  'bpmn.parallelGateway',
  'bpmn.inclusiveGateway',
  'bpmn.eventGateway',
  'bpmn.dataObject',
  'bpmn.dataStore',
  'bpmn.pool',
  'bpmn.lane',
  'bpmn.annotation',
];

ShapeGeometry _default(ShapeDef d) => d.build(
  ShapeBuildContext(d.defaultWidth, d.defaultHeight, d.resolveParams({})),
);

ShapeDef _d(String id) => bpmnShapes.firstWhere((d) => d.id == id);

void main() {
  test('the library lists exactly the frozen ids, in order', () {
    expect(bpmnShapes.map((d) => d.id).toList(), bpmnIds);
    expect(StandardShapes.bpmn.shapes, same(bpmnShapes));
    expect(StandardShapes.bpmn.group, 'Business');
  });

  test('events: a circle that keeps its shape, the label below it', () {
    for (final d in bpmnShapes.where(
      (d) =>
          d.id.contains('Event') ||
          d.id.startsWith('bpmn.start') ||
          d.id.startsWith('bpmn.intermediate') ||
          d.id.startsWith('bpmn.end'),
    )) {
      expect(d.lockAspect, isTrue, reason: d.id);
      expect(d.hasText, isTrue, reason: d.id);
      final g = _default(d);
      final circle = g.outline.bounds;
      expect(circle.width, closeTo(36, 1e-6), reason: d.id);
      expect(circle.height, closeTo(36, 1e-6), reason: d.id);
      expect(g.textBox.top, greaterThanOrEqualTo(circle.bottom - 1e-6));
      for (final p in g.ports) {
        final at = Vec2(p.u * d.defaultWidth, p.v * d.defaultHeight);
        expect(
          (at - circle.center).length,
          closeTo(18, 1e-6),
          reason: '${d.id} ${p.id}',
        );
      }
    }
  });

  test('a start is a thin ring, an intermediate a double, an end a thick', () {
    List<DetailPaint> paints(String id) => [
      for (final x in _default(_d(id)).details) x.paint,
    ];
    expect(paints('bpmn.startEvent'), [DetailPaint.fillAndStroke]);
    expect(paints('bpmn.intermediateEvent'), [
      DetailPaint.fillAndStroke,
      DetailPaint.stroke,
    ]);
    expect(paints('bpmn.endEvent'), [
      DetailPaint.fillAndStroke,
      DetailPaint.strokeFill,
    ]);
    expect(
      paints('bpmn.intermediateMessageCatch').skip(2),
      everyElement(DetailPaint.stroke),
    );
    expect(
      paints('bpmn.intermediateMessageThrow').skip(2),
      everyElement(DetailPaint.strokeFill),
    );
    expect(paints('bpmn.endError').last, DetailPaint.strokeFill);
    expect(paints('bpmn.intermediateError').last, DetailPaint.stroke);
  });

  test('gateways connect on the corners of their diamond', () {
    for (final id in [
      'bpmn.exclusiveGateway',
      'bpmn.parallelGateway',
      'bpmn.inclusiveGateway',
      'bpmn.eventGateway',
    ]) {
      final d = _d(id);
      final g = _default(d);
      expect(d.styleRole, StyleRole.surface, reason: id);
      expect(g.outline.bounds.width, closeTo(50, 1e-6), reason: id);
      for (final p in g.ports) {
        final at = Vec2(p.u * d.defaultWidth, p.v * d.defaultHeight);
        expect(
          g.outline.nearestPoint(at).distance,
          lessThan(1e-6),
          reason: '$id ${p.id}',
        );
      }
    }
  });

  test('activities stretch and keep their glyph at its size', () {
    final task = _d('bpmn.userTask');
    expect(task.lockAspect, isFalse);
    Rect2 glyph(double w, double h) =>
        task.build(ShapeBuildContext(w, h)).details.first.path.bounds;
    final small = glyph(120, 80), big = glyph(480, 320);
    expect(big.width, closeTo(small.width, 1e-6));
    expect(big.left, closeTo(small.left, 1e-6));
  });

  test('pools and lanes are containers titled in a turned band', () {
    for (final id in ['bpmn.pool', 'bpmn.lane']) {
      final d = _d(id);
      expect(d.isContainer, isTrue, reason: id);
      final g = _default(d);
      expect(g.textTurns, 3, reason: id);
      expect(g.textBox.width, closeTo(30, 1e-6), reason: id);
      expect(g.textBox.height, closeTo(d.defaultHeight, 1e-6), reason: id);
      final wide = d.build(
        ShapeBuildContext(d.defaultWidth, d.defaultHeight, {'band': 60}),
      );
      expect(wide.textBox.width, closeTo(60, 1e-6), reason: id);
    }
  });
}
