library;

import 'affine2.dart';
import 'path_algorithms.dart';
import 'path_builder.dart';
import 'path_svg.dart';
import 'rect2.dart';
import 'vec2.dart';

sealed class PathCommand {
  const PathCommand();

  Vec2? get end;

  PathCommand transformed(Affine2 m);
}

final class MoveTo extends PathCommand {
  const MoveTo(this.p);

  final Vec2 p;

  @override
  Vec2 get end => p;

  @override
  MoveTo transformed(Affine2 m) => MoveTo(m.apply(p));

  @override
  bool operator ==(Object other) => other is MoveTo && other.p == p;

  @override
  int get hashCode => Object.hash(MoveTo, p);

  @override
  String toString() => 'MoveTo($p)';
}

final class LineTo extends PathCommand {
  const LineTo(this.p);

  final Vec2 p;

  @override
  Vec2 get end => p;

  @override
  LineTo transformed(Affine2 m) => LineTo(m.apply(p));

  @override
  bool operator ==(Object other) => other is LineTo && other.p == p;

  @override
  int get hashCode => Object.hash(LineTo, p);

  @override
  String toString() => 'LineTo($p)';
}

final class QuadTo extends PathCommand {
  const QuadTo(this.c, this.p);

  final Vec2 c;

  final Vec2 p;

  @override
  Vec2 get end => p;

  @override
  QuadTo transformed(Affine2 m) => QuadTo(m.apply(c), m.apply(p));

  @override
  bool operator ==(Object other) =>
      other is QuadTo && other.c == c && other.p == p;

  @override
  int get hashCode => Object.hash(QuadTo, c, p);

  @override
  String toString() => 'QuadTo($c, $p)';
}

final class CubicTo extends PathCommand {
  const CubicTo(this.c1, this.c2, this.p);

  final Vec2 c1;

  final Vec2 c2;

  final Vec2 p;

  @override
  Vec2 get end => p;

  @override
  CubicTo transformed(Affine2 m) =>
      CubicTo(m.apply(c1), m.apply(c2), m.apply(p));

  @override
  bool operator ==(Object other) =>
      other is CubicTo && other.c1 == c1 && other.c2 == c2 && other.p == p;

  @override
  int get hashCode => Object.hash(CubicTo, c1, c2, p);

  @override
  String toString() => 'CubicTo($c1, $c2, $p)';
}

final class ClosePath extends PathCommand {
  const ClosePath();

  @override
  Vec2? get end => null;

  @override
  ClosePath transformed(Affine2 m) => this;

  @override
  bool operator ==(Object other) => other is ClosePath;

  @override
  int get hashCode => (ClosePath).hashCode;

  @override
  String toString() => 'ClosePath()';
}

final class PathData {
  const PathData(this.commands);

  final List<PathCommand> commands;

  static const PathData empty = PathData(<PathCommand>[]);

  factory PathData.build(void Function(PathBuilder b) build) {
    final b = PathBuilder();
    build(b);
    return b.toPath();
  }

  factory PathData.rect(Rect2 r) => PathData.build((b) => b.addRect(r));

  factory PathData.roundedRect(Rect2 r, double radius) =>
      PathData.build((b) => b.addRoundedRect(r, radius));

  factory PathData.ellipse(Rect2 r) => PathData.build((b) => b.addEllipse(r));

  factory PathData.polygon(List<Vec2> points, {bool closed = true}) =>
      PathData.build((b) {
        if (points.isEmpty) return;
        b.moveTo(points.first.x, points.first.y);
        for (var i = 1; i < points.length; i++) {
          b.lineTo(points[i].x, points[i].y);
        }
        if (closed) b.close();
      });

  factory PathData.parseSvg(String d) => parseSvgPathData(d);

  bool get isEmpty => commands.isEmpty;

  Rect2 get bounds => _boundsCache[this] ??= computePathBounds(this);

  PathData transformed(Affine2 m) => PathData(
    List<PathCommand>.unmodifiable(commands.map((c) => c.transformed(m))),
  );

  List<Polyline> flatten({double tolerance = 0.25}) {
    if (tolerance == defaultFlattenTolerance) {
      return _flattenCache[this] ??= flattenPath(this, tolerance);
    }
    return flattenPath(this, tolerance);
  }

  bool contains(Vec2 p) => pathContains(this, p);

  ({Vec2 point, double distance}) nearestPoint(Vec2 p) =>
      pathNearestPoint(this, p);

  List<Vec2> intersectSegment(Vec2 a, Vec2 b) =>
      pathIntersectSegment(this, a, b);

  String toSvg({int precision = 2}) => formatSvgPathData(this, precision);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PathData || other.commands.length != commands.length) {
      return false;
    }
    for (var i = 0; i < commands.length; i++) {
      if (commands[i] != other.commands[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(commands);

  @override
  String toString() => 'PathData(${toSvg()})';

  static final Expando<Rect2> _boundsCache = Expando<Rect2>('pathBounds');
  static final Expando<List<Polyline>> _flattenCache = Expando<List<Polyline>>(
    'pathFlatten',
  );
}

final class Polyline {
  Polyline(List<Vec2> points, {this.closed = false})
    : points = List<Vec2>.unmodifiable(points);

  final List<Vec2> points;

  final bool closed;

  double get length {
    var sum = 0.0;
    for (var i = 1; i < points.length; i++) {
      sum += points[i - 1].distanceTo(points[i]);
    }
    if (closed && points.length > 1) sum += points.last.distanceTo(points[0]);
    return sum;
  }

  Rect2 get bounds => points.isEmpty ? Rect2.zero : Rect2.fromPoints(points);

  @override
  bool operator ==(Object other) {
    if (other is! Polyline ||
        other.closed != closed ||
        other.points.length != points.length) {
      return false;
    }
    for (var i = 0; i < points.length; i++) {
      if (points[i] != other.points[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(closed, Object.hashAll(points));

  @override
  String toString() => 'Polyline(${points.length} points, closed: $closed)';
}

const double defaultFlattenTolerance = 0.25;
