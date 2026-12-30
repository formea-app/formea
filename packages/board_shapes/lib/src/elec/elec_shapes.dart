library;

import 'package:board_core/board_core.dart';

import 'elec_active.dart';
import 'elec_passive.dart';

export 'elec_active.dart';
export 'elec_passive.dart' hide leadAnchors, leadTerminals, leads;

final List<ShapeDef> elecShapes = List.unmodifiable(<ShapeDef>[
  elecResistor,
  elecResistorAnsi,
  elecVariableResistor,
  elecCapacitor,
  elecCapacitorPolarized,
  elecInductor,
  elecDiode,
  elecLed,
  elecZener,
  elecNpn,
  elecPnp,
  elecNmos,
  elecPmos,
  elecOpAmp,
  elecGround,
  elecBattery,
  elecDcSource,
  elecAcSource,
  elecCurrentSource,
  elecDependentVoltage,
  elecDependentCurrent,
  elecVoltmeter,
  elecAmmeter,
  elecSwitch,
  elecChassisGround,
  elecPushButton,
  elecFuse,
  elecLamp,
  elecMotor,
  elecTransformer,
  elecSpeaker,
  elecMicrophone,
  elecAntenna,
  elecJunction,
  elecTerminal,
]);
