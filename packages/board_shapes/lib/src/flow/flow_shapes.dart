library;

import 'package:board_core/board_core.dart';

import '../basic/basic_marks.dart';
import '../basic/basic_shapes.dart';
import '../dsl.dart';

String _f(double v) {
  final r = (v * 100).round() / 100;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}

String documentPageSvg(double l, double t, double s) {
  String x(double f) => _f(l + f * s);
  String y(double f) => _f(t + f * s);
  return 'M${x(0)} ${y(0)} H${x(1)} V${y(.84)} '
      'C${x(.83)} ${y(.72)} ${x(.67)} ${y(.72)} ${x(.5)} ${y(.84)} '
      'C${x(.33)} ${y(.96)} ${x(.17)} ${y(.96)} ${x(0)} ${y(.84)} Z';
}

final ShapeDef flowProcess = CustomShapeDef(
  id: 'flow.process',
  name: 'Process',
  keywords: const ['process', 'step', 'action', 'task'],
  defaultHeight: 60,
  builder: (c) => rectGeometry(c.w, c.h),
);

final ShapeDef flowDecision = CustomShapeDef(
  id: 'flow.decision',
  name: 'Decision',
  keywords: const ['decision', 'condition', 'if', 'branch', 'diamond'],
  defaultWidth: 140,
  defaultHeight: 90,
  builder: (c) => diamondGeometry(c.w, c.h),
);

final ShapeDef flowTerminator = CustomShapeDef(
  id: 'flow.terminator',
  name: 'Terminator',
  keywords: const ['terminator', 'start', 'end', 'begin', 'stop'],
  defaultHeight: 50,
  builder: (c) => roundRectGeometry(c.w, c.h, c.minSide / 2),
);

final ShapeDef flowData = CustomShapeDef(
  id: 'flow.data',
  name: 'Data',
  keywords: const ['data', 'input', 'output', 'io'],
  defaultHeight: 60,
  params: [skewParam],
  builder: parallelogramGeometry,
);

final ShapeDef flowDocument = UnitShapeDef(
  id: 'flow.document',
  name: 'Document',
  keywords: const ['document', 'report', 'paper', 'file'],
  defaultHeight: 70,
  outline: documentPageSvg(0, 0, 100),
  textBox: const Rect2.fromLTRB(0, 0, 100, 78),
);

final ShapeDef flowMultiDocument = UnitShapeDef(
  id: 'flow.multiDocument',
  name: 'Multiple documents',
  keywords: const ['documents', 'multiple', 'reports', 'pages', 'files'],
  defaultHeight: 80,
  outline:
      '${documentPageSvg(12, 0, 88)} ${documentPageSvg(6, 6, 88)} '
      '${documentPageSvg(0, 12, 88)}',
  details: [
    UnitDetail.body(documentPageSvg(6, 6, 88)),
    UnitDetail.body(documentPageSvg(0, 12, 88)),
  ],
  textBox: const Rect2.fromLTRB(0, 12, 88, 80),
);

final ShapeDef flowPredefinedProcess = UnitShapeDef(
  id: 'flow.predefinedProcess',
  name: 'Predefined process',
  keywords: const ['predefined', 'subroutine', 'function', 'call'],
  defaultHeight: 60,
  outline: rectSvg(0, 0, 100, 100),
  details: [UnitDetail.stroke('M10 0 V100 M90 0 V100')],
  textBox: const Rect2.fromLTRB(10, 0, 90, 100),
);

final ShapeDef flowManualInput = UnitShapeDef(
  id: 'flow.manualInput',
  name: 'Manual input',
  keywords: const ['manual', 'input', 'keyboard', 'entry'],
  defaultHeight: 60,
  outline: 'M0 25 L100 0 V100 H0 Z',
  textBox: const Rect2.fromLTRB(0, 22, 100, 100),
);

final ShapeDef flowPreparation = CustomShapeDef(
  id: 'flow.preparation',
  name: 'Preparation',
  keywords: const ['preparation', 'setup', 'initialise', 'loop', 'hexagon'],
  defaultHeight: 60,
  params: [hexagonInsetParam],
  builder: hexagonGeometry,
);

final ShapeDef flowDatabase = CustomShapeDef(
  id: 'flow.database',
  name: 'Database',
  keywords: const ['database', 'db', 'storage', 'cylinder', 'disk'],
  defaultWidth: 80,
  defaultHeight: 100,
  params: [cylinderCapParam],
  builder: (c) => cylinderGeometry(c.w, c.h, paramOf(c, cylinderCapParam)),
);

final ShapeDef flowStoredData = UnitShapeDef(
  id: 'flow.storedData',
  name: 'Stored data',
  keywords: const ['stored', 'data', 'storage'],
  defaultHeight: 60,
  outline:
      'M15 0 H100 C88 0 85 25 85 50 C85 75 88 100 100 100 H15 '
      'C5 100 0 75 0 50 C0 25 5 0 15 0 Z',
  textBox: const Rect2.fromLTRB(10, 0, 85, 100),
);

final ShapeDef flowInternalStorage = UnitShapeDef(
  id: 'flow.internalStorage',
  name: 'Internal storage',
  keywords: const ['internal', 'storage', 'memory', 'ram'],
  defaultWidth: 100,
  defaultHeight: 80,
  outline: rectSvg(0, 0, 100, 100),
  details: [UnitDetail.stroke('M0 16 H100 M16 0 V100')],
  textBox: const Rect2.fromLTRB(16, 16, 100, 100),
);

final ShapeDef flowDisplay = UnitShapeDef(
  id: 'flow.display',
  name: 'Display',
  keywords: const ['display', 'screen', 'monitor', 'output'],
  defaultHeight: 60,
  outline: 'M0 50 L16 0 H80 C93 0 100 25 100 50 C100 75 93 100 80 100 H16 Z',
  textBox: const Rect2.fromLTRB(14, 0, 90, 100),
);

final ShapeDef flowDelay = UnitShapeDef(
  id: 'flow.delay',
  name: 'Delay',
  keywords: const ['delay', 'wait', 'pause'],
  defaultWidth: 100,
  defaultHeight: 60,
  outline: 'M0 0 H50 C78 0 100 22 100 50 C100 78 78 100 50 100 H0 Z',
  textBox: const Rect2.fromLTRB(0, 0, 86, 100),
);

final ShapeParam _manualInset = insetParam();

final ShapeDef flowManualOperation = CustomShapeDef(
  id: 'flow.manualOperation',
  name: 'Manual operation',
  keywords: const ['manual', 'operation', 'trapezoid'],
  defaultHeight: 60,
  params: [_manualInset],
  builder: (c) {
    final w = c.w, h = c.h, i = paramOf(c, _manualInset);
    return polygonGeometry(
      trapezoidPoints(w, h, i, narrowTop: false),
      w,
      h,
      textBox: trapezoidTextBox(w, h, i),
    );
  },
);

final ShapeDef flowConnector = CustomShapeDef(
  id: 'flow.connector',
  name: 'Connector',
  keywords: const ['connector', 'circle', 'junction', 'on-page'],
  defaultWidth: 40,
  defaultHeight: 40,
  lockAspect: true,
  builder: (c) => ellipseGeometry(c.w, c.h),
);

final ShapeDef flowOffPage = UnitShapeDef(
  id: 'flow.offPage',
  name: 'Off-page reference',
  keywords: const ['off-page', 'reference', 'connector', 'continue'],
  defaultWidth: 60,
  defaultHeight: 60,
  outline: 'M0 0 H100 V60 L50 100 L0 60 Z',
  textBox: const Rect2.fromLTRB(0, 0, 100, 60),
);

final ShapeDef flowMerge = UnitShapeDef(
  id: 'flow.merge',
  name: 'Merge',
  keywords: const ['merge', 'triangle', 'combine'],
  defaultWidth: 80,
  defaultHeight: 60,
  outline: 'M0 0 H100 L50 100 Z',
  textBox: const Rect2.fromLTRB(20, 0, 80, 50),
);

final ShapeDef flowOr = UnitShapeDef(
  id: 'flow.or',
  name: 'Or',
  keywords: const ['or', 'circle', 'plus'],
  defaultWidth: 40,
  defaultHeight: 40,
  lockAspect: true,
  hasText: false,
  outline: circleSvg(50, 50, 50),
  details: [UnitDetail.stroke('M50 0 V100 M0 50 H100')],
);

final ShapeDef flowSumming = UnitShapeDef(
  id: 'flow.summing',
  name: 'Summing junction',
  keywords: const ['summing', 'junction', 'and', 'circle', 'cross'],
  defaultWidth: 40,
  defaultHeight: 40,
  lockAspect: true,
  hasText: false,
  outline: circleSvg(50, 50, 50),
  details: [
    UnitDetail.stroke(
      'M14.645 14.645 L85.355 85.355 M85.355 14.645 L14.645 85.355',
    ),
  ],
);

final ShapeDef flowCard = CustomShapeDef(
  id: 'flow.card',
  name: 'Card',
  keywords: const ['card', 'punched', 'cut corner'],
  defaultHeight: 70,
  builder: (c) {
    final w = c.w, h = c.h, k = minOf(c.minSide * 0.25, 24);
    return polygonGeometry(
      [Vec2(k, 0), Vec2(w, 0), Vec2(w, h), Vec2(0, h), Vec2(0, k)],
      w,
      h,
      textBox: boxRect(w, h),
    );
  },
);

final ShapeDef flowAnnotation = CustomShapeDef(
  id: 'flow.annotation',
  name: 'Annotation',
  keywords: const ['annotation', 'comment', 'note', 'remark'],
  defaultWidth: 120,
  defaultHeight: 60,
  styleRole: StyleRole.outline,
  initialProps: Map.unmodifiable({K.tAlign: HAlign.left.id}),
  builder: (c) {
    final w = c.w, h = c.h, arm = minOf(w, 16);
    final bracket = PathData.build((b) {
      b.moveTo(arm, 0);
      b.lineTo(0, 0);
      b.lineTo(0, h);
      b.lineTo(arm, h);
    });
    return rectGeometry(
      w,
      h,
      textBox: Rect2.fromLTRB(minOf(w, 6), 0, w, h),
      details: [ShapeDetail(bracket, DetailPaint.stroke)],
      outlinePaint: OutlinePaint.none,
    );
  },
);

final List<ShapeDef> flowShapes = List.unmodifiable([
  flowProcess,
  flowDecision,
  flowTerminator,
  flowData,
  flowDocument,
  flowMultiDocument,
  flowPredefinedProcess,
  flowManualInput,
  flowPreparation,
  flowDatabase,
  flowStoredData,
  flowInternalStorage,
  flowDisplay,
  flowDelay,
  flowManualOperation,
  flowConnector,
  flowOffPage,
  flowMerge,
  flowOr,
  flowSumming,
  flowCard,
  flowAnnotation,
]);
