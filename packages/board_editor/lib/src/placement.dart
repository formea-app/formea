library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'controller.dart';

const double placementGap = 16;

const double besideGap = 40;

Vec2 insertionSpot(
  EditorController c,
  double w,
  double h, {
  bool viewFollows = false,
}) {
  final visible = placementRoom(c);
  var room = visible;
  if (viewFollows) {
    room = visible.inflate(besideGap + placementGap + w);
    if (c.paperRect case final paper?) {
      room = room.intersection(paper) ?? visible;
    }
  }
  Rect2? around;
  for (final id in c.selection.ids) {
    final b = c.scene.boundsOf(id);
    around = around == null ? b : around.union(b);
  }
  final anchor = around != null && around.overlaps(visible)
      ? Vec2(around.right + besideGap + w / 2, around.center.y)
      : visible.center;
  return intoSheet(c, freeSpotNear(c, anchor, w, h, room: room), w, h);
}

Rect2 placementRoom(EditorController c) {
  final visible = c.visibleRect;
  final paper = c.paperRect;
  if (paper == null) return visible;
  final both = visible.intersection(paper);
  return both == null || both.isEmpty ? paper : both;
}

Vec2 intoSheet(EditorController c, Vec2 center, double w, double h) {
  final paper = c.paperRect;
  if (paper == null) return center;
  double axis(double v, double size, double lo, double hi) => size >= hi - lo
      ? (lo + hi) / 2
      : v.clamp(lo + size / 2, hi - size / 2).toDouble();
  return Vec2(
    axis(center.x, w.abs(), paper.left, paper.right),
    axis(center.y, h.abs(), paper.top, paper.bottom),
  );
}

Vec2 freeSpotNear(
  EditorController c,
  Vec2 anchor,
  double w,
  double h, {
  Rect2? room,
}) {
  final visible = room ?? placementRoom(c);
  final obstacles = <Rect2>[
    for (final layer in c.document.childrenOf(c.pageId))
      for (final n in c.document.childrenOf(layer.id))
        if (c.scene.boundsOf(n.id) case final b when b.overlaps(visible))
          b.inflate(placementGap),
  ];
  bool free(Vec2 center) {
    final r = Rect2.fromCenter(center, w, h);
    if (!visible.containsRect(r)) return false;
    for (final o in obstacles) {
      if (o.overlaps(r)) return false;
    }
    return true;
  }

  final here = Rect2.fromCenter(anchor, w, h);
  if (visible.containsRect(here) && !obstacles.any(here.overlaps)) {
    return anchor;
  }
  final step = math.max(visible.width, visible.height) / 40;
  if (!(step > 0)) return anchor;
  for (var ring = 1; ring <= 40; ring++) {
    Vec2? best;
    var bestDistance = double.infinity;
    for (var i = -ring; i <= ring; i++) {
      for (final (dx, dy) in [
        (i, -ring),
        (i, ring),
        if (i != -ring && i != ring) ...[(-ring, i), (ring, i)],
      ]) {
        final p = Vec2(anchor.x + dx * step, anchor.y + dy * step);
        final d = (p - anchor).length;
        if (d < bestDistance && free(p)) {
          best = p;
          bestDistance = d;
        }
      }
    }
    if (best != null) return best;
  }
  return anchor;
}
