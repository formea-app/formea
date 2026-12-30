library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

final ShapeDef umlActor = IconShapeDef(
  id: 'uml.actor',
  name: 'Actor',
  keywords: const ['actor', 'user', 'person', 'role', 'stick figure'],
  frameWidth: 56,
  defaultWidth: 48,
  defaultHeight: 116,
  styleRole: StyleRole.outline,
  art: [
    UnitDetail.body(circleSvg(28, 13, 11)),
    UnitDetail.stroke('M28 24 V62 M4 38 H52 M28 62 L8 96 M28 62 L48 96'),
  ],
);

final ShapeDef umlBoundary = IconShapeDef(
  id: 'uml.boundary',
  name: 'Boundary',
  keywords: const ['boundary', 'interface', 'robustness', 'screen', 'ui'],
  defaultWidth: 64,
  defaultHeight: 92,
  art: [
    UnitDetail.stroke('M8 22 V78 M8 50 H26'),
    UnitDetail.body(circleSvg(58, 50, 32)),
  ],
);

final ShapeDef umlControl = IconShapeDef(
  id: 'uml.control',
  name: 'Control',
  keywords: const ['control', 'controller', 'robustness', 'logic'],
  defaultWidth: 64,
  defaultHeight: 92,
  art: [
    UnitDetail.body(circleSvg(50, 54, 32)),
    UnitDetail.stroke('M58 13 L46 22 L58 31'),
  ],
);

final ShapeDef umlEntity = IconShapeDef(
  id: 'uml.entity',
  name: 'Entity',
  keywords: const ['entity', 'robustness', 'data', 'domain'],
  defaultWidth: 64,
  defaultHeight: 92,
  art: [
    UnitDetail.body(circleSvg(50, 46, 32)),
    UnitDetail.stroke('M18 78 H82'),
  ],
);

final ShapeDef umlProvidedInterface = IconShapeDef(
  id: 'uml.providedInterface',
  name: 'Provided interface',
  keywords: const ['provided', 'interface', 'lollipop', 'ball'],
  frameHeight: 36,
  defaultWidth: 64,
  defaultHeight: 52,
  styleRole: StyleRole.outline,
  art: [UnitDetail.stroke('M0 18 H66'), UnitDetail.body(circleSvg(82, 18, 16))],
);

final ShapeDef umlRequiredInterface = IconShapeDef(
  id: 'uml.requiredInterface',
  name: 'Required interface',
  keywords: const ['required', 'interface', 'socket', 'cup'],
  frameHeight: 36,
  defaultWidth: 64,
  defaultHeight: 52,
  styleRole: StyleRole.outline,
  art: [UnitDetail.stroke('M0 18 H66 M82 2 A16 16 0 0 0 82 34')],
);
