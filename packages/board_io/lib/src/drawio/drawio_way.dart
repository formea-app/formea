library;

import 'package:board_core/board_core.dart';

const String formeaWayKey = 'formeaWay';

String drawioNumber(double v) {
  if (!v.isFinite) return '0';
  final r = (v * 10000).roundToDouble() / 10000;
  return r == r.truncateToDouble() ? '${r.truncate()}' : '$r';
}

String _pair(Vec2 p) => '${drawioNumber(p.x)},${drawioNumber(p.y)}';

final class LineWay {
  LineWay._(this.exit, this.entry, this.bends, this._line, this.record);

  factory LineWay.of(
    SceneGeometry scene,
    ConnectorNode n, {
    required NodeBox? source,
    required NodeBox? target,
    required Vec2 origin,
  }) {
    final route = scene.routeOf(n.id);
    final bends = n.route == RouteKind.curve
        ? _controls(route.path)
        : [for (var i = 1; i < route.points.length - 1; i++) route.points[i]];
    final exit = _within(source, route.start);
    final entry = _within(target, route.end);
    bool found(Endpoint e) => e is BoundEndpoint && e.anchor is AutoAnchor;
    final autoExit = exit != null && found(n.from);
    final autoEntry = entry != null && found(n.to);
    String list(List<Vec2> points) =>
        [for (final p in points) _pair(p - origin)].join(' ');
    final written = list(bends), own = list(n.points);
    return LineWay._(
      exit,
      entry,
      bends,
      [route.start, ...bends, route.end],
      autoExit || autoEntry || written != own
          ? '${autoExit ? _pair(exit) : ''}|${autoEntry ? _pair(entry) : ''}'
                '|$written|$own'
          : null,
    );
  }

  final Vec2? exit, entry;

  final List<Vec2> bends;

  final String? record;

  final List<Vec2> _line;

  ({double along, Vec2 off}) placeOf(Vec2 p) {
    var total = 0.0, best = double.infinity, at = 0.0;
    var near = _line.first;
    for (var i = 1; i < _line.length; i++) {
      final a = _line[i - 1], b = _line[i];
      final length = a.distanceTo(b);
      if (length == 0) continue;
      final t = ((p - a).dot(b - a) / (length * length)).clamp(0.0, 1.0);
      final q = a.lerp(b, t);
      final d = q.distanceTo(p);
      if (d < best) {
        best = d;
        at = total + t * length;
        near = q;
      }
      total += length;
    }
    return (along: total == 0 ? 0 : 2 * at / total - 1, off: p - near);
  }

  static Vec2? _within(NodeBox? box, Vec2 p) {
    if (box == null || box.w == 0 || box.h == 0) return null;
    final local = box.toPage.inverted()?.apply(p);
    return local == null ? null : Vec2(local.x / box.w, local.y / box.h);
  }

  static List<Vec2> _controls(PathData path) {
    final out = <Vec2>[];
    var at = Vec2.zero;
    for (final c in path.commands) {
      if (c is CubicTo) {
        out
          ..add(at.lerp(c.c1, 0.75))
          ..add(c.p.lerp(c.c2, 0.75));
      }
      at = c.end ?? at;
    }
    return out;
  }
}

({bool exit, bool entry, List<Vec2>? points}) readWay(
  String? record, {
  required Vec2? exit,
  required Vec2? entry,
  required List<Vec2> points,
}) {
  final parts = record?.split('|');
  if (parts == null || parts.length != 4) {
    return (exit: false, entry: false, points: null);
  }
  bool same(Vec2? now, String then) =>
      now != null && then.isNotEmpty && _pair(now) == then;
  List<Vec2>? own() {
    if (points.map(_pair).join(' ') != parts[2]) return null;
    final out = <Vec2>[];
    for (final p in parts[3].split(' ')) {
      if (p.isEmpty) continue;
      final xy = [for (final v in p.split(',')) double.tryParse(v)];
      if (xy case [
        final double x,
        final double y,
      ] when x.isFinite && y.isFinite) {
        out.add(Vec2(x, y));
      } else {
        return null;
      }
    }
    return out;
  }

  return (
    exit: same(exit, parts[0]),
    entry: same(entry, parts[1]),
    points: own(),
  );
}
