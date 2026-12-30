library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../dsl.dart';
import 'basic_marks.dart';

final ShapeDef basicRect = CustomShapeDef(
  id: 'basic.rect',
  name: 'Rectangle',
  keywords: const ['rectangle', 'box', 'square'],
  builder: (c) => rectGeometry(c.w, c.h),
);

final ShapeParam _radius = cornerRadiusParam();

final ShapeDef basicRoundRect = CustomShapeDef(
  id: 'basic.roundRect',
  name: 'Rounded rectangle',
  keywords: const ['rounded', 'rectangle', 'box', 'card'],
  params: [_radius],
  builder: (c) => roundRectGeometry(c.w, c.h, paramOf(c, _radius) * c.minSide),
);

final ShapeDef basicEllipse = CustomShapeDef(
  id: 'basic.ellipse',
  name: 'Ellipse',
  keywords: const ['ellipse', 'circle', 'oval'],
  builder: (c) => ellipseGeometry(c.w, c.h),
);

final ShapeParam _apex = widthFractionParam(key: 'apex', defaultValue: 0.5);

final ShapeDef basicTriangle = CustomShapeDef(
  id: 'basic.triangle',
  name: 'Triangle',
  keywords: const ['triangle'],
  params: [_apex],
  builder: (c) {
    final w = c.w, h = c.h, a = paramOf(c, _apex) * w;
    return polygonGeometry(
      [Vec2(a, 0), Vec2(w, h), Vec2(0, h)],
      w,
      h,
      textBox: Rect2.fromLTRB(a / 2, h / 2, (a + w) / 2, h),
    );
  },
);

final ShapeDef basicRightTriangle = CustomShapeDef(
  id: 'basic.rightTriangle',
  name: 'Right triangle',
  keywords: const ['triangle', 'right'],
  builder: (c) {
    final w = c.w, h = c.h;
    return polygonGeometry(
      [Vec2.zero, Vec2(w, h), Vec2(0, h)],
      w,
      h,
      textBox: Rect2.fromLTRB(0, h / 2, w / 2, h),
    );
  },
);

final ShapeDef basicDiamond = CustomShapeDef(
  id: 'basic.diamond',
  name: 'Diamond',
  keywords: const ['diamond', 'rhombus'],
  builder: (c) => diamondGeometry(c.w, c.h),
);

final ShapeParam skewParam = widthFractionParam(
  key: 'skew',
  defaultValue: 0.2,
  max: 0.5,
);

ShapeGeometry parallelogramGeometry(ShapeBuildContext c) {
  final w = c.w, h = c.h, s = paramOf(c, skewParam);
  return polygonGeometry(
    parallelogramPoints(w, h, s),
    w,
    h,
    textBox: parallelogramTextBox(w, h, s),
  );
}

final ShapeDef basicParallelogram = CustomShapeDef(
  id: 'basic.parallelogram',
  name: 'Parallelogram',
  keywords: const ['parallelogram', 'slanted'],
  params: [skewParam],
  builder: parallelogramGeometry,
);

final ShapeParam _trapezoidInset = insetParam();

final ShapeDef basicTrapezoid = CustomShapeDef(
  id: 'basic.trapezoid',
  name: 'Trapezoid',
  keywords: const ['trapezoid', 'trapezium'],
  params: [_trapezoidInset],
  builder: (c) {
    final w = c.w, h = c.h, i = paramOf(c, _trapezoidInset);
    return polygonGeometry(
      trapezoidPoints(w, h, i),
      w,
      h,
      textBox: trapezoidTextBox(w, h, i),
    );
  },
);

final ShapeDef basicPentagon = UnitShapeDef(
  id: 'basic.pentagon',
  name: 'Pentagon',
  keywords: const ['pentagon'],
  outline: 'M50 0 L100 38.2 L80.9 100 H19.1 L0 38.2 Z',
  textBox: const Rect2.fromLTRB(19, 28, 81, 100),
);

final ShapeParam hexagonInsetParam = insetParam(defaultValue: 0.25);

ShapeGeometry hexagonGeometry(ShapeBuildContext c) {
  final w = c.w, h = c.h, i = paramOf(c, hexagonInsetParam);
  return polygonGeometry(
    hexagonPoints(w, h, i),
    w,
    h,
    textBox: Rect2.fromLTRB(w * i / 2, 0, w - w * i / 2, h),
  );
}

final ShapeDef basicHexagon = CustomShapeDef(
  id: 'basic.hexagon',
  name: 'Hexagon',
  keywords: const ['hexagon'],
  params: [hexagonInsetParam],
  builder: hexagonGeometry,
);

final ShapeDef basicOctagon = CustomShapeDef(
  id: 'basic.octagon',
  name: 'Octagon',
  keywords: const ['octagon', 'stop'],
  builder: (c) {
    final w = c.w, h = c.h, k = c.minSide * (1 - inscribedFactor);
    return polygonGeometry(
      [
        Vec2(k, 0),
        Vec2(w - k, 0),
        Vec2(w, k),
        Vec2(w, h - k),
        Vec2(w - k, h),
        Vec2(k, h),
        Vec2(0, h - k),
        Vec2(0, k),
      ],
      w,
      h,
      textBox: deflated(boxRect(w, h), k / 3),
    );
  },
);

final ShapeParam _starPoints = ShapeParam(
  key: 'points',
  min: 3,
  max: 12,
  defaultValue: 5,
  unit: ParamUnit.absolute,
  handleAt: (w, h, v) => Vec2((v - 3) / 9 * w, h),
  valueAt: (w, h, p) => w > 0 ? 3 + 9 * p.x / w : 5,
);

final ShapeParam _starInner = ShapeParam(
  key: 'inner',
  min: 0.2,
  max: 0.9,
  defaultValue: 0.45,
  unit: ParamUnit.ofMinSide,
  handleAt: (w, h, v) => Vec2(w / 2, h / 2 - v * h / 2),
  valueAt: (w, h, p) => h > 0 ? (h / 2 - p.y) / (h / 2) : 0.45,
);

final ShapeDef basicStar = CustomShapeDef(
  id: 'basic.star',
  name: 'Star',
  keywords: const ['star', 'rating', 'favourite'],
  params: [_starPoints, _starInner],
  builder: (c) {
    final w = c.w, h = c.h;
    final n = paramOf(c, _starPoints).round();
    final inner = paramOf(c, _starInner);
    double ux(int k) =>
        (k.isEven ? 1.0 : inner) * math.cos(-math.pi / 2 + k * math.pi / n);
    double uy(int k) =>
        (k.isEven ? 1.0 : inner) * math.sin(-math.pi / 2 + k * math.pi / n);
    var minX = 0.0, maxX = 0.0, maxY = 0.0;
    for (var k = 0; k < 2 * n; k++) {
      final x = ux(k), y = uy(k);
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y > maxY) maxY = y;
    }
    final sx = w / (maxX - minX), sy = h / (maxY + 1);
    final points = [
      for (var k = 0; k < 2 * n; k++)
        Vec2((ux(k) - minX) * sx, (uy(k) + 1) * sy),
    ];
    final cx = -minX * sx, cy = sy;
    final hx = inner * inscribedFactor * sx, hy = inner * inscribedFactor * sy;
    return polygonGeometry(
      points,
      w,
      h,
      textBox: Rect2.fromLTRB(cx - hx, cy - hy, cx + hx, cy + hy),
    );
  },
);

final ShapeParam _arrowHead = widthFractionFromRightParam(
  key: 'head',
  defaultValue: 0.4,
);
final ShapeParam _arrowShaft = centredBandParam(
  key: 'shaft',
  defaultValue: 0.5,
  min: 0.05,
);

final ShapeDef basicArrow = CustomShapeDef(
  id: 'basic.arrow',
  name: 'Block arrow',
  keywords: const ['arrow', 'right', 'next', 'direction'],
  params: [_arrowHead, _arrowShaft],
  builder: (c) {
    final w = c.w, h = c.h;
    final hd = paramOf(c, _arrowHead) * w;
    final t = (h - paramOf(c, _arrowShaft) * h) / 2;
    return polygonGeometry(
      [
        Vec2(0, t),
        Vec2(w - hd, t),
        Vec2(w - hd, 0),
        Vec2(w, h / 2),
        Vec2(w - hd, h),
        Vec2(w - hd, h - t),
        Vec2(0, h - t),
      ],
      w,
      h,
      textBox: Rect2.fromLTRB(0, t, w - hd / 2, h - t),
    );
  },
);

final ShapeParam _doubleHead = widthFractionFromRightParam(
  key: 'head',
  defaultValue: 0.3,
  max: 0.5,
);

final ShapeDef basicDoubleArrow = CustomShapeDef(
  id: 'basic.doubleArrow',
  name: 'Double arrow',
  keywords: const ['arrow', 'double', 'both', 'exchange'],
  params: [_doubleHead, _arrowShaft],
  builder: (c) {
    final w = c.w, h = c.h;
    final hd = paramOf(c, _doubleHead) * w;
    final t = (h - paramOf(c, _arrowShaft) * h) / 2;
    return polygonGeometry(
      [
        Vec2(0, h / 2),
        Vec2(hd, 0),
        Vec2(hd, t),
        Vec2(w - hd, t),
        Vec2(w - hd, 0),
        Vec2(w, h / 2),
        Vec2(w - hd, h),
        Vec2(w - hd, h - t),
        Vec2(hd, h - t),
        Vec2(hd, h),
      ],
      w,
      h,
      textBox: Rect2.fromLTRB(hd / 2, t, w - hd / 2, h - t),
    );
  },
);

final ShapeDef basicChevron = CustomShapeDef(
  id: 'basic.chevron',
  name: 'Chevron',
  keywords: const ['chevron', 'step', 'process', 'arrow'],
  builder: (c) {
    final w = c.w, h = c.h, d = minOf(h / 2, w * 0.4);
    return polygonGeometry(
      [
        Vec2.zero,
        Vec2(w - d, 0),
        Vec2(w, h / 2),
        Vec2(w - d, h),
        Vec2(0, h),
        Vec2(d, h / 2),
      ],
      w,
      h,
      textBox: Rect2.fromLTRB(d, 0, w - d, h),
    );
  },
);

final ShapeDef basicCross = CustomShapeDef(
  id: 'basic.cross',
  name: 'Cross',
  keywords: const ['cross', 'plus', 'add'],
  builder: (c) {
    final w = c.w, h = c.h, t = c.minSide / 3;
    final l = (w - t) / 2, r = (w + t) / 2, top = (h - t) / 2;
    final b = (h + t) / 2;
    return polygonGeometry(
      [
        Vec2(l, 0),
        Vec2(r, 0),
        Vec2(r, top),
        Vec2(w, top),
        Vec2(w, b),
        Vec2(r, b),
        Vec2(r, h),
        Vec2(l, h),
        Vec2(l, b),
        Vec2(0, b),
        Vec2(0, top),
        Vec2(l, top),
      ],
      w,
      h,
      textBox: Rect2.fromLTRB(0, top, w, b),
    );
  },
);

final List<ShapeDef> basicShapes = List.unmodifiable([
  basicRect,
  basicRoundRect,
  basicEllipse,
  basicTriangle,
  basicRightTriangle,
  basicDiamond,
  basicParallelogram,
  basicTrapezoid,
  basicPentagon,
  basicHexagon,
  basicOctagon,
  basicStar,
  basicArrow,
  basicDoubleArrow,
  basicChevron,
  basicCross,
  basicCallout,
  basicCloud,
  basicCylinder,
  basicCube,
  basicBracketLeft,
  basicBracketRight,
  basicBraceLeft,
  basicBraceRight,
  basicText,
]);
