library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import 'attach.dart';
import 'elbow_route.dart';

const double detourGap = 16;

const double _room = 200;

const double _bend = 64;

const int _most = 32;

const double _tight = 3;

List<Vec2> aroundObstacles(
  ResolvedEnd a,
  ResolvedEnd b,
  List<Vec2> plain,
  List<Rect2> Function(Rect2 area) obstacles,
) {
  if (plain.length < 2) return plain;
  final area = Rect2.fromPoints(plain).inflate(elbowClearance);
  if (!_touchesAny(plain, obstacles(area))) return plain;
  var region = area;
  for (final box in [a.bounds, b.bounds]) {
    if (box != null) region = region.union(box);
  }
  final flip = _after(a.point, b.point);
  final from = flip ? b : a, to = flip ? a : b;
  final line = flip ? plain.reversed.toList() : plain;
  for (var i = 0; i < 3; i++) {
    region = region.inflate(_room);
    final near = _nearest(obstacles(region), area);
    final found = _search(from, to, line, near);
    if (found == null) return plain;
    final reach = Rect2.fromPoints(found).inflate(elbowClearance);
    if (region.containsRect(reach) || !_touchesAny(found, obstacles(reach))) {
      return flip ? found.reversed.toList() : found;
    }
    region = region.union(reach);
  }
  return plain;
}

bool _after(Vec2 a, Vec2 b) => a.x != b.x ? a.x > b.x : a.y > b.y;

bool _touchesAny(List<Vec2> points, List<Rect2> rects) {
  for (final r in rects) {
    final near = r.inflate(1);
    for (var i = 1; i < points.length; i++) {
      if (crossesInterior(points[i - 1], points[i], near)) return true;
    }
  }
  return false;
}

List<Rect2> _nearest(List<Rect2> rects, Rect2 area) {
  double apart(Rect2 r) {
    final dx = math.max(math.max(area.left - r.right, r.left - area.right), 0);
    final dy = math.max(math.max(area.top - r.bottom, r.top - area.bottom), 0);
    return (dx * dx + dy * dy).toDouble();
  }

  final sorted = [...rects]
    ..sort((x, y) {
      for (final c in [
        apart(x).compareTo(apart(y)),
        x.left.compareTo(y.left),
        x.top.compareTo(y.top),
        x.right.compareTo(y.right),
        x.bottom.compareTo(y.bottom),
      ]) {
        if (c != 0) return c;
      }
      return 0;
    });
  return sorted.length > _most ? sorted.sublist(0, _most) : sorted;
}

Vec2? _stub(ResolvedEnd end, List<Rect2> solid) {
  final dir = end.isBound ? axisSnap(end.direction) : null;
  if (dir == null) return end.point;
  for (var length = elbowStub; length >= 2; length /= 2) {
    final p = end.point + dir * length;
    if (!solid.any((r) => _inside(r, p))) return p;
  }
  return null;
}

bool _inside(Rect2 r, Vec2 p) =>
    p.x > r.left && p.x < r.right && p.y > r.top && p.y < r.bottom;

List<Vec2>? _search(
  ResolvedEnd a,
  ResolvedEnd b,
  List<Vec2> plain,
  List<Rect2> obstacles,
) {
  final solid = [for (final r in obstacles) r.inflate(1)];
  final sa = _stub(a, solid), sb = _stub(b, solid);
  if (sa == null || sb == null) return null;
  final dirA = a.isBound ? axisSnap(a.direction) : null;
  final dirB = b.isBound ? axisSnap(b.direction) : null;
  final ends = [?a.bounds, ?b.bounds];
  final xs = _lines([
    sa.x,
    sb.x,
    for (final p in plain) p.x,
    for (final r in [...obstacles, ...ends]) ...[
      r.left - detourGap,
      r.right + detourGap,
    ],
  ]);
  final ys = _lines([
    sa.y,
    sb.y,
    for (final p in plain) p.y,
    for (final r in [...obstacles, ...ends]) ...[
      r.top - detourGap,
      r.bottom + detourGap,
    ],
  ]);
  final grid = _Grid(xs, ys);
  for (final r in [...solid, ...ends]) {
    grid.mark(r, 0);
  }
  for (final r in [...obstacles, ...ends]) {
    grid.mark(r.inflate(elbowClearance), _tight);
  }
  final walk = grid.walk(
    _indexOf(xs, sa.x),
    _indexOf(ys, sa.y),
    _indexOf(xs, sb.x),
    _indexOf(ys, sb.y),
    dirA,
    dirB == null ? null : -dirB,
  );
  if (walk == null) return null;
  return simplifyOrthogonal([a.point, ...walk, b.point]);
}

Float64List _lines(List<double> values) {
  values.sort();
  final out = <double>[];
  for (final v in values) {
    if (out.isEmpty || v - out.last > 1e-9) out.add(v);
  }
  return Float64List.fromList(out);
}

int _indexOf(Float64List lines, double v) {
  var lo = 0, hi = lines.length - 1;
  while (lo < hi) {
    final mid = (lo + hi) >> 1;
    if (lines[mid] < v - 1e-9) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  return lo;
}

const List<Vec2> _directions = [
  Vec2(1, 0),
  Vec2(0, 1),
  Vec2(-1, 0),
  Vec2(0, -1),
];

final class _Grid {
  _Grid(this.xs, this.ys)
    : _across = Float64List(xs.length * ys.length)
        ..fillRange(0, xs.length * ys.length, 1),
      _down = Float64List(xs.length * ys.length)
        ..fillRange(0, xs.length * ys.length, 1);

  final Float64List xs, ys;

  final Float64List _across, _down;

  int get _w => xs.length;

  void mark(Rect2 r, double cost) {
    const e = 1e-6;
    void set(Float64List at, int i) {
      if (cost == 0) {
        at[i] = 0;
      } else if (at[i] != 0 && at[i] < cost) {
        at[i] = cost;
      }
    }

    for (var y = 0; y < ys.length; y++) {
      if (ys[y] <= r.top + e || ys[y] >= r.bottom - e) continue;
      for (var x = 0; x + 1 < xs.length; x++) {
        if (xs[x] < r.right - e && xs[x + 1] > r.left + e) {
          set(_across, y * _w + x);
        }
      }
    }
    for (var x = 0; x < xs.length; x++) {
      if (xs[x] <= r.left + e || xs[x] >= r.right - e) continue;
      for (var y = 0; y + 1 < ys.length; y++) {
        if (ys[y] < r.bottom - e && ys[y + 1] > r.top + e) {
          set(_down, y * _w + x);
        }
      }
    }
  }

  List<Vec2>? walk(int x0, int y0, int x1, int y1, Vec2? leave, Vec2? arrive) {
    final states = xs.length * ys.length * 4;
    final cost = Float64List(states)..fillRange(0, states, double.infinity);
    final from = Int32List(states)..fillRange(0, states, -1);
    final queue = _Queue();
    final start = y0 * _w + x0, goal = y1 * _w + x1;
    final first = leave == null ? -1 : _directions.indexOf(leave);
    final last = arrive == null ? -1 : _directions.indexOf(arrive);
    for (var d = 0; d < 4; d++) {
      if (first >= 0 && d != first) continue;
      cost[start * 4 + d] = 0;
      queue.add(0, start * 4 + d);
    }
    var best = -1;
    var bestCost = double.infinity;
    while (true) {
      final s = queue.take();
      if (s == null) break;
      final (at, state) = s;
      if (at >= bestCost) break;
      if (at > cost[state]) continue;
      final cell = state >> 2, d = state & 3;
      if (cell == goal && (last < 0 || (d + 2) % 4 != last)) {
        final total = at + (last < 0 || d == last ? 0 : _bend);
        if (total < bestCost) {
          bestCost = total;
          best = state;
        }
      }
      void step(int to, double length, double unit, int dir) {
        if (unit == 0) return;
        final c = at + length * unit + (dir == d ? 0 : _bend);
        final next = to * 4 + dir;
        if (c < cost[next] - 1e-6) {
          cost[next] = c;
          from[next] = state;
          queue.add(c, next);
        }
      }

      final x = cell % _w, y = cell ~/ _w;
      for (var dir = 0; dir < 4; dir++) {
        if ((dir + 2) % 4 == d) continue;
        switch (dir) {
          case 0 when x + 1 < _w:
            step(cell + 1, xs[x + 1] - xs[x], _across[cell], 0);
          case 1 when y + 1 < ys.length:
            step(cell + _w, ys[y + 1] - ys[y], _down[cell], 1);
          case 2 when x > 0:
            step(cell - 1, xs[x] - xs[x - 1], _across[cell - 1], 2);
          case 3 when y > 0:
            step(cell - _w, ys[y] - ys[y - 1], _down[cell - _w], 3);
        }
      }
    }
    if (best < 0) return null;
    final out = <Vec2>[];
    for (var s = best; s >= 0; s = from[s]) {
      final cell = s >> 2;
      out.add(Vec2(xs[cell % _w], ys[cell ~/ _w]));
    }
    return out.reversed.toList();
  }
}

final class _Queue {
  final List<(double, int)> _heap = [];

  static bool _before((double, int) a, (double, int) b) =>
      a.$1 != b.$1 ? a.$1 < b.$1 : a.$2 < b.$2;

  void add(double cost, int state) {
    final item = (cost, state);
    _heap.add(item);
    var i = _heap.length - 1;
    while (i > 0) {
      final up = (i - 1) >> 1;
      if (!_before(item, _heap[up])) break;
      _heap[i] = _heap[up];
      i = up;
    }
    _heap[i] = item;
  }

  (double, int)? take() {
    if (_heap.isEmpty) return null;
    final top = _heap.first;
    final item = _heap.removeLast();
    if (_heap.isEmpty) return top;
    var i = 0;
    while (true) {
      var child = 2 * i + 1;
      if (child >= _heap.length) break;
      if (child + 1 < _heap.length && _before(_heap[child + 1], _heap[child])) {
        child++;
      }
      if (!_before(_heap[child], item)) break;
      _heap[i] = _heap[child];
      i = child;
    }
    _heap[i] = item;
    return top;
  }
}
