library;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../edit/messages.dart';
import '../edit/tree.dart';
import '../overlay.dart';
import '../touch.dart';
import 'wire.dart';

const double portSnapPx = 12;

final class AttachTarget {
  const AttachTarget(this.endpoint, {this.node, this.ports = const []});

  final Endpoint endpoint;

  final NodeId? node;

  final List<PortHint> ports;
}

AttachTarget attachAt(
  EditorController c,
  Vec2 page, {
  Set<NodeId> exclude = const {},
  bool invertPorts = false,
  bool wire = false,
  double reachPx = 4,
  Endpoint? other,
  bool level = true,
}) {
  final scene = c.scene;
  final doc = c.document;
  final px = 1 / c.camera.zoom;
  bool ok(Node n) => isBindable(n) && !exclude.contains(n.id);
  bool wired(NodeId id) => wire && isWiredNode(c, id);
  List<ShapePort> offered(Node n) =>
      wired(n.id) ? terminalsOf(c, n) : portsOf(c, n);

  final radius = (c.touchDensity ? touchPortSnapPx : portSnapPx) * px;
  ({NodeId node, ShapePort? port, Vec2 at})? bestPort;
  var bestDist = radius;
  for (final id in scene.nodesInRect(
    c.pageId,
    Rect2.fromCenter(page, 2 * radius, 2 * radius),
  )) {
    final n = doc.node(id);
    if (n == null || !ok(n)) continue;
    for (final p in offered(n)) {
      final at = scene.anchorPosition(id, p.u, p.v);
      final d = at.distanceTo(page);
      if (d <= bestDist) {
        bestDist = d;
        bestPort = (node: id, port: p, at: at);
      }
    }
    if (timelineOf(scene, n) case final line?) {
      final at = Vec2(
        page.x.clamp(line.left, line.right),
        page.y.clamp(line.top, line.bottom),
      );
      final d = at.distanceTo(page);
      if (d <= bestDist) {
        bestDist = d;
        bestPort = (node: id, port: null, at: at);
      }
    }
  }

  NodeId? nodeId = bestPort?.node;
  if (nodeId == null) {
    final hit = scene.hitTest(
      c.pageId,
      page,
      tolerance: reachPx * px,
      where: ok,
    );
    nodeId = hit?.id;
  }
  if (nodeId == null) return AttachTarget(FreeEndpoint(page));
  final node = doc.node(nodeId)!;
  final ports = offered(node);
  if (bestPort?.port == null && node is ShapeNode) {
    if (timelineOf(scene, node) case final line?) {
      final e = _onTimeline(c, node, line, page, other, level ? radius : 0);
      return AttachTarget(
        e,
        node: nodeId,
        ports: [
          for (final p in ports) _hint(c, node, p),
          PortHint(
            node: nodeId,
            portId: 'line',
            position: e.fallback,
            direction: _anchorOut(c, e),
            active: true,
          ),
        ],
      );
    }
  }

  ShapePort? chosen = bestPort?.port;
  Vec2? chosenAt = bestPort?.at;
  final preferPorts = wired(nodeId) || c.profile.preferPorts != invertPorts;
  if (chosen == null && preferPorts && ports.isNotEmpty) {
    var d = double.infinity;
    for (final p in ports) {
      final at = scene.anchorPosition(nodeId, p.u, p.v);
      final dd = at.distanceTo(page);
      if (dd < d) {
        d = dd;
        chosen = p;
        chosenAt = at;
      }
    }
  }
  final hints = [
    for (final p in ports) _hint(c, node, p, active: identical(p, chosen)),
  ];
  final endpoint = chosen == null
      ? BoundEndpoint(nodeId, anchor: const AutoAnchor(), fallback: page)
      : BoundEndpoint(
          nodeId,
          anchor: FixedAnchor(chosen.u, chosen.v),
          fallback: chosenAt!,
        );
  return AttachTarget(endpoint, node: nodeId, ports: hints);
}

PortHint _hint(
  EditorController c,
  Node n,
  ShapePort p, {
  bool active = false,
}) => PortHint(
  node: n.id,
  portId: p.id,
  position: c.scene.anchorPosition(n.id, p.u, p.v),
  direction: _pageDirection(n, p.direction),
  active: active,
);

BoundEndpoint _onTimeline(
  EditorController c,
  ShapeNode n,
  Rect2 line,
  Vec2 page,
  Endpoint? other,
  double levelWithin,
) {
  final from = other == null ? null : endpointHint(c, other);
  final x = from == null || (from.x - line.center.x).abs() < 1e-9
      ? page.x
      : from.x;
  final right = x >= line.center.x;
  final head = page.y < line.top;
  final top = head ? n.y : line.top, bottom = head ? line.top : line.bottom;
  var y = page.y.clamp(top, bottom);
  if (from != null &&
      (from.y - y).abs() <= levelWithin &&
      from.y >= top &&
      from.y <= bottom) {
    y = from.y;
  }
  final anchor = head
      ? FixedAnchor(right != n.flipH ? 1 : 0, (y - n.y) / n.h)
      : timelineAnchor(c.scene, n, y, right: right);
  return BoundEndpoint(
    n.id,
    anchor: anchor,
    fallback: c.scene.anchorPosition(n.id, anchor.u, anchor.v),
  );
}

Vec2 _anchorOut(EditorController c, BoundEndpoint e) {
  final a = e.anchor as FixedAnchor;
  return c.scene.anchorDirection(e.node, a.u, a.v);
}

List<ShapePort> portsOf(EditorController c, Node n) {
  if (n is! ShapeNode) return const [];
  final ports = c.scene.shapeGeometry(n).ports;
  final line = timelineOf(c.scene, n);
  if (line == null) return ports;
  return [
    for (final p in ports)
      if (n.y + p.v * n.h < line.top) p,
  ];
}

Endpoint endAtSide(EditorController c, BoxedNode n, Vec2 side) {
  final wired = isSymbol(c, n);
  final line = timelineOf(c.scene, n);
  if (n is ShapeNode && line != null && side.y >= line.top) {
    final right = side.x >= line.center.x;
    return BoundEndpoint(
      n.id,
      anchor: timelineAnchor(c.scene, n, side.y, right: right),
      fallback: side,
    );
  }
  if (wired || c.profile.preferPorts) {
    ShapePort? best;
    var d = double.infinity;
    for (final p in wired ? terminalsOf(c, n) : portsOf(c, n)) {
      final dd = n.toPage.apply(Vec2(p.u * n.w, p.v * n.h)).distanceTo(side);
      if (dd < d) {
        d = dd;
        best = p;
      }
    }
    if (best != null) {
      return BoundEndpoint(
        n.id,
        anchor: FixedAnchor(best.u, best.v),
        fallback: side,
      );
    }
  }
  return BoundEndpoint(n.id, anchor: const AutoAnchor(), fallback: side);
}

Vec2 _pageDirection(Node n, Vec2 local) {
  if (n is! BoxedNode) return local;
  final v = n.toPage.applyVector(local).normalized();
  return v;
}

Vec2 endpointHint(EditorController c, Endpoint e) {
  switch (e) {
    case FreeEndpoint(:final point):
      return point;
    case BoundEndpoint(:final node, :final anchor, :final fallback):
      final n = c.document.node(node);
      if (n is! BoxedNode) return fallback;
      return switch (anchor) {
        FixedAnchor(:final u, :final v) => c.scene.anchorPosition(node, u, v),
        AutoAnchor() => n.toPage.apply(Vec2(n.w / 2, n.h / 2)),
      };
  }
}

ConnectorRoute previewRoute(
  EditorController c,
  Endpoint from,
  Endpoint to,
  Map<String, Object?> props, {
  List<Vec2> waypoints = const [],
}) {
  final p = Props(props);
  final strokeW = p.real(K.strokeW) ?? StrokeSpec.defaultWidth;
  return c.scene.router.route(
    RouteRequest(
      from: _routeEnd(c, from),
      to: _routeEnd(c, to),
      kind: RouteKind.fromId(p[K.route]),
      waypoints: waypoints,
      strokeWidth: strokeW,
      startMarker: Marker.fromId(p[K.startMarker]),
      endMarker: Marker.fromId(p[K.endMarker], fallback: Marker.arrow),
      cornerRadius: p.real(K.corner) ?? 0,
      obstacles: c.scene.obstaclesBetween(c.pageId, from, to),
    ),
  );
}

RouteEnd _routeEnd(EditorController c, Endpoint e) {
  switch (e) {
    case FreeEndpoint(:final point):
      return RouteEnd.free(point);
    case BoundEndpoint(:final node, :final anchor, :final fallback):
      final n = c.document.node(node);
      if (n is! BoxedNode || !c.document.isAttached(node)) {
        return RouteEnd.free(fallback);
      }
      final outline = c.scene.outlineOf(node);
      final bounds = c.scene.frameOf(node);
      final name = c.scene.nameBeside(node);
      switch (anchor) {
        case AutoAnchor():
          return RouteEnd(
            point: n.toPage.apply(Vec2(n.w / 2, n.h / 2)),
            outline: outline,
            bounds: bounds,
            name: name,
            isAuto: true,
          );
        case FixedAnchor(:final u, :final v):
          return RouteEnd(
            point: c.scene.anchorPosition(node, u, v),
            outline: outline,
            bounds: bounds,
            name: name,
            direction: c.scene.anchorDirection(node, u, v),
          );
      }
  }
}
