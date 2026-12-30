library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

double _head(double d, double length) => minOf(d / 4, length / 3);

PathData _verticalCapsule(double w, double h, double hh) => PathData.build((b) {
  b.moveTo(0, hh);
  b.arcTo(w / 2, hh, 0, false, true, w, hh);
  b.lineTo(w, h - hh);
  b.arcTo(w / 2, hh, 0, false, true, 0, h - hh);
  b.close();
});

PathData _verticalSeams(double w, double h, double hh) => PathData.build((b) {
  b.moveTo(0, hh);
  b.lineTo(w, hh);
  b.moveTo(0, h - hh);
  b.lineTo(w, h - hh);
});

final ShapeDef pidTank = CustomShapeDef(
  id: 'pid.tank',
  name: 'Tank',
  keywords: const ['tank', 'vessel', 'storage', 'atmospheric', 'reservoir'],
  defaultWidth: 100,
  defaultHeight: 120,
  builder: (c) {
    final w = c.w, h = c.h;
    final roof = minOf(h * 0.15, w * 0.15);
    final points = [
      Vec2(0, roof),
      Vec2(w / 2, 0),
      Vec2(w, roof),
      Vec2(w, h),
      Vec2(0, h),
    ];
    return polygonGeometry(
      points,
      w,
      h,
      textBox: Rect2.fromLTRB(0, roof, w, h),
      details: [
        ShapeDetail(
          PathData.build((b) {
            b.moveTo(0, roof);
            b.lineTo(w, roof);
          }),
          DetailPaint.stroke,
        ),
      ],
      extraPorts: [
        ShapePort('inlet', 0, normalized(roof + (h - roof) * 0.15, h), dirW),
        const ShapePort('outlet', 1, 0.9, dirE),
      ],
    );
  },
);

final ShapeDef pidVerticalDrum = CustomShapeDef(
  id: 'pid.verticalDrum',
  name: 'Vertical drum',
  keywords: const [
    'drum',
    'vessel',
    'vertical',
    'separator',
    'pressure',
    'knockout',
  ],
  defaultWidth: 70,
  defaultHeight: 150,
  builder: (c) {
    final w = c.w, h = c.h, hh = _head(w, h);
    final shell = h - 2 * hh;
    return ShapeGeometry(
      outline: _verticalCapsule(w, h, hh),
      details: [ShapeDetail(_verticalSeams(w, h, hh), DetailPaint.stroke)],
      textBox: Rect2.fromLTRB(0, hh, w, h - hh),
      ports: [
        ...boxPorts,
        ShapePort('inlet', 0, normalized(hh + shell * 0.3, h), dirW),
        ShapePort('outlet', 1, normalized(hh + shell * 0.85, h), dirE),
      ],
    );
  },
);

final ShapeDef pidHorizontalDrum = CustomShapeDef(
  id: 'pid.horizontalDrum',
  name: 'Horizontal drum',
  keywords: const [
    'drum',
    'vessel',
    'horizontal',
    'accumulator',
    'separator',
    'pressure',
  ],
  defaultWidth: 180,
  defaultHeight: 70,
  builder: (c) {
    final w = c.w, h = c.h, hw = _head(h, w);
    final shell = w - 2 * hw;
    final outline = PathData.build((b) {
      b.moveTo(hw, 0);
      b.lineTo(w - hw, 0);
      b.arcTo(hw, h / 2, 0, false, true, w - hw, h);
      b.lineTo(hw, h);
      b.arcTo(hw, h / 2, 0, false, true, hw, 0);
      b.close();
    });
    final seams = PathData.build((b) {
      b.moveTo(hw, 0);
      b.lineTo(hw, h);
      b.moveTo(w - hw, 0);
      b.lineTo(w - hw, h);
    });
    return ShapeGeometry(
      outline: outline,
      details: [ShapeDetail(seams, DetailPaint.stroke)],
      textBox: Rect2.fromLTRB(hw, 0, w - hw, h),
      ports: [
        ...boxPorts,
        ShapePort('inlet', normalized(hw + shell * 0.15, w), 0, dirN),
        ShapePort('vapour', normalized(hw + shell * 0.85, w), 0, dirN),
        ShapePort('outlet', normalized(hw + shell * 0.85, w), 1, dirS),
      ],
    );
  },
);

const double _traySpacing = 22;

final ShapeDef pidColumn = CustomShapeDef(
  id: 'pid.column',
  name: 'Column',
  keywords: const [
    'column',
    'tower',
    'distillation',
    'trays',
    'absorber',
    'stripper',
    'fractionator',
  ],
  defaultWidth: 60,
  defaultHeight: 300,
  builder: (c) {
    final w = c.w, h = c.h, hh = _head(w, h);
    final shell = h - 2 * hh;
    final trays = PathData.build((b) {
      b.moveTo(0, hh);
      b.lineTo(w, hh);
      b.moveTo(0, h - hh);
      b.lineTo(w, h - hh);
      final n = (shell / _traySpacing).floor() - 1;
      if (n < 1 || n > 200) return;
      final step = shell / (n + 1);
      for (var i = 1; i <= n; i++) {
        final y = hh + step * i;
        final fromLeft = i.isOdd;
        b.moveTo(fromLeft ? 0 : w * 0.25, y);
        b.lineTo(fromLeft ? w * 0.75 : w, y);
      }
    });
    return ShapeGeometry(
      outline: _verticalCapsule(w, h, hh),
      details: [ShapeDetail(trays, DetailPaint.stroke)],
      textBox: Rect2.fromLTRB(0, hh, w, h - hh),
      ports: [
        ...boxPorts,
        ShapePort('feed', 0, normalized(hh + shell * 0.55, h), dirW),
        ShapePort('reflux', 1, normalized(hh + shell * 0.08, h), dirE),
        ShapePort('reboiler', 1, normalized(hh + shell * 0.92, h), dirE),
      ],
    );
  },
);
