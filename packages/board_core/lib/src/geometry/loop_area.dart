library;

import 'dart:math' as math;

import 'rect2.dart';
import 'vec2.dart';

final class LoopArea {
  factory LoopArea(List<Vec2> loop) {
    if (loop.length < 3) {
      return LoopArea._(const [], const [], Rect2.zero);
    }
    final bounds = Rect2.fromPoints(loop);
    final bands = List.generate(_bandCount, (_) => <int>[]);
    final area = LoopArea._(List.unmodifiable(loop), bands, bounds);
    for (var i = 0; i < loop.length; i++) {
      final a = loop[i], b = loop[(i + 1) % loop.length];
      if (a.y == b.y) continue;
      final from = area._bandOf(math.min(a.y, b.y));
      final to = area._bandOf(math.max(a.y, b.y));
      for (var band = from; band <= to; band++) {
        bands[band].add(i);
      }
    }
    return area;
  }

  LoopArea._(this._loop, this._bands, this.bounds);

  static const int _bandCount = 64;

  final List<Vec2> _loop;

  final List<List<int>> _bands;

  final Rect2 bounds;

  int _bandOf(double y) => bounds.height <= 0
      ? 0
      : ((y - bounds.top) / bounds.height * _bandCount).floor().clamp(
          0,
          _bandCount - 1,
        );

  bool contains(Vec2 p) {
    if (_loop.isEmpty || !bounds.contains(p)) return false;
    var turns = 0;
    for (final i in _bands[_bandOf(p.y)]) {
      final a = _loop[i], b = _loop[(i + 1) % _loop.length];
      final side = (b - a).cross(p - a);
      if (a.y <= p.y) {
        if (b.y > p.y && side > 0) turns++;
      } else if (b.y <= p.y && side < 0) {
        turns--;
      }
    }
    return turns != 0;
  }
}
