library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'ports.dart';

const double inscribedFactor = 0.7071067811865476;

double minOf(double a, double b) => a < b ? a : b;

double maxOf(double a, double b) => a > b ? a : b;

double clampTo(double v, double lo, double hi) =>
    v < lo ? lo : (v > hi ? (hi < lo ? lo : hi) : v);

Rect2 boxRect(double w, double h) => Rect2.fromLTRB(0, 0, w, h);

Rect2 deflated(Rect2 r, double d) {
  final dx = minOf(d, r.width / 2), dy = minOf(d, r.height / 2);
  return Rect2.fromLTRB(r.left + dx, r.top + dy, r.right - dx, r.bottom - dy);
}

ShapeGeometry rectGeometry(
  double w,
  double h, {
  Rect2? textBox,
  List<ShapeDetail> details = const [],
  OutlinePaint outlinePaint = OutlinePaint.fillAndStroke,
  Rect2? timeline,
}) {
  final box = boxRect(w, h);
  return ShapeGeometry(
    outline: PathData.rect(box),
    textBox: textBox ?? box,
    details: details,
    ports: boxPorts,
    outlinePaint: outlinePaint,
    timeline: timeline,
  );
}

ShapeGeometry roundRectGeometry(
  double w,
  double h,
  double radius, {
  Rect2? textBox,
  List<ShapeDetail> details = const [],
}) {
  final box = boxRect(w, h);
  return ShapeGeometry(
    outline: PathData.roundedRect(box, radius),
    textBox: textBox ?? box,
    details: details,
    ports: boxPorts,
  );
}

Rect2 ellipseTextBox(double w, double h) => Rect2.fromLTRB(
  w / 2 * (1 - inscribedFactor),
  h / 2 * (1 - inscribedFactor),
  w / 2 * (1 + inscribedFactor),
  h / 2 * (1 + inscribedFactor),
);

ShapeGeometry ellipseGeometry(
  double w,
  double h, {
  List<ShapeDetail> details = const [],
  Rect2? textBox,
}) => ShapeGeometry(
  outline: PathData.ellipse(boxRect(w, h)),
  textBox: textBox ?? ellipseTextBox(w, h),
  details: details,
  ports: boxPorts,
);

ShapeGeometry diamondGeometry(
  double w,
  double h, {
  List<ShapeDetail> details = const [],
}) => ShapeGeometry(
  outline: PathData.polygon(diamondPoints(w, h, 0)),
  textBox: Rect2.fromLTRB(w / 4, h / 4, w * 3 / 4, h * 3 / 4),
  details: details,
  ports: boxPorts,
);

List<Vec2> diamondPoints(double w, double h, double inset) {
  final a = w / 2, b = h / 2;
  var ai = a, bi = b;
  if (inset > 0 && a > 0 && b > 0) {
    final hyp = math.sqrt(a * a + b * b);
    ai = maxOf(0, a - inset * hyp / b);
    bi = maxOf(0, b - inset * hyp / a);
  }
  return [Vec2(a, b - bi), Vec2(a + ai, b), Vec2(a, b + bi), Vec2(a - ai, b)];
}

ShapeGeometry polygonGeometry(
  List<Vec2> points,
  double w,
  double h, {
  required Rect2 textBox,
  List<ShapeDetail> details = const [],
  List<ShapePort> extraPorts = const [],
}) => ShapeGeometry(
  outline: PathData.polygon(points),
  textBox: textBox,
  details: details,
  ports: extraPorts.isEmpty
      ? polygonPorts(points, w, h)
      : [...polygonPorts(points, w, h), ...extraPorts],
);

ShapeGeometry cylinderGeometry(double w, double h, double cap) {
  final ry = h * clampTo(cap, 0, 0.5) / 2;
  final rx = w / 2;
  final outline = PathData.build((b) {
    b.moveTo(0, ry);
    b.arcTo(rx, ry, 0, false, true, w, ry);
    b.lineTo(w, h - ry);
    b.arcTo(rx, ry, 0, false, true, 0, h - ry);
    b.close();
  });
  final rim = PathData.build((b) {
    b.moveTo(0, ry);
    b.arcTo(rx, ry, 0, false, false, w, ry);
  });
  return ShapeGeometry(
    outline: outline,
    details: [ShapeDetail(rim, DetailPaint.stroke)],
    textBox: Rect2.fromLTRB(0, 2 * ry, w, maxOf(2 * ry, h - ry)),
    ports: boxPorts,
  );
}

ShapeGeometry cubeGeometry(double w, double h, double depth) {
  final d = clampTo(depth, 0, minOf(w, h) / 2);
  final points = [
    Vec2(0, d),
    Vec2(d, 0),
    Vec2(w, 0),
    Vec2(w, h - d),
    Vec2(w - d, h),
    Vec2(0, h),
  ];
  final edges = PathData.build((b) {
    b.moveTo(0, d);
    b.lineTo(w - d, d);
    b.lineTo(w - d, h);
    b.moveTo(w - d, d);
    b.lineTo(w, 0);
  });
  return ShapeGeometry(
    outline: PathData.polygon(points),
    details: [ShapeDetail(edges, DetailPaint.stroke)],
    textBox: Rect2.fromLTRB(0, d, w - d, h),
    ports: polygonPorts(points, w, h),
  );
}

List<Vec2> hexagonPoints(double w, double h, double inset) {
  final i = w * clampTo(inset, 0, 0.5);
  return [
    Vec2(i, 0),
    Vec2(w - i, 0),
    Vec2(w, h / 2),
    Vec2(w - i, h),
    Vec2(i, h),
    Vec2(0, h / 2),
  ];
}

List<Vec2> trapezoidPoints(
  double w,
  double h,
  double inset, {
  bool narrowTop = true,
}) {
  final i = w * clampTo(inset, 0, 0.5);
  return narrowTop
      ? [Vec2(i, 0), Vec2(w - i, 0), Vec2(w, h), Vec2(0, h)]
      : [Vec2.zero, Vec2(w, 0), Vec2(w - i, h), Vec2(i, h)];
}

Rect2 trapezoidTextBox(double w, double h, double inset) {
  final i = w * clampTo(inset, 0, 0.5) / 2;
  return Rect2.fromLTRB(i, 0, w - i, h);
}

List<Vec2> parallelogramPoints(double w, double h, double skew) {
  final s = w * clampTo(skew, 0, 0.5);
  return [Vec2(s, 0), Vec2(w, 0), Vec2(w - s, h), Vec2(0, h)];
}

Rect2 parallelogramTextBox(double w, double h, double skew) {
  final s = w * clampTo(skew, 0, 0.5);
  return Rect2.fromLTRB(s / 2, 0, w - s / 2, h);
}

PathData verticalDashes(
  double x,
  double top,
  double bottom, {
  double dash = 8,
  double gap = 6,
}) {
  return PathData.build((b) {
    var y = top;
    while (y < bottom) {
      final end = minOf(y + dash, bottom);
      b.moveTo(x, y);
      b.lineTo(x, end);
      y = end + gap;
    }
  });
}
