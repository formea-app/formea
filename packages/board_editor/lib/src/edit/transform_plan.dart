library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'contents.dart';
import 'messages.dart';
import 'tree.dart';

double normalizeDegrees(double degrees) {
  var r = degrees % 360;
  if (r < 0) r += 360;
  if ((360 - r).abs() < 1e-9 || r.abs() < 1e-9) r = 0;
  return r;
}

typedef MinSizeOf = ({double w, double h}) Function(BoxedNode node);

typedef GrowHeightOf = double? Function(ShapeNode node, double w);

final class TransformPlan {
  TransformPlan._({
    required this.roots,
    required this.moving,
    required this.boxed,
    required this.connectors,
    required this.riders,
    required this.endPositions,
    required this.slides,
    required this.frame,
  });

  factory TransformPlan.capture(
    Document doc,
    SceneGeometry scene,
    Iterable<NodeId> ids, {
    Set<NodeId> except = const {},
  }) {
    final asked = topLevelOf(doc, ids);
    final roots = [
      ...asked,
      for (final id in looseContents(doc, scene, asked))
        if (!except.contains(id)) id,
    ];
    final moving = <NodeId>{};
    final boxed = <NodeId, BoxedNode>{};
    final connectors = <NodeId, ConnectorNode>{};
    for (final r in roots) {
      for (final n in doc.descendantsOf(r, includeSelf: true)) {
        moving.add(n.id);
        if (n is ConnectorNode) {
          connectors[n.id] = n;
        } else if (n is BoxedNode && n is! SceneNode) {
          boxed[n.id] = n;
        }
      }
    }
    final riders = <NodeId, ConnectorNode>{};
    for (final id in boxed.keys) {
      for (final c in doc.connectorsAttachedTo(id)) {
        if (connectors.containsKey(c.id) || riders.containsKey(c.id)) continue;
        final ends = [c.from, c.to];
        if (ends.every(
          (e) => e is BoundEndpoint && boxed.containsKey(e.node),
        )) {
          riders[c.id] = c;
        }
      }
    }
    final endPositions = <(NodeId, bool), Vec2>{};
    final slides = <(NodeId, bool), TimelineEnd>{};
    for (final r in roots) {
      final c = connectors[r];
      if (c == null) continue;
      for (final (e, start) in [(c.from, true), (c.to, false)]) {
        endPositions[(r, start)] = scene.endpointPosition(r, start: start);
        final on = timelineEnd(doc, scene, e);
        if (on != null && !moving.contains(on.node.id)) {
          slides[(r, start)] = on;
        }
      }
    }
    Rect2? frame;
    for (final r in roots) {
      final f = scene.frameOf(r);
      frame = frame == null ? f : frame.union(f);
    }
    return TransformPlan._(
      roots: roots,
      moving: moving,
      boxed: boxed,
      connectors: connectors,
      riders: riders,
      endPositions: endPositions,
      slides: slides,
      frame: frame,
    );
  }

  final List<NodeId> roots;

  final Set<NodeId> moving;

  final Map<NodeId, BoxedNode> boxed;

  final Map<NodeId, ConnectorNode> connectors;

  final Map<NodeId, ConnectorNode> riders;

  final Map<(NodeId, bool), Vec2> endPositions;

  final Map<(NodeId, bool), TimelineEnd> slides;

  final Rect2? frame;

  bool get isEmpty => boxed.isEmpty && connectors.isEmpty;

  List<Op> translate(Vec2 d) =>
      _build((p) => p + d, (n) => {K.x: n.x + d.x, K.y: n.y + d.y}, down: d.y);

  List<Op> rotate(Vec2 center, double degrees) {
    final (cs, sn) = cosSinDegrees(degrees);
    Vec2 map(Vec2 p) {
      final d = p - center;
      return center + Vec2(d.x * cs - d.y * sn, d.x * sn + d.y * cs);
    }

    return _build(map, (n) {
      final c = map(_centerOf(n));
      return {
        K.x: c.x - n.w / 2,
        K.y: c.y - n.h / 2,
        K.rot: normalizeDegrees(n.rotation + degrees),
      };
    });
  }

  List<Op> scale(
    Vec2 origin,
    double sx,
    double sy, {
    required MinSizeOf minSize,
    GrowHeightOf? growHeight,
  }) {
    Vec2 map(Vec2 p) => Vec2(
      origin.x + (p.x - origin.x) * sx,
      origin.y + (p.y - origin.y) * sy,
    );
    return _build(map, (n) {
      final c = map(_centerOf(n));
      final (cs, sn) = cosSinDegrees(n.rotation);
      final kx = Vec2(sx * cs, sy * sn).length;
      final ky = Vec2(-sx * sn, sy * cs).length;
      final min = minSize(n);
      final w = math.max(n.w * kx, min.w);
      var h = math.max(n.h * ky, min.h);
      if (n is ShapeNode && growHeight != null) {
        h = growHeight(n, w) ?? h;
      }
      return {K.x: c.x - w / 2, K.y: c.y - h / 2, K.w: w, K.h: h};
    });
  }

  List<Op> mirror(Vec2 center, {required bool horizontal}) {
    Vec2 map(Vec2 p) => horizontal
        ? Vec2(2 * center.x - p.x, p.y)
        : Vec2(p.x, 2 * center.y - p.y);
    return _build(map, (n) {
      final c = map(_centerOf(n));
      return {
        K.x: c.x - n.w / 2,
        K.y: c.y - n.h / 2,
        K.rot: normalizeDegrees(-n.rotation),
        if (horizontal) K.flipH: n.flipH ? null : true,
        if (!horizontal) K.flipV: n.flipV ? null : true,
      };
    });
  }

  static Vec2 _centerOf(BoxedNode n) => n.toPage.apply(Vec2(n.w / 2, n.h / 2));

  List<Op> _build(
    Vec2 Function(Vec2 p) map,
    Map<String, Object?> Function(BoxedNode n) boxPatch, {
    double? down,
  }) {
    final ops = <Op>[];
    for (final n in boxed.values) {
      ops.add(UpdateOp(n.id, boxPatch(n)));
    }
    for (final c in connectors.values) {
      var pointsMove = true;
      final a = slides[(c.id, true)], b = slides[(c.id, false)];
      final slide = down == null ? null : _slide([?a, ?b], down);
      Endpoint end(Endpoint e, bool start) {
        final on = start ? a : b;
        if (on != null && slide != null) return on.slid(e, slide);
        switch (e) {
          case FreeEndpoint(:final point):
            return FreeEndpoint(map(point));
          case BoundEndpoint(:final node, :final fallback):
            if (boxed.containsKey(node) || moving.contains(node)) {
              return e.withFallback(map(fallback));
            }
            final detached = endPositions[(c.id, start)];
            if (detached != null) return FreeEndpoint(map(detached));
            pointsMove = false;
            return e;
        }
      }

      final from = end(c.from, true);
      final to = end(c.to, false);
      ops.add(
        UpdateOp(c.id, {
          K.from: from.toJson(),
          K.to: to.toJson(),
          if (pointsMove && c.points.isNotEmpty)
            K.points: _points(
              c,
              a != null && b != null && slide != null
                  ? (p) => Vec2(p.x, p.y + slide)
                  : map,
            ),
        }),
      );
    }
    for (final c in riders.values) {
      ops.add(
        UpdateOp(c.id, {
          K.from: _withMappedFallback(c.from, map).toJson(),
          K.to: _withMappedFallback(c.to, map).toJson(),
          if (c.points.isNotEmpty) K.points: _points(c, map),
        }),
      );
    }
    return ops;
  }

  static double? _slide(List<TimelineEnd> ends, double down) {
    if (ends.isEmpty) return null;
    var lo = double.negativeInfinity, hi = double.infinity;
    for (final e in ends) {
      lo = math.max(lo, e.line.top - e.y);
      hi = math.min(hi, e.line.bottom - e.y);
    }
    return lo > hi ? 0 : math.max(lo, math.min(hi, down));
  }

  static Endpoint _withMappedFallback(Endpoint e, Vec2 Function(Vec2) map) =>
      switch (e) {
        BoundEndpoint(:final fallback) => e.withFallback(map(fallback)),
        FreeEndpoint(:final point) => FreeEndpoint(map(point)),
      };

  static List<List<double>> _points(ConnectorNode c, Vec2 Function(Vec2) map) =>
      [
        for (final q in c.points.map(map)) [q.x, q.y],
      ];
}
