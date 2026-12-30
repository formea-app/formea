library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';
import 'symbol_kit.dart';

List<SymbolTerminal> leadTerminals({
  String a = 'a',
  String b = 'b',
  double length = 60,
}) => [westTerminal(a, 0, 0), eastTerminal(b, length, 0)];

Map<String, String> leadAnchors({String a = 'a', String b = 'b'}) => {
  'w': a,
  'e': b,
};

UnitDetail leads(double from, double to, {double length = 60}) =>
    UnitDetail.stroke('M0 0 H$from M$to 0 H$length');

final ShapeDef elecResistor = schematicSymbol(
  id: 'elec.resistor',
  name: 'Resistor',
  keywords: const ['resistor', 'resistance', 'r', 'ohm', 'iec'],
  art: [leads(15, 45), UnitDetail.body(rectSvg(15, -6, 45, 6))],
  terminals: leadTerminals(),
);

final ShapeDef elecResistorAnsi = schematicSymbol(
  id: 'elec.resistorAnsi',
  name: 'Resistor (ANSI)',
  keywords: const ['resistor', 'resistance', 'r', 'ohm', 'ansi', 'zigzag'],
  art: [
    UnitDetail.stroke(
      'M0 0 H15 L17.5 -6 L22.5 6 L27.5 -6 L32.5 6 L37.5 -6 L42.5 6 '
      'L45 0 H60',
    ),
  ],
  terminals: leadTerminals(),
);

final ShapeDef elecVariableResistor = schematicSymbol(
  id: 'elec.variableResistor',
  name: 'Variable resistor',
  keywords: const [
    'variable',
    'resistor',
    'rheostat',
    'adjustable',
    'trimmer',
    'r',
  ],
  art: [
    leads(15, 45),
    UnitDetail.body(rectSvg(15, -6, 45, 6)),
    ...arrowArt(12, 13, 48, -13, length: 6, half: 2.5),
  ],
  terminals: leadTerminals(),
  anchors: leadAnchors(),
);

final ShapeDef elecCapacitor = schematicSymbol(
  id: 'elec.capacitor',
  name: 'Capacitor',
  keywords: const ['capacitor', 'condenser', 'condensador', 'c', 'farad'],
  art: [leads(26, 34), UnitDetail.stroke('M26 -11 V11 M34 -11 V11')],
  terminals: leadTerminals(),
);

final ShapeDef elecCapacitorPolarized = schematicSymbol(
  id: 'elec.capacitorPolarized',
  name: 'Polarized capacitor',
  keywords: const [
    'polarized',
    'polarised',
    'electrolytic',
    'capacitor',
    'condensador',
    'c',
  ],
  art: [
    UnitDetail.stroke('M0 0 H26 M34.5 0 H60'),
    UnitDetail.stroke('M26 -11 V11 M37.5 -11 Q31.5 0 37.5 11'),
    UnitDetail.stroke('M16 -7 H22 M19 -10 V-4'),
  ],
  terminals: leadTerminals(a: 'plus', b: 'minus'),
  anchors: leadAnchors(a: 'plus', b: 'minus'),
);

final ShapeDef elecInductor = schematicSymbol(
  id: 'elec.inductor',
  name: 'Inductor',
  keywords: const ['inductor', 'coil', 'choke', 'l', 'henry'],
  art: [
    UnitDetail.stroke(
      'M0 0 H10 A5 5 0 0 1 20 0 A5 5 0 0 1 30 0 A5 5 0 0 1 40 0 '
      'A5 5 0 0 1 50 0 H60',
    ),
  ],
  terminals: leadTerminals(),
  anchors: leadAnchors(),
);

final ShapeDef elecFuse = schematicSymbol(
  id: 'elec.fuse',
  name: 'Fuse',
  keywords: const ['fuse', 'protection', 'f', 'breaker'],
  art: [UnitDetail.body(rectSvg(15, -5, 45, 5)), UnitDetail.stroke('M0 0 H60')],
  terminals: leadTerminals(),
);

final ShapeDef elecSwitch = schematicSymbol(
  id: 'elec.switch',
  name: 'Switch (SPST)',
  keywords: const ['switch', 'spst', 'toggle', 'contact', 'open', 's', 'sw'],
  art: [
    UnitDetail.stroke('M0 0 H18 M42 0 H60 M21.8 -0.9 L40 -12'),
    UnitDetail.body(circleSvg(20, 0, 2)),
    UnitDetail.body(circleSvg(40, 0, 2)),
  ],
  terminals: leadTerminals(),
  anchors: leadAnchors(),
);

final ShapeDef elecPushButton = schematicSymbol(
  id: 'elec.pushButton',
  name: 'Push button',
  keywords: const [
    'push',
    'button',
    'pushbutton',
    'momentary',
    'switch',
    'no',
    's',
  ],
  art: [
    UnitDetail.stroke('M0 0 H18 M42 0 H60'),
    UnitDetail.body(circleSvg(20, 0, 2)),
    UnitDetail.body(circleSvg(40, 0, 2)),
    UnitDetail.stroke('M16 -6 H44 M30 -6 V-16 M23 -16 H37'),
  ],
  terminals: leadTerminals(),
  anchors: leadAnchors(),
);

final ShapeDef elecLamp = schematicSymbol(
  id: 'elec.lamp',
  name: 'Lamp',
  keywords: const ['lamp', 'light', 'bulb', 'indicator', 'h', 'lp'],
  art: [
    leads(18, 42),
    UnitDetail.body(circleSvg(30, 0, 12)),
    UnitDetail.stroke('M21.51 -8.49 L38.49 8.49 M21.51 8.49 L38.49 -8.49'),
  ],
  terminals: leadTerminals(),
);

final ShapeDef elecMotor = schematicSymbol(
  id: 'elec.motor',
  name: 'Motor',
  keywords: const ['motor', 'm', 'electric', 'machine', 'fan'],
  art: [
    leads(16, 44),
    UnitDetail.body(circleSvg(30, 0, 14)),
    UnitDetail.stroke('M24.5 6 V-6 L30 2 L35.5 -6 V6'),
  ],
  terminals: leadTerminals(),
);

String _coil(double x, {required bool right}) {
  final s = right ? 1 : 0;
  return 'M$x -20 A5 5 0 0 $s $x -10 A5 5 0 0 $s $x 0 '
      'A5 5 0 0 $s $x 10 A5 5 0 0 $s $x 20';
}

final ShapeDef elecTransformer = schematicSymbol(
  id: 'elec.transformer',
  name: 'Transformer',
  keywords: const [
    'transformer',
    'coil',
    'core',
    'primary',
    'secondary',
    't',
    'tr',
  ],
  art: [
    UnitDetail.stroke('M0 -20 H12 M0 20 H12 M36 -20 H48 M36 20 H48'),
    UnitDetail.stroke(_coil(12, right: true)),
    UnitDetail.stroke(_coil(36, right: false)),
    UnitDetail.stroke('M22 -20 V20 M26 -20 V20'),
  ],
  terminals: [
    westTerminal('p1', 0, -20),
    westTerminal('p2', 0, 20),
    eastTerminal('s1', 48, -20),
    eastTerminal('s2', 48, 20),
  ],
);

final ShapeDef elecSpeaker = schematicSymbol(
  id: 'elec.speaker',
  name: 'Speaker',
  keywords: const ['speaker', 'loudspeaker', 'audio', 'sound', 'ls', 'sp'],
  art: [
    UnitDetail.stroke('M0 -4 H12 M0 4 H12'),
    UnitDetail.body(rectSvg(12, -8, 20, 8)),
    UnitDetail.body(polygonSvg([20, -8, 32, -18, 32, 18, 20, 8])),
  ],
  terminals: [westTerminal('a', 0, -4), westTerminal('b', 0, 4)],
);

final ShapeDef elecMicrophone = schematicSymbol(
  id: 'elec.microphone',
  name: 'Microphone',
  keywords: const ['microphone', 'mic', 'audio', 'sound', 'input', 'mk'],
  art: [
    UnitDetail.stroke('M0 -6 H12 M0 6 H12'),
    UnitDetail.body(circleSvg(24, 0, 12)),
    UnitDetail.stroke('M12 -12 V12'),
  ],
  terminals: [westTerminal('a', 0, -6), westTerminal('b', 0, 6)],
);

final ShapeDef elecAntenna = schematicSymbol(
  id: 'elec.antenna',
  name: 'Antenna',
  keywords: const ['antenna', 'aerial', 'radio', 'rf', 'wireless', 'ant'],
  art: [UnitDetail.stroke('M2 0 H22 L12 14 Z M12 0 V30')],
  terminals: [southTerminal('feed', 12, 30)],
);
