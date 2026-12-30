part of 'scene_geometry.dart';

const double _solidLeast = 32;

typedef _Watch = ({NodeId page, Rect2 area});

extension on SceneGeometry {
  Rect2? _solidBox(Node? n) {
    if (n is! ShapeNode && n is! ImageNode) return null;
    final b = n! as BoxedNode;
    final box = b.toPage.applyToRect(NodeBox(b.toPage, b.w, b.h).local);
    final finite =
        box.left.isFinite &&
        box.top.isFinite &&
        box.right.isFinite &&
        box.bottom.isFinite;
    return finite ? box : null;
  }

  void _prepareSolids(NodeId page) {
    if (!_solidPages.add(page)) return;
    for (final n in document.descendantsOf(page)) {
      final box = _solidBox(n);
      if (box != null) _solids.insert(n.id, page, box);
    }
  }

  void _trackSolid(NodeId id, _Invalidation inv) {
    if (_solidPages.isEmpty) return;
    final page = _solids.pageOf(id);
    if (page != null) inv.solids.add((page: page, area: _solids.boundsOf(id)!));
    final box = _solidBox(document.node(id));
    final now = box == null ? null : _attachedPage(id);
    if (now == null || !_solidPages.contains(now)) {
      _solids.remove(id);
      return;
    }
    _solids.insert(id, now, box!);
    inv.solids.add((page: now, area: box));
  }

  void _wakeWatchers(_Invalidation inv) {
    if (_watches.isEmpty || (inv.solids.isEmpty && !inv.visibility)) return;
    final moved = _fewPlaces(inv.solids);
    final woken = [
      for (final MapEntry(key: id, value: w) in _watches.entries)
        if (inv.visibility ||
            moved.any((s) => s.page == w.page && s.area.overlaps(w.area)))
          id,
    ];
    for (final id in woken) {
      _watches.remove(id);
      final c = document.node(id);
      if (c == null) continue;
      _entries.remove(id);
      _dirty.add(id);
      inv.report.add(id);
      _invalidateAncestors(c.parent, inv);
    }
  }

  void _watch(NodeId connector, NodeId page, Rect2 area) {
    final known = _watches[connector];
    _watches[connector] = (
      page: page,
      area: known == null || known.page != page ? area : known.area.union(area),
    );
  }

  List<Rect2> _endBoxes(Endpoint from, Endpoint to) => [
    for (final e in [from, to])
      switch (e) {
        FreeEndpoint(:final point) => Rect2.fromPoints([point]),
        BoundEndpoint(:final node, :final fallback) =>
          _solidBox(document.node(node)) ?? Rect2.fromPoints([fallback]),
      },
  ];

  List<Rect2> _obstaclesIn(
    NodeId page,
    Rect2 area,
    Endpoint from,
    Endpoint to, {
    void Function(Rect2 area)? looked,
  }) {
    _prepareSolids(page);
    looked?.call(area);
    final ends = _endBoxes(from, to);
    final joined = {
      for (final e in [from, to])
        if (e case BoundEndpoint(:final node)) node,
    };
    final out = <Rect2>[];
    for (final id in _solids.query(page, area)) {
      if (joined.contains(id)) continue;
      final box = _solids.boundsOf(id)!;
      if (box.width < _solidLeast && box.height < _solidLeast) continue;
      if (ends.any((e) => _meet(box, e))) continue;
      final n = document.node(id);
      if (n is ShapeNode) {
        final def = shapes.resolve(n.shape);
        if (def.isContainer ||
            def.styleRole == StyleRole.container ||
            def.styleRole == StyleRole.text ||
            _shapeGeometry(n).timeline != null) {
          continue;
        }
      }
      if (document.isHidden(id)) continue;
      looked?.call(box);
      if (_holdsOthers(page, id, box)) continue;
      out.add(box);
    }
    return out;
  }

  bool _holdsOthers(NodeId page, NodeId id, Rect2 box) {
    for (final other in _solids.query(page, box, fullyContained: true)) {
      if (other == id || document.isHidden(other)) continue;
      final n = document.node(other);
      if (n is ShapeNode &&
          shapes.resolve(n.shape).styleRole == StyleRole.text) {
        continue;
      }
      final b = _solids.boundsOf(other)!;
      if (b != box) return true;
    }
    return false;
  }

  Rect2? _titleRect(ShapeNode n) {
    final r = n.text.isEmpty || n.rotation != 0
        ? null
        : _textLayout(n)?.localContentRect;
    return r == null
        ? null
        : Rect2.fromLTWH(
            n.box.left + r.left,
            n.box.top + r.top,
            r.width,
            r.height,
          );
  }

  bool _clearForLabel(NodeId page, Rect2 plate, Endpoint from, Endpoint to) {
    _prepareSolids(page);
    final ends = _endBoxes(from, to);
    for (final id in _solids.query(page, plate)) {
      final n = document.node(id);
      if (document.isHidden(id)) continue;
      if (n is ShapeNode && _shapeGeometry(n).timeline != null) continue;
      final box = _solids.boundsOf(id)!;
      if (!_meet(box, plate)) continue;
      if (box.containsRect(plate) && ends.any(box.containsRect)) {
        if (n is! ShapeNode) continue;
        final title = _titleRect(n);
        if (title != null && _meet(title, plate)) return false;
        continue;
      }
      return false;
    }
    return true;
  }
}

bool _meet(Rect2 a, Rect2 b) =>
    a.left < b.right &&
    b.left < a.right &&
    a.top < b.bottom &&
    b.top < a.bottom;
