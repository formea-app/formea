library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';
import '../elec/symbol_kit.dart';
import 'logic_glyphs.dart';

UnitDetail _clockMark(double y) =>
    UnitDetail.stroke('M10 ${y - 6} L18 $y L10 ${y + 6}');

List<UnitDetail> _outputs() => [
  UnitDetail.stroke('M50 -20 H60 M50 20 H60'),
  ...glyphArt('Q', 41, -24),
  ...glyphArt('_Q', 41, 16),
];

final ShapeDef logicDFlipFlop = schematicSymbol(
  id: 'logic.dFlipFlop',
  name: 'D flip-flop',
  keywords: const [
    'd',
    'flip-flop',
    'flipflop',
    'latch',
    'register',
    'memory',
    'ff',
    'biestable',
  ],
  art: [
    UnitDetail.body(rectSvg(10, -30, 50, 30)),
    UnitDetail.stroke('M0 -20 H10 M0 20 H10'),
    _clockMark(20),
    ...glyphArt('D', 14, -24),
    ..._outputs(),
  ],
  terminals: [
    westTerminal('d', 0, -20),
    westTerminal('clk', 0, 20),
    eastTerminal('q', 60, -20),
    eastTerminal('qBar', 60, 20),
  ],
);

final ShapeDef logicJkFlipFlop = schematicSymbol(
  id: 'logic.jkFlipFlop',
  name: 'JK flip-flop',
  keywords: const [
    'jk',
    'flip-flop',
    'flipflop',
    'memory',
    'toggle',
    'ff',
    'biestable',
  ],
  art: [
    UnitDetail.body(rectSvg(10, -30, 50, 30)),
    UnitDetail.stroke('M0 -20 H10 M0 0 H10 M0 20 H10'),
    _clockMark(0),
    ...glyphArt('J', 14, -24),
    ...glyphArt('K', 14, 16),
    ..._outputs(),
  ],
  terminals: [
    westTerminal('j', 0, -20),
    westTerminal('clk', 0, 0),
    westTerminal('k', 0, 20),
    eastTerminal('q', 60, -20),
    eastTerminal('qBar', 60, 20),
  ],
);

final ShapeDef logicMux2 = schematicSymbol(
  id: 'logic.mux2',
  name: 'Multiplexer 2:1',
  keywords: const [
    'multiplexer',
    'mux',
    'selector',
    'select',
    '2:1',
    'data',
    'u',
  ],
  art: [
    UnitDetail.stroke('M0 -10 H10 M0 10 H10 M40 0 H50 M25 24 V38'),
    UnitDetail.body(polygonSvg([10, -30, 40, -18, 40, 18, 10, 30])),
    ...glyphArt('0', 14, -14),
    ...glyphArt('1', 14, 6),
  ],
  terminals: [
    westTerminal('in0', 0, -10),
    westTerminal('in1', 0, 10),
    southTerminal('sel', 25, 38),
    eastTerminal('out', 50, 0),
  ],
);

final ShapeDef logicDecoder = schematicSymbol(
  id: 'logic.decoder',
  name: 'Decoder',
  keywords: const [
    'decoder',
    'demultiplexer',
    'demux',
    '2:4',
    'address',
    'block',
    'u',
  ],
  art: [
    UnitDetail.body(rectSvg(10, -40, 60, 40)),
    UnitDetail.stroke(
      'M0 -10 H10 M0 10 H10 M60 -30 H70 M60 -10 H70 M60 10 H70 M60 30 H70',
    ),
    ...glyphArt('0', 14, -14),
    ...glyphArt('1', 14, 6),
    for (var i = 0; i < 4; i++) ...glyphArt('$i', 51, -34.0 + 20 * i),
  ],
  terminals: [
    westTerminal('a0', 0, -10),
    westTerminal('a1', 0, 10),
    for (var i = 0; i < 4; i++) eastTerminal('y$i', 70, -30.0 + 20 * i),
  ],
  textRect: const Rect2.fromLTRB(21, -38, 49, 38),
  initialProps: {K.fontSize: 11, K.tPad: 2},
);

final ShapeDef logicClock = schematicSymbol(
  id: 'logic.clock',
  name: 'Clock source',
  keywords: const [
    'clock',
    'clk',
    'oscillator',
    'square',
    'wave',
    'timer',
    'source',
  ],
  art: [
    UnitDetail.body(rectSvg(0, -12, 30, 12)),
    UnitDetail.stroke('M5 5 H10 V-5 H15 V5 H20 V-5 H25'),
    UnitDetail.stroke('M30 0 H40'),
  ],
  terminals: [eastTerminal('out', 40, 0)],
);

final ShapeDef logicInputPin = schematicSymbol(
  id: 'logic.inputPin',
  name: 'Input pin',
  keywords: const ['input', 'pin', 'port', 'signal', 'in', 'terminal'],
  art: [
    UnitDetail.body(polygonSvg([0, -10, 36, -10, 44, 0, 36, 10, 0, 10])),
    UnitDetail.stroke('M44 0 H54'),
  ],
  terminals: [eastTerminal('out', 54, 0)],
  textRect: const Rect2.fromLTRB(2, -9, 38, 9),
  initialProps: {K.fontSize: 11, K.tPad: 2},
);

final ShapeDef logicOutputPin = schematicSymbol(
  id: 'logic.outputPin',
  name: 'Output pin',
  keywords: const ['output', 'pin', 'port', 'signal', 'out', 'terminal'],
  art: [
    UnitDetail.stroke('M0 0 H10'),
    UnitDetail.body(polygonSvg([10, -10, 46, -10, 54, 0, 46, 10, 10, 10])),
  ],
  terminals: [westTerminal('in', 0, 0)],
  textRect: const Rect2.fromLTRB(12, -9, 48, 9),
  initialProps: {K.fontSize: 11, K.tPad: 2},
);
