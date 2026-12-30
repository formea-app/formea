library;

import 'dart:math' as math;

final class Vec2 {
  const Vec2(this.x, this.y);

  final double x;

  final double y;

  static const Vec2 zero = Vec2(0, 0);

  Vec2 operator +(Vec2 o) => Vec2(x + o.x, y + o.y);

  Vec2 operator -(Vec2 o) => Vec2(x - o.x, y - o.y);

  Vec2 operator -() => Vec2(-x, -y);

  Vec2 operator *(double s) => Vec2(x * s, y * s);

  Vec2 operator /(double s) => Vec2(x / s, y / s);

  double get length => math.sqrt(x * x + y * y);

  double get lengthSquared => x * x + y * y;

  double dot(Vec2 o) => x * o.x + y * o.y;

  double cross(Vec2 o) => x * o.y - y * o.x;

  double distanceTo(Vec2 o) {
    final dx = x - o.x;
    final dy = y - o.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  Vec2 normalized() {
    final l = length;
    return l == 0 ? zero : Vec2(x / l, y / l);
  }

  Vec2 perpendicular() => Vec2(-y, x);

  Vec2 lerp(Vec2 to, double t) => Vec2(x + (to.x - x) * t, y + (to.y - y) * t);

  Vec2 rotatedRadians(double r) {
    final c = math.cos(r);
    final s = math.sin(r);
    return Vec2(x * c - y * s, x * s + y * c);
  }

  @override
  bool operator ==(Object other) =>
      other is Vec2 && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'Vec2($x, $y)';
}
