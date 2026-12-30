library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

ShapeGeometry _solidBox(ShapeBuildContext c) => rectGeometry(
  c.w,
  c.h,
  details: [
    ShapeDetail(PathData.rect(boxRect(c.w, c.h)), DetailPaint.strokeFill),
  ],
);

final ShapeDef planWall = CustomShapeDef(
  id: 'plan.wall',
  name: 'Wall',
  keywords: const ['wall', 'partition', 'segment', 'structure'],
  defaultWidth: 200,
  defaultHeight: 12,
  minHeight: 2,
  hasText: false,
  styleRole: StyleRole.outline,
  builder: _solidBox,
);

final ShapeDef planDoor = UnitShapeDef(
  id: 'plan.door',
  name: 'Door',
  keywords: const ['door', 'swing', 'hinged', 'opening', 'entrance'],
  defaultWidth: 80,
  defaultHeight: 80,
  lockAspect: true,
  hasText: false,
  styleRole: StyleRole.outline,
  outline: 'M0 100 V0 A100 100 0 0 1 100 100 Z',
  outlinePaint: OutlinePaint.none,
  details: [
    UnitDetail.stroke('M0 0 A100 100 0 0 1 100 100'),
    UnitDetail.body(rectSvg(0, 0, 4, 100)),
  ],
);

final ShapeDef planDoubleDoor = UnitShapeDef(
  id: 'plan.doubleDoor',
  name: 'Double door',
  keywords: const ['door', 'double', 'french', 'swing', 'opening', 'entrance'],
  defaultWidth: 160,
  defaultHeight: 80,
  lockAspect: true,
  hasText: false,
  styleRole: StyleRole.outline,
  outline: 'M0 100 V0 A50 100 0 0 1 50 100 A50 100 0 0 1 100 0 V100 Z',
  outlinePaint: OutlinePaint.none,
  details: [
    UnitDetail.stroke('M0 0 A50 100 0 0 1 50 100 A50 100 0 0 1 100 0'),
    UnitDetail.body(rectSvg(0, 0, 2.5, 100)),
    UnitDetail.body(rectSvg(97.5, 0, 100, 100)),
  ],
);

final ShapeDef planSlidingDoor = UnitShapeDef(
  id: 'plan.slidingDoor',
  name: 'Sliding door',
  keywords: const [
    'door',
    'sliding',
    'slider',
    'pocket',
    'patio',
    'opening',
    'corredera',
  ],
  defaultWidth: 120,
  defaultHeight: 12,
  minHeight: 4,
  hasText: false,
  styleRole: StyleRole.outline,
  outline: rectSvg(0, 0, 100, 100),
  outlinePaint: OutlinePaint.none,
  details: [
    UnitDetail.stroke('M0 0 V100 M100 0 V100'),
    UnitDetail.body(rectSvg(0, 12, 58, 46)),
    UnitDetail.body(rectSvg(42, 54, 100, 88)),
  ],
);

final ShapeDef planWindow = UnitShapeDef(
  id: 'plan.window',
  name: 'Window',
  keywords: const ['window', 'glazing', 'glass', 'opening'],
  defaultWidth: 120,
  defaultHeight: 12,
  minHeight: 3,
  hasText: false,
  styleRole: StyleRole.outline,
  outline: rectSvg(0, 0, 100, 100),
  details: [UnitDetail.stroke('M0 50 H100')],
);

final ShapeDef planStairs = UnitShapeDef(
  id: 'plan.stairs',
  name: 'Stairs',
  keywords: const ['stairs', 'staircase', 'steps', 'flight', 'treads', 'stair'],
  defaultWidth: 240,
  defaultHeight: 100,
  hasText: false,
  styleRole: StyleRole.outline,
  outline: rectSvg(0, 0, 100, 100),
  details: [
    UnitDetail.stroke(
      'M10 0 V100 M20 0 V100 M30 0 V100 M40 0 V100 M50 0 V100 '
      'M60 0 V100 M70 0 V100 M80 0 V100 M90 0 V100',
    ),
    UnitDetail.stroke('M4 50 H94 M89 42 L95 50 L89 58'),
    UnitDetail.solid(circleSvg(4, 50, 1.6)),
  ],
);

final ShapeDef planColumn = CustomShapeDef(
  id: 'plan.column',
  name: 'Column',
  keywords: const ['column', 'pillar', 'post', 'pier', 'structure'],
  defaultWidth: 30,
  defaultHeight: 30,
  minWidth: 2,
  minHeight: 2,
  hasText: false,
  styleRole: StyleRole.outline,
  builder: _solidBox,
);

final ShapeDef planDimension = CustomShapeDef(
  id: 'plan.dimension',
  name: 'Dimension line',
  keywords: const [
    'dimension',
    'measure',
    'length',
    'distance',
    'size',
    'annotation',
  ],
  defaultWidth: 200,
  defaultHeight: 30,
  minHeight: 8,
  styleRole: StyleRole.outline,
  initialProps: const {K.tVAlign: 'bottom', K.fontSize: 11},
  builder: (c) {
    final w = c.w, h = c.h;
    final m = minOf(6, h / 2);
    final y = h - m;
    final k = minOf(3, m);
    final a = minOf(10, w / 4);
    final lines = PathData.build((b) {
      b.moveTo(0, maxOf(0, y - 10));
      b.lineTo(0, h);
      b.moveTo(w, maxOf(0, y - 10));
      b.lineTo(w, h);
      b.moveTo(0, y);
      b.lineTo(w, y);
    });
    final heads = PathData.build((b) {
      b.moveTo(0, y);
      b.lineTo(a, y - k);
      b.lineTo(a, y + k);
      b.close();
      b.moveTo(w, y);
      b.lineTo(w - a, y - k);
      b.lineTo(w - a, y + k);
      b.close();
    });
    return rectGeometry(
      w,
      h,
      textBox: Rect2.fromLTRB(0, 0, w, maxOf(0, y - 2)),
      outlinePaint: OutlinePaint.none,
      details: [
        ShapeDetail(lines, DetailPaint.stroke),
        ShapeDetail(heads, DetailPaint.strokeFill),
      ],
    ).withPorts([
      ShapePort('start', 0, normalized(y, h), dirW),
      ShapePort('end', 1, normalized(y, h), dirE),
    ]);
  },
);

extension on ShapeGeometry {
  ShapeGeometry withPorts(List<ShapePort> extra) => ShapeGeometry(
    outline: outline,
    details: details,
    textBox: textBox,
    ports: [...ports, ...extra],
    outlinePaint: outlinePaint,
    textTurns: textTurns,
  );
}
