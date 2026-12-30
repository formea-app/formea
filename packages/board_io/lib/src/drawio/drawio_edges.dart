library;

import 'package:board_core/board_core.dart';

import 'drawio_context.dart';
import 'drawio_model.dart';
import 'drawio_shapes.dart';
import 'drawio_style.dart';
import 'drawio_vertices.dart';
import 'drawio_visual.dart';
import 'drawio_way.dart';
import 'export/drawio_looks.dart' show formeaLabelKey;
import 'import_warning.dart';

const double _endLabelThreshold = 1 / 3;

const double _straight = 1;

const double _nearlyLevel = 0.15;

Map<String, Object?> edgeProps(
  PageContext ctx,
  RawCell c,
  Vec2 origin,
  List<RawCell> labels, {
  required bool hidden,
  required bool Function(String id) isEdge,
}) {
  final s = ctx.styleOf(c);
  final g = c.geometry ?? RawGeometry();
  Vec2 abs(Vec2 p) =>
      Vec2(roundCoord(origin.x + p.x), roundCoord(origin.y + p.y));
  Vec2? port(String name) =>
      switch ((s.number('${name}X'), s.number('${name}Y'))) {
        (final double u, final double v) => Vec2(u, v),
        _ => null,
      };
  final was = readWay(
    s[formeaWayKey],
    exit: port('exit'),
    entry: port('entry'),
    points: g.points,
  );
  final points = [for (final p in was.points ?? g.points) abs(p)];
  final moved = <String, ({Vec2 was, Vec2 now})>{};

  Endpoint end(
    String? cellId,
    Vec2? free,
    String prefix,
    Vec2? near, {
    Vec2? other,
    required bool auto,
  }) {
    final freePoint = free == null ? null : abs(free);
    if (cellId != null && cellId.isNotEmpty) {
      final placed = ctx.placed[cellId];
      if (placed != null && placed.bindable) {
        if (auto) {
          return BoundEndpoint(placed.node, fallback: _round(placed.center));
        }
        final u = s.number('${prefix}X'), v = s.number('${prefix}Y');
        if (u != null && v != null) {
          final f = placed.fixed(
            u,
            v,
            s.number('${prefix}Dx') ?? 0,
            s.number('${prefix}Dy') ?? 0,
            perimeter: s.flag('${prefix}Perimeter', fallback: true),
          );
          if (placed.terminals.isNotEmpty) {
            moved[prefix] = (
              was: placed.pointAt(
                u,
                v,
                s.number('${prefix}Dx') ?? 0,
                s.number('${prefix}Dy') ?? 0,
                perimeter: s.flag('${prefix}Perimeter', fallback: true),
              ),
              now: f.point,
            );
          }
          return BoundEndpoint(
            placed.node,
            anchor: f.anchor,
            fallback: _round(f.point),
          );
        }
        final side = _sideOf(ctx, s, c, prefix, other, bends: points);
        if (side != null) {
          final f = placed.anchorAt(side);
          return BoundEndpoint(
            placed.node,
            anchor: f.anchor,
            fallback: _round(f.point),
          );
        }
        if (placed.sideways) {
          final right = other != null && other.x >= placed.center.x;
          final f = placed.fixed(right ? 1 : 0, 0.5, 0, 0);
          return BoundEndpoint(
            placed.node,
            anchor: f.anchor,
            fallback: _round(f.point),
          );
        }
        return BoundEndpoint(placed.node, fallback: _round(placed.center));
      }
      ctx.warn(
        ImportWarningKind.unresolvedEndpoint,
        detail: placed != null
            ? 'group'
            : isEdge(cellId)
            ? 'edge'
            : 'missing',
        cellId: c.id,
      );
      return FreeEndpoint(
        freePoint ??
            (placed == null ? null : _round(placed.center)) ??
            near ??
            origin,
      );
    }
    if (freePoint != null) return FreeEndpoint(freePoint);
    ctx.warn(
      ImportWarningKind.unresolvedEndpoint,
      detail: 'missing',
      cellId: c.id,
    );
    return FreeEndpoint(near ?? origin);
  }

  Vec2? centre(String? cellId, Vec2? free) =>
      ctx.placed[cellId]?.center ?? (free == null ? null : abs(free));
  Vec2? fixedAt(String? cellId, String prefix) {
    final placed = ctx.placed[cellId];
    final at = port(prefix);
    if (placed == null || at == null) return null;
    return placed
        .fixed(
          at.x,
          at.y,
          s.number('${prefix}Dx') ?? 0,
          s.number('${prefix}Dy') ?? 0,
          perimeter: s.flag('${prefix}Perimeter', fallback: true),
        )
        .point;
  }

  var from = end(
    c.source,
    g.sourcePoint,
    'exit',
    points.isEmpty ? null : points.first,
    other: points.isEmpty
        ? fixedAt(c.target, 'entry') ?? centre(c.target, g.targetPoint)
        : points.first,
    auto: was.exit,
  );
  var to = end(
    c.target,
    g.targetPoint,
    'entry',
    points.isEmpty ? null : points.last,
    other: points.isEmpty
        ? fixedAt(c.source, 'exit') ?? centre(c.source, g.sourcePoint)
        : points.last,
    auto: was.entry,
  );
  Vec2 straight(Vec2 p, ({Vec2 was, Vec2 now}) end) => Vec2(
    (p.x - end.was.x).abs() <= _straight ? roundCoord(end.now.x) : p.x,
    (p.y - end.was.y).abs() <= _straight ? roundCoord(end.now.y) : p.y,
  );
  if (moved['exit'] case final end?) {
    if (points.isNotEmpty) {
      points.first = straight(points.first, end);
    } else if (to case FreeEndpoint(:final point)) {
      to = FreeEndpoint(straight(point, end));
    }
  }
  if (moved['entry'] case final end?) {
    if (points.isNotEmpty) {
      points.last = straight(points.last, end);
    } else if (from case FreeEndpoint(:final point)) {
      from = FreeEndpoint(straight(point, end));
    }
  }

  MarkerMapping arrow(String key, String fallback, String fillKey) {
    final name = s[key] ?? fallback;
    final m = mapDrawioArrow(name, filled: s.flag(fillKey, fallback: true));
    if (!m.exact) {
      ctx.warn(ImportWarningKind.unsupportedArrow, detail: name, cellId: c.id);
    }
    return m;
  }

  final start = arrow('startArrow', 'none', 'startFill');
  final endArrow = arrow('endArrow', 'classic', 'endFill');

  final vis = readVisualStyle(
    s,
    filled: false,
    stroked: true,
    unsupported: (key) =>
        ctx.warn(ImportWarningKind.unsupportedStyle, detail: key, cellId: c.id),
  );

  final middle = <RichText>[cellText(ctx, c, s)];
  final startTexts = <RichText>[], endTexts = <RichText>[];
  for (final label in labels) {
    final style = ctx.styleOf(label);
    final text = cellText(ctx, label, style);
    if (text.isEmpty) continue;
    final t = switch (style[formeaLabelKey]) {
      'start' => -1.0,
      'end' => 1.0,
      _ => _along(label.geometry, from, to),
    };
    (t < -_endLabelThreshold
            ? startTexts
            : t > _endLabelThreshold
            ? endTexts
            : middle)
        .add(text);
  }

  final route = mapDrawioRoute(s);
  final corner = s.flag('rounded', fallback: route != RouteKind.curve)
      ? (s.number('arcSize') ?? drawioEdgeArcSize) / 2
      : 0.0;

  return ConnectorNode.createProps(
    hidden: hidden,
    locked: s.flag('locked'),
    link: ctx.linkOf(c),
    data: ctx.dataOf(c),
    from: from,
    to: to,
    route: route,
    points: points,
    startMarker: start.marker,
    endMarker: endArrow.marker,
    stroke: vis.stroke,
    text: _joinLines(middle),
    textStart: _joinLines(startTexts),
    textEnd: _joinLines(endTexts),
    textStyle: vis.textStyle,
    opacity: vis.opacity,
    corner: corner,
  );
}

Vec2? _sideOf(
  PageContext ctx,
  DrawioStyle s,
  RawCell c,
  String prefix,
  Vec2? other, {
  required List<Vec2> bends,
}) {
  final here = ctx.placed[prefix == 'exit' ? c.source : c.target]!;
  final b = here.box;
  if (other == null) return null;
  if (here.aside) {
    final d = other - here.center;
    final sideX = d.x < 0 ? b.x : b.x + b.w;
    final sideY = d.y < 0 ? b.y : b.y + b.h;
    if (d.y.abs() <= _straight) return Vec2(sideX, other.y);
    if (d.x.abs() <= _straight) return Vec2(other.x, sideY);
    if (here.terminals.isNotEmpty) return null;
    if (mapDrawioRoute(s) == RouteKind.straight && bends.isEmpty) {
      if (d.y.abs() <= d.x.abs() * _nearlyLevel) {
        return Vec2(sideX, here.center.y);
      }
      if (d.x.abs() <= d.y.abs() * _nearlyLevel) {
        return Vec2(here.center.x, sideY);
      }
    }
  }
  if (here.follows) {
    final inHeight = other.y >= b.y && other.y <= b.y + b.h;
    if (!inHeight) return null;
    final right = other.x >= here.center.x;
    return Vec2(right ? b.x + b.w : b.x, other.y);
  }
  if (bends.isNotEmpty) return null;
  final there = ctx.placed[prefix == 'exit' ? c.target : c.source];
  if (there == null) return null;
  final o = there.box;
  final apartX = o.x >= b.x + b.w || o.x + o.w <= b.x;
  final apartY = o.y >= b.y + b.h || o.y + o.h <= b.y;
  final beside = Vec2(
    o.x + o.w / 2 >= b.x + b.w / 2 ? b.x + b.w : b.x,
    b.y + b.h / 2,
  );
  final over = Vec2(
    b.x + b.w / 2,
    o.y + o.h / 2 >= b.y + b.h / 2 ? b.y + b.h : b.y,
  );
  return switch (s['edgeStyle']) {
    'entityRelationEdgeStyle' => beside,
    'elbowEdgeStyle' when s['elbow'] == 'vertical' => apartY ? over : null,
    'elbowEdgeStyle' => apartX ? beside : (apartY ? over : null),
    'topToBottomEdgeStyle' => apartY ? over : null,
    'sideToSideEdgeStyle' => apartX ? beside : null,
    _ => null,
  };
}

double _along(RawGeometry? g, Endpoint from, Endpoint to) {
  final at = g?.x ?? 0;
  final offset = g?.offset;
  final a = _pointOf(from), b = _pointOf(to);
  if (offset == null || a == null || b == null) return at;
  final way = b - a;
  final long = way.length;
  if (long < 1) return at;
  return at + 2 * (offset.x * way.x + offset.y * way.y) / (long * long);
}

Vec2? _pointOf(Endpoint e) => switch (e) {
  FreeEndpoint(:final point) => point,
  BoundEndpoint(:final fallback) => fallback,
};

RichText _joinLines(List<RichText> texts) {
  final runs = <TextRun>[];
  for (final t in texts) {
    if (t.isEmpty) continue;
    if (runs.isNotEmpty) runs.add(const TextRun('\n'));
    runs.addAll(t.runs);
  }
  return RichText(runs);
}

Vec2 _round(Vec2 p) => Vec2(roundCoord(p.x), roundCoord(p.y));
