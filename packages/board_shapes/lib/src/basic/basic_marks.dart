library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

const String cloudSvg =
    'M20.1 82 A20 20 0 0 1 16.6 42.3 A22 22 0 0 1 45.8 12.3 '
    'A24 24 0 0 1 85.8 38.1 A16 16 0 0 1 87.1 69.7 '
    'A20 20 0 0 1 55 93.2 A20 20 0 0 1 20.1 82 Z';

final ShapeParam _tail = widthFractionParam(
  key: 'tail',
  defaultValue: 0.25,
  atY: 1,
);

const double _calloutBody = 0.78;

final ShapeDef basicCallout = CustomShapeDef(
  id: 'basic.callout',
  name: 'Speech bubble',
  keywords: const [
    'callout',
    'speech',
    'bubble',
    'comment',
    'say',
    'bocadillo',
  ],
  defaultWidth: 160,
  defaultHeight: 100,
  params: [_tail],
  builder: (c) {
    final w = c.w, h = c.h, bh = h * _calloutBody;
    final r = minOf(12, minOf(w / 2, bh / 2));
    final tip = paramOf(c, _tail) * w;
    final bw = minOf(w * 0.2, maxOf(0, w - 2 * r));
    final bl = clampTo(tip - bw / 2, r, w - r - bw);
    const k = 0.5522847498307936;
    final outline = PathData.build((b) {
      b.moveTo(r, 0);
      b.lineTo(w - r, 0);
      b.cubicTo(w - r + r * k, 0, w, r - r * k, w, r);
      b.lineTo(w, bh - r);
      b.cubicTo(w, bh - r + r * k, w - r + r * k, bh, w - r, bh);
      b.lineTo(bl + bw, bh);
      b.lineTo(tip, h);
      b.lineTo(bl, bh);
      b.lineTo(r, bh);
      b.cubicTo(r - r * k, bh, 0, bh - r + r * k, 0, bh - r);
      b.lineTo(0, r);
      b.cubicTo(0, r - r * k, r - r * k, 0, r, 0);
      b.close();
    });
    final cx = w / 2;
    var sy = bh;
    if (cx >= bl && cx <= tip && tip > bl) {
      sy = bh + (h - bh) * (cx - bl) / (tip - bl);
    } else if (cx >= tip && cx <= bl + bw && bl + bw > tip) {
      sy = bh + (h - bh) * (bl + bw - cx) / (bl + bw - tip);
    }
    return ShapeGeometry(
      outline: outline,
      textBox: Rect2.fromLTRB(0, 0, w, bh),
      ports: [
        boxPorts[0],
        ShapePort('e', 1, normalized(minOf(h / 2, bh), h), dirE),
        ShapePort('s', 0.5, normalized(sy, h), dirS),
        ShapePort('w', 0, normalized(minOf(h / 2, bh), h), dirW),
      ],
    );
  },
);

final PathData _cloudUnit = () {
  final p = parseUnitSvg(cloudSvg);
  final b = p.bounds;
  return fitPath(
    p,
    Rect2.fromLTRB(
      maxOf(0, b.left),
      maxOf(0, b.top),
      minOf(unitSide, b.right),
      minOf(unitSide, b.bottom),
    ),
  );
}();

final List<ShapePort> _cloudPorts = List.unmodifiable(unitPorts(_cloudUnit));

const Rect2 _cloudText = Rect2.fromLTRB(16, 26, 86, 84);

final ShapeDef basicCloud = CustomShapeDef(
  id: 'basic.cloud',
  name: 'Cloud',
  keywords: const ['cloud', 'idea', 'thought'],
  defaultWidth: 160,
  defaultHeight: 110,
  builder: (c) => ShapeGeometry(
    outline: _cloudUnit.transformed(unitToBox(c.w, c.h)),
    textBox: unitRectToBox(_cloudText, c.w, c.h),
    ports: _cloudPorts,
  ),
);

final ShapeParam cylinderCapParam = heightFractionParam(
  key: 'cap',
  defaultValue: 0.2,
  max: 0.5,
);

final ShapeDef basicCylinder = CustomShapeDef(
  id: 'basic.cylinder',
  name: 'Cylinder',
  keywords: const ['cylinder', 'database', 'storage', 'disk'],
  defaultWidth: 100,
  defaultHeight: 120,
  params: [cylinderCapParam],
  builder: (c) => cylinderGeometry(c.w, c.h, paramOf(c, cylinderCapParam)),
);

final ShapeParam depthParam = absoluteXParam(key: 'depth', defaultValue: 20);

final ShapeDef basicCube = CustomShapeDef(
  id: 'basic.cube',
  name: 'Cube',
  keywords: const ['cube', 'box', '3d', 'block'],
  defaultWidth: 120,
  defaultHeight: 100,
  params: [depthParam],
  builder: (c) => cubeGeometry(c.w, c.h, paramOf(c, depthParam)),
);

ShapeGeometry _mark(double w, double h, PathData line) => rectGeometry(
  w,
  h,
  details: [ShapeDetail(line, DetailPaint.stroke)],
  outlinePaint: OutlinePaint.none,
);

PathData _bracket(double w, double h, {required bool mirror}) {
  final out = mirror ? 0.0 : w, spine = mirror ? w : 0.0;
  return PathData.build((b) {
    b.moveTo(out, 0);
    b.lineTo(spine, 0);
    b.lineTo(spine, h);
    b.lineTo(out, h);
  });
}

PathData _brace(double w, double h, {required bool mirror}) {
  double x(double v) => mirror ? w - v : v;
  final r = minOf(w / 2, h / 4), m = w / 2;
  return PathData.build((b) {
    b.moveTo(x(w), 0);
    b.quadTo(x(m), 0, x(m), r);
    b.lineTo(x(m), h / 2 - r);
    b.quadTo(x(m), h / 2, x(0), h / 2);
    b.quadTo(x(m), h / 2, x(m), h / 2 + r);
    b.lineTo(x(m), h - r);
    b.quadTo(x(m), h, x(w), h);
  });
}

final ShapeDef basicBracketLeft = CustomShapeDef(
  id: 'basic.bracketLeft',
  name: 'Left bracket',
  keywords: const ['bracket', 'square', 'group'],
  defaultWidth: 20,
  defaultHeight: 100,
  minWidth: 2,
  hasText: false,
  styleRole: StyleRole.outline,
  builder: (c) => _mark(c.w, c.h, _bracket(c.w, c.h, mirror: false)),
);

final ShapeDef basicBracketRight = CustomShapeDef(
  id: 'basic.bracketRight',
  name: 'Right bracket',
  keywords: const ['bracket', 'square', 'group'],
  defaultWidth: 20,
  defaultHeight: 100,
  minWidth: 2,
  hasText: false,
  styleRole: StyleRole.outline,
  builder: (c) => _mark(c.w, c.h, _bracket(c.w, c.h, mirror: true)),
);

final ShapeDef basicBraceLeft = CustomShapeDef(
  id: 'basic.braceLeft',
  name: 'Left brace',
  keywords: const ['brace', 'curly', 'group'],
  defaultWidth: 24,
  defaultHeight: 120,
  minWidth: 2,
  hasText: false,
  styleRole: StyleRole.outline,
  builder: (c) => _mark(c.w, c.h, _brace(c.w, c.h, mirror: false)),
);

final ShapeDef basicBraceRight = CustomShapeDef(
  id: 'basic.braceRight',
  name: 'Right brace',
  keywords: const ['brace', 'curly', 'group'],
  defaultWidth: 24,
  defaultHeight: 120,
  minWidth: 2,
  hasText: false,
  styleRole: StyleRole.outline,
  builder: (c) => _mark(c.w, c.h, _brace(c.w, c.h, mirror: true)),
);

final ShapeDef basicText = CustomShapeDef(
  id: 'basic.text',
  name: 'Text',
  keywords: const ['text', 'label', 'title', 'paragraph'],
  defaultWidth: 160,
  defaultHeight: 40,
  styleRole: StyleRole.text,
  initialProps: Map.unmodifiable({
    K.tFit: TextFit.grow.id,
    K.tAlign: HAlign.left.id,
    K.tVAlign: VAlign.top.id,
  }),
  builder: (c) => rectGeometry(c.w, c.h, outlinePaint: OutlinePaint.none),
);
