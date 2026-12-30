library;

import 'package:board_core/board_core.dart';

import 'uml_behaviour.dart';
import 'uml_icons.dart';
import 'uml_structure.dart';

export 'uml_behaviour.dart';
export 'uml_icons.dart';
export 'uml_structure.dart';

final List<ShapeDef> umlShapes = List.unmodifiable([
  umlClass,
  umlInterface,
  umlPackage,
  umlNote,
  umlActor,
  umlUseCase,
  umlComponent,
  umlNode,
  umlArtifact,
  umlObject,
  umlLifeline,
  umlActivation,
  umlState,
  umlInitial,
  umlFinal,
  umlChoice,
  umlFork,
  umlFrame,
  umlBoundary,
  umlControl,
  umlEntity,
  umlProvidedInterface,
  umlRequiredInterface,
]);
