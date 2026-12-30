library;

import 'dart:math' as math;

import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import 'reveal_plan.dart';

final class VideoFrameSpec {
  const VideoFrameSpec({
    required this.width,
    required this.height,
    this.margin = 0.06,
    this.bottomExtra = 0,
  });

  final double width;

  final double height;

  final double margin;

  final double bottomExtra;

  double get aspect => width / height;

  Rect2 viewOf(Rect2 content) {
    final side = math.min(width, height);
    final m = margin * side;
    final bottom = m + bottomExtra * side;
    final cw = math.max(content.width, 1.0);
    final ch = math.max(content.height, 1.0);
    final scale = math.max(
      1e-6,
      math.min(
        math.max(1.0, width - 2 * m) / cw,
        math.max(1.0, height - m - bottom) / ch,
      ),
    );
    final c = content.center;
    final sx = width / 2, sy = (m + height - bottom) / 2;
    return Rect2.fromLTWH(
      c.x - sx / scale,
      c.y - sy / scale,
      width / scale,
      height / scale,
    );
  }
}

final class CameraOptions {
  const CameraOptions({
    this.minZoom = 2,
    this.maxZoom = 3,
    this.stillZoom = 1.8,
    this.minDwell = 1.6,
    this.moveSeconds = 0.9,
    this.pad = 0.05,
  });

  final double minZoom;

  final double maxZoom;

  final double stillZoom;

  final double minDwell;

  final double moveSeconds;

  final double pad;
}

final class CameraMove {
  const CameraMove(this.start, this.end, this.from, this.to);

  final double start;

  final double end;

  final Rect2 from;

  final Rect2 to;
}

final class RevealCamera {
  RevealCamera._(this.whole, this.first, List<CameraMove> moves)
    : moves = List.unmodifiable(moves);

  factory RevealCamera.still(Rect2 whole) => RevealCamera._(whole, whole, []);

  factory RevealCamera.follow({
    required RevealPlan plan,
    required List<Rect2?> bounds,
    required VideoFrameSpec frame,
    required Rect2 whole,
    CameraOptions options = const CameraOptions(),
  }) {
    assert(bounds.length == plan.steps.length, 'One bounds per step');
    final groups = _groups(plan, bounds, frame, whole, options);
    if (groups.every((g) => g.view == whole)) return RevealCamera.still(whole);
    final moves = <CameraMove>[];
    for (var i = 1; i < groups.length; i++) {
      final a = groups[i - 1], b = groups[i];
      if (a.view == b.view) continue;
      final d = math.min(
        options.moveSeconds,
        0.6 * math.min(a.end - a.start, b.end - b.start),
      );
      if (d <= 0) continue;
      final floor = moves.isEmpty ? 0.0 : moves.last.end;
      final start = math.max(floor, b.start - d / 2);
      moves.add(CameraMove(start, start + d, a.view, b.view));
    }
    final last = groups.last.view;
    if (last != whole && plan.hold > 0) {
      final start = plan.drawEnd + math.min(0.15, plan.hold * 0.1);
      final d = math.min(1.0, plan.hold * 0.6);
      moves.add(CameraMove(start, start + d, last, whole));
    }
    return RevealCamera._(whole, groups.first.view, moves);
  }

  final Rect2 whole;

  final Rect2 first;

  final List<CameraMove> moves;

  bool get isMoving => moves.isNotEmpty;

  Rect2 viewAt(double t) {
    var view = first;
    for (final m in moves) {
      if (t <= m.start) return view;
      if (t < m.end) {
        return _between(m.from, m.to, (t - m.start) / (m.end - m.start));
      }
      view = m.to;
    }
    return view;
  }

  double get settledAt => moves.isEmpty ? 0 : moves.last.end;
}

final class _Group {
  _Group(this.first, this.last, this.union);

  int first, last;
  Rect2? union;
  double start = 0, end = 0;
  Rect2 view = Rect2.zero;
}

List<_Group> _groups(
  RevealPlan plan,
  List<Rect2?> bounds,
  VideoFrameSpec frame,
  Rect2 whole,
  CameraOptions o,
) {
  final pad = o.pad * math.min(whole.width, whole.height);
  Rect2? join(Rect2? a, Rect2? b) =>
      a == null ? b : (b == null ? a : a.union(b));
  bool fits(Rect2? union) =>
      union == null ||
      frame.viewOf(union.inflate(pad)).width <= whole.width / o.minZoom;

  final groups = <_Group>[];
  for (var i = 0; i < plan.steps.length; i++) {
    final b = bounds[i];
    if (groups.isNotEmpty && fits(join(groups.last.union, b))) {
      groups.last
        ..last = i
        ..union = join(groups.last.union, b);
    } else {
      groups.add(_Group(i, i, b));
    }
  }
  if (groups.isEmpty) return [_Group(0, 0, null)..view = whole];

  void measure(_Group g) {
    g
      ..start = plan.steps[g.first].start
      ..end = plan.steps[g.last].end
      ..view = _viewOf(g.union, frame, whole, pad, o);
  }

  void merge(int i) {
    final a = groups[i], b = groups.removeAt(i + 1);
    a
      ..last = b.last
      ..union = join(a.union, b.union);
    measure(a);
  }

  groups.forEach(measure);
  while (groups.length > 1) {
    final i = groups.indexWhere((g) => g.end - g.start < o.minDwell);
    if (i < 0) break;
    double grown(int a) {
      final u = join(groups[a].union, groups[a + 1].union);
      return u == null ? 0 : u.width * u.height;
    }

    if (i == 0) {
      merge(0);
    } else if (i == groups.length - 1 || grown(i - 1) <= grown(i)) {
      merge(i - 1);
    } else {
      merge(i);
    }
  }
  var i = 0;
  while (i + 1 < groups.length) {
    if (_alike(groups[i].view, groups[i + 1].view)) {
      merge(i);
    } else {
      i++;
    }
  }
  return groups;
}

Rect2 _viewOf(
  Rect2? union,
  VideoFrameSpec frame,
  Rect2 whole,
  double pad,
  CameraOptions o,
) {
  if (union == null) return whole;
  var v = frame.viewOf(union.inflate(pad));
  final least = whole.width / o.maxZoom;
  if (v.width < least) {
    v = Rect2.fromCenter(v.center, least, least / frame.aspect);
  }
  if (v.width >= whole.width / o.stillZoom) return whole;
  return keepViewInside(v, whole);
}

Rect2 keepViewInside(Rect2 view, Rect2 bounds) {
  var dx = 0.0, dy = 0.0;
  if (view.width <= bounds.width) {
    if (view.left < bounds.left) dx = bounds.left - view.left;
    if (view.right > bounds.right) dx = bounds.right - view.right;
  }
  if (view.height <= bounds.height) {
    if (view.top < bounds.top) dy = bounds.top - view.top;
    if (view.bottom > bounds.bottom) dy = bounds.bottom - view.bottom;
  }
  return dx == 0 && dy == 0 ? view : view.translate(Vec2(dx, dy));
}

bool _alike(Rect2 a, Rect2 b) {
  if (a == b) return true;
  final ratio = a.width / b.width;
  if (ratio < 0.88 || ratio > 1.14) return false;
  final reach = 0.1 * math.min(a.width, b.width);
  final ca = a.center, cb = b.center;
  return (ca.x - cb.x).abs() <= reach && (ca.y - cb.y).abs() <= reach;
}

Rect2 _between(Rect2 a, Rect2 b, double u) {
  final x = u.clamp(0.0, 1.0);
  final e = x * x * x * (x * (6 * x - 15) + 10);
  final w = a.width * math.pow(b.width / a.width, e);
  final h = a.height * math.pow(b.height / a.height, e);
  final ca = a.center, cb = b.center;
  return Rect2.fromCenter(
    Vec2(ca.x + (cb.x - ca.x) * e, ca.y + (cb.y - ca.y) * e),
    w,
    h,
  );
}
