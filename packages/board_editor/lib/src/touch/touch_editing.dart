part of '../controller.dart';

final class _PendingInsert {
  _PendingInsert(this.request, this.props, this.preview);

  final QuickInsertRequest request;
  final Map<String, Object?> props;
  final ConnectorRoute? preview;
}

extension _TouchEditing on EditorController {
  void _requestQuickInsert(
    Vec2 screen,
    Vec2 page,
    Endpoint? from,
    Map<String, Object?> props,
  ) {
    if (_insert != null) _cancelQuickInsert();
    final request = QuickInsertRequest(
      screenPosition: screen,
      pagePosition: page,
      from: from,
    );
    ConnectorRoute? preview;
    if (from != null) {
      final to = FreeEndpoint(page);
      preview = previewRoute(
        this,
        from,
        to,
        connectorProps(from, to, extra: props),
      );
    }
    _insert = _PendingInsert(request, Map.unmodifiable(props), preview);
    _mark(EditorChange.overlay);
    _requests.emit(request);
  }

  Endpoint _liveEnd(Endpoint from) => switch (from) {
    BoundEndpoint(:final node) when !document.contains(node) => FreeEndpoint(
      endpointHint(this, from),
    ),
    _ => from,
  };

  NodeId? _completeQuickInsert(String shapeId) {
    final p = _insert;
    if (p == null) return null;
    _insert = null;
    _mark(EditorChange.overlay);
    if (_textEdit != null) commitTextEdit();
    final def = shapes.resolve(shapeId);
    final at = p.request.pagePosition;
    final ops = <Op>[];
    final layer = _ensureLayer(ops);
    final id = newId();
    final box = Rect2.fromCenter(at, def.defaultWidth, def.defaultHeight);
    final props = shapeProps(
      shapeId,
      box,
      parent: homeFor(box, ops, shape: shapeId),
    );
    ops.add(CreateOp(id, NodeKind.shape, Props(props)));
    final from = p.request.from;
    if (from != null) {
      final start = _liveEnd(from);
      final shape = Node.decode(id, NodeKind.shape, Props(props)) as BoxedNode;
      final box = Rect2.fromLTWH(shape.x, shape.y, shape.w, shape.h);
      final hint = endpointHint(this, start);
      final facing = Vec2(
        hint.x.clamp(box.left, box.right).toDouble(),
        hint.y.clamp(box.top, box.bottom).toDouble(),
      );
      final end = endAtSide(this, shape, facing);
      ops.add(
        CreateOp(
          newId(exclude: {id}),
          NodeKind.connector,
          Props(
            connectorProps(
              start,
              end,
              parent: homeForLine(
                start,
                end,
                ops,
                parents: {id: shape.parent ?? layer},
              ),
              extra: p.props,
              target: shape,
            ),
          ),
        ),
      );
    }
    apply(ops, label: 'Add ${def.name}');
    _setSelection([id]);
    _bringSymbolToHand(
      id,
      beside: switch (from) {
        BoundEndpoint(:final node) => scene.boundsOf(node),
        _ => null,
      },
    );
    return id;
  }

  void _cancelQuickInsert() {
    final p = _insert;
    if (p == null) return;
    _insert = null;
    _mark(EditorChange.overlay);
    final from = p.request.from;
    if (from == null) return;
    insertConnector(
      _liveEnd(from),
      FreeEndpoint(p.request.pagePosition),
      props: p.props,
    );
  }

  void _fitTextEdit({required bool zoom}) {
    final s = _textEdit;
    if (s == null) return;
    final touch = touchDensity;
    if (!touch && _obscured <= 0) return;
    var cam = _camera;
    final fs = s.style.fontSize;
    if (zoom &&
        touch &&
        !_settings.zoomLocked &&
        fs > 0 &&
        fs * cam.zoom < textEditMinPx) {
      cam = cam.zoomAbout(cam.toScreen(s.box.center), textEditZoomPx / fs);
    }
    if (touch) cam = _stepBack(s, cam);
    final r = _rotatedBounds(s.box, s.rotation);
    final a = cam.toScreen(r.topLeft), b = cam.toScreen(r.bottomRight);
    const m = textEditMarginPx;
    final right = _viewportSize.x - m;
    final bottom = _viewportSize.y - _obscured - m;
    if (right <= m || bottom <= m) return;
    double shift(double lo, double hi, double vlo, double vhi) {
      if (hi - lo > vhi - vlo || lo < vlo) return vlo - lo;
      if (hi > vhi) return vhi - hi;
      return 0;
    }

    var dy = shift(a.y, b.y, m, bottom);
    final top = math.min(math.max(m, _stripInsets.top), bottom);
    if (_obscured > 0 && b.y - a.y > bottom - top - 1e-6) {
      dy = switch (s.rotation == 0 ? s.verticalAlign : VAlign.middle) {
        VAlign.top => top - a.y,
        VAlign.middle => (top + bottom) / 2 - (a.y + b.y) / 2,
        VAlign.bottom => bottom - b.y,
      };
    }
    cam = cam.panBy(Vec2(shift(a.x, b.x, m, right), dy));
    if (cam == _camera) return;
    _editBefore ??= _camera;
    _fitting = true;
    try {
      camera = cam;
    } finally {
      _fitting = false;
    }
  }

  Camera _stepBack(TextEditSession s, Camera cam) {
    if (_obscured <= 0 && _editZoom == null) return cam;
    if (_settings.zoomLocked || _editMoved) return cam;
    final from = _editZoom ?? cam.zoom;
    final height = _rotatedBounds(s.box, s.rotation).height;
    final top = math.max(textEditMarginPx, _stripInsets.top);
    final room = _viewportSize.y - _obscured - textEditMarginPx - top;
    if (height <= 0 || room <= 0 || s.style.fontSize <= 0) return cam;
    final zoom = math.min(
      from,
      math.max(room / height, textEditMinPx / s.style.fontSize),
    );
    if ((zoom - cam.zoom).abs() < 1e-9) return cam;
    _editZoom = from;
    return cam.zoomAbout(cam.toScreen(s.box.center), zoom);
  }

  void _restoreEditCamera() {
    final before = _editBefore;
    final moved = _editMoved;
    _editBefore = null;
    _editZoom = null;
    _editMoved = false;
    if (before == null || moved) return;
    _fitting = true;
    try {
      camera = before;
    } finally {
      _fitting = false;
    }
  }

  static Rect2 _rotatedBounds(Rect2 box, double degrees) {
    final t = degrees * math.pi / 180;
    final c = math.cos(t).abs(), s = math.sin(t).abs();
    final hw = box.width / 2, hh = box.height / 2;
    return Rect2.fromCenter(
      box.center,
      2 * (hw * c + hh * s),
      2 * (hw * s + hh * c),
    );
  }
}
