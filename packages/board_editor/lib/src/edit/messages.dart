library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

const double _levelSlack = 0.5;

const Set<String> _boxKeys = {
  K.x,
  K.y,
  K.w,
  K.h,
  K.rot,
  K.flipH,
  K.flipV,
  K.params,
  K.shape,
};

Rect2? timelineOf(SceneGeometry scene, Node? n) {
  if (n is! ShapeNode || n.rotation != 0 || n.flipV) return null;
  if (n.w <= 0 || n.h <= 0) return null;
  final line = scene.shapeGeometry(n).timeline;
  return line == null ? null : n.toPage.applyToRect(line);
}

FixedAnchor timelineAnchor(
  SceneGeometry scene,
  ShapeNode n,
  double y, {
  required bool right,
}) {
  final line = timelineOf(scene, n)!;
  var u = ((right ? line.right : line.left) - n.x) / n.w;
  if (line.width == 0) u += right ? timelineLean : -timelineLean;
  if (n.flipH) u = 1 - u;
  return FixedAnchor(u, (_clamp(y, line.top, line.bottom) - n.y) / n.h);
}

BoundEndpoint messageEnd(
  SceneGeometry scene,
  ShapeNode n,
  double y, {
  required double towards,
}) {
  final line = timelineOf(scene, n);
  if (line == null) return BoundEndpoint(n.id, fallback: n.box.center);
  final right = towards >= line.center.x;
  return _boundAt(n, timelineAnchor(scene, n, y, right: right));
}

final class TimelineEnd {
  const TimelineEnd(this.node, this.line, this.y);

  final ShapeNode node;

  final Rect2 line;

  final double y;

  Endpoint slid(Endpoint e, double by) {
    if (e is! BoundEndpoint) return e;
    final anchor = e.anchor;
    if (anchor is! FixedAnchor) return e;
    return _boundAt(node, FixedAnchor(anchor.u, (y + by - node.y) / node.h));
  }
}

TimelineEnd? timelineEnd(
  Document doc,
  SceneGeometry scene,
  Endpoint e, {
  Node? target,
}) {
  if (e is! BoundEndpoint) return null;
  final anchor = e.anchor;
  final n = target ?? doc.node(e.node);
  if (anchor is! FixedAnchor || n is! ShapeNode) return null;
  final line = timelineOf(scene, n);
  if (line == null) return null;
  final y = n.y + anchor.v * n.h;
  if (y < line.top - _levelSlack || y > line.bottom + _levelSlack) return null;
  return TimelineEnd(n, line, y);
}

bool isMessage(
  Document doc,
  SceneGeometry scene,
  Endpoint from,
  Endpoint to, {
  Node? target,
}) {
  final a = timelineEnd(doc, scene, from);
  final b = timelineEnd(doc, scene, to, target: target);
  return a != null && b != null && a.node.id != b.node.id;
}

Endpoint facing(Document doc, SceneGeometry scene, Endpoint e, double x) {
  final on = timelineEnd(doc, scene, e);
  if (on == null || (x - on.line.center.x).abs() < 1e-9) return e;
  final a = timelineAnchor(scene, on.node, on.y, right: x > on.line.center.x);
  return _boundAt(on.node, a);
}

BoundEndpoint _boundAt(ShapeNode n, FixedAnchor a) => BoundEndpoint(
  n.id,
  anchor: a,
  fallback: n.toPage.apply(Vec2(a.u * n.w, a.v * n.h)),
);

double _clamp(double v, double lo, double hi) =>
    math.max(lo, math.min(math.max(lo, hi), v));

final class MessageKeeper {
  final Map<NodeId, _Message> _messages = {};
  final Map<NodeId, ShapeNode> _before = {};
  final Map<NodeId, ShapeNode> _bars = {};

  List<Op> follow(Document doc, SceneGeometry scene, List<Op> ops) {
    final now = <NodeId, ShapeNode>{};
    final points = <NodeId>{};
    final ends = <(NodeId, String), Object?>{};
    for (final op in ops) {
      if (op is! UpdateOp) continue;
      if (op.patch.containsKey(K.points)) points.add(op.id);
      for (final key in const [K.from, K.to]) {
        if (op.patch.containsKey(key)) ends[(op.id, key)] = op.patch[key];
      }
      if (!op.patch.keys.any(_boxKeys.contains)) continue;
      final n = now[op.id] ?? doc.node(op.id);
      if (n is ShapeNode && scene.shapeGeometry(n).timeline != null) {
        now[op.id] = n.patched(op.patch) as ShapeNode;
      }
    }
    if (now.isEmpty) return const [];
    for (final id in now.keys) {
      if (!_before.containsKey(id)) _capture(doc, scene, id);
    }
    ShapeNode at(ShapeNode n) => now[n.id] ?? doc.node(n.id) as ShapeNode? ?? n;
    final out = <Op>[];
    for (final MapEntry(key: id, value: bar) in _bars.entries) {
      final line = now[bar.parent];
      final old = _before[bar.parent];
      if (line == null || old == null || now.containsKey(id)) continue;
      final a = timelineOf(scene, old), b = timelineOf(scene, line);
      if (a == null || b == null) continue;
      final same = line.w == old.w && line.h == old.h;
      final patch = {
        K.x: bar.x + b.center.x - a.center.x,
        K.y: bar.y + (same ? line.y - old.y : 0),
      };
      now[id] = bar.patched(patch) as ShapeNode;
      out.add(UpdateOp(id, patch));
    }

    final touched = [
      for (final m in _messages.values)
        if (now.containsKey(m.from?.node.id) || now.containsKey(m.to?.node.id))
          if (doc.node(m.id) is ConnectorNode) m,
    ];
    final level = [
      for (final m in touched)
        if (m.isLevel) m,
    ];
    final shift = level.every((m) => m.follows(now, at))
        ? null
        : _shift(scene, level, at);
    for (final m in touched) {
      if (points.contains(m.id) && !(m.isLevel && shift != null)) continue;
      if (m.isRewired(ends[(m.id, K.from)], ends[(m.id, K.to)])) continue;
      final patch = <String, Object?>{};
      void put(String key, _End? end, _End? other) {
        if (end == null) return;
        final n = at(end.node);
        final line = timelineOf(scene, n);
        if (line == null) return;
        double y;
        if (m.isLevel && shift != null) {
          final o = timelineOf(scene, at(other!.node));
          if (o == null) return;
          final lo = math.max(line.top, o.top);
          final hi = math.min(line.bottom, o.bottom);
          y = lo > hi ? end.y : _clamp(end.y + shift, lo, hi);
        } else if (n.h != end.node.h && !_alsoMoves(m, end, now)) {
          y = end.y;
        } else {
          y = n.y + end.anchor.v * n.h;
        }
        var right = end.right;
        if (other != null && other.node.id != end.node.id) {
          final was = other.x - end.x;
          final is_ = _middle(scene, at(other.node)) - line.center.x;
          if (was * is_ < 0) right = !right;
        }
        final anchor =
            right == end.right && (y - (n.y + end.anchor.v * n.h)).abs() < 1e-9
            ? end.anchor
            : timelineAnchor(scene, n, y, right: right);
        final current = doc.node(m.id)! as ConnectorNode;
        final e = key == K.from ? current.from : current.to;
        if (anchor == end.anchor && e is BoundEndpoint && e.anchor == anchor) {
          return;
        }
        final home =
            anchor == end.anchor && n.x == end.node.x && n.y == end.node.y;
        patch[key] = (home ? end.endpoint : _boundAt(n, anchor)).toJson();
      }

      put(K.from, m.from, m.to);
      put(K.to, m.to, m.from);
      if (patch.isNotEmpty) out.add(UpdateOp(m.id, patch));
    }
    return out;
  }

  static bool _alsoMoves(_Message m, _End end, Map<NodeId, ShapeNode> now) {
    final other = identical(end, m.from) ? m.to : m.from;
    return other != null &&
        other.node.id != end.node.id &&
        now.containsKey(other.node.id);
  }

  static double _shift(
    SceneGeometry scene,
    List<_Message> level,
    ShapeNode Function(ShapeNode n) at,
  ) {
    var lo = double.negativeInfinity, hi = double.infinity;
    for (final m in level) {
      final a = timelineOf(scene, at(m.from!.node));
      final b = timelineOf(scene, at(m.to!.node));
      if (a == null || b == null) continue;
      final top = math.max(a.top, b.top), end = math.min(a.bottom, b.bottom);
      if (top > end) continue;
      lo = math.max(lo, top - m.from!.y);
      hi = math.min(hi, end - m.from!.y);
    }
    return _clamp(0, lo, math.max(lo, hi));
  }

  static double _middle(SceneGeometry scene, ShapeNode n) =>
      timelineOf(scene, n)?.center.x ?? n.x + n.w / 2;

  void _capture(Document doc, SceneGeometry scene, NodeId id) {
    final n = doc.node(id)! as ShapeNode;
    _before[id] = n;
    final carries = scene.shapes.resolve(n.shape).carries;
    if (carries.isNotEmpty) {
      for (final c in doc.childrenOf(id)) {
        if (c is ShapeNode && carries.contains(c.shape)) {
          _bars[c.id] = c;
          _captureMessages(doc, scene, c.id);
        }
      }
    }
    _captureMessages(doc, scene, id);
  }

  void _captureMessages(Document doc, SceneGeometry scene, NodeId id) {
    for (final c in doc.connectorsAttachedTo(id)) {
      if (_messages.containsKey(c.id)) continue;
      _End? end(Endpoint e) {
        final on = timelineEnd(doc, scene, e);
        if (on == null) return null;
        final bound = e as BoundEndpoint;
        final anchor = bound.anchor as FixedAnchor;
        final u = on.node.flipH ? 1 - anchor.u : anchor.u;
        final x = on.line.center.x;
        return (
          node: on.node,
          endpoint: bound,
          anchor: anchor,
          y: on.y,
          x: x,
          right: on.node.x + u * on.node.w >= x,
        );
      }

      final from = end(c.from), to = end(c.to);
      if (from == null && to == null) continue;
      _messages[c.id] = _Message(c.id, from, to, bent: c.points.isNotEmpty);
    }
  }
}

typedef _End = ({
  ShapeNode node,
  BoundEndpoint endpoint,
  FixedAnchor anchor,
  double y,
  double x,
  bool right,
});

final class _Message {
  _Message(this.id, this.from, this.to, {required this.bent});

  final NodeId id;
  final _End? from;
  final _End? to;

  final bool bent;

  bool get isLevel {
    final a = from, b = to;
    return !bent &&
        a != null &&
        b != null &&
        a.node.id != b.node.id &&
        (a.y - b.y).abs() < _levelSlack;
  }

  bool isRewired(Object? newFrom, Object? newTo) {
    bool off(Object? json, _End? end) {
      if (json == null || end == null) return false;
      final e = Endpoint.fromJson(json);
      return e is! BoundEndpoint ||
          e.node != end.node.id ||
          e.anchor is! FixedAnchor;
    }

    return off(newFrom, from) || off(newTo, to);
  }

  bool follows(Map<NodeId, ShapeNode> now, ShapeNode Function(ShapeNode n) at) {
    final a = from!, b = to!;
    if (!now.containsKey(a.node.id) || !now.containsKey(b.node.id)) {
      return false;
    }
    final na = at(a.node), nb = at(b.node);
    final ya = na.y + a.anchor.v * na.h, yb = nb.y + b.anchor.v * nb.h;
    return (ya - yb).abs() < _levelSlack;
  }
}
