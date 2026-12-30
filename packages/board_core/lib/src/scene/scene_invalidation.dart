part of 'scene_geometry.dart';

const Set<String> _paintOnlyKeys = {
  K.name,
  K.locked,
  K.hidden,
  K.link,
  K.data,
  K.order,
  K.fill,
  K.dash,
  K.shadow,
  K.opacity,
  K.tColor,
  K.color,
  K.brush,
  K.prs,
  K.tlt,
  K.tms,
  K.alt,
  K.asset,
  K.crop,
  K.corner,
  K.bg,
  K.grid,
  K.gridSize,
  K.snap,
  K.title,
  K.profile,
};

const Set<String> _attachKeys = {
  K.x,
  K.y,
  K.w,
  K.h,
  K.rot,
  K.flipH,
  K.flipV,
  K.shape,
  K.params,
};

const Set<String> _nameKeys = {
  K.text,
  K.font,
  K.fontSize,
  K.bold,
  K.italic,
  K.tAlign,
  K.tVAlign,
  K.tPad,
  K.tFit,
  K.tFitMax,
};

final class _Invalidation {
  final Set<NodeId> report = {};
  final Set<NodeId> ancestorsDone = {};

  final List<_Watch> solids = [];

  bool visibility = false;
}

extension on SceneGeometry {
  void _onChange(DocumentChange change) {
    _seenRevision = document.revision;
    final cs = change.changes;
    final inv = _Invalidation();

    for (final n in cs.deleted.values) {
      _forget(n.id);
      _dirty.add(n.id);
      inv.report.add(n.id);
      _trackSolid(n.id, inv);
      if (n is PageNode) {
        _builtPages.remove(n.id);
        _index.removePage(n.id);
        _solidPages.remove(n.id);
        _solids.removePage(n.id);
        _linePages.remove(n.id);
        _lines.removePage(n.id);
      }
      _touchConnectorsOf(n.id, inv);
      _invalidateAncestors(n.parent, inv);
    }

    for (final n in cs.created.values) {
      _entries.remove(n.id);
      _invalidateAncestors(n.parent, inv);
      if (cs.created.containsKey(n.parent)) continue;
      _reattachSubtree(n.id, inv);
    }

    for (final ch in cs.updated.values) {
      final id = ch.after.id;
      final keys = ch.keys;
      if (keys.contains(K.hidden)) inv.visibility = true;
      if (keys.contains(K.parent)) {
        _entries.remove(id);
        _invalidateAncestors(ch.before.parent, inv);
        _invalidateAncestors(ch.after.parent, inv);
        _reattachSubtree(id, inv);
        continue;
      }
      if (keys.every(_paintOnlyKeys.contains) && !_reroutes(ch.after, keys)) {
        continue;
      }
      _entries.remove(id);
      inv.report.add(id);
      if (_isIndexable(ch.after) || _isIndexable(ch.before)) _dirty.add(id);
      _invalidateAncestors(ch.after.parent, inv);
      if (keys.any(_attachKeys.contains)) {
        _touchConnectorsOf(id, inv);
        _trackSolid(id, inv);
      } else if (keys.any(_nameKeys.contains)) {
        final shape = ch.after;
        if (shape is ShapeNode && _namesOutside(shape)) {
          _touchConnectorsOf(id, inv);
        }
      }
    }
    _wakeWatchers(inv);
    _wakeLabels(inv);
    _forgetJoints(cs, inv);

    if (inv.report.isNotEmpty) {
      _geometryChanged.emit(Set.unmodifiable(inv.report));
    }
  }

  bool _reroutes(Node node, Set<String> keys) =>
      node is ConnectorNode && keys.contains(K.corner);

  void _forget(NodeId id) {
    _entries.remove(id);
    _geometryCache.remove(id);
    _textCache.remove(id);
    _watches.remove(id);
    _labelWatches.remove(id);
  }

  void _invalidateAncestors(NodeId? parent, _Invalidation inv) {
    var cur = parent;
    while (cur != null && inv.ancestorsDone.add(cur)) {
      final n = document.node(cur);
      if (n == null) return;
      final e = _entries[cur];
      if (e != null) {
        e
          ..subtreeDone = false
          ..subtreeBounds = null
          ..subtreeFrame = null;
      }
      if (n is GroupNode || _isIndexable(n)) inv.report.add(cur);
      if (_isIndexable(n)) _dirty.add(cur);
      cur = n.parent;
    }
  }

  void _reattachSubtree(NodeId id, _Invalidation inv) {
    for (final n in document.descendantsOf(id, includeSelf: true)) {
      inv.report.add(n.id);
      if (_isIndexable(n)) _dirty.add(n.id);
      _touchConnectorsOf(n.id, inv);
      _trackSolid(n.id, inv);
      if (n is ConnectorNode) {
        _watches.remove(n.id);
        _labelWatches.remove(n.id);
        _entries.remove(n.id);
        _invalidateAncestors(n.parent, inv);
      }
    }
  }

  void _touchConnectorsOf(NodeId id, _Invalidation inv) {
    for (final c in document.connectorsAttachedTo(id)) {
      _entries.remove(c.id);
      _dirty.add(c.id);
      inv.report.add(c.id);
      _invalidateAncestors(c.parent, inv);
    }
  }
}
