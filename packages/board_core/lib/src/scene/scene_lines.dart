part of 'scene_geometry.dart';

final class StruckLabel {
  const StruckLabel({
    required this.connector,
    required this.label,
    required this.by,
  });

  final NodeId connector;

  final ConnectorLabel label;

  final Set<NodeId> by;

  bool showsWith(bool Function(NodeId id) shown) =>
      shown(connector) && by.any(shown);
}

extension on SceneGeometry {
  bool _namesOutside(ShapeNode n) {
    if (shapes.resolve(n.shape).isWired) return false;
    final g = _shapeGeometry(n);
    final drawing = g.outline.bounds.inflate(-0.01);
    return g.timeline == null && !drawing.contains(g.textBox.center);
  }

  Rect2? _nameBeside(ShapeNode n) {
    if (n.text.isEmpty || !_namesOutside(n)) return null;
    final text = _textLayout(n);
    if (text == null) return null;
    return n.toPage.applyToRect(text.localContentRect).inflate(_nameAir);
  }

  Rect2 _lineBox(ConnectorNode c) => Rect2.fromPoints([
    for (final line in _route(c).path.flatten()) ...line.points,
    _route(c).start,
    _route(c).end,
  ]);

  void _prepareLines(NodeId page) {
    if (!_linePages.add(page)) return;
    for (final n in document.descendantsOf(page)) {
      if (n is ConnectorNode) _lines.insert(n.id, page, _lineBox(n));
    }
  }

  Iterable<NodeId> _linesThrough(NodeId page, Rect2 plate, NodeId self) {
    _prepareLines(page);
    return _lines.query(page, plate).where((id) {
      if (id == self || document.isHidden(id)) return false;
      final n = document.node(id);
      if (n is! ConnectorNode || !n.stroke.isVisible) return false;
      for (final line in _route(n).path.flatten()) {
        final p = line.points;
        for (var i = 1; i < p.length; i++) {
          if (crossesInterior(p[i - 1], p[i], plate)) return true;
        }
      }
      return false;
    });
  }

  void _watchLines(NodeId connector, NodeId page, Rect2 area) {
    final known = _labelWatches[connector];
    _labelWatches[connector] = (
      page: page,
      area: known == null || known.page != page ? area : known.area.union(area),
    );
  }

  void _wakeLabels(_Invalidation inv) {
    if (_linePages.isEmpty) return;
    final moved = <_Watch>[];
    for (final id in inv.report) {
      final page = _lines.pageOf(id);
      if (page != null) moved.add((page: page, area: _lines.boundsOf(id)!));
      final n = document.node(id);
      final now = n is ConnectorNode ? _attachedPage(id) : null;
      if (now == null || !_linePages.contains(now)) {
        if (page != null) _lines.remove(id);
        continue;
      }
      final box = _lineBox(n! as ConnectorNode);
      _lines.insert(id, now, box);
      moved.add((page: now, area: box));
    }
    if (_labelWatches.isEmpty || (moved.isEmpty && !inv.visibility)) return;
    final places = _fewPlaces(moved);
    final woken = [
      for (final MapEntry(key: id, value: w) in _labelWatches.entries)
        if (inv.visibility ||
            places.any((s) => s.page == w.page && s.area.overlaps(w.area)))
          id,
    ];
    for (final id in woken) {
      _labelWatches.remove(id);
      final c = document.node(id);
      if (c == null) continue;
      _entries[id]
        ?..labels = null
        ..ownDone = false
        ..ownFrame = null
        ..ownBounds = null
        ..subtreeDone = false
        ..subtreeBounds = null
        ..subtreeFrame = null;
      _dirty.add(id);
      inv.report.add(id);
      _invalidateAncestors(c.parent, inv);
    }
  }

  List<StruckLabel> _findStruck(NodeId page) {
    final out = <StruckLabel>[];
    for (final c in document.descendantsOf(page).toList()) {
      if (c is! ConnectorNode ||
          c.text.isEmpty && c.textStart.isEmpty && c.textEnd.isEmpty ||
          document.isHidden(c.id)) {
        continue;
      }
      for (final label in _labels(c, _entry(c))) {
        final lines = _linesThrough(page, label.plate, c.id).toList();
        if (lines.isEmpty) continue;
        final by = _paintOrder([
          c.id,
          ...lines,
        ]).skipWhile((id) => id != c.id).skip(1).toSet();
        if (by.isEmpty || _coveredByShape(page, c.id, label.plate)) continue;
        out.add(StruckLabel(connector: c.id, label: label, by: by));
      }
    }
    return List.unmodifiable(out);
  }

  bool _coveredByShape(NodeId page, NodeId connector, Rect2 plate) {
    _prepareSolids(page);
    final on = [
      for (final id in _solids.query(page, plate))
        if (!document.isHidden(id) && _meet(_solids.boundsOf(id)!, plate)) id,
    ];
    return on.isNotEmpty && _paintOrder([connector, ...on]).last != connector;
  }
}

const double _nameAir = 3;

List<_Watch> _fewPlaces(List<_Watch> moved) {
  if (moved.length <= 64) return moved;
  final boxes = <NodeId, Rect2>{};
  for (final m in moved) {
    boxes[m.page] = boxes[m.page]?.union(m.area) ?? m.area;
  }
  return [for (final e in boxes.entries) (page: e.key, area: e.value)];
}
