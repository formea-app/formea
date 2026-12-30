library;

import 'dart:math' as math;

import 'rect2.dart';
import 'vec2.dart';

final class Affine2 {
  const Affine2(this.a, this.b, this.c, this.d, this.tx, this.ty);

  final double a;

  final double b;

  final double c;

  final double d;

  final double tx;

  final double ty;

  static const Affine2 identity = Affine2(1, 0, 0, 1, 0, 0);

  factory Affine2.translation(double dx, double dy) =>
      Affine2(1, 0, 0, 1, dx, dy);

  factory Affine2.rotationRadians(double r) {
    final cs = math.cos(r);
    final sn = math.sin(r);
    return Affine2(cs, sn, -sn, cs, 0, 0);
  }

  factory Affine2.scale(double sx, double sy) => Affine2(sx, 0, 0, sy, 0, 0);

  factory Affine2.forBox({
    required double x,
    required double y,
    required double w,
    required double h,
    double rotationDegrees = 0,
    bool flipH = false,
    bool flipV = false,
  }) {
    final hw = w / 2;
    final hh = h / 2;
    final sx = flipH ? -1.0 : 1.0;
    final sy = flipV ? -1.0 : 1.0;
    final (cs, sn) = cosSinDegrees(rotationDegrees);
    final a = cs * sx;
    final b = sn * sx;
    final c = -sn * sy;
    final d = cs * sy;
    return Affine2(
      a,
      b,
      c,
      d,
      x + hw - (a * hw + c * hh),
      y + hh - (b * hw + d * hh),
    );
  }

  Affine2 then(Affine2 next) => Affine2(
    next.a * a + next.c * b,
    next.b * a + next.d * b,
    next.a * c + next.c * d,
    next.b * c + next.d * d,
    next.a * tx + next.c * ty + next.tx,
    next.b * tx + next.d * ty + next.ty,
  );

  double get determinant => a * d - b * c;

  Affine2? inverted() {
    final det = determinant;
    if (det == 0 || !det.isFinite) return null;
    return Affine2(
      d / det,
      -b / det,
      -c / det,
      a / det,
      (c * ty - d * tx) / det,
      (b * tx - a * ty) / det,
    );
  }

  Vec2 apply(Vec2 p) => Vec2(a * p.x + c * p.y + tx, b * p.x + d * p.y + ty);

  Vec2 applyVector(Vec2 v) => Vec2(a * v.x + c * v.y, b * v.x + d * v.y);

  Rect2 applyToRect(Rect2 r) => Rect2.fromPoints([
    apply(r.topLeft),
    apply(r.topRight),
    apply(r.bottomLeft),
    apply(r.bottomRight),
  ]);

  @override
  bool operator ==(Object other) =>
      other is Affine2 &&
      other.a == a &&
      other.b == b &&
      other.c == c &&
      other.d == d &&
      other.tx == tx &&
      other.ty == ty;

  @override
  int get hashCode => Object.hash(a, b, c, d, tx, ty);

  @override
  String toString() => 'Affine2($a, $b, $c, $d, $tx, $ty)';
}

(double, double) cosSinDegrees(double degrees) {
  final m = degrees % 360;
  if (m == 0) return (1.0, 0.0);
  if (m == 90) return (0.0, 1.0);
  if (m == 180) return (-1.0, 0.0);
  if (m == 270) return (0.0, -1.0);
  final r = degrees * math.pi / 180;
  return (math.cos(r), math.sin(r));
}
