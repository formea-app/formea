import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

List<String> _ids(List<ShapeSearchHit> hits) => [
  for (final h in hits) h.def.id,
];

void main() {
  final libs = StandardShapes.libraries;

  test('Spanish names find the shapes, accents optional', () {
    final index = ShapeSearchIndex(libs, l10nOf('es'));
    final cases = {
      'resistencia': 'elec.resistor',
      'condensador polarizado': 'elec.capacitorPolarized',
      'compuerta nand': 'logic.nand',
      'puerta nand': 'logic.nand',
      'biestable': 'logic.dFlipFlop',
      'compuerta exclusiva': 'bpmn.exclusiveGateway',
      'evento de inicio': 'bpmn.startEvent',
      'valvula de bola': 'pid.ballValve',
      'bomba centrifuga': 'pid.centrifugalPump',
      'puerta corredera': 'plan.slidingDoor',
      'banera': 'plan.bathtub',
      'casilla': 'ui.checkbox',
      'barra de navegacion': 'ui.navBar',
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      expect(_ids(index.search(key)), contains(value), reason: key);
    }
  });

  test('English names and keywords find them in both languages', () {
    for (final locale in ['en', 'es']) {
      final index = ShapeSearchIndex(libs, l10nOf(locale));
      final cases = {
        'resistor': 'elec.resistorAnsi',
        'mosfet': 'elec.nmos',
        'xor': 'logic.xor',
        'flip-flop': 'logic.jkFlipFlop',
        'gateway': 'bpmn.parallelGateway',
        'swimlane': 'bpmn.lane',
        'control valve': 'pid.controlValve',
        'door': 'plan.door',
        'wireframe': 'ui.phone',
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        expect(
          _ids(index.search(key)),
          contains(value),
          reason: '$locale $key',
        );
      }
    }
  });

  test('every library group has a heading in both languages', () {
    for (final locale in ['en', 'es']) {
      final l = l10nOf(locale);
      for (final lib in libs) {
        final label = libraryGroupLabel(l, lib.group);
        expect(label, isNotEmpty, reason: '$locale ${lib.group}');
        if (locale == 'es') {
          expect(
            label == lib.group && lib.group != 'Software',
            isFalse,
            reason: 'es ${lib.group} is not translated',
          );
        }
      }
    }
  });
}
