library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const List<String> pidIds = [
  'pid.tank',
  'pid.verticalDrum',
  'pid.horizontalDrum',
  'pid.column',
  'pid.centrifugalPump',
  'pid.compressor',
  'pid.heatExchanger',
  'pid.filter',
  'pid.agitator',
  'pid.gateValve',
  'pid.globeValve',
  'pid.checkValve',
  'pid.ballValve',
  'pid.controlValve',
  'pid.reliefValve',
  'pid.instrumentField',
  'pid.instrumentPanel',
  'pid.instrumentDcs',
];

const Map<String, List<String>> promisedPorts = {
  'pid.tank': ['inlet', 'outlet'],
  'pid.verticalDrum': ['inlet', 'outlet'],
  'pid.horizontalDrum': ['inlet', 'vapour', 'outlet'],
  'pid.column': ['feed', 'reflux', 'reboiler'],
  'pid.centrifugalPump': ['suction', 'discharge'],
  'pid.compressor': ['suction', 'discharge'],
  'pid.heatExchanger': ['tubeIn', 'tubeOut', 'shellIn', 'shellOut'],
  'pid.filter': ['inlet', 'outlet'],
  'pid.gateValve': ['inlet', 'outlet'],
  'pid.globeValve': ['inlet', 'outlet'],
  'pid.checkValve': ['inlet', 'outlet'],
  'pid.ballValve': ['inlet', 'outlet'],
  'pid.controlValve': ['inlet', 'outlet', 'signal'],
  'pid.reliefValve': ['inlet', 'outlet'],
};

ShapeGeometry _geometry(ShapeDef d, [double scale = 1]) => d.build(
  ShapeBuildContext(
    d.defaultWidth * scale,
    d.defaultHeight * scale,
    d.resolveParams(const {}),
  ),
);

ShapePort _port(ShapeGeometry g, String id) =>
    g.ports.firstWhere((p) => p.id == id);

void main() {
  test('the library lists exactly the frozen ids, in order', () {
    expect(pidShapes.map((d) => d.id).toList(), pidIds);
    expect(StandardShapes.pid.shapes, same(pidShapes));
    expect(StandardShapes.pid.group, 'Engineering');
  });

  test('every shape builds at its default size with n e s w first', () {
    for (final d in pidShapes) {
      final g = _geometry(d);
      expect(g.outline.isEmpty, isFalse, reason: d.id);
      expect(g.ports.take(4).map((p) => p.id), ['n', 'e', 's', 'w']);
      expect(d.keywords, isNotEmpty, reason: d.id);
    }
  });

  test('promised nozzles and terminals exist and point outwards', () {
    for (final MapEntry(key: id, value: ports) in promisedPorts.entries) {
      final d = pidShapes.firstWhere((s) => s.id == id);
      for (final scale in [1.0, 2.5]) {
        final g = _geometry(d, scale);
        final w = d.defaultWidth * scale, h = d.defaultHeight * scale;
        final centre = Vec2(w / 2, h / 2);
        for (final pid in ports) {
          final p = _port(g, pid);
          expect(p.direction.length, closeTo(1, 1e-9), reason: '$id.$pid');
          final at = Vec2(p.u * w, p.v * h);
          final out = at - centre;
          expect(
            out.x * p.direction.x + out.y * p.direction.y,
            greaterThan(0),
            reason: '$id.$pid points inwards',
          );
        }
      }
    }
  });

  test('inline valves put w and e on the pipe', () {
    for (final id in [
      'pid.gateValve',
      'pid.globeValve',
      'pid.checkValve',
      'pid.ballValve',
      'pid.controlValve',
      'pid.centrifugalPump',
    ]) {
      final d = pidShapes.firstWhere((s) => s.id == id);
      final g = _geometry(d);
      final first = id == 'pid.centrifugalPump' ? 'suction' : 'inlet';
      final last = id == 'pid.centrifugalPump' ? 'discharge' : 'outlet';
      expect(_port(g, 'w').v, closeTo(_port(g, first).v, 1e-9), reason: id);
      expect(_port(g, 'w').u, closeTo(_port(g, first).u, 1e-9), reason: id);
      expect(_port(g, 'e').v, closeTo(_port(g, last).v, 1e-9), reason: id);
      expect(_port(g, 'e').u, closeTo(_port(g, last).u, 1e-9), reason: id);
    }
    final relief = _geometry(
      pidShapes.firstWhere((s) => s.id == 'pid.reliefValve'),
    );
    expect(_port(relief, 's').v, closeTo(_port(relief, 'inlet').v, 1e-9));
    expect(_port(relief, 'e').u, closeTo(_port(relief, 'outlet').u, 1e-9));
  });

  test('roles, aspect and text follow the notation', () {
    ShapeDef d(String id) => pidShapes.firstWhere((s) => s.id == id);
    for (final id in [
      'pid.tank',
      'pid.verticalDrum',
      'pid.horizontalDrum',
      'pid.column',
    ]) {
      expect(d(id).lockAspect, isFalse, reason: id);
      expect(d(id).styleRole, StyleRole.surface, reason: id);
    }
    for (final s in pidShapes.skip(4)) {
      expect(s.lockAspect, isTrue, reason: s.id);
    }
    for (final id in [
      'pid.instrumentField',
      'pid.instrumentPanel',
      'pid.instrumentDcs',
    ]) {
      expect(d(id).styleRole, StyleRole.surface, reason: id);
      final g = _geometry(d(id));
      expect(g.textBox.bottom, lessThan(d(id).defaultHeight), reason: id);
      expect(g.textBox.top, greaterThan(0), reason: id);
    }
    expect(pidShapes.every((s) => s.hasText), isTrue);
    expect(pidShapes.any((s) => s.isContainer), isFalse);
  });
}
