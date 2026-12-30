part of 'pen_tool.dart';

const int drawHoldMs = 600;

const double drawHoldMinPx = 48;

const double drawHoldJoinMinPx = 16;

const double drawHoldReachPx = 12;

final class _PenRest {
  _PenRest(PointerInput down) : _at = down.position, _since = down.timeMs;

  Vec2 _at;
  int _since;
  bool _asked = false;

  int drawn = 1;

  void move(PointerInput e, int samples) {
    if ((e.position - _at).length <= DragTracker.thresholdFor(e.kind)) return;
    _at = e.position;
    _since = e.timeMs;
    _asked = false;
    drawn = samples;
  }

  bool get pending => !_asked;

  bool due(double nowMs) {
    if (_asked || nowMs - _since < drawHoldMs) return false;
    return _asked = true;
  }
}

(String kind, Map<String, Object?> props) _figureNode(
  EditorController c,
  InkFigure figure, {
  required NodeId layer,
  required InkBrush brush,
  required ColorValue color,
  required double size,
  required double pressure,
}) {
  final look = {
    K.stroke: color.toHex(),
    K.strokeW: jsonNum(size),
    K.drawn: true,
  };
  switch (figure) {
    case InkLine(:final from, :final to):
      final joined = _joins(c, from, to, brush);
      if (joined == null) {
        return (
          NodeKind.ink,
          _inkProps(
            c,
            layer: layer,
            brush: brush,
            color: color,
            size: size,
            samples: [
              for (final p in [from, to])
                InkSample(p.x, p.y, pressure: pressure),
            ],
          ),
        );
      }
      return (
        NodeKind.connector,
        c.connectorProps(
          joined.from,
          joined.to,
          parent: c.homeForLine(joined.from, joined.to, []),
          extra: {
            K.route: RouteKind.straight.id,
            K.startMarker: Marker.none.id,
            K.endMarker: Marker.none.id,
            ...look,
          },
        ),
      );
    case final InkOutline f:
      return (
        NodeKind.shape,
        c.shapeProps(
          switch (f.kind) {
            InkOutlineKind.rect => 'basic.rect',
            InkOutlineKind.ellipse => 'basic.ellipse',
            InkOutlineKind.diamond => 'basic.diamond',
            InkOutlineKind.triangle => 'basic.triangle',
          },
          f.box,
          parent: layer,
          extra: {
            K.fill: 'none',
            K.tColor: c.profile.style.propsFor(StyleRole.outline)[K.tColor],
            ...look,
            if (f.rotation != 0) K.rot: jsonNum(f.rotation),
            if (f.pointsDown) K.flipV: true,
            if (f.apex != 0.5) K.params: {'apex': jsonNum(f.apex)},
          },
        ),
      );
  }
}

({Endpoint from, Endpoint to})? _joins(
  EditorController c,
  Vec2 from,
  Vec2 to,
  InkBrush brush,
) {
  if (brush == InkBrush.highlighter) return null;
  final a = _landing(c, from), b = _landing(c, to);
  return a.node == b.node ? null : (from: a.endpoint, to: b.endpoint);
}

AttachTarget _landing(EditorController c, Vec2 at) {
  final t = attachAt(c, at, wire: true, reachPx: drawHoldReachPx);
  final node = t.node;
  return node != null && c.document.node(node) is ShapeNode
      ? t
      : AttachTarget(FreeEndpoint(at));
}

Map<String, Object?> _inkProps(
  EditorController c, {
  required NodeId layer,
  required InkBrush brush,
  required ColorValue color,
  required double size,
  required List<InkSample> samples,
}) {
  final r = Rect2.fromPoints([for (final p in samples) Vec2(p.x, p.y)]);
  final w = math.max(r.width, 1.0);
  final h = math.max(r.height, 1.0);
  final left = r.center.x - w / 2;
  final top = r.center.y - h / 2;
  return InkNode.createProps(
    parent: layer,
    order: c.document.orderAtEnd(layer),
    x: left,
    y: top,
    w: w,
    h: h,
    brush: brush,
    color: color,
    size: size,
    samples: [
      for (final p in samples)
        InkSample(
          p.x - left,
          p.y - top,
          pressure: p.pressure,
          altitude: p.altitude,
          azimuth: p.azimuth,
          timeMs: p.timeMs,
        ),
    ],
  );
}
