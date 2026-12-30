part of 'scene_geometry.dart';

final class _SubtreeFrame {
  _SubtreeFrame(this.entry, this.children);

  final _Entry entry;
  final List<Node> children;
  int next = 0;
  Rect2? bounds;
  Rect2? frame;

  void add(_Entry child) {
    bounds = _union(bounds, child.subtreeBounds);
    frame = _union(frame, child.subtreeFrame);
  }
}

Rect2? _union(Rect2? a, Rect2? b) =>
    a == null ? b : (b == null ? a : a.union(b));

bool _axisAligned(Affine2 m) =>
    (m.b == 0 && m.c == 0) || (m.a == 0 && m.d == 0);

bool _draws(PathData p) {
  for (final c in p.commands) {
    if (c is LineTo || c is QuadTo || c is CubicTo) return true;
  }
  return false;
}

Rect2? _pageBoundsOf(PathData p, Affine2 m) {
  if (!_draws(p)) return null;
  return _axisAligned(m) ? m.applyToRect(p.bounds) : p.transformed(m).bounds;
}

extension on SceneGeometry {
  void _ensureOwn(_Entry e) {
    if (e.ownDone) return;
    final n = e.node;
    switch (n) {
      case ShapeNode():
        _measureShape(e, n);
      case ConnectorNode():
        _measureConnector(e, n);
      case InkNode():
        final points = _inkPoints(n, e);
        final frame = points.isEmpty
            ? n.toPage.applyToRect(NodeBox(n.toPage, n.w, n.h).local)
            : Rect2.fromPoints(points);
        e
          ..ownFrame = frame
          ..ownBounds = frame.inflate(e.inkHalfWidth);
      default:
        final r = switch (_boxOf(n)) {
          final NodeBox box => box.toPage.applyToRect(box.local),
          null => null,
        };
        e
          ..ownFrame = r
          ..ownBounds = r;
    }
    e.ownDone = true;
  }

  void _measureShape(_Entry e, ShapeNode n) {
    final g = _shapeGeometry(n);
    final m = n.toPage;
    final stroke = n.stroke.isVisible ? n.stroke.width / 2 : 0.0;
    var frame =
        _pageBoundsOf(g.outline, m) ??
        m.applyToRect(NodeBox(m, n.w, n.h).local);
    var bounds = frame.inflate(
      g.outlinePaint == OutlinePaint.none ? 0 : stroke,
    );
    for (final d in g.details) {
      final r = _pageBoundsOf(d.path, m);
      if (r == null) continue;
      frame = frame.union(r);
      final inflate = switch (d.paint) {
        DetailPaint.stroke || DetailPaint.fillAndStroke => stroke,
        DetailPaint.art => d.stroke == null ? 0.0 : d.strokeWidth / 2,
        _ => 0.0,
      };
      bounds = bounds.union(r.inflate(inflate));
    }
    final text = _textLayout(n);
    if (text != null) {
      bounds = bounds.union(m.applyToRect(text.localContentRect));
    }
    e
      ..ownFrame = frame
      ..ownBounds = bounds;
  }

  void _measureConnector(_Entry e, ConnectorNode c) {
    final route = _route(c);
    final frame = _draws(route.path)
        ? route.path.bounds
        : Rect2.fromPoints([route.start, route.end]);
    var bounds = route.bounds
        .union(frame)
        .inflate(c.stroke.isVisible ? c.stroke.width / 2 : 0);
    for (final label in _labels(c, e)) {
      bounds = bounds.union(label.plate);
    }
    e
      ..ownFrame = frame
      ..ownBounds = bounds;
  }

  ({Rect2? bounds, Rect2? frame}) _subtree(Node n) {
    final root = _entry(n);
    if (!root.subtreeDone) {
      final stack = [_SubtreeFrame(root, document.childrenOf(n.id))];
      while (stack.isNotEmpty) {
        final top = stack.last;
        if (top.next < top.children.length) {
          final child = top.children[top.next++];
          if (child is SceneNode) continue;
          final ce = _entry(child);
          if (ce.subtreeDone) {
            top.add(ce);
          } else {
            stack.add(_SubtreeFrame(ce, document.childrenOf(child.id)));
          }
          continue;
        }
        stack.removeLast();
        final e = top.entry;
        _ensureOwn(e);
        e
          ..subtreeBounds = _union(e.ownBounds, top.bounds)
          ..subtreeFrame = _union(e.ownFrame, top.frame)
          ..subtreeDone = true;
        if (stack.isNotEmpty) stack.last.add(e);
      }
    }
    return (bounds: root.subtreeBounds, frame: root.subtreeFrame);
  }

  ConnectorRoute _route(ConnectorNode c) {
    final e = _entry(c);
    final known = e.route;
    if (known != null) return known;
    _watches.remove(c.id);
    final page = c.route == RouteKind.elbow && c.points.isEmpty
        ? _attachedPage(c.id)
        : null;
    return e.route = router.route(
      RouteRequest(
        from: _routeEnd(c.from),
        to: _routeEnd(c.to),
        kind: c.route,
        waypoints: c.points,
        strokeWidth: c.stroke.width,
        startMarker: c.startMarker,
        endMarker: c.endMarker,
        cornerRadius: c.corner,
        obstacles: page == null
            ? null
            : (area) => _obstaclesIn(
                page,
                area,
                c.from,
                c.to,
                looked: (area) => _watch(c.id, page, area),
              ),
      ),
    );
  }

  List<ConnectorLabel> _labels(ConnectorNode c, _Entry e) {
    final route = _route(c);
    final known = e.labels;
    if (known != null) return known;
    _labelWatches.remove(c.id);
    final page = c.text.isEmpty && c.textStart.isEmpty && c.textEnd.isEmpty
        ? null
        : _attachedPage(c.id);
    if (page == null) {
      return e.labels = layoutConnectorLabels(c, route, textMeasurer);
    }
    return e.labels = layoutConnectorLabels(
      c,
      route,
      textMeasurer,
      isClear: (plate) {
        _watch(c.id, page, plate);
        return _clearForLabel(page, plate, c.from, c.to);
      },
      isUncrossed: (plate) {
        _watchLines(c.id, page, plate);
        return _linesThrough(page, plate, c.id).isEmpty;
      },
    );
  }

  RouteEnd _routeEnd(Endpoint ep) {
    switch (ep) {
      case FreeEndpoint(:final point):
        return RouteEnd.free(point);
      case BoundEndpoint(:final node, :final anchor, :final fallback):
        final target = document.node(node);
        if (target is! BoxedNode ||
            target is SceneNode ||
            !document.isAttached(node)) {
          return RouteEnd.free(fallback);
        }
        final e = _entry(target);
        _ensureOwn(e);
        final outline = _attachOutline(target, e);
        final m = target.toPage;
        final w = target.w, h = target.h;
        final name = target is ShapeNode ? _nameBeside(target) : null;
        switch (anchor) {
          case AutoAnchor():
            return RouteEnd(
              point: m.apply(Vec2(w / 2, h / 2)),
              outline: outline,
              bounds: e.ownFrame,
              name: name,
              isAuto: true,
            );
          case FixedAnchor(:final u, :final v):
            return RouteEnd(
              point: m.apply(Vec2(u * w, v * h)),
              outline: outline,
              bounds: e.ownFrame,
              name: name,
              direction: _anchorDirection(target, u, v),
            );
        }
    }
  }

  PathData _attachOutline(BoxedNode n, _Entry e) => n is ShapeNode
      ? _pageOutline(n, e)
      : e.pageOutline ??= PathData.rect(
          NodeBox(n.toPage, n.w, n.h).local,
        ).transformed(n.toPage);

  Vec2 _anchorDirection(BoxedNode n, double u, double v) {
    final m = n.toPage;
    if (n is ShapeNode) {
      final g = _shapeGeometry(n);
      if (g.timeline case final t? when t.width == 0) {
        final lean = u * n.w - t.left;
        if (lean != 0 &&
            lean.abs() <= 1.5 * timelineLean * n.w &&
            v * n.h >= t.top - 1e-6 &&
            v * n.h <= t.bottom + 1e-6) {
          final dir = lean < 0 ? const Vec2(-1, 0) : const Vec2(1, 0);
          return m.applyVector(dir).normalized();
        }
      }
      ShapePort? best;
      var bestD = double.infinity;
      for (final p in g.ports) {
        final d = math.sqrt((p.u - u) * (p.u - u) + (p.v - v) * (p.v - v));
        if (d <= 0.02 + 1e-12 && d < bestD) {
          best = p;
          bestD = d;
        }
      }
      if (best != null) {
        final dir = m.applyVector(best.direction).normalized();
        if (dir != Vec2.zero) return dir;
      }
    }
    final sides = [
      (u * n.w, const Vec2(-1, 0)),
      ((1 - u) * n.w, const Vec2(1, 0)),
      (v * n.h, const Vec2(0, -1)),
      ((1 - v) * n.h, const Vec2(0, 1)),
    ];
    var normal = sides.first;
    for (final s in sides.skip(1)) {
      if (s.$1 < normal.$1) normal = s;
    }
    return m.applyVector(normal.$2).normalized();
  }

  PathData _pageOutline(ShapeNode n, _Entry e) =>
      e.pageOutline ??= _shapeGeometry(n).outline.transformed(n.toPage);

  List<Vec2> _inkPoints(InkNode n, _Entry e) {
    final cached = e.inkPoints;
    if (cached != null) return cached;
    final sx = n.bw > 0 ? n.w / n.bw : 1.0;
    final sy = n.bh > 0 ? n.h / n.bh : 1.0;
    final m = n.toPage;
    final points = List<Vec2>.unmodifiable([
      for (final s in n.samples) m.apply(Vec2(s.x * sx, s.y * sy)),
    ]);
    e
      ..inkHalfWidth = n.size / 2 * math.max(sx.abs(), sy.abs())
      ..inkPoints = points;
    return points;
  }

  PathData _inkCentreLine(InkNode n, _Entry e) =>
      e.inkCentreLine ??= PathData.build((b) {
        final pts = _inkPoints(n, e);
        if (pts.isEmpty) return;
        b.moveTo(pts.first.x, pts.first.y);
        if (pts.length == 1) b.lineTo(pts.first.x, pts.first.y);
        for (var i = 1; i < pts.length; i++) {
          b.lineTo(pts[i].x, pts[i].y);
        }
      });

  NodeBox? _boxOf(Node n) => switch (n) {
    BoxedNode() => NodeBox(n.toPage, n.w, n.h),
    UnknownNode() => _unknownBox(n),
    _ => null,
  };

  NodeBox? _unknownBox(UnknownNode n) {
    final p = n.props;
    final x = p.real(K.x), y = p.real(K.y), w = p.real(K.w), h = p.real(K.h);
    if (x == null || y == null || w == null || h == null) return null;
    if (!x.isFinite || !y.isFinite || !w.isFinite || !h.isFinite) return null;
    final rot = p.real(K.rot);
    return NodeBox(
      Affine2.forBox(
        x: x,
        y: y,
        w: w,
        h: h,
        rotationDegrees: (rot != null && rot.isFinite) ? rot : 0,
        flipH: p.flag(K.flipH) ?? false,
        flipV: p.flag(K.flipV) ?? false,
      ),
      w,
      h,
    );
  }
}
