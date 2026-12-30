part of '../controller.dart';

final class _AddPress {
  _AddPress(this.pointer, this.start);

  final int pointer;

  final Vec2 start;
}

typedef _StripBefore = ({PageStrip? strip, NodeId page});

extension NotebookEditing on EditorController {
  PageStrip? get strip {
    final s = _allSheets();
    return s.contains(_pageId) ? s : null;
  }

  Vec2? stripOffsetOf(NodeId pageId) => strip?.offsetBetween(_pageId, pageId);

  bool get offersNewSheet => _offersNewSheet;
  set offersNewSheet(bool value) {
    if (value == _offersNewSheet) return;
    _offersNewSheet = value;
    _batched(() => _mark(EditorChange.camera));
  }

  double get addZoneShown {
    final s = strip;
    if (s == null || s.isEmpty || !_offersNewSheet) return 0;
    if (!_viewportKnown) return 1;
    final bottom = _camera
        .toScreen(Vec2(0, s.addZone.bottom) - s.entryOf(_pageId)!.origin)
        .y;
    final over = bottom - (_viewportSize.y - _stripInsets.bottom);
    return (1 - over / _addZoneFadePx).clamp(0.0, 1.0);
  }

  static const double _addZoneFadePx = 24;

  int get pageIndex => document.pages.indexWhere((p) => p.id == _pageId);

  int get pageCount => document.pages.length;

  Rect2? get paperRect => switch (document.node(_pageId)) {
    final PageNode p => p.paperRect,
    _ => null,
  };

  StripInsets get stripInsets => _stripInsets;
  set stripInsets(StripInsets value) {
    final to = value.sanitized;
    final from = _stripInsets;
    if (to == from) return;
    final s = strip;
    if (!_viewportKnown || s == null) {
      _stripInsets = to;
      if (!_viewportKnown) return;
      if (_textEdit != null) _batched(() => _fitTextEdit(zoom: false));
      return;
    }
    final zone = addZoneShown;
    _stripInsets = to;
    if (_openedCamera != null && _camera == _openedCamera) {
      _batched(_openSheet);
      return;
    }
    _batched(() {
      final next = reinsetStripCamera(
        _camera,
        s,
        s.entryOf(_pageId)!.origin,
        _viewportSize,
        from: from,
        to: to,
      );
      final moved = next != _camera;
      _camera = next;
      if (moved || addZoneShown != zone) _mark(EditorChange.camera);
      _fitTextEdit(zoom: false);
    });
  }

  void showPage(NodeId pageId, {bool fit = false}) {
    if (document.node(pageId) is! PageNode) {
      throw ArgumentError.value(pageId, 'pageId', 'is not a page');
    }
    _batched(() {
      final target = _allSheets().entryOf(pageId);
      if (target == null) {
        this.pageId = pageId;
        return;
      }
      final keepX = !fit && strip != null;
      this.pageId = pageId;
      final zoom = fit
          ? readingZoom(target.frame.width, _viewportSize)
          : _camera.zoom;
      camera = sheetTopCamera(
        target.frame.size,
        _viewportSize,
        zoom,
        originX: keepX ? _camera.origin.x : null,
        insets: _stripInsets,
      );
      _viewMoved = false;
    });
  }

  void fitWidth() {
    final paper = paperRect;
    if (paper == null) return;
    _batched(() {
      final z = fitWidthZoom(paper.width, _viewportSize);
      final shift = (_stripInsets.top - _stripInsets.bottom) / 2;
      final mid = visibleCenter.y + shift / _camera.zoom;
      camera = Camera(
        origin: Vec2(
          paper.width / 2 - _viewportSize.x / z / 2,
          mid - _viewportSize.y / z / 2 - shift / z,
        ),
        zoom: z,
      );
      _viewMoved = false;
    });
  }

  void fitPage() {
    final paper = paperRect;
    if (paper == null) return;
    _batched(() {
      final top = _stripInsets.top;
      final room = _viewportSize.y - top - _stripInsets.bottom;
      final fit = Camera.fit(
        paper,
        Vec2(_viewportSize.x, room),
        padding: stripMarginPx,
        maxZoom: stripMaxZoom,
      );
      camera = Camera(
        origin: Vec2(fit.origin.x, fit.origin.y - top / fit.zoom),
        zoom: fit.zoom,
      );
      _viewMoved = false;
    });
  }
}

extension _StripInternals on EditorController {
  PageStrip _allSheets() => _sheetCache ??= PageStrip.of(document);

  Camera _constrainCamera(Camera c, {Camera? previous}) {
    final s = strip;
    if (s == null) return c;
    return constrainStripCamera(
      c,
      s,
      s.entryOf(_pageId)!.origin,
      _viewportSize,
      previous: previous,
      insets: _stripInsets,
    );
  }

  Vec2? _offsetTo(NodeId id) => _allSheets().offsetBetween(_pageId, id);

  void _shiftCameras(Vec2 offset) {
    Camera shift(Camera c) => Camera(origin: c.origin - offset, zoom: c.zoom);
    _camera = shift(_camera);
    if (_touchCamera case final t?) _touchCamera = shift(t);
    if (_viewBeforePan case final v?) _viewBeforePan = shift(v);
    if (_scaleStart case final s?) {
      _scaleStart = (camera: shift(s.camera), focal: s.focal);
    }
    if (_editBefore case final b?) _editBefore = shift(b);
    if (_lastPointerPage case final p?) _lastPointerPage = p - offset;
    _penTip = null;
  }

  void _switchSheet(NodeId id) {
    final offset = _offsetTo(id);
    if (offset == null || id == _pageId) return;
    if (_textEdit != null) commitTextEdit();
    if (_insert != null) _cancelQuickInsert();
    _pageId = id;
    _layerId = _defaultLayer(id);
    _selection = Selection.empty;
    _enteredGroup = null;
    _hovered = null;
    _shiftCameras(offset);
    _mark(EditorChange.page | EditorChange.selection | EditorChange.camera);
  }

  PointerOwner _stripPress(PointerInput e, PointerOwner owner) {
    final s = strip;
    if (s == null) return owner;
    if (owner != PointerOwner.tool &&
        owner != PointerOwner.eraser &&
        owner != PointerOwner.contextMenu) {
      return owner;
    }
    if (_contacts.isNotEmpty || _hold != null) return owner;
    final at = _camera.toPage(e.position) + s.entryOf(_pageId)!.origin;
    final hit = s.entryAt(at);
    if (hit != null) {
      _switchSheet(hit.pageId);
      return owner;
    }
    if (owner == PointerOwner.contextMenu) return owner;
    _router.takeOver(e.pointer, PointerOwner.pan);
    if (s.inAddZone(at) && addZoneShown > 0.5) {
      _addPress = _AddPress(e.pointer, e.position);
    }
    return PointerOwner.pan;
  }

  void _stripRelease(PointerInput e, PointerOwner owner) {
    final a = _addPress;
    if (a == null || a.pointer != e.pointer) return;
    _addPress = null;
    if (e.phase != PointerPhase.up || owner != PointerOwner.pan) return;
    if ((e.position - a.start).length >= touchSlopPx) return;
    final s = strip;
    if (s == null) return;
    _momentum = null;
    _switchSheet(s.entries.last.pageId);
    run('page.add');
  }

  void _followView() {
    final s = strip;
    if (s == null) {
      _viewMoved = false;
      return;
    }
    if (_selection.isNotEmpty ||
        isBusy ||
        _router.anyDown ||
        _textEdit != null ||
        _scaleStart != null ||
        _insert != null) {
      return;
    }
    _viewMoved = false;
    final hit = s.entryAt(visibleCenter + s.entryOf(_pageId)!.origin);
    if (hit != null && hit.pageId != _pageId) _switchSheet(hit.pageId);
  }

  void _stripViewportChanged() {
    final first = !_viewportKnown;
    _viewportKnown = true;
    final s = strip;
    if (s == null) return;
    if (first && _camera == const Camera()) {
      _openSheet();
      return;
    }
    _camera = _constrainCamera(_camera);
  }

  void _openSheet() {
    showPage(_pageId, fit: true);
    final height = openingHeight;
    if (height == null) return;
    final room =
        _viewportSize.y -
        _stripInsets.top -
        _stripInsets.bottom -
        2 * stripMarginPx;
    final zoom = math.max(1.0, room) / height;
    if (zoom < _camera.zoom) {
      camera = sheetTopCamera(
        paperRect!.size,
        _viewportSize,
        zoom,
        insets: _stripInsets,
      );
      _viewMoved = false;
    }
    _openedCamera = _camera;
  }

  _StripBefore? _stripBeforeChange(DocumentChange change) {
    final cs = change.changes;
    final touched =
        cs.created.values.any((n) => n is PageNode) ||
        cs.updated.keys.any((id) => document.node(id) is PageNode) ||
        cs.deleted.values.any((n) => n is PageNode);
    if (!touched) return null;
    final old = _sheetCache;
    _sheetCache = null;
    return (strip: old, page: _pageId);
  }

  int _stripAfterChange(_StripBefore before) {
    var bits = 0;
    final old = before.strip;
    final gone =
        document.node(before.page) is! PageNode ||
        !document.isAttached(before.page);
    if (gone && old != null && old.contains(before.page)) {
      final now = _allSheets();
      final i = old.entryOf(before.page)!.index;
      final candidates = [
        for (var k = i - 1; k >= 0; k--) old.entries[k],
        for (var k = i + 1; k < old.length; k++) old.entries[k],
      ];
      for (final e in candidates) {
        if (!now.contains(e.pageId)) continue;
        _shiftCameras(old.offsetBetween(before.page, e.pageId)!);
        _pageId = e.pageId;
        _layerId = _defaultLayer(_pageId);
        _enteredGroup = null;
        _hovered = null;
        bits |= EditorChange.page.bits | EditorChange.camera.bits;
        break;
      }
    }
    if (strip != null) {
      final c = _constrainCamera(_camera);
      if (c != _camera) {
        _camera = c;
        bits |= EditorChange.camera.bits;
      }
    }
    return bits;
  }
}
