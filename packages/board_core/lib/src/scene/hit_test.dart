part of 'scene_geometry.dart';

enum HitPart { body, stroke, text, label }

final class HitResult {
  const HitResult(this.id, this.part, this.distance);

  final NodeId id;

  final HitPart part;

  final double distance;

  @override
  bool operator ==(Object other) =>
      other is HitResult &&
      other.id == id &&
      other.part == part &&
      other.distance == distance;

  @override
  int get hashCode => Object.hash(id, part, distance);

  @override
  String toString() => 'HitResult(${id.value}, ${part.name}, $distance)';
}

extension on SceneGeometry {
  List<Node> _hitCandidates(NodeId page, Vec2 point, double tolerance) {
    _prepare(page);
    final probe = Rect2.fromCenter(point, 2 * tolerance, 2 * tolerance);
    final ids = _index.query(page, probe)..removeWhere(document.isHidden);
    final ordered = _paintOrder(ids);
    return [
      for (var i = ordered.length - 1; i >= 0; i--) ?document.node(ordered[i]),
    ];
  }

  HitResult? _hitNode(Node n, Vec2 point, double tolerance) => switch (n) {
    ShapeNode() => _hitShape(n, point, tolerance),
    ConnectorNode() => _hitConnector(n, point, tolerance),
    InkNode() => _hitInk(n, point, tolerance),
    ImageNode() || UnknownNode() => _hitBox(n, point),
    _ => null,
  };

  HitResult? _hitShape(ShapeNode n, Vec2 point, double tolerance) {
    final e = _entry(n);
    final def = shapes.resolve(n.shape);
    final g = _shapeGeometry(n);
    final local = _toLocal(n.toPage, e).apply(point);
    final hollow = def.isContainer || g.outlinePaint == OutlinePaint.strokeOnly;
    if (!hollow && g.outline.contains(local)) {
      return HitResult(n.id, HitPart.body, 0);
    }
    final reach = math.max(
      tolerance,
      n.stroke.isVisible ? n.stroke.width / 2 : 0,
    );
    final d = g.outline.nearestPoint(local).distance;
    if (d <= reach) return HitResult(n.id, HitPart.stroke, d);
    if (hollow) {
      final text = _textLayout(n);
      if (text != null && text.localContentRect.contains(local)) {
        return HitResult(n.id, HitPart.text, 0);
      }
    }
    return null;
  }

  HitResult? _hitConnector(ConnectorNode c, Vec2 point, double tolerance) {
    final e = _entry(c);
    for (final label in _labels(c, e)) {
      if (label.plate.contains(point)) return HitResult(c.id, HitPart.label, 0);
    }
    final route = _route(c);
    final reach = math.max(tolerance, c.stroke.width / 2);
    var d = double.infinity;
    final lines = route.path.flatten();
    if (lines.isEmpty) {
      d = _segmentDistance(route.start, route.end, point);
    } else {
      d = route.path.nearestPoint(point).distance;
      d = math.min(
        d,
        _segmentDistance(route.start, lines.first.points.first, point),
      );
      d = math.min(
        d,
        _segmentDistance(lines.last.points.last, route.end, point),
      );
    }
    return d <= reach ? HitResult(c.id, HitPart.stroke, d) : null;
  }

  HitResult? _hitInk(InkNode n, Vec2 point, double tolerance) {
    final e = _entry(n);
    final pts = _inkPoints(n, e);
    if (pts.isEmpty) return null;
    var d = point.distanceTo(pts.first);
    for (var i = 1; i < pts.length; i++) {
      final s = _segmentDistance(pts[i - 1], pts[i], point);
      if (s < d) d = s;
    }
    final reach = math.max(tolerance, e.inkHalfWidth);
    return d <= reach ? HitResult(n.id, HitPart.stroke, d) : null;
  }

  HitResult? _hitBox(Node n, Vec2 point) {
    final box = _boxOf(n);
    if (box == null) return null;
    final local = _toLocal(box.toPage, _entry(n)).apply(point);
    return box.local.contains(local) ? HitResult(n.id, HitPart.body, 0) : null;
  }

  Affine2 _toLocal(Affine2 toPage, _Entry e) =>
      e.inverse ??= toPage.inverted() ?? Affine2.identity;
}

double _segmentDistance(Vec2 a, Vec2 b, Vec2 p) {
  final ab = b - a;
  final len2 = ab.lengthSquared;
  if (len2 == 0) return p.distanceTo(a);
  final t = ((p - a).dot(ab) / len2).clamp(0.0, 1.0);
  return p.distanceTo(a + ab * t);
}
