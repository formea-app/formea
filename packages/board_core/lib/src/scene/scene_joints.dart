part of 'scene_geometry.dart';

final class WireJoint {
  const WireJoint({
    required this.position,
    required this.radius,
    required this.color,
    required this.opacity,
    required this.wires,
  });

  final Vec2 position;

  final double radius;

  final ColorValue color;

  final double opacity;

  final List<NodeId> wires;

  bool showsWith(bool Function(NodeId id) shown) =>
      wires.where(shown).length > 1;
}

typedef SharedRun = ({Rect2 area, NodeId under});

typedef _Circuits = ({
  List<WireJoint> joints,
  Map<NodeId, List<SharedRun>> shared,
});

const double _jointReach = 0.5;

const double _jointSameWay = 0.999;

final class _Wire {
  _Wire(this.node, this.points, this.bounds, this.ends);

  final ConnectorNode node;
  final List<Vec2> points;
  final Rect2 bounds;

  final List<({Vec2 at, bool free, Vec2? lead})> ends;

  late _Wire root = this;

  bool wired = false;

  _Wire find() {
    var r = this;
    while (!identical(r.root, r)) {
      r = r.root;
    }
    return root = r;
  }

  void join(_Wire other) {
    final a = find(), b = other.find();
    if (identical(a, b)) return;
    b.root = a;
    a.wired = a.wired || b.wired;
  }
}

extension on SceneGeometry {
  _Circuits _findJoints(NodeId page) {
    final wires = _wiresOf(page);
    if (wires.isEmpty) return const (joints: [], shared: {});

    final places = <(int, int), List<(Vec2, _Wire)>>{};
    (int, int) cell(Vec2 p) =>
        ((p.x / _jointReach).floor(), (p.y / _jointReach).floor());
    for (final w in wires) {
      for (final end in w.ends) {
        final (cx, cy) = cell(end.at);
        for (var dx = -1; dx <= 1; dx++) {
          for (var dy = -1; dy <= 1; dy++) {
            for (final (at, other)
                in places[(cx + dx, cy + dy)] ?? const <(Vec2, _Wire)>[]) {
              if (at.distanceTo(end.at) <= _jointReach) other.join(w);
            }
          }
        }
        (places[(cx, cy)] ??= []).add((end.at, w));
        if (!end.free) continue;
        for (final other in wires) {
          if (!identical(other, w) && _touches(other, end.at)) other.join(w);
        }
      }
    }

    final nets = <_Wire, List<_Wire>>{};
    for (final w in wires) {
      final root = w.find();
      if (root.wired) (nets[root] ??= []).add(w);
    }
    return (
      joints: List.unmodifiable([
        for (final net in nets.values)
          if (net.length > 1) ..._jointsOf(net),
      ]),
      shared: Map.unmodifiable({
        for (final net in nets.values)
          for (final (i, w) in net.indexed)
            if (_sharedBy(w, net.take(i)) case final runs when runs.isNotEmpty)
              w.node.id: runs,
      }),
    );
  }

  static List<SharedRun> _sharedBy(_Wire w, Iterable<_Wire> before) {
    bool plain(ConnectorNode n) =>
        n.corner == 0 &&
        n.stroke.dash == Dash.solid &&
        n.text.isEmpty &&
        n.textStart.isEmpty &&
        n.textEnd.isEmpty;
    if (!plain(w.node)) return const [];
    final out = <SharedRun>[];
    final side = w.node.stroke.width / 2 + 1;
    for (final o in before) {
      if (!plain(o.node) ||
          o.node.stroke != w.node.stroke ||
          o.node.opacity != w.node.opacity ||
          !o.bounds.inflate(side).overlaps(w.bounds.inflate(side))) {
        continue;
      }
      for (var i = 1; i < w.points.length; i++) {
        for (var k = 1; k < o.points.length; k++) {
          final run = _sharedRun(
            w.points[i - 1],
            w.points[i],
            o.points[k - 1],
            o.points[k],
          );
          if (run == null) continue;
          final box = Rect2.fromPoints([run.$1, run.$2]);
          double past(Vec2 p) => w.ends.any((e) => e.at == p) ? side : 0;
          final (low, high) = box.width > box.height
              ? (Vec2(box.left, box.top), Vec2(box.right, box.top))
              : (Vec2(box.left, box.top), Vec2(box.left, box.bottom));
          out.add((
            area: box.width > box.height
                ? Rect2.fromLTRB(
                    low.x - past(low),
                    low.y - side,
                    high.x + past(high),
                    low.y + side,
                  )
                : Rect2.fromLTRB(
                    low.x - side,
                    low.y - past(low),
                    low.x + side,
                    high.y + past(high),
                  ),
            under: o.node.id,
          ));
        }
      }
    }
    return List.unmodifiable(out);
  }

  static (Vec2, Vec2)? _sharedRun(Vec2 a, Vec2 b, Vec2 c, Vec2 d) {
    const same = 0.01;
    bool near(double p, double q) => (p - q).abs() <= same;
    if (near(a.y, b.y) && near(c.y, d.y) && near(a.y, c.y)) {
      final lo = math.max(math.min(a.x, b.x), math.min(c.x, d.x));
      final hi = math.min(math.max(a.x, b.x), math.max(c.x, d.x));
      return hi - lo > same ? (Vec2(lo, a.y), Vec2(hi, a.y)) : null;
    }
    if (near(a.x, b.x) && near(c.x, d.x) && near(a.x, c.x)) {
      final lo = math.max(math.min(a.y, b.y), math.min(c.y, d.y));
      final hi = math.min(math.max(a.y, b.y), math.max(c.y, d.y));
      return hi - lo > same ? (Vec2(a.x, lo), Vec2(a.x, hi)) : null;
    }
    return null;
  }

  List<_Wire> _wiresOf(NodeId page) {
    final lines = [
      for (final n in document.descendantsOf(page))
        if (n is ConnectorNode &&
            n.startMarker == Marker.none &&
            n.endMarker == Marker.none &&
            n.route != RouteKind.curve &&
            n.stroke.isVisible &&
            n.opacity > 0 &&
            !document.isHidden(n.id))
          n,
    ];
    if (lines.length < 2 || !lines.any(_isWired)) return const [];
    return [
      for (final id in _paintOrder([for (final n in lines) n.id]))
        if (document.node(id) case final ConnectorNode n) _wireOf(n),
    ];
  }

  bool _isWired(ConnectorNode n) =>
      n.boundNodes.any((id) => _symbolOf(id) != null);

  _Wire _wireOf(ConnectorNode n) {
    final route = _route(n);
    final wire = _Wire(n, route.points, Rect2.fromPoints(route.points), [
      (at: route.start, free: n.from is FreeEndpoint, lead: _leadOf(n.from)),
      (at: route.end, free: n.to is FreeEndpoint, lead: _leadOf(n.to)),
    ]);
    return wire..wired = _isWired(n);
  }

  ShapeNode? _symbolOf(NodeId id) {
    final n = _attachedNode(id);
    return n is ShapeNode && shapes.resolve(n.shape).isWired ? n : null;
  }

  Vec2? _leadOf(Endpoint e) {
    if (e is! BoundEndpoint) return null;
    final symbol = _symbolOf(e.node);
    return switch (e.anchor) {
      FixedAnchor(:final u, :final v) when symbol != null => -_anchorDirection(
        symbol,
        u,
        v,
      ),
      _ => null,
    };
  }

  static bool _touches(_Wire w, Vec2 p) {
    if (!w.bounds.inflate(_jointReach).contains(p)) return false;
    for (var i = 1; i < w.points.length; i++) {
      if (_segmentDistance(w.points[i - 1], w.points[i], p) <= _jointReach) {
        return true;
      }
    }
    return false;
  }

  static List<WireJoint> _jointsOf(List<_Wire> net) {
    final out = <WireJoint>[];
    for (final w in net) {
      for (final at in w.points) {
        if (out.any((j) => j.position.distanceTo(at) <= 2 * _jointReach)) {
          continue;
        }
        final ways = <Vec2>[];
        void way(Vec2 v) {
          final d = v.normalized();
          if (d == Vec2.zero) return;
          if (!ways.any((o) => o.dot(d) > _jointSameWay)) ways.add(d);
        }

        final meeting = <_Wire>[];
        for (final other in net) {
          if (!_touches(other, at)) continue;
          meeting.add(other);
          final p = other.points;
          for (var i = 1; i < p.length; i++) {
            final a = p[i - 1], b = p[i];
            if (_segmentDistance(a, b, at) > _jointReach) continue;
            if (a.distanceTo(at) > _jointReach) way(a - at);
            if (b.distanceTo(at) > _jointReach) way(b - at);
          }
          for (final end in other.ends) {
            final lead = end.lead;
            if (lead != null && end.at.distanceTo(at) <= _jointReach) way(lead);
          }
        }
        if (ways.length < 3 || meeting.length < 2) continue;
        final top = meeting.last.node;
        var width = 0.0;
        for (final m in meeting) {
          width = math.max(width, m.node.stroke.width);
        }
        out.add(
          WireJoint(
            position: at,
            radius: math.max(3, 2 * width),
            color: top.stroke.color ?? ColorValue.ink,
            opacity: top.opacity,
            wires: List.unmodifiable([for (final m in meeting) m.node.id]),
          ),
        );
      }
    }
    return out;
  }

  void _forgetJoints(ChangeSet cs, _Invalidation inv) {
    if (_struck.isNotEmpty && (inv.visibility || !cs.isEmpty)) _struck.clear();
    if (_joints.isEmpty) return;
    bool line(NodeId id) => document.node(id) is ConnectorNode;
    if (inv.visibility ||
        cs.deleted.values.any((n) => n is ConnectorNode || n is PageNode) ||
        cs.updated.keys.any(line) ||
        inv.report.any(line)) {
      _joints.clear();
    }
  }
}
