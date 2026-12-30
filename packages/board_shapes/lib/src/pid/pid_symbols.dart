library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

const double _labelWidth = 64;

final ShapeDef pidCentrifugalPump = SymbolShapeDef(
  id: 'pid.centrifugalPump',
  defaultWidth: _labelWidth,
  name: 'Centrifugal pump',
  keywords: const ['pump', 'centrifugal', 'rotating', 'impeller', 'liquid'],
  art: [
    UnitDetail.body(circleSvg(20, 22, 16)),
    UnitDetail.stroke('M0 22 H4 M20 6 H42'),
    UnitDetail.stroke('M10 34 L6 44 H34 L30 34'),
  ],
  terminals: [westTerminal('suction', 0, 22), eastTerminal('discharge', 42, 6)],
  anchors: const {'w': 'suction', 'e': 'discharge'},
);

final ShapeDef pidCompressor = SymbolShapeDef(
  id: 'pid.compressor',
  defaultWidth: _labelWidth,
  name: 'Compressor',
  keywords: const ['compressor', 'blower', 'gas', 'rotating', 'turbo'],
  art: [
    UnitDetail.body(polygonSvg([0, 0, 44, 10, 44, 30, 0, 40])),
  ],
  terminals: [
    westTerminal('suction', 0, 20),
    eastTerminal('discharge', 44, 20),
  ],
);

final ShapeDef pidHeatExchanger = SymbolShapeDef(
  id: 'pid.heatExchanger',
  name: 'Shell and tube heat exchanger',
  keywords: const [
    'heat exchanger',
    'exchanger',
    'shell',
    'tube',
    'cooler',
    'heater',
    'condenser',
    'reboiler',
  ],
  art: [
    UnitDetail.body('M22 8 H96 A10 18 0 0 1 96 44 H22 Z'),
    UnitDetail.body(rectSvg(6, 8, 22, 44)),
    UnitDetail.stroke('M6 26 H22 M22 20 H90 A6 6 0 0 1 90 32 H22'),
    UnitDetail.stroke('M14 8 V0 M14 44 V52 M36 8 V0 M82 44 V52'),
  ],
  terminals: [
    northTerminal('tubeIn', 14, 0),
    southTerminal('tubeOut', 14, 52),
    northTerminal('shellIn', 36, 0),
    southTerminal('shellOut', 82, 52),
  ],
);

final ShapeDef pidFilter = SymbolShapeDef(
  id: 'pid.filter',
  defaultWidth: _labelWidth,
  name: 'Filter',
  keywords: const ['filter', 'strainer', 'screen', 'separator'],
  art: [
    UnitDetail.body(polygonSvg([0, 16, 16, 0, 32, 16, 16, 32])),
    UnitDetail.stroke('M16 4 V9 M16 13.5 V18.5 M16 23 V28'),
  ],
  terminals: [westTerminal('inlet', 0, 16), eastTerminal('outlet', 32, 16)],
);

final ShapeDef pidAgitator = SymbolShapeDef(
  id: 'pid.agitator',
  defaultWidth: _labelWidth,
  name: 'Mixer / agitator',
  keywords: const ['agitator', 'mixer', 'stirrer', 'impeller', 'blender'],
  art: [
    UnitDetail.body(roundRectSvg(10, 0, 30, 14, 2)),
    UnitDetail.stroke('M20 14 V56 M6 56 H34'),
    UnitDetail.body(rectSvg(4, 50, 10, 62)),
    UnitDetail.body(rectSvg(30, 50, 36, 62)),
  ],
);

const String _leftHalf = 'M0 0 L16 8 L0 16 Z';

const String _rightHalf = 'M32 0 L16 8 L32 16 Z';

List<SymbolTerminal> _inline(double y) => [
  westTerminal('inlet', 0, y),
  eastTerminal('outlet', 32, y),
];

final ShapeDef pidGateValve = SymbolShapeDef(
  id: 'pid.gateValve',
  defaultWidth: _labelWidth,
  name: 'Gate valve',
  keywords: const ['valve', 'gate', 'block', 'isolation', 'shutoff'],
  art: [UnitDetail.body(_leftHalf), UnitDetail.body(_rightHalf)],
  terminals: _inline(8),
);

final ShapeDef pidGlobeValve = SymbolShapeDef(
  id: 'pid.globeValve',
  defaultWidth: _labelWidth,
  name: 'Globe valve',
  keywords: const ['valve', 'globe', 'throttling', 'regulating'],
  art: [
    UnitDetail.body(_leftHalf),
    UnitDetail.body(_rightHalf),
    UnitDetail.solid(circleSvg(16, 8, 3.5)),
  ],
  terminals: _inline(8),
);

final ShapeDef pidCheckValve = SymbolShapeDef(
  id: 'pid.checkValve',
  defaultWidth: _labelWidth,
  name: 'Check valve',
  keywords: const ['valve', 'check', 'non-return', 'non return', 'one-way'],
  art: [UnitDetail.body(_leftHalf), UnitDetail.solid(_rightHalf)],
  terminals: _inline(8),
);

final ShapeDef pidBallValve = SymbolShapeDef(
  id: 'pid.ballValve',
  defaultWidth: _labelWidth,
  name: 'Ball valve',
  keywords: const ['valve', 'ball', 'quarter turn', 'isolation'],
  art: [
    UnitDetail.body('M0 0 L11.53 5.76 A5 5 0 0 0 11.53 10.24 L0 16 Z'),
    UnitDetail.body('M32 0 L20.47 5.76 A5 5 0 0 1 20.47 10.24 L32 16 Z'),
    UnitDetail.body(circleSvg(16, 8, 5)),
  ],
  terminals: _inline(8),
);

final ShapeDef pidControlValve = SymbolShapeDef(
  id: 'pid.controlValve',
  defaultWidth: _labelWidth,
  name: 'Control valve',
  keywords: const [
    'valve',
    'control',
    'actuator',
    'diaphragm',
    'pneumatic',
    'modulating',
    'fcv',
  ],
  art: [
    UnitDetail.body('M0 24 L16 32 L0 40 Z'),
    UnitDetail.body('M32 24 L16 32 L32 40 Z'),
    UnitDetail.stroke('M16 32 V14'),
    UnitDetail.body('M4 14 H28 A12 12 0 0 0 4 14 Z'),
  ],
  terminals: [..._inline(32), northTerminal('signal', 16, 2)],
  anchors: const {'w': 'inlet', 'e': 'outlet'},
);

final ShapeDef pidReliefValve = SymbolShapeDef(
  id: 'pid.reliefValve',
  defaultWidth: _labelWidth,
  name: 'Relief valve',
  keywords: const [
    'valve',
    'relief',
    'safety',
    'psv',
    'prv',
    'pressure',
    'spring',
  ],
  art: [
    UnitDetail.body('M8 42 L16 26 L24 42 Z'),
    UnitDetail.body('M32 18 L16 26 L32 34 Z'),
    UnitDetail.stroke('M16 26 V20 L10 18 L22 14 L10 10 L22 6 L16 4 M8 2 H24'),
  ],
  terminals: [southTerminal('inlet', 16, 42), eastTerminal('outlet', 32, 26)],
  anchors: const {'s': 'inlet', 'e': 'outlet'},
);

const double _bubble = 44;

const double _bubbleText = _bubble / 2 * (1 - inscribedFactor);

const Map<String, Object?> _bubbleProps = {K.fontSize: 11, K.tPad: 1};

SymbolShapeDef _instrument(
  String id,
  String name,
  List<String> keywords,
  List<UnitDetail> art,
) => SymbolShapeDef(
  id: id,
  name: name,
  keywords: keywords,
  art: art,
  styleRole: StyleRole.surface,
  textRect: const Rect2.fromLTRB(
    _bubbleText,
    _bubbleText,
    _bubble - _bubbleText,
    _bubble - _bubbleText,
  ),
  initialProps: _bubbleProps,
);

final ShapeDef pidInstrumentField = _instrument(
  'pid.instrumentField',
  'Field instrument',
  const ['instrument', 'bubble', 'field', 'tag', 'transmitter', 'isa'],
  [UnitDetail.body(circleSvg(_bubble / 2, _bubble / 2, _bubble / 2))],
);

final ShapeDef pidInstrumentPanel = _instrument(
  'pid.instrumentPanel',
  'Panel instrument',
  const ['instrument', 'bubble', 'panel', 'control room', 'board', 'isa'],
  [
    UnitDetail.body(circleSvg(_bubble / 2, _bubble / 2, _bubble / 2)),
    UnitDetail.stroke('M0 ${_bubble / 2} H$_bubble'),
  ],
);

final ShapeDef pidInstrumentDcs = _instrument(
  'pid.instrumentDcs',
  'DCS function',
  const [
    'instrument',
    'dcs',
    'shared display',
    'control system',
    'bubble',
    'isa',
  ],
  [
    UnitDetail.body(rectSvg(0, 0, _bubble, _bubble)),
    UnitDetail.stroke(circleSvg(_bubble / 2, _bubble / 2, _bubble / 2)),
  ],
);
