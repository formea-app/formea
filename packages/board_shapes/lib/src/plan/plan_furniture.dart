library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

UnitShapeDef _piece(
  String id,
  String name,
  List<String> keywords,
  double w,
  double h,
  List<UnitDetail> parts, {
  bool lockAspect = false,
  bool hasText = false,
  Rect2 textBox = unitBox,
}) => UnitShapeDef(
  id: id,
  name: name,
  keywords: keywords,
  defaultWidth: w,
  defaultHeight: h,
  lockAspect: lockAspect,
  hasText: hasText,
  styleRole: StyleRole.outline,
  outline: rectSvg(0, 0, 100, 100),
  outlinePaint: OutlinePaint.none,
  textBox: textBox,
  details: parts,
);

final ShapeDef planTable = _piece(
  'plan.table',
  'Table',
  const ['table', 'desk', 'dining', 'furniture'],
  160,
  90,
  [UnitDetail.body(roundRectSvg(0, 0, 100, 100, 3))],
  hasText: true,
);

final ShapeDef planChair = _piece(
  'plan.chair',
  'Chair',
  const ['chair', 'seat', 'stool', 'furniture'],
  44,
  44,
  [
    UnitDetail.body(roundRectSvg(6, 20, 94, 100, 10)),
    UnitDetail.body(roundRectSvg(0, 0, 100, 18, 6)),
  ],
  lockAspect: true,
);

final ShapeDef planBed = _piece(
  'plan.bed',
  'Bed',
  const ['bed', 'double bed', 'bedroom', 'mattress', 'furniture'],
  160,
  200,
  [
    UnitDetail.body(rectSvg(0, 0, 100, 100)),
    UnitDetail.stroke('M0 4 H100'),
    UnitDetail.body(roundRectSvg(8, 8, 46, 20, 6)),
    UnitDetail.body(roundRectSvg(54, 8, 92, 20, 6)),
    UnitDetail.stroke('M0 30 H100 M0 36 H100'),
  ],
);

final ShapeDef planSofa = _piece(
  'plan.sofa',
  'Sofa',
  const ['sofa', 'couch', 'settee', 'living room', 'furniture'],
  200,
  90,
  [
    UnitDetail.body(roundRectSvg(0, 0, 100, 100, 5)),
    UnitDetail.stroke('M10 30 H90 M10 0 V100 M90 0 V100'),
    UnitDetail.stroke('M50 30 V100'),
  ],
);

final ShapeDef planToilet = _piece(
  'plan.toilet',
  'Toilet',
  const ['toilet', 'wc', 'lavatory', 'bathroom', 'fixture'],
  40,
  65,
  [
    UnitDetail.body(roundRectSvg(0, 0, 100, 26, 8)),
    UnitDetail.body(ellipseSvg(50, 64, 38, 35)),
    UnitDetail.stroke(ellipseSvg(50, 67, 26, 24)),
  ],
  lockAspect: true,
);

final ShapeDef planSink = _piece(
  'plan.sink',
  'Sink',
  const [
    'sink',
    'basin',
    'washbasin',
    'lavatory',
    'bathroom',
    'kitchen',
    'fixture',
  ],
  60,
  45,
  [
    UnitDetail.body(roundRectSvg(0, 0, 100, 100, 8)),
    UnitDetail.stroke(ellipseSvg(50, 58, 38, 32)),
    UnitDetail.stroke('M50 8 V22'),
    UnitDetail.solid(ellipseSvg(50, 60, 3, 4)),
  ],
  lockAspect: true,
);

final ShapeDef planBathtub = _piece(
  'plan.bathtub',
  'Bathtub',
  const ['bathtub', 'bath', 'tub', 'bathroom', 'fixture'],
  170,
  75,
  [
    UnitDetail.body(roundRectSvg(0, 0, 100, 100, 4)),
    UnitDetail.stroke(roundRectSvg(5, 12, 95, 88, 22)),
    UnitDetail.solid(ellipseSvg(87, 50, 1.6, 3.6)),
  ],
);

final ShapeDef planCounter = _piece(
  'plan.counter',
  'Kitchen counter',
  const [
    'counter',
    'kitchen',
    'worktop',
    'countertop',
    'cabinet',
    'furniture',
    'encimera',
  ],
  240,
  60,
  [UnitDetail.body(rectSvg(0, 0, 100, 100)), UnitDetail.stroke('M0 88 H100')],
  hasText: true,
  textBox: const Rect2.fromLTRB(0, 0, 100, 88),
);
