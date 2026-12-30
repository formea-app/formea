library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

const double _corner = 10;

const double _glyph = 16, _glyphInset = 6;

final List<PathData> _userGlyph = [
  parseUnitSvg(circleSvg(8, 4.6, 3.4)),
  parseUnitSvg('M1.5 15.5 C1.5 11 4.5 9.4 8 9.4 C11.5 9.4 14.5 11 14.5 15.5 Z'),
];

final List<PathData> _serviceGlyph = [
  parseUnitSvg(
    polygonSvg([
      for (var k = 0; k < 8; k++)
        for (final (deg, r) in const [
          (-15.0, 5.6),
          (-8.0, 7.8),
          (8.0, 7.8),
          (15.0, 5.6),
        ]) ...[
          8 + r * math.sin((k * 45 + deg) * math.pi / 180),
          8 - r * math.cos((k * 45 + deg) * math.pi / 180),
        ],
    ]),
  ),
  parseUnitSvg(circleSvg(8, 8, 2.4)),
];

final List<PathData> _plusMarker = [
  parseUnitSvg(rectSvg(0, 0, 14, 14)),
  parseUnitSvg('M7 3 V11 M3 7 H11'),
];

ShapeDef _activity(
  String id,
  String name,
  List<String> keywords, {
  List<PathData> glyph = const [],
  List<PathData> marker = const [],
}) => CustomShapeDef(
  id: id,
  name: name,
  keywords: ['activity', 'bpmn', ...keywords],
  defaultWidth: 120,
  defaultHeight: 80,
  builder: (c) {
    final w = c.w, h = c.h;
    final k = clampTo(c.minSide / 48, 0, 1);
    final details = <ShapeDetail>[
      for (final p in glyph)
        ShapeDetail(
          p.transformed(Affine2(k, 0, 0, k, _glyphInset * k, _glyphInset * k)),
          DetailPaint.stroke,
        ),
      for (final p in marker)
        ShapeDetail(
          p.transformed(Affine2(k, 0, 0, k, w / 2 - 7 * k, h - 18 * k)),
          DetailPaint.stroke,
        ),
    ];
    final top = glyph.isEmpty ? 0.0 : (_glyphInset + _glyph) * k * 0.5;
    final bottom = marker.isEmpty ? h : h - 20 * k;
    return roundRectGeometry(
      w,
      h,
      minOf(_corner, c.minSide / 2),
      details: details,
      textBox: Rect2.fromLTRB(
        0,
        minOf(top, h),
        w,
        maxOf(bottom, minOf(top, h)),
      ),
    );
  },
);

final ShapeDef bpmnTask = _activity('bpmn.task', 'Task', const [
  'task',
  'activity',
  'step',
  'work',
]);

final ShapeDef bpmnUserTask = _activity('bpmn.userTask', 'User task', const [
  'task',
  'user',
  'human',
  'person',
  'manual',
  'approval',
], glyph: _userGlyph);

final ShapeDef bpmnServiceTask = _activity(
  'bpmn.serviceTask',
  'Service task',
  const ['task', 'service', 'automatic', 'system', 'api', 'gear'],
  glyph: _serviceGlyph,
);

final ShapeDef bpmnSubProcess = _activity(
  'bpmn.subProcess',
  'Sub-process',
  const ['subprocess', 'sub-process', 'collapsed', 'call', 'nested'],
  marker: _plusMarker,
);

final Map<String, Object?> _dataLabel = Map.unmodifiable({
  ...IconShapeDef.iconLabelProps,
  K.fontSize: 12,
});

final ShapeDef bpmnDataObject = SymbolShapeDef(
  id: 'bpmn.dataObject',
  name: 'Data object',
  keywords: const ['data', 'object', 'document', 'file', 'information', 'bpmn'],
  art: [
    UnitDetail.body('M0 0 H26 L36 10 V48 H0 Z'),
    UnitDetail.stroke('M26 0 V10 H36'),
  ],
  outlineSvg: 'M0 0 H26 L36 10 V48 H0 Z',
  labelHeight: 30,
  defaultWidth: 80,
  styleRole: StyleRole.surface,
  initialProps: _dataLabel,
);

final ShapeDef bpmnDataStore = SymbolShapeDef(
  id: 'bpmn.dataStore',
  name: 'Data store',
  keywords: const ['data', 'store', 'database', 'storage', 'db', 'bpmn'],
  art: [
    UnitDetail.body('M0 8 A26 8 0 0 1 52 8 V40 A26 8 0 0 1 0 40 Z'),
    UnitDetail.stroke(
      'M0 8 A26 8 0 0 0 52 8 M0 13 A26 8 0 0 0 52 13 '
      'M0 18 A26 8 0 0 0 52 18',
    ),
  ],
  outlineSvg: 'M0 8 A26 8 0 0 1 52 8 V40 A26 8 0 0 1 0 40 Z',
  labelHeight: 30,
  defaultWidth: 80,
  styleRole: StyleRole.surface,
  initialProps: _dataLabel,
);

final ShapeParam bpmnBandParam = absoluteXParam(
  key: 'band',
  defaultValue: 30,
  min: 20,
  max: 80,
);

ShapeDef _swimlane(
  String id,
  String name,
  List<String> keywords, {
  required double w,
  required double h,
}) => CustomShapeDef(
  id: id,
  name: name,
  keywords: ['swimlane', 'bpmn', ...keywords],
  defaultWidth: w,
  defaultHeight: h,
  minWidth: 40,
  minHeight: 30,
  isContainer: true,
  styleRole: StyleRole.outline,
  params: [bpmnBandParam],
  builder: (c) {
    final w = c.w, h = c.h;
    final band = clampTo(paramOf(c, bpmnBandParam), 0, w);
    final line = PathData.build((b) {
      b.moveTo(band, 0);
      b.lineTo(band, h);
    });
    final box = boxRect(w, h);
    return ShapeGeometry(
      outline: PathData.rect(box),
      details: [ShapeDetail(line, DetailPaint.stroke)],
      textBox: Rect2.fromLTRB(0, 0, band, h),
      ports: boxPorts,
      textTurns: 3,
    );
  },
);

final ShapeDef bpmnPool = _swimlane(
  'bpmn.pool',
  'Pool',
  const ['pool', 'participant', 'organisation', 'organization', 'company'],
  w: 640,
  h: 240,
);

final ShapeDef bpmnLane = _swimlane(
  'bpmn.lane',
  'Lane',
  const ['lane', 'role', 'department', 'actor', 'responsibility'],
  w: 610,
  h: 120,
);

final ShapeDef bpmnAnnotation = CustomShapeDef(
  id: 'bpmn.annotation',
  name: 'Text annotation',
  keywords: const ['annotation', 'comment', 'note', 'remark', 'bpmn'],
  defaultWidth: 120,
  defaultHeight: 60,
  styleRole: StyleRole.outline,
  initialProps: Map.unmodifiable({K.tAlign: HAlign.left.id}),
  builder: (c) {
    final w = c.w, h = c.h, arm = minOf(w, 14);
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
