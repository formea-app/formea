library;

import 'package:board_core/board_core.dart';

import 'logic_blocks.dart';
import 'logic_gates.dart';

export 'logic_blocks.dart';
export 'logic_gates.dart';

final List<ShapeDef> logicShapes = List.unmodifiable(<ShapeDef>[
  logicAnd,
  logicOr,
  logicNot,
  logicNand,
  logicNor,
  logicXor,
  logicXnor,
  logicBuffer,
  logicDFlipFlop,
  logicJkFlipFlop,
  logicMux2,
  logicDecoder,
  logicClock,
  logicInputPin,
  logicOutputPin,
]);
