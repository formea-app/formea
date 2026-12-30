library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';
import '../elec/symbol_kit.dart';

const String _andBody = 'M10 -20 H30 A20 20 0 0 1 30 20 H10 Z';

const String _orBody =
    'M10 -20 C26 -20 42 -14 50 0 C42 14 26 20 10 20 Q20 0 10 -20 Z';

const String _xorBack = 'M5 -20 Q15 0 5 20';

String _inputs(double end) => 'M0 -10 H$end M0 10 H$end';

ShapeDef _gate({
  required String id,
  required String name,
  required List<String> keywords,
  required String body,
  required double inputEnd,
  bool inverted = false,
  List<UnitDetail> extra = const [],
}) {
  final out = inverted ? 66.0 : 60.0;
  return schematicSymbol(
    id: id,
    name: name,
    keywords: keywords,
    art: [
      UnitDetail.stroke(_inputs(inputEnd)),
      ...extra,
      UnitDetail.body(body),
      if (inverted) UnitDetail.body(circleSvg(54, 0, 4)),
      UnitDetail.stroke('M${inverted ? 58 : 50} 0 H$out'),
    ],
    terminals: [
      westTerminal('in1', 0, -10),
      westTerminal('in2', 0, 10),
      eastTerminal('out', out, 0),
    ],
  );
}

final ShapeDef logicAnd = _gate(
  id: 'logic.and',
  name: 'AND gate',
  keywords: const ['and', 'gate', 'logic', 'conjunction', 'u'],
  body: _andBody,
  inputEnd: 10,
);

final ShapeDef logicOr = _gate(
  id: 'logic.or',
  name: 'OR gate',
  keywords: const ['or', 'gate', 'logic', 'disjunction', 'u'],
  body: _orBody,
  inputEnd: 13.75,
);

final ShapeDef logicNot = schematicSymbol(
  id: 'logic.not',
  name: 'NOT gate',
  keywords: const ['not', 'inverter', 'gate', 'logic', 'negation', 'u'],
  art: [
    UnitDetail.stroke('M0 0 H10 M48 0 H58'),
    UnitDetail.body(polygonSvg([10, -15, 40, 0, 10, 15])),
    UnitDetail.body(circleSvg(44, 0, 4)),
  ],
  terminals: [westTerminal('in', 0, 0), eastTerminal('out', 58, 0)],
);

final ShapeDef logicNand = _gate(
  id: 'logic.nand',
  name: 'NAND gate',
  keywords: const ['nand', 'not and', 'gate', 'logic', 'u'],
  body: _andBody,
  inputEnd: 10,
  inverted: true,
);

final ShapeDef logicNor = _gate(
  id: 'logic.nor',
  name: 'NOR gate',
  keywords: const ['nor', 'not or', 'gate', 'logic', 'u'],
  body: _orBody,
  inputEnd: 13.75,
  inverted: true,
);

final ShapeDef logicXor = _gate(
  id: 'logic.xor',
  name: 'XOR gate',
  keywords: const ['xor', 'exclusive', 'or', 'gate', 'logic', 'u'],
  body: _orBody,
  inputEnd: 8.75,
  extra: [UnitDetail.stroke(_xorBack)],
);

final ShapeDef logicXnor = _gate(
  id: 'logic.xnor',
  name: 'XNOR gate',
  keywords: const [
    'xnor',
    'exclusive',
    'nor',
    'equivalence',
    'gate',
    'logic',
    'u',
  ],
  body: _orBody,
  inputEnd: 8.75,
  inverted: true,
  extra: [UnitDetail.stroke(_xorBack)],
);

final ShapeDef logicBuffer = schematicSymbol(
  id: 'logic.buffer',
  name: 'Buffer',
  keywords: const ['buffer', 'driver', 'gate', 'logic', 'repeater', 'u'],
  art: [
    UnitDetail.stroke('M0 0 H10 M40 0 H50'),
    UnitDetail.body(polygonSvg([10, -15, 40, 0, 10, 15])),
  ],
  terminals: [westTerminal('in', 0, 0), eastTerminal('out', 50, 0)],
);
