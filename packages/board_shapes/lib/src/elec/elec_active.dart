library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';
import 'elec_passive.dart' show leadAnchors, leadTerminals, leads;
import 'symbol_kit.dart';

List<UnitDetail> _diodeArt(String bar) => [
  leads(20, 40),
  UnitDetail.body(polygonSvg([20, -10, 40, 0, 20, 10])),
  UnitDetail.stroke(bar),
];

final ShapeDef elecDiode = schematicSymbol(
  id: 'elec.diode',
  name: 'Diode',
  keywords: const ['diode', 'rectifier', 'd', 'anode', 'cathode'],
  art: _diodeArt('M40 -10 V10'),
  terminals: leadTerminals(a: 'anode', b: 'cathode'),
  anchors: leadAnchors(a: 'anode', b: 'cathode'),
);

final ShapeDef elecLed = schematicSymbol(
  id: 'elec.led',
  name: 'LED',
  keywords: const ['led', 'light', 'emitting', 'diode', 'd', 'indicator'],
  art: [
    ..._diodeArt('M40 -10 V10'),
    ...arrowArt(25, -11, 32, -19, length: 4.5, half: 2),
    ...arrowArt(32, -11, 39, -19, length: 4.5, half: 2),
  ],
  terminals: leadTerminals(a: 'anode', b: 'cathode'),
  anchors: leadAnchors(a: 'anode', b: 'cathode'),
);

final ShapeDef elecZener = schematicSymbol(
  id: 'elec.zener',
  name: 'Zener diode',
  keywords: const ['zener', 'diode', 'regulator', 'reference', 'd', 'z'],
  art: _diodeArt('M36 -12 L40 -10 V10 L44 12'),
  terminals: leadTerminals(a: 'anode', b: 'cathode'),
  anchors: leadAnchors(a: 'anode', b: 'cathode'),
);

final List<UnitDetail> _bjtArt = [
  UnitDetail.body(circleSvg(28, 0, 16)),
  UnitDetail.stroke('M0 0 H22 M22 -10 V10'),
  UnitDetail.stroke('M22 -5 L34 -13 V-26 M22 5 L34 13 V26'),
];

final List<SymbolTerminal> _bjtTerminals = [
  westTerminal('base', 0, 0),
  northTerminal('collector', 34, -26),
  southTerminal('emitter', 34, 26),
];

const Map<String, String> _bjtAnchors = {
  'n': 'collector',
  's': 'emitter',
  'w': 'base',
};

final ShapeDef elecNpn = schematicSymbol(
  id: 'elec.npn',
  name: 'NPN transistor',
  keywords: const ['npn', 'transistor', 'bjt', 'bipolar', 'q'],
  art: [
    ..._bjtArt,
    UnitDetail.solid(arrowHeadSvg(31.5, 11.33, 12, 8, length: 5.5, half: 2.4)),
  ],
  terminals: _bjtTerminals,
  anchors: _bjtAnchors,
);

final ShapeDef elecPnp = schematicSymbol(
  id: 'elec.pnp',
  name: 'PNP transistor',
  keywords: const ['pnp', 'transistor', 'bjt', 'bipolar', 'q'],
  art: [
    ..._bjtArt,
    UnitDetail.solid(arrowHeadSvg(25.5, 7.33, -12, -8, length: 5.5, half: 2.4)),
  ],
  terminals: _bjtTerminals,
  anchors: _bjtAnchors,
);

final List<UnitDetail> _mosArt = [
  UnitDetail.body(circleSvg(28, 0, 16)),
  UnitDetail.stroke('M0 0 H18 M18 -9 V9'),
  UnitDetail.stroke('M23 -12 V-6 M23 -3 V3 M23 6 V12'),
  UnitDetail.stroke('M23 -9 H34 V-26 M23 9 H34 V26'),
];

final List<SymbolTerminal> _mosTerminals = [
  westTerminal('gate', 0, 0),
  northTerminal('drain', 34, -26),
  southTerminal('source', 34, 26),
];

const Map<String, String> _mosAnchors = {
  'n': 'drain',
  's': 'source',
  'w': 'gate',
};

final ShapeDef elecNmos = schematicSymbol(
  id: 'elec.nmos',
  name: 'N-channel MOSFET',
  keywords: const [
    'nmos',
    'mosfet',
    'n-channel',
    'fet',
    'transistor',
    'q',
    'm',
  ],
  art: [
    ..._mosArt,
    UnitDetail.stroke('M28 0 H34 V9'),
    UnitDetail.solid(arrowHeadSvg(23.8, 0, -1, 0, length: 5, half: 2.4)),
  ],
  terminals: _mosTerminals,
  anchors: _mosAnchors,
);

final ShapeDef elecPmos = schematicSymbol(
  id: 'elec.pmos',
  name: 'P-channel MOSFET',
  keywords: const [
    'pmos',
    'mosfet',
    'p-channel',
    'fet',
    'transistor',
    'q',
    'm',
  ],
  art: [
    ..._mosArt,
    UnitDetail.stroke('M23 0 H34 V9'),
    UnitDetail.solid(arrowHeadSvg(33, 0, 1, 0, length: 5, half: 2.4)),
  ],
  terminals: _mosTerminals,
  anchors: _mosAnchors,
);

final ShapeDef elecOpAmp = schematicSymbol(
  id: 'elec.opAmp',
  name: 'Operational amplifier',
  keywords: const [
    'op-amp',
    'opamp',
    'operational',
    'amplifier',
    'comparator',
    'u',
  ],
  art: [
    UnitDetail.stroke('M0 -12 H12 M0 12 H12 M56 0 H68'),
    UnitDetail.body(polygonSvg([12, -24, 56, 0, 12, 24])),
    UnitDetail.stroke('M15.5 -12 H21.5 M15.5 12 H21.5 M18.5 9 V15'),
  ],
  terminals: [
    westTerminal('inN', 0, -12),
    westTerminal('inP', 0, 12),
    eastTerminal('out', 68, 0),
  ],
);

final ShapeDef elecGround = schematicSymbol(
  id: 'elec.ground',
  name: 'Ground',
  keywords: const ['ground', 'earth', 'gnd', '0v', 'common'],
  art: [UnitDetail.stroke('M12 0 V10 M0 10 H24 M4 15 H20 M8 20 H16')],
);

final ShapeDef elecChassisGround = schematicSymbol(
  id: 'elec.chassisGround',
  name: 'Chassis ground',
  keywords: const ['chassis', 'frame', 'ground', 'earth', 'gnd', 'masa'],
  art: [
    UnitDetail.stroke(
      'M12 0 V10 M0 10 H24 M4 10 L0 17 M12 10 L8 17 M20 10 L16 17',
    ),
  ],
);

final ShapeDef elecBattery = schematicSymbol(
  id: 'elec.battery',
  name: 'Battery',
  keywords: const ['battery', 'cell', 'dc', 'power', 'b', 'bt', 'vbat'],
  art: [
    UnitDetail.stroke('M0 0 H20 M27.5 0 H32 M40 0 H60'),
    UnitDetail.stroke('M20 -11 V11 M32 -11 V11'),
    UnitDetail.solid(rectSvg(25, -5.5, 27.5, 5.5)),
    UnitDetail.solid(rectSvg(37.5, -5.5, 40, 5.5)),
    UnitDetail.stroke('M9 -8 H15 M12 -11 V-5'),
  ],
  terminals: leadTerminals(a: 'plus', b: 'minus'),
  anchors: leadAnchors(a: 'plus', b: 'minus'),
);

List<UnitDetail> _sourceArt(List<UnitDetail> inside) => [
  leads(16, 44),
  UnitDetail.body(circleSvg(30, 0, 14)),
  ...inside,
];

final ShapeDef elecDcSource = schematicSymbol(
  id: 'elec.dcSource',
  name: 'DC voltage source',
  keywords: const [
    'dc',
    'voltage',
    'source',
    'supply',
    'power',
    'tensión',
    'v',
    'vcc',
  ],
  art: _sourceArt([UnitDetail.stroke('M20 0 H26 M23 -3 V3 M34 0 H40')]),
  terminals: leadTerminals(a: 'plus', b: 'minus'),
);

final ShapeDef elecAcSource = schematicSymbol(
  id: 'elec.acSource',
  name: 'AC source',
  keywords: const [
    'ac',
    'alternating',
    'source',
    'sine',
    'generator',
    'mains',
    'v',
  ],
  art: _sourceArt([
    UnitDetail.stroke('M21 0 C23.5 -9 27.5 -9 30 0 C32.5 9 36.5 9 39 0'),
  ]),
  terminals: leadTerminals(),
);

final ShapeDef elecCurrentSource = schematicSymbol(
  id: 'elec.currentSource',
  name: 'Current source',
  keywords: const ['current', 'source', 'constant', 'i', 'ampere'],
  art: _sourceArt(arrowArt(21, 0, 39, 0, length: 6, half: 3)),
  terminals: leadTerminals(),
);

List<UnitDetail> _dependentArt(List<UnitDetail> inside) => [
  leads(13, 47),
  UnitDetail.body(polygonSvg([13, 0, 30, -17, 47, 0, 30, 17])),
  ...inside,
];

final ShapeDef elecDependentVoltage = schematicSymbol(
  id: 'elec.dependentVoltage',
  name: 'Dependent voltage source',
  keywords: const [
    'dependent',
    'controlled',
    'voltage',
    'source',
    'tensión',
    'vcvs',
    'ccvs',
    'e',
    'h',
  ],
  art: _dependentArt([UnitDetail.stroke('M20 0 H26 M23 -3 V3 M34 0 H40')]),
  terminals: leadTerminals(a: 'plus', b: 'minus'),
);

final ShapeDef elecDependentCurrent = schematicSymbol(
  id: 'elec.dependentCurrent',
  name: 'Dependent current source',
  keywords: const [
    'dependent',
    'controlled',
    'current',
    'source',
    'vccs',
    'cccs',
    'g',
    'f',
  ],
  art: _dependentArt(arrowArt(21, 0, 39, 0, length: 6, half: 3)),
  terminals: leadTerminals(),
);

final ShapeDef elecVoltmeter = schematicSymbol(
  id: 'elec.voltmeter',
  name: 'Voltmeter',
  keywords: const ['voltmeter', 'meter', 'voltage', 'volt', 'measure', 'v'],
  art: _sourceArt([UnitDetail.stroke('M25 -6 L30 6 L35 -6')]),
  terminals: leadTerminals(),
);

final ShapeDef elecAmmeter = schematicSymbol(
  id: 'elec.ammeter',
  name: 'Ammeter',
  keywords: const [
    'ammeter',
    'amperemeter',
    'meter',
    'current',
    'ampere',
    'measure',
    'a',
  ],
  art: _sourceArt([UnitDetail.stroke('M25 6 L30 -6 L35 6 M26.7 2 H33.3')]),
  terminals: leadTerminals(),
);

final ShapeDef elecJunction = schematicSymbol(
  id: 'elec.junction',
  name: 'Junction',
  keywords: const ['junction', 'dot', 'node', 'connection', 'join'],
  art: [UnitDetail.solid(circleSvg(4, 4, 4))],
  labelHeight: 0,
  minWidth: 2,
  minHeight: 2,
);

final ShapeDef elecTerminal = schematicSymbol(
  id: 'elec.terminal',
  name: 'Terminal',
  keywords: const [
    'terminal',
    'connection',
    'pin',
    'port',
    'net',
    'connector',
    'x',
    'borne',
  ],
  art: [UnitDetail.body(circleSvg(4, 0, 4)), UnitDetail.stroke('M8 0 H20')],
);
