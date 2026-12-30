library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

const int _maxPasses = 400;

List<List<Vec2>> fillStrokes(List<List<Vec2>> rings, {required double width}) {
  final shapes = [
    for (final r in rings)
      if (r.length >= 3) r,
  ];
  if (shapes.isEmpty || !(width > 0)) return const [];
  var top = double.infinity, bottom = -double.infinity;
  for (final r in shapes) {
    for (final p in r) {
      top = math.min(top, p.y);
      bottom = math.max(bottom, p.y);
    }
  }
  final half = width / 2;
  final height = bottom - top;
  if (!(height > 0)) return const [];
  final passes = math.min(
    _maxPasses,
    math.max(1, ((height - width) / (width * 0.7)).ceil() + 1),
  );
  final ys = passes == 1
      ? [top + height / 2]
      : [
          for (var i = 0; i < passes; i++)
            top + half + (height - width) * i / (passes - 1),
        ];

  final open = <_Run>[];
  final done = <List<Vec2>>[];
  for (final y in ys) {
    final spans = _spans(shapes, y);
    final next = <_Run>[];
    for (final (a, b) in spans) {
      _Run? run;
      for (final r in open) {
        if (!next.contains(r) && r.a <= b && a <= r.b) {
          run = r;
          break;
        }
      }
      run ??= _Run();
      final (l, r) = b - a > width
          ? (a + half, b - half)
          : ((a + b) / 2, (a + b) / 2);
      if (run.rightward) {
        run.points
          ..add(Vec2(r, y))
          ..add(Vec2(l, y));
      } else {
        run.points
          ..add(Vec2(l, y))
          ..add(Vec2(r, y));
      }
      run
        ..rightward = !run.rightward
        ..a = a
        ..b = b;
      next.add(run);
    }
    for (final r in open) {
      if (!next.contains(r)) done.add(r.points);
    }
    open
      ..clear()
      ..addAll(next);
  }
  for (final r in open) {
    done.add(r.points);
  }
  return done;
}

final class _Run {
  final List<Vec2> points = [];
  double a = 0, b = 0;

  bool rightward = false;
}

List<(double, double)> _spans(List<List<Vec2>> rings, double y) {
  final xs = <double>[];
  for (final r in rings) {
    for (var i = 0; i < r.length; i++) {
      final p = r[i], q = r[(i + 1) % r.length];
      if ((p.y <= y && y < q.y) || (q.y <= y && y < p.y)) {
        xs.add(p.x + (y - p.y) * (q.x - p.x) / (q.y - p.y));
      }
    }
  }
  xs.sort();
  return [
    for (var i = 0; i + 1 < xs.length; i += 2)
      if (xs[i + 1] > xs[i]) (xs[i], xs[i + 1]),
  ];
}
