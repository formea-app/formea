library;

import 'dart:math' as math;

import '../dsl.dart';

String _n(double v) {
  final r = (v * 1000).round() / 1000;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}

String circleCcwSvg(double cx, double cy, double r) =>
    'M${_n(cx - r)} ${_n(cy)} '
    'A${_n(r)} ${_n(r)} 0 1 0 ${_n(cx + r)} ${_n(cy)} '
    'A${_n(r)} ${_n(r)} 0 1 0 ${_n(cx - r)} ${_n(cy)} Z';

String ringSvg(double cx, double cy, double outer, double inner) =>
    '${circleSvg(cx, cy, outer)} ${circleCcwSvg(cx, cy, inner)}';

String barCrossSvg(
  double cx,
  double cy,
  double arm,
  double half,
  double degrees,
) {
  final a = degrees * math.pi / 180;
  final c = math.cos(a), s = math.sin(a);
  final pts = <double>[
    -half,
    -arm,
    half,
    -arm,
    half,
    -half,
    arm,
    -half,
    arm,
    half,
    half,
    half,
    half,
    arm,
    -half,
    arm,
    -half,
    half,
    -arm,
    half,
    -arm,
    -half,
    -half,
    -half,
  ];
  return polygonSvg([
    for (var i = 0; i < pts.length; i += 2) ...[
      cx + pts[i] * c - pts[i + 1] * s,
      cy + pts[i] * s + pts[i + 1] * c,
    ],
  ]);
}

String regularPolygonSvg(double cx, double cy, double r, int sides) =>
    polygonSvg([
      for (var i = 0; i < sides; i++) ...[
        cx + r * math.sin(2 * math.pi * i / sides),
        cy - r * math.cos(2 * math.pi * i / sides),
      ],
    ]);

List<UnitDetail> envelopeMark(double cx, double cy, {required bool solid}) {
  final l = cx - 8, r = cx + 8, t = cy - 5.5, b = cy + 5.5, v = cy + 0.5;
  if (!solid) {
    return [
      UnitDetail.stroke(rectSvg(l, t, r, b)),
      UnitDetail.stroke(
        'M${_n(l)} ${_n(t)} L${_n(cx)} ${_n(v)} L${_n(r)} ${_n(t)}',
      ),
    ];
  }
  return [
    UnitDetail.solid(polygonSvg([l + 1, t, r - 1, t, cx, v - 0.9])),
    UnitDetail.solid(
      polygonSvg([l, t + 1.3, cx, v + 1.1, r, t + 1.3, r, b, l, b]),
    ),
  ];
}

List<UnitDetail> clockMark(double cx, double cy) {
  final ticks = StringBuffer();
  for (var i = 0; i < 12; i++) {
    final a = 2 * math.pi * i / 12;
    final s = math.sin(a), c = math.cos(a);
    ticks.write(
      'M${_n(cx + 7.6 * s)} ${_n(cy - 7.6 * c)} '
      'L${_n(cx + 9.4 * s)} ${_n(cy - 9.4 * c)} ',
    );
  }
  return [
    UnitDetail.stroke(circleSvg(cx, cy, 10.5)),
    UnitDetail.stroke(ticks.toString().trim()),
    UnitDetail.stroke(
      'M${_n(cx)} ${_n(cy - 6.5)} L${_n(cx)} ${_n(cy)} '
      'L${_n(cx + 4.3)} ${_n(cy - 2.5)}',
    ),
  ];
}

UnitDetail errorMark(double cx, double cy, {required bool solid}) {
  final svg = polygonSvg([
    cx - 7.5,
    cy + 7.5,
    cx - 3,
    cy - 7,
    cx + 1.5,
    cy,
    cx + 7.5,
    cy - 7.5,
    cx + 3,
    cy + 7,
    cx - 1.5,
    cy,
  ]);
  return solid ? UnitDetail.solid(svg) : UnitDetail.stroke(svg);
}
