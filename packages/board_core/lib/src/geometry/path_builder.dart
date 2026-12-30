library;

import 'dart:math' as math;

import 'path_data.dart';
import 'rect2.dart';
import 'vec2.dart';

const double _kappa = 0.5522847498307936;

final class PathBuilder {
  PathBuilder();

  final List<PathCommand> _commands = [];
  Vec2? _current;
  Vec2 _start = Vec2.zero;
  bool _closed = false;

  Vec2? get currentPoint => _current;

  void moveTo(double x, double y) {
    final p = Vec2(x, y);
    _commands.add(MoveTo(p));
    _current = p;
    _start = p;
    _closed = false;
  }

  void lineTo(double x, double y) {
    _ensureStarted();
    final p = Vec2(x, y);
    _commands.add(LineTo(p));
    _current = p;
  }

  void quadTo(double cx, double cy, double x, double y) {
    _ensureStarted();
    final p = Vec2(x, y);
    _commands.add(QuadTo(Vec2(cx, cy), p));
    _current = p;
  }

  void cubicTo(
    double c1x,
    double c1y,
    double c2x,
    double c2y,
    double x,
    double y,
  ) {
    _ensureStarted();
    final p = Vec2(x, y);
    _commands.add(CubicTo(Vec2(c1x, c1y), Vec2(c2x, c2y), p));
    _current = p;
  }

  void arcTo(
    double rx,
    double ry,
    double xAxisRotationDegrees,
    bool largeArc,
    bool sweep,
    double x,
    double y,
  ) {
    _ensureStarted();
    final p0 = _current!;
    if (p0.x == x && p0.y == y) return;
    rx = rx.abs();
    ry = ry.abs();
    final phi = xAxisRotationDegrees * math.pi / 180;
    if (rx == 0 ||
        ry == 0 ||
        !rx.isFinite ||
        !ry.isFinite ||
        !phi.isFinite ||
        !_finite(p0.x, p0.y, x, y)) {
      lineTo(x, y);
      return;
    }
    final cosPhi = math.cos(phi);
    final sinPhi = math.sin(phi);
    final dx2 = (p0.x - x) / 2;
    final dy2 = (p0.y - y) / 2;
    final x1p = cosPhi * dx2 + sinPhi * dy2;
    final y1p = -sinPhi * dx2 + cosPhi * dy2;
    final ax = x1p / rx, ay = y1p / ry;
    final lambda = ax * ax + ay * ay;
    var coef = 0.0;
    if (lambda > 1 || !lambda.isFinite) {
      final ratio = ry / rx;
      rx = _hypot(x1p, y1p / ratio);
      ry = _hypot(x1p * ratio, y1p);
    } else if (lambda > 0) {
      coef = math.sqrt(math.max(0.0, (1 - lambda) / lambda));
      if (largeArc == sweep) coef = -coef;
    }
    final cxp = coef * rx * ay;
    final cyp = -coef * ry * ax;
    final cx = cosPhi * cxp - sinPhi * cyp + (p0.x + x) / 2;
    final cy = sinPhi * cxp + cosPhi * cyp + (p0.y + y) / 2;

    double angle(double ux, double uy, double vx, double vy) =>
        math.atan2(ux * vy - uy * vx, ux * vx + uy * vy);
    final ux = (x1p - cxp) / rx, uy = (y1p - cyp) / ry;
    final vx = (-x1p - cxp) / rx, vy = (-y1p - cyp) / ry;
    final theta1 = angle(1, 0, ux, uy);
    var delta = angle(ux, uy, vx, vy);
    if (!sweep && delta > 0) delta -= 2 * math.pi;
    if (sweep && delta < 0) delta += 2 * math.pi;
    if (!_finite(rx, ry, cx, cy) || !theta1.isFinite || !delta.isFinite) {
      lineTo(x, y);
      return;
    }

    final segments = math.max(1, (delta.abs() / (math.pi / 2) - 1e-9).ceil());
    final step = delta / segments;
    final k = 4 / 3 * math.tan(step / 4);
    Vec2 point(double t) => Vec2(
      cx + rx * cosPhi * math.cos(t) - ry * sinPhi * math.sin(t),
      cy + rx * sinPhi * math.cos(t) + ry * cosPhi * math.sin(t),
    );
    Vec2 tangent(double t) => Vec2(
      -rx * cosPhi * math.sin(t) - ry * sinPhi * math.cos(t),
      -rx * sinPhi * math.sin(t) + ry * cosPhi * math.cos(t),
    );
    final cubics = <(Vec2, Vec2, Vec2)>[];
    var t1 = theta1;
    var from = p0;
    for (var i = 0; i < segments; i++) {
      final t2 = t1 + step;
      final to = i == segments - 1 ? Vec2(x, y) : point(t2);
      final c1 = from + tangent(t1) * k;
      final c2 = to - tangent(t2) * k;
      if (!_finite(c1.x, c1.y, c2.x, c2.y) || !_finite(to.x, to.y, 0, 0)) {
        lineTo(x, y);
        return;
      }
      cubics.add((c1, c2, to));
      from = to;
      t1 = t2;
    }
    for (final (c1, c2, to) in cubics) {
      cubicTo(c1.x, c1.y, c2.x, c2.y, to.x, to.y);
    }
  }

  static bool _finite(double a, double b, double c, double d) =>
      a.isFinite && b.isFinite && c.isFinite && d.isFinite;

  static double _hypot(double a, double b) {
    a = a.abs();
    b = b.abs();
    final m = math.max(a, b);
    if (m == 0 || !m.isFinite) return m;
    final r = math.min(a, b) / m;
    return m * math.sqrt(1 + r * r);
  }

  void close() {
    if (_current == null || _closed) return;
    _commands.add(const ClosePath());
    _current = _start;
    _closed = true;
  }

  void addRect(Rect2 r) {
    moveTo(r.left, r.top);
    lineTo(r.right, r.top);
    lineTo(r.right, r.bottom);
    lineTo(r.left, r.bottom);
    close();
  }

  void addRoundedRect(Rect2 r, double radius) {
    final rad = math.min(radius, math.min(r.width.abs(), r.height.abs()) / 2);
    if (!(rad > 0)) {
      addRect(r);
      return;
    }
    final k = rad * (1 - _kappa);
    final l = r.left, t = r.top, rt = r.right, b = r.bottom;
    moveTo(l + rad, t);
    if (rt - rad > l + rad) lineTo(rt - rad, t);
    cubicTo(rt - k, t, rt, t + k, rt, t + rad);
    if (b - rad > t + rad) lineTo(rt, b - rad);
    cubicTo(rt, b - k, rt - k, b, rt - rad, b);
    if (rt - rad > l + rad) lineTo(l + rad, b);
    cubicTo(l + k, b, l, b - k, l, b - rad);
    if (b - rad > t + rad) lineTo(l, t + rad);
    cubicTo(l, t + k, l + k, t, l + rad, t);
    close();
  }

  void addEllipse(Rect2 r) {
    final cx = (r.left + r.right) / 2, cy = (r.top + r.bottom) / 2;
    final rx = r.width / 2, ry = r.height / 2;
    final kx = rx * _kappa, ky = ry * _kappa;
    moveTo(cx + rx, cy);
    cubicTo(cx + rx, cy + ky, cx + kx, cy + ry, cx, cy + ry);
    cubicTo(cx - kx, cy + ry, cx - rx, cy + ky, cx - rx, cy);
    cubicTo(cx - rx, cy - ky, cx - kx, cy - ry, cx, cy - ry);
    cubicTo(cx + kx, cy - ry, cx + rx, cy - ky, cx + rx, cy);
    close();
  }

  void addPath(PathData p) {
    for (final c in p.commands) {
      switch (c) {
        case MoveTo(:final p):
          moveTo(p.x, p.y);
        case LineTo(:final p):
          lineTo(p.x, p.y);
        case QuadTo(:final c, :final p):
          quadTo(c.x, c.y, p.x, p.y);
        case CubicTo(:final c1, :final c2, :final p):
          cubicTo(c1.x, c1.y, c2.x, c2.y, p.x, p.y);
        case ClosePath():
          close();
      }
    }
  }

  PathData toPath() => _commands.isEmpty
      ? PathData.empty
      : PathData(List<PathCommand>.unmodifiable(_commands));

  void _ensureStarted() {
    final current = _current;
    if (current == null) {
      moveTo(0, 0);
    } else if (_closed) {
      moveTo(current.x, current.y);
    }
  }
}
