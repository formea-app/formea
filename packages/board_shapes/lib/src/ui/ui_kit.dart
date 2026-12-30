library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

const double uiRadius = 6;

final Map<String, Object?> uiLeftText = Map.unmodifiable({
  K.tAlign: HAlign.left.id,
  K.fontSize: 14,
});

final Map<String, Object?> uiTopLeftText = Map.unmodifiable({
  K.tAlign: HAlign.left.id,
  K.tVAlign: VAlign.top.id,
  K.fontSize: 14,
});

ShapeDetail uiStroke(PathData p) => ShapeDetail(p, DetailPaint.stroke);

ShapeDetail uiSolid(PathData p) => ShapeDetail(p, DetailPaint.strokeFill);

ShapeDetail uiBody(PathData p) => ShapeDetail(p, DetailPaint.fillAndStroke);

PathData uiLine(double x0, double y0, double x1, double y1) =>
    PathData.build((b) {
      b.moveTo(x0, y0);
      b.lineTo(x1, y1);
    });

PathData uiCircle(double cx, double cy, double r) =>
    PathData.ellipse(Rect2.fromLTRB(cx - r, cy - r, cx + r, cy + r));

PathData uiChevron(double cx, double cy, double s, ChevronDirection to) =>
    PathData.build((b) {
      switch (to) {
        case ChevronDirection.down:
          b.moveTo(cx - s, cy - s / 2);
          b.lineTo(cx, cy + s / 2);
          b.lineTo(cx + s, cy - s / 2);
        case ChevronDirection.right:
          b.moveTo(cx - s / 2, cy - s);
          b.lineTo(cx + s / 2, cy);
          b.lineTo(cx - s / 2, cy + s);
        case ChevronDirection.left:
          b.moveTo(cx + s / 2, cy - s);
          b.lineTo(cx - s / 2, cy);
          b.lineTo(cx + s / 2, cy + s);
        case ChevronDirection.up:
          b.moveTo(cx - s, cy + s / 2);
          b.lineTo(cx, cy - s / 2);
          b.lineTo(cx + s, cy + s / 2);
      }
    });

enum ChevronDirection { up, right, down, left }

double uiScale(ShapeBuildContext c, double natural) =>
    clampTo(c.h / natural, 0, 1) * clampTo(c.w / natural, 0, 1);

Rect2 uiRect(double l, double t, double r, double b) =>
    Rect2.fromLTRB(l, t, maxOf(l, r), maxOf(t, b));

ShapeGeometry uiBox(
  ShapeBuildContext c, {
  double radius = uiRadius,
  List<ShapeDetail> details = const [],
  Rect2? textBox,
  OutlinePaint outlinePaint = OutlinePaint.fillAndStroke,
}) {
  final box = boxRect(c.w, c.h);
  final r = minOf(radius, c.minSide / 2);
  return ShapeGeometry(
    outline: r > 0 ? PathData.roundedRect(box, r) : PathData.rect(box),
    details: details,
    textBox: textBox ?? box,
    ports: boxPorts,
    outlinePaint: outlinePaint,
  );
}
