import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

import '../schematic_support.dart';

const Map<String, List<String>> _released = {
  'logic.and': ['in1', 'in2', 'out'],
  'logic.or': ['in1', 'in2', 'out'],
  'logic.not': ['in', 'out'],
  'logic.nand': ['in1', 'in2', 'out'],
  'logic.nor': ['in1', 'in2', 'out'],
  'logic.xor': ['in1', 'in2', 'out'],
  'logic.xnor': ['in1', 'in2', 'out'],
  'logic.buffer': ['in', 'out'],
  'logic.dFlipFlop': ['d', 'clk', 'q', 'qBar'],
  'logic.jkFlipFlop': ['j', 'clk', 'k', 'q', 'qBar'],
  'logic.mux2': ['in0', 'in1', 'sel', 'out'],
  'logic.decoder': ['a0', 'a1', 'y0', 'y1', 'y2', 'y3'],
  'logic.clock': ['out'],
  'logic.inputPin': ['out'],
  'logic.outputPin': ['in'],
};

void main() {
  test('the library lists the released ids in display order', () {
    expect([for (final d in logicShapes) d.id], _released.keys.toList());
    expect(StandardShapes.logic.shapes, same(logicShapes));
  });

  test('every pin is a port on the edge of the drawing', () {
    for (final def in logicShapes) {
      expectTerminals(def, _released[def.id]!);
    }
  });

  test('gates share one grid: inputs 20 apart, output on the centre', () {
    for (final def in logicShapes) {
      final pins = _released[def.id]!;
      if (!pins.contains('in2')) continue;
      final a = portAt(def, 'in1'), b = portAt(def, 'in2');
      final out = portAt(def, 'out');
      expect(b.y - a.y, closeTo(20, 1e-6), reason: def.id);
      expect(a.x, closeTo(b.x, 1e-6), reason: def.id);
      expect(out.y, closeTo((a.y + b.y) / 2, 1e-6), reason: def.id);
      expectSamePoint(portAt(def, 'e'), out, reason: def.id);
    }
  });

  test('blocks keep their proportions; pins and the decoder carry their '
      'text inside', () {
    for (final def in logicShapes) {
      expect(def.lockAspect, isTrue, reason: def.id);
      expect(def.styleRole, StyleRole.outline, reason: def.id);
      expect(def.hasText, isTrue, reason: def.id);
      expect(def.keywords, isNotEmpty, reason: def.id);
    }
    for (final id in ['logic.decoder', 'logic.inputPin', 'logic.outputPin']) {
      final def = StandardShapes.registry().resolve(id);
      final g = def.build(
        ShapeBuildContext(def.defaultWidth, def.defaultHeight),
      );
      final b = g.outline.bounds;
      expect(g.textBox.top, greaterThanOrEqualTo(b.top), reason: id);
      expect(g.textBox.bottom, lessThanOrEqualTo(b.bottom), reason: id);
    }
  });
}
