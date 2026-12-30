library;

import 'dart:math' as math;

import 'vec2.dart';

final class Rect2 {
  const Rect2.fromLTRB(this.left, this.top, this.right, this.bottom);

  const Rect2.fromLTWH(double l, double t, double w, double h)
    : left = l,
      top = t,
      right = l + w,
      bottom = t + h;

  factory Rect2.fromCenter(Vec2 c, double w, double h) =>
      Rect2.fromLTRB(c.x - w / 2, c.y - h / 2, c.x + w / 2, c.y + h / 2);

  factory Rect2.fromPoints(Iterable<Vec2> points) {
    final it = points.iterator;
    if (!it.moveNext()) {
      throw ArgumentError.value(points, 'points', 'must not be empty');
    }
    var l = it.current.x, r = l, t = it.current.y, b = t;
    while (it.moveNext()) {
      final p = it.current;
      if (p.x < l) l = p.x;
      if (p.x > r) r = p.x;
      if (p.y < t) t = p.y;
      if (p.y > b) b = p.y;
    }
    return Rect2.fromLTRB(l, t, r, b);
  }

  static const Rect2 zero = Rect2.fromLTRB(0, 0, 0, 0);

  final double left;

  final double top;

  final double right;

  final double bottom;

  double get width => right - left;

  double get height => bottom - top;

  Vec2 get center => Vec2((left + right) / 2, (top + bottom) / 2);

  Vec2 get topLeft => Vec2(left, top);

  Vec2 get topRight => Vec2(right, top);

  Vec2 get bottomLeft => Vec2(left, bottom);

  Vec2 get bottomRight => Vec2(right, bottom);

  Vec2 get size => Vec2(width, height);

  bool get isEmpty => width <= 0 || height <= 0;

  bool contains(Vec2 p) =>
      p.x >= left && p.x <= right && p.y >= top && p.y <= bottom;

  bool containsRect(Rect2 o) =>
      o.left >= left && o.right <= right && o.top >= top && o.bottom <= bottom;

  bool overlaps(Rect2 o) =>
      left <= o.right && o.left <= right && top <= o.bottom && o.top <= bottom;

  Rect2 union(Rect2 o) => Rect2.fromLTRB(
    math.min(left, o.left),
    math.min(top, o.top),
    math.max(right, o.right),
    math.max(bottom, o.bottom),
  );

  Rect2? intersection(Rect2 o) {
    if (!overlaps(o)) return null;
    return Rect2.fromLTRB(
      math.max(left, o.left),
      math.max(top, o.top),
      math.min(right, o.right),
      math.min(bottom, o.bottom),
    );
  }

  Rect2 inflate(double d) =>
      Rect2.fromLTRB(left - d, top - d, right + d, bottom + d);

  Rect2 translate(Vec2 d) =>
      Rect2.fromLTRB(left + d.x, top + d.y, right + d.x, bottom + d.y);

  @override
  bool operator ==(Object other) =>
      other is Rect2 &&
      other.left == left &&
      other.top == top &&
      other.right == right &&
      other.bottom == bottom;

  @override
  int get hashCode => Object.hash(left, top, right, bottom);

  @override
  String toString() => 'Rect2.fromLTRB($left, $top, $right, $bottom)';
}
