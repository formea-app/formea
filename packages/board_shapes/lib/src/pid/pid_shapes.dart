library;

import 'package:board_core/board_core.dart';

import 'pid_symbols.dart';
import 'pid_vessels.dart';

export 'pid_symbols.dart';
export 'pid_vessels.dart';

final List<ShapeDef> pidShapes = List.unmodifiable(<ShapeDef>[
  pidTank,
  pidVerticalDrum,
  pidHorizontalDrum,
  pidColumn,
  pidCentrifugalPump,
  pidCompressor,
  pidHeatExchanger,
  pidFilter,
  pidAgitator,
  pidGateValve,
  pidGlobeValve,
  pidCheckValve,
  pidBallValve,
  pidControlValve,
  pidReliefValve,
  pidInstrumentField,
  pidInstrumentPanel,
  pidInstrumentDcs,
]);
