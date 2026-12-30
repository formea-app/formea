library;

import 'dart:math' as math;

import '../geometry/vec2.dart';

const double _cornerTurn = 1.75;

final class InkCurve {
  InkCurve(this.points)
    : _gap = [
        for (var i = 0; i + 1 < points.length; i++)
          math.sqrt(points[i].distanceTo(points[i + 1])),
      ];

  final List<Vec2> points;

  final List<double> _gap;

  InkCurveSegment segment(int i) {
    final p = points;
    final a = p[i], b = p[i + 1];
    final chord = b - a;
    final g = _gap[i];
    var from = _bendsAt(i)
        ? chord +
              ((a - p[i - 1]) * (1 / _gap[i - 1]) -
                      (b - p[i - 1]) * (1 / (_gap[i - 1] + g))) *
                  g
        : null;
    var to = _bendsAt(i + 1)
        ? chord +
              ((p[i + 2] - b) * (1 / _gap[i + 1]) -
                      (p[i + 2] - a) * (1 / (g + _gap[i + 1]))) *
                  g
        : null;
    if (from == null && to == null) {
      from = to = chord;
    } else {
      from ??= chord * 2 - to!;
      to ??= chord * 2 - from;
    }
    return InkCurveSegment._(a, chord, from, to);
  }

  bool _bendsAt(int i) {
    if (i <= 0 || i >= points.length - 1) return false;
    final a = points[i] - points[i - 1], b = points[i + 1] - points[i];
    return math.atan2(a.cross(b), a.dot(b)).abs() <= _cornerTurn;
  }
}

final class InkCurveSegment {
  const InkCurveSegment._(this._start, this._chord, this._from, this._to);

  final Vec2 _start, _chord, _from, _to;

  Vec2 at(double t) {
    final t2 = t * t, t3 = t2 * t;
    return _start +
        _chord * (3 * t2 - 2 * t3) +
        _from * (t3 - 2 * t2 + t) +
        _to * (t3 - t2);
  }
}
