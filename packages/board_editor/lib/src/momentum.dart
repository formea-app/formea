library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'touch.dart';

final class FlingSampler {
  final List<(int, Vec2)> _samples = [];

  void clear() => _samples.clear();

  void add(int timeMs, Vec2 position) {
    _samples.add((timeMs, position));
    while (_samples.length > 2 && timeMs - _samples.first.$1 > flingWindowMs) {
      _samples.removeAt(0);
    }
  }

  Vec2 velocity(int nowMs) {
    final recent = [
      for (final s in _samples)
        if (nowMs - s.$1 <= flingWindowMs) s,
    ];
    if (recent.length < 2) return Vec2.zero;
    final dt = recent.last.$1 - recent.first.$1;
    if (dt <= 0) return Vec2.zero;
    return (recent.last.$2 - recent.first.$2) * (1000 / dt);
  }
}

final class Momentum {
  Momentum(this._velocity);

  Vec2 _velocity;

  Vec2 get velocity => _velocity;

  bool get isDone => _velocity.length < momentumStopSpeed;

  Vec2 step(double dtMs) {
    if (isDone || dtMs <= 0) return Vec2.zero;
    final d = _velocity * (dtMs / 1000);
    final frames = dtMs / (1000 / 60);
    _velocity =
        _velocity * math.pow(1 - momentumFrictionPerFrame, frames).toDouble();
    return d;
  }
}
