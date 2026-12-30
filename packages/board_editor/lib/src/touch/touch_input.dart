part of '../controller.dart';

final class _Hold {
  _Hold(this.pointer, this.start, this.startPage, this.target);

  final int pointer;

  final Vec2 start;

  final Vec2 startPage;

  final NodeId? target;

  HeldDrag? drag;

  bool moved = false;

  bool multiSelected = false;
}

final class _Assist {
  _Assist(this.pointer, this.position, this.downMs, this.target);

  final int pointer;
  Vec2 position;
  final int downMs;
  final NodeId? target;
}

extension _TouchInput on EditorController {
  void _advanceClock(int timeMs) {
    if (timeMs > _nowMs) _nowMs = timeMs.toDouble();
    _fireHolds();
  }

  void _fireHolds() {
    for (final p in _router.dueHolds(_nowMs.floor())) {
      _beginHold(p);
    }
  }

  void _beginHold(int pointer) {
    final t = _contacts.remove(pointer);
    t?.cancel(this);
    setToolOverlay(ToolOverlay.none);
    final start = _router.downPositionOf(pointer) ?? Vec2.zero;
    final startPage = _camera.toPage(start);
    final target = _inkToolArmed
        ? _inkPickAt(startPage)
        : selectableAt(startPage, kind: PointerKind.touch);
    if (_inkToolArmed && target == null) return;
    _fling.clear();
    _hold = _Hold(pointer, start, startPage, target);
    _haptic(HapticKind.menu);
  }

  void _notePointer(PointerInput e, Vec2 page) {
    final k = e.kind;
    final pen = k == PointerKind.stylus || k == PointerKind.eraser;
    if ((e.phase == PointerPhase.down || e.phase == PointerPhase.hover) &&
        k != _lastKind) {
      _lastKind = k;
      _mark(EditorChange.pointerKind);
    }
    if (pen && !_stylusNoted) {
      _stylusNoted = true;
      final next = _settings.copyWith(penOnlyDrawing: true, fingerDraws: false);
      if (next != _settings) {
        _settings = next;
        _mark(EditorChange.settings);
      }
    }
    switch (e.phase) {
      case PointerPhase.down:
        _momentum = null;
        _snapKey = null;
        if (_insert != null) _cancelQuickInsert();
        if (k == PointerKind.touch && !_router.anyDown) {
          _touchCamera = _camera;
          _touchSelection = _selection;
        }
        _setPenTip(null);
      case PointerPhase.hover:
        _setPenTip(_tipAt(e, page));
      case PointerPhase.move:
      case PointerPhase.up:
      case PointerPhase.cancel:
        break;
    }
  }

  PenTipPreview? _tipAt(PointerInput e, Vec2 page) {
    if (_tool is EraserTool || e.kind == PointerKind.eraser) {
      return PenTipPreview(center: page, radius: EraserTool.radiusOf(this));
    }
    if (e.kind != PointerKind.stylus) return null;
    final Tool? pen = switch (_tool.id) {
      'pen' => _tool,
      'select' when _stylusWrites(e, page) => _primedPen(),
      _ => null,
    };
    if (pen is! PenTool) return null;
    return PenTipPreview(center: page, radius: pen.size / 2, color: pen.color);
  }

  PenTool _primedPen() => PenTool()..activate(this, _penArgs());

  void _setPenTip(PenTipPreview? tip) {
    final old = _penTip;
    if (tip == null && old == null) return;
    if (tip != null &&
        old != null &&
        tip.center == old.center &&
        tip.radius == old.radius &&
        tip.color == old.color) {
      return;
    }
    _penTip = tip;
    _mark(EditorChange.overlay);
  }

  void _haptic(HapticKind kind) {
    if (touchDensity) _requests.emit(HapticRequest(kind));
  }

  void _panPointer(PointerInput e, Vec2 delta, Vec2 page) {
    final touch = e.kind == PointerKind.touch;
    switch (e.phase) {
      case PointerPhase.down:
        if (touch) {
          _fling
            ..clear()
            ..add(e.timeMs, e.position);
          if (_inkPickAt(page) != null) _router.allowHold(e.pointer);
        }
        setCursor(CursorKind.grabbing);
      case PointerPhase.move:
        if (delta == Vec2.zero) return;
        camera = _camera.panBy(delta);
        if (touch) _fling.add(e.timeMs, e.position);
        setCursor(CursorKind.grabbing);
      case PointerPhase.up:
        if (touch) {
          _fling.add(e.timeMs, e.position);
          _startMomentum(e.timeMs);
        }
        setCursor(_tool.cursorFor(this, page));
      case PointerPhase.cancel:
      case PointerPhase.hover:
        _fling.clear();
        setCursor(_tool.cursorFor(this, page));
    }
  }

  void _pinchPointer(PointerInput e, PinchStep? s) {
    if (e.phase == PointerPhase.down) _fling.clear();
    if (s != null) {
      camera = _camera
          .zoomAbout(
            s.previousFocal,
            _camera.zoom * (_settings.zoomLocked ? 1 : s.scale),
          )
          .panBy(s.focal - s.previousFocal);
      _fling.add(e.timeMs, s.focal);
    }
    if (e.phase == PointerPhase.up && !_router.pinching) {
      _startMomentum(e.timeMs);
    }
  }

  void _holdPointer(PointerInput e, Vec2 page) {
    final h = _hold;
    if (h == null || h.pointer != e.pointer) return;
    switch (e.phase) {
      case PointerPhase.move:
        if (!h.moved) {
          if ((e.position - h.start).length < touchSlopPx) return;
          h.moved = true;
          final target = h.target;
          if (target != null && !_selection.contains(target)) {
            _setSelection([target]);
          }
          h.drag = HeldDrag.start(this, h.startPage, onNode: target != null);
        }
        _dragEvent = e;
        h.drag?.update(this, e, page);
      case PointerPhase.up:
        _hold = null;
        _assist = null;
        _dragEvent = null;
        final d = h.drag;
        if (d != null) {
          d
            ..update(this, e, page)
            ..end(this);
        } else if (!h.moved && !h.multiSelected) {
          _contextMenu(e, h.startPage, pick: h.target);
        }
      case PointerPhase.cancel:
        _cancelHold();
      case PointerPhase.down:
      case PointerPhase.hover:
        break;
    }
  }

  void _assistPointer(PointerInput e, Vec2 page) {
    switch (e.phase) {
      case PointerPhase.down:
        _assist = _Assist(
          e.pointer,
          e.position,
          e.timeMs,
          selectableAt(page, kind: PointerKind.touch),
        );
        _refreshDrag();
      case PointerPhase.move:
        final a = _assist;
        if (a != null && a.pointer == e.pointer) a.position = e.position;
      case PointerPhase.up:
      case PointerPhase.cancel:
        final a = _assist;
        if (a == null || a.pointer != e.pointer) return;
        _assist = null;
        final h = _hold;
        final t = a.target;
        if (e.phase == PointerPhase.up &&
            h != null &&
            !h.moved &&
            h.target != null &&
            t != null) {
          final ids = _selection.ids.toList();
          if (!ids.contains(h.target)) ids.add(h.target!);
          if (!ids.remove(t)) ids.add(t);
          _setSelection(ids);
          h.multiSelected = true;
        } else {
          _refreshDrag();
        }
      case PointerPhase.hover:
        break;
    }
  }

  void _toolPointer(PointerInput e, Vec2 page, PointerOwner owner) {
    var t = owner == PointerOwner.eraser ? _tools['eraser']! : _tool;
    var keepEdit = false;
    final select = _tools['select'];
    if (e.phase == PointerPhase.down && owner == PointerOwner.tool) {
      if (_textEdit != null &&
          select is SelectTool &&
          SelectTool.onEditedFrame(this, page, e.kind)) {
        t = select;
        keepEdit = true;
      } else if (e.kind == PointerKind.stylus &&
          _tool.id == 'select' &&
          _stylusWrites(e, page)) {
        t = _primedPen();
      }
    }
    _toTool(t, e, page, keepEdit: keepEdit);
    final contact = _contacts[e.pointer];
    switch (e.phase) {
      case PointerPhase.down:
        if (contact == null) return;
        if (isTouchKind(e.kind)) _dragEvent = e;
        if (e.kind == PointerKind.touch &&
            (contact.acceptsHold ||
                (contact == _tool && _inkPickAt(page) != null))) {
          _router.allowHold(e.pointer);
        }
      case PointerPhase.move:
        if (contact != null && isTouchKind(e.kind)) _dragEvent = e;
      case PointerPhase.up:
      case PointerPhase.cancel:
        if (_dragEvent?.pointer == e.pointer) _dragEvent = null;
        _assist = null;
      case PointerPhase.hover:
        break;
    }
  }

  void _fingerTap(int fingers) {
    final cam = _touchCamera;
    final sel = _touchSelection;
    _touchCamera = null;
    _touchSelection = null;
    _momentum = null;
    if (cam != null) camera = cam;
    if (sel != null) _setSelection(sel.ids);
    if (fingers == 2) {
      undo();
    } else if (fingers == 3) {
      redo();
    }
  }

  void _cancelHold() {
    final h = _hold;
    if (h == null) return;
    _hold = null;
    h.drag?.cancel(this);
    setToolOverlay(ToolOverlay.none);
  }

  void _startMomentum(int timeMs) {
    final v = _fling.velocity(timeMs);
    _fling.clear();
    _momentum = v.length >= momentumStopSpeed ? Momentum(v) : null;
  }

  void _glide(double dtMs) {
    final m = _momentum;
    if (m == null) return;
    final d = m.step(dtMs);
    _gliding = true;
    try {
      camera = _camera.panBy(d);
    } finally {
      _gliding = false;
    }
    if (m.isDone && identical(_momentum, m)) _momentum = null;
  }

  Vec2 _edgeVelocity() {
    final e = _dragEvent;
    if (e == null) return Vec2.zero;
    final h = _hold;
    final drags = h != null && h.pointer == e.pointer
        ? h.drag != null
        : (_contacts[e.pointer]?.autoPans ?? false);
    if (!drags) return Vec2.zero;
    double axis(double v, double size) {
      if (size <= 2 * edgePanZonePx) return 0;
      if (v < edgePanZonePx) {
        return edgePanMaxSpeed *
            math.min(1, (edgePanZonePx - v) / edgePanZonePx);
      }
      if (v > size - edgePanZonePx) {
        return -edgePanMaxSpeed *
            math.min(1, (v - size + edgePanZonePx) / edgePanZonePx);
      }
      return 0;
    }

    final p = e.position;
    return Vec2(
      axis(p.x, _viewportSize.x),
      axis(p.y, _viewportSize.y - _obscured),
    );
  }

  void _autoPan(double dtMs) {
    final v = _edgeVelocity();
    if (v == Vec2.zero) return;
    camera = _camera.panBy(v * (dtMs / 1000));
    _refreshDrag();
  }

  void _refreshDrag() {
    final e = _dragEvent;
    if (e == null) return;
    final again = PointerInput(
      pointer: e.pointer,
      phase: PointerPhase.move,
      position: e.position,
      kind: e.kind,
      buttons: e.buttons,
      pressure: e.pressure,
      hasPressure: e.hasPressure,
      altitude: e.altitude,
      azimuth: e.azimuth,
      modifiers: e.modifiers,
      timeMs: math.max(e.timeMs, _nowMs.floor()),
    );
    final page = _camera.toPage(again.position);
    final h = _hold;
    if (h != null && h.pointer == e.pointer) {
      h.drag?.update(this, again, page);
    } else {
      _contacts[e.pointer]?.pointer(this, again, page);
    }
  }
}
