import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

import '../schematic_support.dart';

const Map<String, List<String>> _released = {
  'elec.resistor': ['a', 'b'],
  'elec.resistorAnsi': ['a', 'b'],
  'elec.variableResistor': ['a', 'b'],
  'elec.capacitor': ['a', 'b'],
  'elec.capacitorPolarized': ['plus', 'minus'],
  'elec.inductor': ['a', 'b'],
  'elec.diode': ['anode', 'cathode'],
  'elec.led': ['anode', 'cathode'],
  'elec.zener': ['anode', 'cathode'],
  'elec.npn': ['base', 'collector', 'emitter'],
  'elec.pnp': ['base', 'collector', 'emitter'],
  'elec.nmos': ['gate', 'drain', 'source'],
  'elec.pmos': ['gate', 'drain', 'source'],
  'elec.opAmp': ['inN', 'inP', 'out'],
  'elec.ground': [],
  'elec.battery': ['plus', 'minus'],
  'elec.dcSource': ['plus', 'minus'],
  'elec.acSource': ['a', 'b'],
  'elec.currentSource': ['a', 'b'],
  'elec.dependentVoltage': ['plus', 'minus'],
  'elec.dependentCurrent': ['a', 'b'],
  'elec.voltmeter': ['a', 'b'],
  'elec.ammeter': ['a', 'b'],
  'elec.switch': ['a', 'b'],
  'elec.chassisGround': [],
  'elec.pushButton': ['a', 'b'],
  'elec.fuse': ['a', 'b'],
  'elec.lamp': ['a', 'b'],
  'elec.motor': ['a', 'b'],
  'elec.transformer': ['p1', 'p2', 's1', 's2'],
  'elec.speaker': ['a', 'b'],
  'elec.microphone': ['a', 'b'],
  'elec.antenna': ['feed'],
  'elec.junction': [],
  'elec.terminal': [],
};

void main() {
  test('the library lists the released ids in display order', () {
    expect([for (final d in elecShapes) d.id], _released.keys.toList());
    expect(StandardShapes.elec.shapes, same(elecShapes));
  });

  test('every symbol has its terminals on the edge of its drawing', () {
    for (final def in elecShapes) {
      expectTerminals(def, _released[def.id]!);
    }
  });

  test('symbols keep their proportions and draw with the outline role', () {
    for (final def in elecShapes) {
      expect(def.lockAspect, isTrue, reason: def.id);
      expect(def.styleRole, StyleRole.outline, reason: def.id);
      expect(def.keywords, isNotEmpty, reason: def.id);
      expect(def.hasText, def.id != 'elec.junction', reason: def.id);
    }
  });

  test('two-terminal parts put w and e on their lead ends', () {
    for (final def in elecShapes) {
      final t = _released[def.id]!;
      if (t.length != 2 || def.id == 'elec.speaker') continue;
      if (def.id == 'elec.microphone') continue;
      expectSamePoint(portAt(def, 'w'), portAt(def, t[0]), reason: def.id);
      expectSamePoint(portAt(def, 'e'), portAt(def, t[1]), reason: def.id);
    }
  });

  test('transistors put n, s and w on their three leads', () {
    for (final (id, w, n, s) in [
      ('elec.npn', 'base', 'collector', 'emitter'),
      ('elec.pnp', 'base', 'collector', 'emitter'),
      ('elec.nmos', 'gate', 'drain', 'source'),
      ('elec.pmos', 'gate', 'drain', 'source'),
    ]) {
      final def = StandardShapes.registry().resolve(id);
      expectSamePoint(portAt(def, 'w'), portAt(def, w), reason: id);
      expectSamePoint(portAt(def, 'n'), portAt(def, n), reason: id);
      expectSamePoint(portAt(def, 's'), portAt(def, s), reason: id);
    }
  });

  test('grounds and the antenna connect at the end of their lead', () {
    for (final id in ['elec.ground', 'elec.chassisGround']) {
      final def = StandardShapes.registry().resolve(id);
      final top = portAt(def, 'n');
      expect(top.x, closeTo(def.defaultWidth / 2, 1e-6), reason: id);
    }
    final antenna = StandardShapes.registry().resolve('elec.antenna');
    expectSamePoint(portAt(antenna, 's'), portAt(antenna, 'feed'));
  });

  test('a narrow symbol gets a label band wide enough for a designator', () {
    for (final def in elecShapes) {
      if (!def.hasText) continue;
      expect(def.defaultWidth, greaterThanOrEqualTo(40), reason: def.id);
      expect(def.initialProps[K.fontSize], 11, reason: def.id);
    }
  });
}
