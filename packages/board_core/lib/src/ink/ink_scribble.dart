part of 'ink_figure.dart';

const int _minPasses = 6;

const double _maxSpacing = 0.24;

const double _minStraight = 0.85;

final class InkScribble {
  const InkScribble._(this._path, this._hull, this.spacing, this.across);

  final List<Vec2> _path;

  final List<Vec2> _hull;

  final double spacing;

  final double across;

  List<int> takes(List<List<Vec2>> strokes) {
    final area = _area(_hull).abs();
    final out = <int>[];
    var whole = false;
    final under = <Vec2>[];
    final lines = <Vec2>[];
    for (final (i, stroke) in strokes.indexed) {
      final p = _clean(stroke);
      final covered = p.isEmpty ? 0.0 : _covered(p);
      if (covered < 0.5) continue;
      whole = whole || covered >= 0.8;
      if (p.length > 2) {
        if (readInkScribble(p) != null) return const [];
        final ring = _closed(_resample(p, 72));
        if (ring != null && _area(_hullOf(ring)).abs() > 0.5 * area) {
          return const [];
        }
      }
      if (p.length > 1) {
        final chord = p.last - p.first;
        if (chord.length > 0.6 * across && chord.length > 0.95 * _length(p)) {
          lines.add(chord / chord.length);
        }
      }
      out.add(i);
      under.addAll(p);
    }
    if (!whole) return const [];
    for (final a in lines) {
      if (lines.where((b) => a.cross(b).abs() < 0.2).length > 4) {
        return const [];
      }
    }
    final box = Rect2.fromPoints(under).inflate(spacing);
    return box.width * box.height < 0.2 * area ? const [] : out;
  }

  double _covered(List<Vec2> p) {
    final even = p.length == 1 ? p : _resample(p, 40);
    final margin = 0.08 * math.sqrt(_area(_hull).abs());
    var inside = 0;
    for (final q in even) {
      if (_depth(q) >= margin && _distance(q, _path) <= 1.5 * spacing + 1) {
        inside++;
      }
    }
    return inside / even.length;
  }

  double _depth(Vec2 q) {
    var least = double.infinity;
    for (var i = 0; i < _hull.length; i++) {
      final a = _hull[i], d = _hull[(i + 1) % _hull.length] - a;
      if (d.length == 0) continue;
      least = math.min(least, d.cross(q - a) / d.length);
    }
    return least;
  }
}

InkScribble? readInkScribble(List<Vec2> points) {
  final path = _clean(points);
  if (path.length < _minPasses) return null;
  final length = _length(path);
  var c = 0.0, s = 0.0;
  for (var i = 1; i < path.length; i++) {
    final d = path[i] - path[i - 1];
    final l = d.length;
    c += (d.x * d.x - d.y * d.y) / l;
    s += 2 * d.x * d.y / l;
  }
  final turn = math.atan2(s, c) / 2;
  final along = [
    for (final p in path) p.x * math.cos(turn) + p.y * math.sin(turn),
  ];
  var turns = _turnsOf(along, length / 60);
  if (turns.length <= _minPasses) return null;
  turns = _turnsOf(along, 0.4 * _middlePass(along, turns));
  final passes = turns.length - 1;
  if (passes < _minPasses) return null;
  final pass = _middlePass(along, turns);
  var straight = 0.0;
  for (var i = 1; i < turns.length; i++) {
    final part = path.sublist(turns[i - 1], turns[i] + 1);
    straight += part.first.distanceTo(part.last) / _length(part);
  }
  if (straight < _minStraight * passes) return null;
  final hull = _hullOf(path);
  if (hull.length < 3) return null;
  final spacing = _area(hull).abs() / length;
  if (spacing > _maxSpacing * pass) return null;
  final box = _smallestBox(hull);
  return InkScribble._(
    _resample(path, 256),
    hull,
    spacing,
    math.min(box.w, box.h),
  );
}

List<Vec2> _clean(List<Vec2> points) {
  final out = <Vec2>[];
  for (final p in points) {
    if (!p.x.isFinite || !p.y.isFinite) continue;
    if (out.isEmpty || p.distanceTo(out.last) > 1e-9) out.add(p);
  }
  return out;
}

List<int> _turnsOf(List<double> at, double slack) {
  final out = [0];
  var far = 0, way = 0;
  for (var i = 1; i < at.length; i++) {
    if (way == 0) {
      if ((at[i] - at[0]).abs() <= slack) continue;
      way = at[i] > at[0] ? 1 : -1;
      far = i;
    } else if ((at[i] - at[far]) * way >= 0) {
      far = i;
    } else if ((at[far] - at[i]) * way > slack) {
      out.add(far);
      way = -way;
      far = i;
    }
  }
  if (far != out.last) out.add(far);
  return out;
}

double _middlePass(List<double> at, List<int> turns) {
  final all = [
    for (var i = 1; i < turns.length; i++)
      (at[turns[i]] - at[turns[i - 1]]).abs(),
  ]..sort();
  return all[all.length ~/ 2];
}
