library;

import 'dart:math' as math;

import '../document/change_set.dart';
import '../document/document.dart';
import '../geometry/affine2.dart';
import '../geometry/path_data.dart';
import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../model/keys.dart';
import '../model/node.dart';
import '../routing/connector_router.dart';
import '../routing/elbow_route.dart' show crossesInterior;
import '../shape/shape_def.dart';
import '../text/text_measurer.dart';
import '../util/emitter.dart';
import '../util/ids.dart';
import '../values/color.dart';
import '../values/endpoint.dart';
import '../values/enums.dart';
import '../values/rich_text.dart';
import '../values/stroke.dart';
import '../values/text.dart';
import 'connector_labels.dart';
import 'shape_text_layout.dart';
import 'spatial_index.dart';

part 'hit_test.dart';
part 'scene_cache.dart';
part 'scene_invalidation.dart';
part 'scene_joints.dart';
part 'scene_lines.dart';
part 'scene_measure.dart';
part 'scene_solids.dart';

final class NodeBox {
  const NodeBox(this.toPage, this.w, this.h);

  final Affine2 toPage;

  final double w;

  final double h;

  Rect2 get local => Rect2.fromLTRB(
    math.min(0, w),
    math.min(0, h),
    math.max(0, w),
    math.max(0, h),
  );
}

final class SceneGeometry {
  SceneGeometry(
    this.document,
    this.shapes, {
    required this.textMeasurer,
    required this.router,
  }) : _seenRevision = document.revision {
    _unlisten = document.changes.listen(_onChange);
  }

  final Document document;

  final ShapeRegistry shapes;

  final TextMeasurer textMeasurer;

  final ConnectorRouter router;

  final Map<NodeId, _Entry> _entries = {};
  final Map<NodeId, _GeometryCache> _geometryCache = {};
  final Map<NodeId, _TextCache> _textCache = {};
  final SpatialIndex _index = SpatialIndex();
  final Set<NodeId> _builtPages = {};
  final Set<NodeId> _dirty = {};
  final SpatialIndex _solids = SpatialIndex();
  final Set<NodeId> _solidPages = {};
  final Map<NodeId, _Watch> _watches = {};
  final Map<NodeId, _Circuits> _joints = {};
  final SpatialIndex _lines = SpatialIndex();
  final Set<NodeId> _linePages = {};
  final Map<NodeId, _Watch> _labelWatches = {};
  final Map<NodeId, List<StruckLabel>> _struck = {};
  final Emitter<Set<NodeId>> _geometryChanged = Emitter<Set<NodeId>>();
  late final void Function() _unlisten;
  int _seenRevision;
  bool _disposed = false;

  ShapeGeometry shapeGeometry(ShapeNode node) {
    _check();
    return _shapeGeometry(node);
  }

  ShapeTextLayout? textLayout(ShapeNode node) {
    _check();
    return _textLayout(node);
  }

  ({double w, double h}) sizeForText(ShapeNode node, {double? width}) {
    _check();
    final def = shapes.resolve(node.shape);
    return measureSizeForText(
      node: node,
      def: def,
      measurer: textMeasurer,
      width: width,
      geometryAt: (w, h) => (w == node.w && h == node.h)
          ? _shapeGeometry(node)
          : def.build(
              ShapeBuildContext(
                math.max(0, w),
                math.max(0, h),
                def.resolveParams(node.params),
              ),
            ),
    );
  }

  ConnectorRoute routeOf(NodeId connector) {
    _check();
    return _route(_connector(connector));
  }

  List<Rect2> Function(Rect2 area) obstaclesBetween(
    NodeId page,
    Endpoint from,
    Endpoint to,
  ) {
    _check();
    return (area) => _obstaclesIn(page, area, from, to);
  }

  Vec2 endpointPosition(NodeId connector, {required bool start}) {
    _check();
    final route = _route(_connector(connector));
    return start ? route.start : route.end;
  }

  Vec2 anchorPosition(NodeId node, double u, double v) {
    _check();
    final n = document.node(node);
    if (n is! BoxedNode) {
      throw ArgumentError.value(node, 'node', 'is not a boxed node');
    }
    return n.toPage.apply(Vec2(u * n.w, v * n.h));
  }

  Vec2 anchorDirection(NodeId node, double u, double v) {
    _check();
    final n = document.node(node);
    if (n is! BoxedNode) {
      throw ArgumentError.value(node, 'node', 'is not a boxed node');
    }
    return _anchorDirection(n, u, v);
  }

  List<ConnectorLabel> labelsOf(NodeId connector) {
    _check();
    final c = _connector(connector);
    return _labels(c, _entry(c));
  }

  Rect2 boundsOf(NodeId id) {
    _check();
    return _boundsOrNull(id) ?? Rect2.zero;
  }

  Rect2 frameOf(NodeId id) {
    _check();
    final n = _attachedNode(id);
    if (n == null) return Rect2.zero;
    final e = _entry(n);
    _ensureOwn(e);
    return e.ownFrame ?? _subtree(n).frame ?? Rect2.zero;
  }

  Rect2? boundsOfAll(Iterable<NodeId> ids) {
    _check();
    Rect2? out;
    for (final id in ids) {
      final b = _boundsOrNull(id);
      if (b != null) out = out == null ? b : out.union(b);
    }
    return out;
  }

  PathData outlineOf(NodeId id) {
    _check();
    final n = _attachedNode(id);
    if (n == null) return PathData.empty;
    return switch (n) {
      ShapeNode() => _pageOutline(n, _entry(n)),
      ConnectorNode() => _route(n).path,
      InkNode() => _inkCentreLine(n, _entry(n)),
      _ => switch (_boxOf(n)) {
        final NodeBox box => PathData.rect(box.local).transformed(box.toPage),
        null => PathData.empty,
      },
    };
  }

  NodeBox? boxOf(NodeId id) {
    _check();
    final n = document.node(id);
    return n == null ? null : _boxOf(n);
  }

  List<WireJoint> wireJoints(NodeId page) {
    _check();
    return (_joints[page] ??= _findJoints(page)).joints;
  }

  Map<NodeId, List<SharedRun>> sharedRuns(NodeId page) {
    _check();
    return (_joints[page] ??= _findJoints(page)).shared;
  }

  List<StruckLabel> struckLabels(NodeId page) {
    _check();
    return _struck[page] ??= _findStruck(page);
  }

  Rect2? nameBeside(NodeId id) {
    _check();
    final n = document.node(id);
    return n is ShapeNode ? _nameBeside(n) : null;
  }

  List<NodeId> nodesInRect(
    NodeId page,
    Rect2 rect, {
    bool fullyContained = false,
  }) {
    _check();
    _prepare(page);
    final ids = _index.query(page, rect, fullyContained: fullyContained)
      ..removeWhere(document.isHidden);
    return _paintOrder(ids);
  }

  HitResult? hitTest(
    NodeId page,
    Vec2 point, {
    double tolerance = 4,
    bool Function(Node node)? where,
  }) {
    _check();
    final tol = _tolerance(tolerance);
    for (final n in _hitCandidates(page, point, tol)) {
      if (where != null && !where(n)) continue;
      final hit = _hitNode(n, point, tol);
      if (hit != null) return hit;
    }
    return null;
  }

  List<HitResult> hitTestAll(NodeId page, Vec2 point, {double tolerance = 4}) {
    _check();
    final tol = _tolerance(tolerance);
    return [
      for (final n in _hitCandidates(page, point, tol))
        ?_hitNode(n, point, tol),
    ];
  }

  Emitter<Set<NodeId>> get geometryChanged => _geometryChanged;

  void invalidateAll() {
    _check();
    _entries.clear();
    _geometryCache.clear();
    _textCache.clear();
    _index.clear();
    _builtPages.clear();
    _dirty.clear();
    _solids.clear();
    _solidPages.clear();
    _watches.clear();
    _joints.clear();
    _lines.clear();
    _linePages.clear();
    _labelWatches.clear();
    _struck.clear();
    final all = <NodeId>{
      for (final n in document.allNodes)
        if (_isIndexable(n)) n.id,
    };
    if (all.isNotEmpty) _geometryChanged.emit(Set.unmodifiable(all));
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _unlisten();
    _geometryChanged.dispose();
    _entries.clear();
    _geometryCache.clear();
    _textCache.clear();
    _index.clear();
    _builtPages.clear();
    _dirty.clear();
    _solids.clear();
    _solidPages.clear();
    _watches.clear();
    _joints.clear();
    _lines.clear();
    _linePages.clear();
    _labelWatches.clear();
    _struck.clear();
  }

  void _check() {
    if (_disposed) throw StateError('SceneGeometry used after dispose');
    assert(
      document.revision == _seenRevision,
      'SceneGeometry read before it processed the latest transaction: create '
      'it before any other Document.changes listener that reads geometry',
    );
  }

  static double _tolerance(double t) => (t.isFinite && t > 0) ? t : 0.0;

  ConnectorNode _connector(NodeId id) {
    final n = document.node(id);
    if (n is! ConnectorNode) {
      throw ArgumentError.value(id, 'connector', 'is not a connector');
    }
    return n;
  }

  Node? _attachedNode(NodeId id) {
    final n = document.node(id);
    if (n == null || n is DocNode || !document.isAttached(id)) return null;
    return n;
  }

  Rect2? _boundsOrNull(NodeId id) {
    final n = _attachedNode(id);
    return n == null ? null : _subtree(n).bounds;
  }

  bool _isIndexable(Node n) => switch (n) {
    ShapeNode() || ConnectorNode() || InkNode() || ImageNode() => true,
    UnknownNode() => _unknownBox(n) != null,
    _ => false,
  };

  NodeId? _attachedPage(NodeId id) {
    NodeId? page;
    var n = document.node(id);
    while (n != null) {
      if (n is PageNode) page = n.id;
      if (n.id == NodeId.root) return page;
      final p = n.parent;
      if (p == null) return null;
      n = document.node(p);
    }
    return null;
  }

  void _prepare(NodeId page) {
    if (_dirty.isNotEmpty) {
      final dirty = _dirty.toList();
      _dirty.clear();
      for (final id in dirty) {
        _reindex(id);
      }
    }
    if (_builtPages.contains(page)) return;
    final p = document.node(page);
    if (p is! PageNode || !document.isAttached(page)) return;
    _builtPages.add(page);
    for (final n in document.descendantsOf(page)) {
      if (_isIndexable(n)) {
        _index.insert(n.id, page, _subtree(n).bounds ?? Rect2.zero);
      }
    }
  }

  void _reindex(NodeId id) {
    final n = document.node(id);
    final page = (n != null && _isIndexable(n)) ? _attachedPage(id) : null;
    if (page == null || !_builtPages.contains(page)) {
      _index.remove(id);
      return;
    }
    _index.insert(id, page, _subtree(n!).bounds ?? Rect2.zero);
  }

  List<NodeId> _paintOrder(List<NodeId> ids) {
    if (ids.length < 2) return ids;
    final memo = <NodeId, _ZKey>{};
    final keyed = [for (final id in ids) (_zKeyOf(id, memo), id)];
    keyed.sort((a, b) => _ZKey.compare(a.$1, b.$1));
    return [for (final k in keyed) k.$2];
  }

  _ZKey _zKeyOf(NodeId id, Map<NodeId, _ZKey> memo) {
    final cached = memo[id];
    if (cached != null) return cached;
    final pending = <Node>[];
    _ZKey? base;
    var n = document.node(id);
    while (n != null) {
      final known = memo[n.id];
      if (known != null) {
        base = known;
        break;
      }
      pending.add(n);
      final p = n.parent;
      n = p == null ? null : document.node(p);
    }
    var key = base;
    for (var i = pending.length - 1; i >= 0; i--) {
      final node = pending[i];
      key = memo[node.id] = _ZKey(key, node.order, node.id.value);
    }
    return key!;
  }
}

final class _ZKey {
  _ZKey(this.parent, this.order, this.id)
    : depth = parent == null ? 0 : parent.depth + 1;

  final _ZKey? parent;
  final int depth;
  final String order;
  final String id;

  static int compare(_ZKey a, _ZKey b) {
    if (identical(a, b)) return 0;
    var x = a, y = b;
    while (x.depth > y.depth) {
      x = x.parent!;
    }
    while (y.depth > x.depth) {
      y = y.parent!;
    }
    if (identical(x, y)) return a.depth - b.depth;
    while (!identical(x.parent, y.parent)) {
      x = x.parent!;
      y = y.parent!;
    }
    final c = x.order.compareTo(y.order);
    return c != 0 ? c : x.id.compareTo(y.id);
  }
}
