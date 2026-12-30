library;

import 'package:board_core/board_core.dart';

const Vec2 dirN = Vec2(0, -1);

const Vec2 dirE = Vec2(1, 0);

const Vec2 dirS = Vec2(0, 1);

const Vec2 dirW = Vec2(-1, 0);

const List<ShapePort> boxPorts = [
  ShapePort('n', 0.5, 0, dirN),
  ShapePort('e', 1, 0.5, dirE),
  ShapePort('s', 0.5, 1, dirS),
  ShapePort('w', 0, 0.5, dirW),
];

double normalized(double x, double size) => size > 0 ? x / size : 0.5;

List<ShapePort> rectPorts(Rect2 r, double w, double h) {
  final cu = normalized((r.left + r.right) / 2, w);
  final cv = normalized((r.top + r.bottom) / 2, h);
  return [
    ShapePort('n', cu, normalized(r.top, h), dirN),
    ShapePort('e', normalized(r.right, w), cv, dirE),
    ShapePort('s', cu, normalized(r.bottom, h), dirS),
    ShapePort('w', normalized(r.left, w), cv, dirW),
  ];
}

List<ShapePort> polygonPorts(List<Vec2> points, double w, double h) {
  final hits = _AxisHits(w / 2, h / 2);
  final n = points.length;
  for (var i = 0; i < n; i++) {
    hits.edge(points[i], points[(i + 1) % n]);
  }
  return hits.ports(w, h);
}

List<ShapePort> pathPorts(PathData outline, double w, double h) {
  final hits = _AxisHits(w / 2, h / 2);
  for (final poly in outline.flatten()) {
    final pts = poly.points;
    final n = pts.length;
    for (var i = 0; i < n; i++) {
      hits.edge(pts[i], pts[(i + 1) % n]);
    }
  }
  return hits.ports(w, h);
}

final class _AxisHits {
  _AxisHits(this.cx, this.cy);

  final double cx;
  final double cy;
  double minY = double.infinity;
  double maxY = double.negativeInfinity;
  double minX = double.infinity;
  double maxX = double.negativeInfinity;

  void edge(Vec2 a, Vec2 b) {
    if (a.x == b.x) {
      if (a.x == cx) {
        _y(a.y);
        _y(b.y);
      }
    } else if ((a.x - cx) * (b.x - cx) <= 0) {
      final t = (cx - a.x) / (b.x - a.x);
      _y(a.y + (b.y - a.y) * t);
    }
    if (a.y == b.y) {
      if (a.y == cy) {
        _x(a.x);
        _x(b.x);
      }
    } else if ((a.y - cy) * (b.y - cy) <= 0) {
      final t = (cy - a.y) / (b.y - a.y);
      _x(a.x + (b.x - a.x) * t);
    }
  }

  void _y(double y) {
    if (y < minY) minY = y;
    if (y > maxY) maxY = y;
  }

  void _x(double x) {
    if (x < minX) minX = x;
    if (x > maxX) maxX = x;
  }

  List<ShapePort> ports(double w, double h) {
    final hasV = minY <= maxY;
    final hasH = minX <= maxX;
    final cu = normalized(cx, w);
    final cv = normalized(cy, h);
    return [
      ShapePort('n', cu, hasV ? normalized(minY, h) : 0, dirN),
      ShapePort('e', hasH ? normalized(maxX, w) : 1, cv, dirE),
      ShapePort('s', cu, hasV ? normalized(maxY, h) : 1, dirS),
      ShapePort('w', hasH ? normalized(minX, w) : 0, cv, dirW),
    ];
  }
}
