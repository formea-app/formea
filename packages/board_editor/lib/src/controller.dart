library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'assets.dart';
import 'camera.dart';
import 'clipboard.dart';
import 'commands/command.dart';
import 'commands/standard_commands.dart';
import 'cursor.dart';
import 'edit/contents.dart';
import 'edit/messages.dart';
import 'edit/structure.dart';
import 'edit/style.dart';
import 'edit/transform_plan.dart';
import 'edit/tree.dart';
import 'events.dart';
import 'handles.dart';
import 'input.dart';
import 'momentum.dart';
import 'notebook/page_strip.dart';
import 'notebook/strip_camera.dart';
import 'overlay.dart';
import 'placement.dart';
import 'pointer_router.dart';
import 'profile.dart';
import 'selection.dart';
import 'settings.dart';
import 'snapping.dart';
import 'text_edit.dart';
import 'tools/attach.dart';
import 'tools/connector_tool.dart';
import 'tools/eraser_tool.dart';
import 'tools/hand_tool.dart';
import 'tools/pen_tool.dart';
import 'tools/pointer_tool.dart';
import 'tools/select_tool.dart';
import 'tools/shape_tool.dart';
import 'tools/text_tool.dart';
import 'tools/tool.dart';
import 'tools/wire.dart';
import 'touch.dart';

part 'gesture.dart';
part 'reveal.dart';
part 'touch/reach.dart';
part 'touch/symbol_view.dart';
part 'touch/touch_input.dart';
part 'touch/touch_editing.dart';
part 'notebook/strip_editing.dart';

const double quickConnectGap = 80;

const double duplicateOffset = 16;

const Map<String, Vec2> quickConnectSides = {
  'n': Vec2(0, -1),
  'e': Vec2(1, 0),
  's': Vec2(0, 1),
  'w': Vec2(-1, 0),
};

final class EditorController {
  EditorController({
    required this.document,
    required this.shapes,
    TextMeasurer? textMeasurer,
    ConnectorRouter? router,
    AssetStore? assets,
    IdGenerator? ids,
    EditorSettings? settings,
    ProfileSpec? profile,
    ShortcutTable? shortcuts,
  }) : scene = SceneGeometry(
         document,
         shapes,
         textMeasurer: textMeasurer ?? const FakeTextMeasurer(),
         router: router ?? const StandardConnectorRouter(),
       ),
       history = History(document),
       assets = assets ?? MemoryAssetStore(),
       ids = ids ?? RandomIdGenerator(),
       commands = CommandRegistry(),
       shortcuts = shortcuts ?? ShortcutTable.standard,
       _profile = profile ?? ProfileSpec.of(document.root.profile),
       _pageId = document.pages.first.id {
    _layerId = _defaultLayer(_pageId);
    final page = document.node(_pageId)! as PageNode;
    _settings =
        settings ??
        EditorSettings(
          showGrid: page.grid != GridKind.none,
          snapToGrid: page.snap,
        );
    for (final t in <Tool>[
      SelectTool(),
      HandTool(),
      ShapeTool(),
      ConnectorTool(),
      TextTool(),
      PenTool(),
      EraserTool(),
      PointerTool(),
    ]) {
      _tools[t.id] = t;
    }
    registerStandardCommands(commands);
    _unlisteners
      ..add(document.changes.listen(_onDocumentChange))
      ..add(
        history.dropped.listen((d) => _requests.emit(HistoryNoticeRequest(d))),
      );
    final first = _tools[_profile.defaultTool] ?? _tools['select']!;
    _tool = first;
    _toolArgs = _argsFor(first.id, const {});
    first.activate(this, _toolArgs);
  }

  final Document document;

  final History history;

  final SceneGeometry scene;

  final ShapeRegistry shapes;

  final AssetStore assets;

  final CommandRegistry commands;

  final ShortcutTable shortcuts;

  final IdGenerator ids;

  final Map<String, Tool> _tools = {};
  late Tool _tool;
  Map<String, Object?> _toolArgs = const {};

  ({String id, Map<String, Object?> args})? _lastTool;
  late EditorSettings _settings;
  ProfileSpec _profile;
  NodeId _pageId;
  NodeId? _layerId;
  Camera _camera = const Camera();
  Vec2 _viewportSize = const Vec2(1024, 768);
  Selection _selection = Selection.empty;
  NodeId? _enteredGroup;
  NodeId? _hovered;
  ToolOverlay _toolOverlay = ToolOverlay.none;
  OverlayState? _overlay;
  CursorKind _cursor = CursorKind.basic;
  TextEditSession? _textEdit;
  GestureTx? _textTx;

  final Emitter<EditorChange> _changes = Emitter<EditorChange>();
  final Emitter<EditorRequest> _requests = Emitter<EditorRequest>();
  final List<void Function()> _unlisteners = [];
  final PointerRouter _router = PointerRouter();

  final Map<int, List<PointerInput>> _waiting = {};
  final Map<int, Tool> _contacts = {};
  ({Camera camera, Vec2 focal})? _scaleStart;
  bool _spaceHeld = false;
  int _batch = 0;
  int _pending = 0;
  int _gestureSeq = 0;
  bool _disposed = false;
  Vec2? _lastPointerPage;
  ClipboardPayload? _pasteSource;

  int _pasteCount = -1;

  PointerKind _lastKind = PointerKind.mouse;
  bool _stylusNoted = false;

  double _nowMs = 0;
  _Hold? _hold;
  _Assist? _assist;
  final FlingSampler _fling = FlingSampler();
  Momentum? _momentum;

  bool _gliding = false;

  bool _fitting = false;

  PointerInput? _dragEvent;
  Camera? _touchCamera;

  Camera? _viewBeforePan;
  Selection? _touchSelection;
  Object? _snapKey;
  _PendingInsert? _insert;
  double _obscured = 0;
  Camera? _editBefore;
  bool _editMoved = false;

  double? _editZoom;
  PenTipPreview? _penTip;

  PageStrip? _sheetCache;
  bool _viewportKnown = false;
  StripInsets _stripInsets = StripInsets.zero;
  bool _offersNewSheet = true;

  double? openingHeight;

  Camera? _openedCamera;

  bool _viewMoved = false;
  _AddPress? _addPress;

  NodeId get pageId => _pageId;
  set pageId(NodeId id) {
    if (document.node(id) is! PageNode) {
      throw ArgumentError.value(id, 'id', 'is not a page');
    }
    if (id == _pageId) return;
    _batched(() {
      final wasSheet = strip != null;
      final offset = _offsetTo(id);
      _endInteractions();
      _pageId = id;
      _layerId = _defaultLayer(id);
      _selection = Selection.empty;
      _enteredGroup = null;
      _hovered = null;
      _mark(EditorChange.page | EditorChange.selection);
      if (offset != null) {
        _shiftCameras(offset);
        _mark(EditorChange.camera);
      } else if (paperRect case final paper? when !wasSheet) {
        camera = sheetTopCamera(
          paper.size,
          _viewportSize,
          readingZoom(paper.width, _viewportSize),
          insets: _stripInsets,
        );
      }
    });
  }

  NodeId get activeLayerId => _layerId ?? _pageId;
  set activeLayerId(NodeId id) {
    final n = document.node(id);
    if (n is! LayerNode || n.parent != _pageId) {
      throw ArgumentError.value(id, 'id', 'is not a layer of the page');
    }
    if (id == _layerId) return;
    _batched(() {
      _layerId = id;
      _mark(EditorChange.page);
    });
  }

  Camera get camera => _camera;
  set camera(Camera c) {
    final next = _constrainCamera(c, previous: _camera);
    if (next == _camera) return;
    _batched(() {
      if (!_gliding) _momentum = null;
      if (_textEdit != null && !_fitting) _editMoved = true;
      _camera = next;
      _viewMoved = true;
      _mark(EditorChange.camera);
    });
  }

  Vec2 get viewportSize => _viewportSize;
  set viewportSize(Vec2 size) {
    if (size == _viewportSize) {
      if (!_viewportKnown) _batched(_stripViewportChanged);
      return;
    }
    _batched(() {
      _viewportSize = size;
      _mark(EditorChange.camera);
      _stripViewportChanged();
      _fitTextEdit(zoom: false);
    });
  }

  Rect2 get visibleRect => _camera.visibleRect(_viewportSize);

  Vec2 get visibleCenter => visibleRect.center;

  double get pixel => 1 / _camera.zoom;

  Selection get selection => _selection;

  void select(Iterable<NodeId> ids) => _batched(() => _setSelection(ids));

  void clearSelection() => _batched(() => _setSelection(const []));

  NodeId? get enteredGroup => _enteredGroup;
  set enteredGroup(NodeId? id) {
    if (id != null && document.node(id) is! GroupNode) return;
    if (id == _enteredGroup) return;
    _batched(() {
      _enteredGroup = id;
      _mark(EditorChange.selection);
    });
  }

  String get toolId => _tool.id;

  Tool get tool => _tool;

  Map<String, Object?> get toolArgs => _toolArgs;

  Map<String, Tool> get tools => Map.unmodifiable(_tools);

  void registerTool(Tool t) => _tools[t.id] = t;

  void setTool(String id, {Map<String, Object?> args = const {}}) {
    final next = _tools[id];
    if (next == null) throw ArgumentError.value(id, 'id', 'unknown tool');
    _batched(() {
      _endInteractions();
      _tool.deactivate(this);
      _toolOverlay = ToolOverlay.none;
      if (id != _tool.id ||
          args[SelectTool.lassoArg] != _toolArgs[SelectTool.lassoArg]) {
        if (_tool is! PointerTool) {
          _lastTool = (id: _tool.id, args: _toolArgs);
        }
      }
      _tool = next;
      if (id == 'pen') {
        updateSettings(
          (s) => s.copyWith(ink: s.ink.remembering(args, _profile.inkDefaults)),
        );
      }
      _toolArgs = _argsFor(id, args);
      _setPenTip(null);
      next.activate(this, _toolArgs);
      _cursor = CursorKind.basic;
      _mark(EditorChange.tool);
    });
  }

  void stylusAction(StylusAction action) {
    if (isBusy) return;
    switch (action) {
      case StylusAction.swapEraser:
        _tool.id == 'eraser' ? _takeLastTool() : setTool('eraser');
      case StylusAction.lastTool:
        _takeLastTool();
      case StylusAction.palette:
        if (_tool.id != 'pen') setTool('pen');
        _requests.emit(const PenPaletteRequest());
    }
  }

  void _takeLastTool() {
    final last = _lastTool;
    last == null || last.id == 'pen'
        ? setTool('pen')
        : setTool(last.id, args: last.args);
  }

  Map<String, Object?> _argsFor(String id, Map<String, Object?> args) =>
      id == 'pen' ? _penArgs(args) : Map.unmodifiable(args);

  Map<String, Object?> _penArgs([Map<String, Object?> asked = const {}]) {
    final ink = _settings.ink.resolve(_profile.inkDefaults, asked: asked);
    return Map.unmodifiable({
      'brush': ink.brush.id,
      'color': ink.color.toHex(),
      'size': ink.size,
    });
  }

  EditorSettings get settings => _settings;

  void updateSettings(EditorSettings Function(EditorSettings s) update) {
    final next = update(_settings);
    if (next == _settings) return;
    _batched(() {
      final rearm =
          next.ink != _settings.ink && _tool is PenTool && !_tool.isBusy;
      _settings = next;
      if (rearm) {
        _toolArgs = _penArgs();
        _tool.activate(this, _toolArgs);
        _mark(EditorChange.tool);
      }
      _mark(EditorChange.settings);
    });
  }

  ProfileSpec get profile => _profile;

  void setProfile(BoardProfile profile) => _batched(() {
    _profile = ProfileSpec.of(profile);
    if (document.root.profile != profile) {
      apply([
        UpdateOp(NodeId.root, {K.profile: profile.id}),
      ], label: 'Change profile');
    }
    _mark(EditorChange.settings | EditorChange.tool);
  });

  OverlayState get overlay => _overlay ??= _computeOverlay();

  TextEditSession? get textEdit => _textEdit;

  GestureTx? get textEditGesture => _textTx;

  CursorKind get cursor => _cursor;

  NodeId? get hovered => _hovered;

  Emitter<EditorChange> get changes => _changes;

  Emitter<EditorRequest> get requests => _requests;

  void pointer(PointerInput event) {
    if (_disposed) return;
    _batched(() {
      _advanceClock(event.timeMs);
      final now = _nowMs.floor();
      final e = event.timeMs < now ? event.copyWith(timeMs: now) : event;
      final viewBefore = _camera;
      var page = _camera.toPage(e.position);
      _lastPointerPage = page;
      _notePointer(e, page);
      final route = _router.route(
        e,
        RouterContext(
          toolId: _tool.id,
          penOnlyDrawing: _settings.penOnlyDrawing,
          spaceHeld: _spaceHeld,
          fingerDraws: _settings.fingerDraws,
          assistable: _contacts.values.any((t) => t.acceptsAssist),
          restHand: _settings.restHand,
        ),
      );
      var owner = route.owner;
      for (final p in route.cancelPointers) {
        if (_hold?.pointer == p) {
          _cancelHold();
          continue;
        }
        final t = _contacts.remove(p);
        t?.cancel(this);
        if (t != null) setToolOverlay(ToolOverlay.none);
      }
      if (route.cancelPointers.isNotEmpty) {
        _assist = null;
        _dragEvent = null;
      }
      final view = _viewBeforePan;
      if (route.restoresView && view != null) {
        camera = view;
        _fling.clear();
        page = _lastPointerPage = _camera.toPage(e.position);
      }
      if (route.begins) {
        for (final was
            in _waiting.remove(e.pointer) ?? const <PointerInput>[]) {
          if (was.phase == PointerPhase.down) owner = _stripPress(was, owner);
          final at = _camera.toPage(was.position);
          if (owner == PointerOwner.pan) {
            _panPointer(was, Vec2.zero, at);
          } else {
            _toolPointer(was, at, owner);
          }
        }
        page = _lastPointerPage = _camera.toPage(e.position);
      } else if (owner != PointerOwner.waiting) {
        _waiting.remove(e.pointer);
      }
      if (e.phase == PointerPhase.down) {
        owner = _stripPress(e, owner);
        page = _lastPointerPage = _camera.toPage(e.position);
      }
      switch (owner) {
        case PointerOwner.waiting:
          (_waiting[e.pointer] ??= []).add(e);
        case PointerOwner.pan:
          _panPointer(e, route.panDelta, page);
        case PointerOwner.pinch:
          _pinchPointer(e, route.pinch);
        case PointerOwner.contextMenu:
          if (e.phase == PointerPhase.down) _contextMenu(e, page);
        case PointerOwner.hold:
          _holdPointer(e, page);
        case PointerOwner.assist:
          _assistPointer(e, page);
        case PointerOwner.none:
          break;
        case PointerOwner.tool:
        case PointerOwner.eraser:
          _toolPointer(e, page, owner);
      }
      if (e.phase == PointerPhase.up || e.phase == PointerPhase.cancel) {
        _stripRelease(e, owner);
      }
      if (route.fingerTap != 0) _fingerTap(route.fingerTap);
      if (_router.takeHandSeen() && !_settings.restHand) {
        _requests.emit(const RestHandRequest());
      }
      _viewBeforePan = _router.navigating ? _viewBeforePan ?? viewBefore : null;
    });
  }

  void _toTool(Tool t, PointerInput e, Vec2 page, {bool keepEdit = false}) {
    switch (e.phase) {
      case PointerPhase.hover:
        t.pointer(this, e, page);
        setCursor(t.cursorFor(this, page));
      case PointerPhase.down:
        if (_contacts.isNotEmpty) return;
        if (_textEdit != null && !keepEdit) commitTextEdit();
        _contacts[e.pointer] = t;
        t.pointer(this, e, page);
      case PointerPhase.move:
        _contacts[e.pointer]?.pointer(this, e, page);
      case PointerPhase.up:
      case PointerPhase.cancel:
        final ct = _contacts.remove(e.pointer);
        if (ct == null) return;
        ct.pointer(this, e, page);
        setCursor(_tool.cursorFor(this, page));
        _mark(EditorChange.overlay);
    }
  }

  void _contextMenu(PointerInput e, Vec2 page, {NodeId? pick}) {
    _endInteractions();
    final target = pick != null && document.contains(pick)
        ? pick
        : selectableAt(page, kind: e.kind);
    if (target == null) {
      _setSelection(const []);
    } else if (!_selection.contains(target)) {
      _setSelection([target]);
    }
    _requests.emit(
      ContextMenuRequest(
        screenPosition: e.position,
        pagePosition: page,
        target: target,
      ),
    );
  }

  void scroll(ScrollInput e) {
    if (_disposed) return;
    final m = e.modifiers;
    if (m.primary) {
      if (_settings.zoomLocked) return;
      zoomTo(
        _camera.zoom * math.exp(-e.delta.y / 300),
        screenFocus: e.position,
      );
    } else if (m.shift) {
      final d = e.delta.x != 0 ? e.delta.x : e.delta.y;
      camera = _camera.panBy(Vec2(-d, 0));
    } else {
      camera = _camera.panBy(-e.delta);
    }
  }

  void scale(ScaleInput e) {
    if (_disposed) return;
    _batched(() {
      switch (e.phase) {
        case ScalePhase.start:
          _cancelContacts();
          _scaleStart = (camera: _camera, focal: e.focal);
        case ScalePhase.update:
          final s = _scaleStart ?? (camera: _camera, focal: e.focal);
          _scaleStart = s;
          camera = s.camera
              .zoomAbout(
                s.focal,
                s.camera.zoom * (_settings.zoomLocked ? 1 : e.scale),
              )
              .panBy(e.focal - s.focal);
        case ScalePhase.end:
          _scaleStart = null;
      }
    });
  }

  bool key(KeyInput e) {
    if (_disposed) return false;
    return _batched(() {
      if (e.key == 'Space') {
        if (_textEdit != null) return false;
        _spaceHeld = e.isDown;
        return true;
      }
      if (!e.isDown) return _tool.key(this, e);
      if (_textEdit != null) {
        if (e.key == 'Escape') {
          commitTextEdit();
          return true;
        }
        return false;
      }
      if (e.key == 'Escape' && isBusy) {
        _cancelContacts();
        return true;
      }
      if (_tool.key(this, e)) return true;
      final b = shortcuts.lookup(e);
      if (b == null) return false;
      if (!canRun(b.commandId)) return false;
      run(b.commandId, b.argument);
      return true;
    });
  }

  bool get isBusy =>
      _contacts.values.any((t) => t.isBusy) || _tool.isBusy || _hold != null;

  PointerKind get lastPointerKind => _lastKind;

  bool get touchDensity => isTouchKind(_lastKind);

  bool get fingerNavigates =>
      _settings.penOnlyDrawing && !_settings.fingerDraws;

  bool get lassoArmed {
    final t = _tool;
    return t is SelectTool && t.lasso;
  }

  void assumePointerKind(PointerKind kind) => _batched(() {
    if (kind == _lastKind) return;
    _lastKind = kind;
    _mark(EditorChange.pointerKind);
  });

  double get handleSizePx =>
      touchDensity ? touchHandleDrawPx : _settings.handleSizePx;

  double get handleHitPx =>
      touchDensity ? touchHandleHitPx : _settings.handleSizePx + 6;

  double get portHintPx => touchDensity ? touchPortHintPx : 8;

  double get obscuredBottom => _obscured;
  set obscuredBottom(double px) {
    final v = px.isFinite && px > 0 ? px : 0.0;
    if (v == _obscured) return;
    _batched(() {
      _obscured = v;
      _fitTextEdit(zoom: false);
    });
  }

  void tick(double elapsedMs) {
    if (_disposed || !(elapsedMs > 0)) return;
    _batched(() {
      _nowMs += elapsedMs;
      _fireHolds();
      for (final t in {..._contacts.values, _tool}) {
        t.tick(this, _nowMs);
      }
      _glide(elapsedMs);
      _autoPan(elapsedMs);
    });
  }

  bool get wantsTicks =>
      _router.holdPending ||
      _momentum != null ||
      _edgeVelocity() != Vec2.zero ||
      _contacts.values.any((t) => t.wantsTicks(this)) ||
      _tool.wantsTicks(this);

  TouchAssist? get touchAssist {
    final a = _assist;
    return a == null
        ? null
        : TouchAssist(position: a.position, target: a.target);
  }

  void snapFeedback(Object? target) {
    if (target != null && target != _snapKey) _haptic(HapticKind.snap);
    _snapKey = target;
  }

  void continueAsPan(PointerInput e, Vec2 downPosition) => _batched(() {
    _contacts.remove(e.pointer);
    if (_dragEvent?.pointer == e.pointer) _dragEvent = null;
    _router.takeOver(e.pointer, PointerOwner.pan);
    _fling
      ..clear()
      ..add(e.timeMs, e.position);
    camera = _camera.panBy(e.position - downPosition);
    setCursor(CursorKind.grabbing);
  });

  void endHover() => _batched(() {
    setHovered(null);
    _setPenTip(null);
  });

  QuickInsertRequest? get pendingQuickInsert => _insert?.request;

  void requestQuickInsert({
    required Vec2 screenPosition,
    required Vec2 pagePosition,
    Endpoint? from,
    Map<String, Object?> props = const {},
  }) => _batched(
    () => _requestQuickInsert(screenPosition, pagePosition, from, props),
  );

  NodeId? completeQuickInsert(String shapeId) =>
      _batched(() => _completeQuickInsert(shapeId));

  void cancelQuickInsert() => _batched(_cancelQuickInsert);

  bool canRun(String commandId) =>
      commands[commandId]?.isEnabled(this) ?? false;

  void run(String commandId, [Object? argument]) {
    final c = commands[commandId];
    if (c == null) throw ArgumentError.value(commandId, 'commandId');
    _batched(() {
      if (c.isEnabled(this)) c.run(this, argument);
    });
  }

  bool get canUndo => history.canUndo || isBusy || _insert != null;

  bool get canRedo => history.canRedo;

  void undo() => _batched(() {
    if (isBusy) {
      _cancelContacts();
      return;
    }
    if (_insert != null) {
      _insert = null;
      _mark(EditorChange.overlay);
      return;
    }
    if (_textEdit != null) commitTextEdit();
    history.undo();
  });

  void redo() => _batched(() {
    if (!canRedo) return;
    if (_textEdit != null) commitTextEdit();
    history.redo();
  });

  ChangeSet apply(
    List<Op> ops, {
    String label = '',
    String? mergeKey,
    bool interim = false,
  }) => _applyExact(
    [...ops, ...MessageKeeper().follow(document, scene, ops)],
    label: label,
    mergeKey: mergeKey,
    interim: interim,
  );

  ChangeSet _applyExact(
    List<Op> ops, {
    required String label,
    String? mergeKey,
    bool interim = false,
  }) {
    if (ops.isEmpty) return ChangeSet.empty;
    return _batched(
      () => document.apply(
        Transaction(ops, label: label, mergeKey: mergeKey, interim: interim),
      ),
    );
  }

  NodeId insertShape(
    String shapeId, {
    Vec2? center,
    double? w,
    double? h,
    Map<String, Object?> props = const {},
    bool select = true,
  }) => _batched(() {
    if (select) _leaveInkForInsert();
    if (_textEdit != null) commitTextEdit();
    final def = shapes.resolve(shapeId);
    final ww = w ?? def.defaultWidth;
    final hh = h ?? def.defaultHeight;
    final beside = select ? _besideSymbol(def) : null;
    final spot =
        center ??
        insertionSpot(
          this,
          ww,
          hh,
          viewFollows: select && touchDensity && def.isWired,
        );
    final c = intoSheet(this, spot, ww, hh);
    final ops = <Op>[];
    final box = Rect2.fromCenter(c, ww, hh);
    final id = newId();
    ops.add(
      CreateOp(
        id,
        NodeKind.shape,
        Props(
          shapeProps(
            shapeId,
            box,
            parent: homeFor(box, ops, shape: shapeId),
            extra: props,
          ),
        ),
      ),
    );
    apply(ops, label: 'Add ${def.name}');
    if (select) {
      _setSelection([id]);
      _bringSymbolToHand(id, beside: beside);
    }
    return id;
  });

  NodeId insertConnector(
    Endpoint from,
    Endpoint to, {
    Map<String, Object?> props = const {},
    bool select = true,
  }) => _batched(() {
    if (_textEdit != null) commitTextEdit();
    final ops = <Op>[];
    final home = homeForLine(from, to, ops);
    final id = newId();
    ops.add(
      CreateOp(
        id,
        NodeKind.connector,
        Props(connectorProps(from, to, parent: home, extra: props)),
      ),
    );
    apply(ops, label: 'Add connector');
    if (select) _setSelection([id]);
    return id;
  });

  NodeId insertImage(
    String assetId, {
    required double width,
    required double height,
    Vec2? center,
  }) => _batched(() {
    _leaveInkForInsert();
    if (_textEdit != null) commitTextEdit();
    if (paperRect case final paper?) {
      final s = math.min(
        1.0,
        math.min(paper.width / width, paper.height / height),
      );
      if (s.isFinite && s > 0) {
        width *= s;
        height *= s;
      }
    }
    final c = intoSheet(
      this,
      center ?? placementRoom(this).center,
      width,
      height,
    );
    final ops = <Op>[];
    final layer = _ensureLayer(ops);
    final id = newId();
    ops.add(
      CreateOp(
        id,
        NodeKind.image,
        Props(
          ImageNode.createProps(
            parent: layer,
            order: document.orderAtEnd(layer),
            x: c.x - width / 2,
            y: c.y - height / 2,
            w: width,
            h: height,
            asset: assetId,
          ),
        ),
      ),
    );
    apply(ops, label: 'Add image');
    _setSelection([id]);
    return id;
  });

  void styleSelection(
    Map<String, Object?> patch, {
    String label = 'style',
    String? mergeKey,
  }) => _batched(() {
    final ops = <Op>[];
    for (final n in styleTargets()) {
      final sub = <String, Object?>{
        for (final e in patch.entries)
          if (understands(n, e.key)) e.key: e.value,
      };
      if (sub.isEmpty) continue;
      if (sub.containsKey(K.fontSize) && !sub.containsKey(K.tFitMax)) {
        sub.addAll(chosenSizePatch(n));
      }
      if (n is ShapeNode && sub.keys.any(textLayoutKeys.contains)) {
        sub.addAll(growPatch(scene, n.patched(sub) as ShapeNode));
      }
      ops.add(UpdateOp(n.id, sub));
    }
    apply(ops, label: label, mergeKey: mergeKey);
  });

  List<Node> styleTargets() {
    final out = <Node>[];
    final seen = <NodeId>{};
    void visit(Node n) {
      if (document.isLocked(n.id) || !seen.add(n.id)) return;
      if (n is GroupNode) {
        document.childrenOf(n.id).forEach(visit);
      } else {
        out.add(n);
      }
    }

    for (final id in _selection.ids) {
      if (document.node(id) case final n?) visit(n);
    }
    return out;
  }

  Object? commonProp(String key) {
    Object? value;
    var first = true;
    for (final n in styleTargets()) {
      if (!understands(n, key)) continue;
      final v = n.props[key];
      if (first) {
        value = v;
        first = false;
      } else if (!jsonEquals(value, v)) {
        return null;
      }
    }
    return value;
  }

  void moveSelectionBy(Vec2 delta, {String? mergeKey, bool interim = false}) =>
      _batched(() {
        final plan = TransformPlan.capture(document, scene, movableSelection);
        applyMove(
          plan.translate(delta),
          plan.roots,
          label: 'Move',
          mergeKey: mergeKey,
          interim: interim,
        );
      });

  void applyMove(
    List<Op> ops,
    Iterable<NodeId> moved, {
    required String label,
    String? mergeKey,
    bool interim = false,
  }) => _batched(() {
    final key = mergeKey ?? 'move:${++_gestureSeq}';
    apply(ops, label: label, mergeKey: key, interim: interim);
    if (interim) return;
    apply(settleOps(document, scene, moved), label: label, mergeKey: key);
  });

  List<NodeId> get movableSelection => [
    for (final id in _selection.ids)
      if (!document.isLocked(id)) id,
  ];

  void deleteSelection({String? label}) => _batched(() {
    if (_textEdit != null) commitTextEdit();
    final ids = movableSelection;
    if (ids.isEmpty) return;
    final went = label == null ? deletedWithContents(scene, ids) : 0;
    apply(
      deleteOps(document, scene, ids),
      label: label ?? (went > 0 ? deleteWithContentsLabel : 'Delete'),
    );
    if (went > 0) _requests.emit(ContentsDeletedRequest(went));
  });

  void beginTextEdit(
    NodeId id, {
    TextSlot slot = TextSlot.main,
    bool selectAll = false,
    Vec2? caretAt,
  }) => _batched(
    () => _beginText(id, slot, selectAll: selectAll, caretAt: caretAt),
  );

  void _beginText(
    NodeId id,
    TextSlot slot, {
    bool selectAll = false,
    bool isNew = false,
    GestureTx? tx,
    Vec2? caretAt,
  }) {
    if (_textEdit != null) commitTextEdit();
    final n = document.node(id);
    var s = slot;
    final ok = switch (n) {
      ShapeNode() => shapes.resolve(n.shape).hasText,
      ConnectorNode() => true,
      _ => false,
    };
    if (n == null || !ok || (!isNew && document.isLocked(id))) {
      tx?.cancel();
      return;
    }
    if (n is ShapeNode) s = TextSlot.main;
    if (_selection.single != id) _setSelection([id]);
    _textTx = tx ?? beginGesture('Edit text');
    _textEdit = _sessionFor(
      n,
      s,
      isNew: isNew,
      selectAll: selectAll,
      caretAt: caretAt,
    );
    _editBefore = null;
    _editZoom = null;
    _editMoved = false;
    _mark(EditorChange.textEdit);
    _fitTextEdit(zoom: true);
  }

  void updateTextEdit(RichText text) => _batched(() {
    final s = _textEdit;
    final tx = _textTx;
    if (s == null || tx == null) return;
    final n = document.node(s.nodeId);
    if (n == null) {
      _dropTextEdit();
      return;
    }
    final patch = <String, Object?>{
      _textKey(s.slot): text.isEmpty ? null : text.toJson(),
    };
    if (n is ShapeNode) {
      patch.addAll(growPatch(scene, n.patched(patch) as ShapeNode));
    }
    tx.frame([UpdateOp(n.id, patch)]);
    final after = document.node(s.nodeId);
    if (after != null) {
      _textEdit = _sessionFor(after, s.slot, isNew: s.isNew);
    }
    _mark(EditorChange.textEdit);
    _fitTextEdit(zoom: false);
  });

  void commitTextEdit() => _batched(() {
    final s = _textEdit;
    final tx = _textTx;
    if (s == null || tx == null) return;
    _textEdit = null;
    _textTx = null;
    _mark(EditorChange.textEdit);
    _restoreEditCamera();
    final n = document.node(s.nodeId);
    final empty = n == null || _textOf(n, s.slot).plainText.trim().isEmpty;
    if (s.isNew && empty) {
      tx.cancel();
      _setSelection(const []);
    } else if (n is ShapeNode &&
        empty &&
        shapes.resolve(n.shape).styleRole == StyleRole.text) {
      tx.commit(deleteOps(document, scene, [n.id]));
    } else {
      tx.commit();
    }
  });

  void cancelTextEdit() => _batched(() {
    final s = _textEdit;
    final tx = _textTx;
    if (s == null || tx == null) return;
    _textEdit = null;
    _textTx = null;
    tx.cancel();
    _mark(EditorChange.textEdit);
    _restoreEditCamera();
  });

  NodeId createTextAt(Vec2 page) => _batched(() {
    _leaveInkForInsert();
    if (_textEdit != null) commitTextEdit();
    final tx = beginGesture('Add text');
    final ops = <Op>[];
    final def = shapes.resolve('basic.text');
    final id = newId();
    final w = def.defaultWidth;
    final into = intoSheet(this, page + Vec2(w / 2, 0), w, def.defaultHeight);
    page = into - Vec2(w / 2, 0);
    final box = Rect2.fromLTWH(page.x, page.y, w, def.defaultHeight);
    final p = shapeProps('basic.text', box, parent: homeFor(box, ops));
    final h = (p[K.h]! as num).toDouble();
    p[K.y] = page.y - h / 2;
    ops.add(CreateOp(id, NodeKind.shape, Props(p)));
    tx.frame(ops);
    _setSelection([id]);
    _beginText(id, TextSlot.main, isNew: true, tx: tx);
    return id;
  });

  void _dropTextEdit() {
    _textEdit = null;
    _textTx = null;
    _mark(EditorChange.textEdit);
    _restoreEditCamera();
  }

  static String _textKey(TextSlot slot) => switch (slot) {
    TextSlot.main => K.text,
    TextSlot.start => K.textStart,
    TextSlot.end => K.textEnd,
  };

  static RichText _textOf(Node n, TextSlot slot) => switch (n) {
    ShapeNode() => n.text,
    ConnectorNode() => switch (slot) {
      TextSlot.main => n.text,
      TextSlot.start => n.textStart,
      TextSlot.end => n.textEnd,
    },
    _ => RichText.empty,
  };

  TextEditSession _sessionFor(
    Node n,
    TextSlot slot, {
    required bool isNew,
    bool selectAll = false,
    Vec2? caretAt,
  }) {
    if (n is ShapeNode) {
      final geo = scene.shapeGeometry(n);
      final layout = scene.textLayout(n);
      final turns = geo.textTurns % 4;
      final localBox =
          layout?.localBox ?? paddedTextBox(geo.textBox, n.textPadding);
      final frameBox = textFrameBox(localBox, turns);
      final center = n.toPage.apply(localBox.center);
      return TextEditSession(
        nodeId: n.id,
        slot: slot,
        box: Rect2.fromCenter(center, frameBox.width, frameBox.height),
        rotation: normalizeDegrees(n.rotation + 90.0 * turns),
        style:
            layout?.request.style ??
            n.textStyle.copyWith(fontSize: shownFontSize(scene, n)),
        align: n.textAlign,
        verticalAlign: n.textVAlign,
        text: n.text,
        isNew: isNew,
        selectAll: selectAll,
        caretAt: caretAt,
      );
    }
    final c = n as ConnectorNode;
    final route = scene.routeOf(c.id);
    final want = switch (slot) {
      TextSlot.main => ConnectorLabelSlot.main,
      TextSlot.start => ConnectorLabelSlot.start,
      TextSlot.end => ConnectorLabelSlot.end,
    };
    Rect2? rect;
    for (final l in scene.labelsOf(c.id)) {
      if (l.slot == want) rect = l.textRect;
    }
    final fs = c.textStyle.fontSize;
    final at = route.at(switch (slot) {
      TextSlot.main => 0.5,
      TextSlot.start => 0.15,
      TextSlot.end => 0.85,
    }).point;
    final center = rect?.center ?? at;
    final box = Rect2.fromCenter(
      center,
      math.max(rect?.width ?? 0, fs * 6),
      math.max(rect?.height ?? 0, fs * 1.4),
    );
    return TextEditSession(
      nodeId: c.id,
      slot: slot,
      box: box,
      rotation: 0,
      style: c.textStyle,
      align: HAlign.center,
      verticalAlign: VAlign.middle,
      text: _textOf(c, slot),
      isNew: isNew,
      selectAll: selectAll,
      caretAt: caretAt,
    );
  }

  void zoomToFit({double clearBottom = 0}) {
    if (strip != null) {
      showPage(_pageId, fit: true);
      return;
    }
    final ids = [
      for (final l in document.childrenOf(_pageId))
        for (final n in document.childrenOf(l.id)) n.id,
    ];
    final r = scene.boundsOfAll(ids);
    camera = r == null
        ? Camera(origin: -(_viewportSize / 2), zoom: 1)
        : Camera.fit(
            r,
            Vec2(
              _viewportSize.x,
              math.max(_viewportSize.y - clearBottom, _viewportSize.y / 2),
            ),
          );
  }

  void zoomToSelection() {
    final r = scene.boundsOfAll(_selection.ids);
    if (r == null) return;
    camera = Camera.fit(r, _viewportSize, maxZoom: 2);
  }

  void zoomTo(double zoom, {Vec2? screenFocus}) {
    camera = _camera.zoomAbout(screenFocus ?? _viewportSize / 2, zoom);
  }

  ClipboardPayload? copySelection() {
    final roots = topLevelOf(document, _selection.ids);
    if (roots.isEmpty) return null;
    final payload = buildPayload(document, roots, scene: scene);
    _pasteSource = payload;
    _pasteCount = -1;
    _requests.emit(ClipboardWriteRequest(payload));
    return payload;
  }

  void paste(
    ClipboardPayload payload, {
    Vec2? at,
    String label = 'Paste',
  }) => _batched(() {
    if (payload.isEmpty) return;
    if (_textEdit != null) commitTextEdit();
    final nodes = [for (final j in payload.nodes) ?Node.tryFromJson(j)];
    final bounds = payloadBounds(nodes);
    var offset = Vec2.zero;
    if (at != null) {
      if (bounds != null) offset = at - bounds.center;
    } else {
      if (payload == _pasteSource && _pasteCount >= 0) {
        _pasteCount++;
      } else {
        _pasteSource = payload;
        _pasteCount = nodes.any((n) => document.contains(n.id)) ? 1 : 0;
      }
      offset =
          const Vec2(duplicateOffset, duplicateOffset) * _pasteCount.toDouble();
      if (bounds != null && !visibleRect.overlaps(bounds.translate(offset))) {
        offset = visibleCenter - bounds.center;
      }
    }
    if (bounds != null) {
      final moved = bounds.translate(offset);
      offset +=
          intoSheet(this, moved.center, moved.width, moved.height) -
          moved.center;
    }
    final ops = <Op>[];
    final layer = _ensureLayer(ops);
    final plan = planPaste(document, payload, layer, offset, _idSource);
    if (plan.ops.isEmpty) return;
    ops.addAll(plan.ops);
    apply(ops, label: label);
    _setSelection(plan.roots);
  });

  ClipboardPayload? get copiedPayload => _pasteSource;

  void duplicateSelection() => _batched(() {
    if (_textEdit != null) commitTextEdit();
    final plan = duplicatePlan(
      topLevelOf(document, _selection.ids),
      const Vec2(duplicateOffset, duplicateOffset),
    );
    if (plan.ops.isEmpty) return;
    apply(plan.ops, label: 'Duplicate');
    _setSelection(plan.roots);
  });

  PastePlan duplicatePlan(List<NodeId> roots, Vec2 offset) {
    final ops = <Op>[];
    final out = <NodeId>[];
    final groups = byParent(document, roots);
    if (groups.length == 1) {
      final e = groups.entries.single;
      final p = planPaste(
        document,
        buildPayload(document, e.value, scene: scene),
        e.key,
        offset,
        _idSource,
      );
      return p;
    }
    for (final e in groups.entries) {
      final p = planPaste(
        document,
        buildPayload(document, e.value, scene: scene),
        e.key,
        offset,
        _idSource,
      );
      ops.addAll(p.ops);
      out.addAll(p.roots);
    }
    return PastePlan(ops, out);
  }

  NodeId? quickConnect(NodeId node, String side) => _batched(() {
    final n = document.node(node);
    final dirLocal = quickConnectSides[side];
    if (n is! BoxedNode || !isBindable(n) || dirLocal == null) return null;
    if (_textEdit != null) commitTextEdit();
    final f = SelectionFrame.ofBox(n);
    final dir = f.axisX * dirLocal.x + f.axisY * dirLocal.y;
    final extent = dirLocal.x != 0 ? f.width : f.height;
    final center = f.center + dir * (extent + quickConnectGap);
    final copyId = newId();
    final scope = scopeOf(document, node) ?? activeLayerId;
    final parent =
        containerAt(
          document,
          scene,
          page: _pageId,
          scope: scope,
          box: Rect2.fromCenter(center, n.w, n.h),
        ) ??
        scope;
    final props = <String, Object?>{
      ...n.props.toJson(),
      K.name: null,
      K.link: null,
      K.data: null,
      K.locked: null,
      K.text: null,
      K.parent: parent.value,
      K.order: document.orderAtEnd(parent),
      K.x: center.x - n.w / 2,
      K.y: center.y - n.h / 2,
    };
    final ops = <Op>[CreateOp(copyId, n.kind, Props(props))];
    final copy = Node.decode(copyId, n.kind, Props(props));
    if (copy is ShapeNode) {
      final grow = growPatch(scene, copy);
      if (grow.isNotEmpty) ops.add(UpdateOp(copyId, grow));
    }
    final fromAt = f.center + dir * (extent / 2);
    final toAt = center - dir * (extent / 2);
    final from = endAtSide(this, n, fromAt);
    final to = endAtSide(this, copy as BoxedNode, toAt);
    final cid = newId(exclude: {copyId});
    final line =
        containerOfLine(
          document,
          scene,
          from,
          to,
          page: _pageId,
          scope: scope,
          parents: {copyId: parent},
        ) ??
        scope;
    ops.add(
      CreateOp(
        cid,
        NodeKind.connector,
        Props(connectorProps(from, to, parent: line, target: copy)),
      ),
    );
    apply(ops, label: 'Quick connect');
    _setSelection([copyId]);
    _bringSymbolToHand(copyId, beside: scene.boundsOf(node));
    return copyId;
  });

  NodeId newId({Set<NodeId> exclude = const {}}) {
    var id = ids.next();
    while (document.contains(id) || exclude.contains(id)) {
      id = ids.next();
    }
    return id;
  }

  late final IdGenerator _idSource = _DocumentAwareIds(this);

  GestureTx beginGesture(String label) => GestureTx._(this, label);

  ToolOverlay get toolOverlay => _toolOverlay;

  void setToolOverlay(ToolOverlay o) {
    if (identical(o, _toolOverlay)) return;
    _batched(() {
      _toolOverlay = o;
      _mark(EditorChange.overlay);
    });
  }

  void setCursor(CursorKind k) {
    if (k == _cursor) return;
    _batched(() {
      _cursor = k;
      _mark(EditorChange.overlay);
    });
  }

  void setHovered(NodeId? id) {
    if (id == _hovered) return;
    _batched(() {
      _hovered = id;
      _mark(EditorChange.overlay);
    });
  }

  double hitTolerance(PointerKind kind) =>
      (kind == PointerKind.touch ? 10 : 4) / _camera.zoom;

  HitResult? hitAt(
    Vec2 page, {
    PointerKind kind = PointerKind.mouse,
    bool includeLocked = false,
  }) => scene.hitTest(
    _pageId,
    page,
    tolerance: hitTolerance(kind),
    where: includeLocked ? null : (n) => !document.isLocked(n.id),
  );

  NodeId? selectableAt(Vec2 page, {PointerKind kind = PointerKind.mouse}) {
    final h = hitAt(page, kind: kind);
    return h == null ? null : selectionTargetFor(h.id);
  }

  NodeId selectionTargetFor(NodeId id) {
    final entered = _enteredGroup;
    final ancestors = document.ancestorsOf(id).toList();
    final inside = entered != null && ancestors.any((a) => a.id == entered);
    var target = id;
    for (final a in ancestors) {
      if (inside && a.id == entered) break;
      if (a is LayerNode || a is PageNode || a is DocNode) break;
      if (a is GroupNode) target = a.id;
    }
    return target;
  }

  SnapEngine snapEngine({
    required Set<NodeId> exclude,
    required Vec2 near,
    bool disable = false,
  }) {
    if (disable) return SnapEngine.disabled;
    final page = document.node(_pageId);
    final grid = _settings.snapToGrid && page is PageNode
        ? page.gridSize
        : null;
    if (grid == null && !_settings.anyGuides) return SnapEngine.disabled;
    return SnapEngine(
      candidates: grid != null
          ? const []
          : SnapEngine.collect(
              scene,
              _pageId,
              visibleRect,
              exclude,
              near: near,
            ),
      threshold: 6 / _camera.zoom,
      gridSize: grid,
      settings: _settings,
      sheet: grid == null && page is PageNode ? page.paperRect : null,
    );
  }

  Map<String, Object?> shapeProps(
    String shapeId,
    Rect2 box, {
    NodeId? parent,
    String? order,
    Map<String, Object?> extra = const {},
  }) {
    final def = shapes.resolve(shapeId);
    final layer = parent ?? activeLayerId;
    final theme = _profile.style;
    final p = <String, Object?>{
      ...ShapeNode.createProps(
        parent: layer,
        order: order ?? document.orderAtEnd(layer),
        x: box.left,
        y: box.top,
        w: box.width,
        h: box.height,
      ),
      K.shape: shapeId,
      ...theme.propsFor(def.styleRole),
      if (def.styleRole == StyleRole.text &&
          theme.textFontSize != TextStyleSpec.shapeFontSize)
        K.fontSize: theme.textFontSize,
      ...def.initialProps,
      ...extra,
    }..removeWhere((k, v) => v == null);
    final probe = ShapeNode(const NodeId('probe'), Props(p));
    if (probe.textFit == TextFit.grow) {
      final h = scene.sizeForText(probe).h;
      if (h.isFinite && h > 0) p[K.h] = h;
    }
    return p;
  }

  Map<String, Object?> connectorProps(
    Endpoint from,
    Endpoint to, {
    NodeId? parent,
    Map<String, Object?> extra = const {},
    Node? target,
  }) {
    final layer = parent ?? activeLayerId;
    return <String, Object?>{
      ...ConnectorNode.createProps(
        parent: layer,
        order: document.orderAtEnd(layer),
        from: from,
        to: to,
      ),
      ..._profile.connectorDefaults,
      if (_settings.defaultRoute != null) K.route: _settings.defaultRoute!.id,
      if (isMessage(document, scene, from, to, target: target))
        K.route: RouteKind.straight.id,
      if (isWireBetween(this, from, to, target: target)) ...wireProps,
      ...extra,
    }..removeWhere((k, v) => v == null);
  }

  NodeId homeFor(Rect2 box, List<Op> ops, {String? shape}) {
    final layer = _ensureLayer(ops);
    if (!document.contains(layer)) return layer;
    return containerAt(
          document,
          scene,
          page: _pageId,
          scope: layer,
          box: box,
          shape: shape,
        ) ??
        layer;
  }

  NodeId homeForLine(
    Endpoint from,
    Endpoint to,
    List<Op> ops, {
    Map<NodeId, NodeId> parents = const {},
  }) {
    final layer = _ensureLayer(ops);
    if (!document.contains(layer)) return layer;
    return containerOfLine(
          document,
          scene,
          from,
          to,
          page: _pageId,
          scope: layer,
          parents: parents,
        ) ??
        layer;
  }

  NodeId ensureLayer(List<Op> ops) => _ensureLayer(ops);

  NodeId _ensureLayer(List<Op> ops) {
    final l = _layerId;
    if (l != null && document.node(l) is LayerNode) return l;
    final id = newId();
    ops.add(
      CreateOp(
        id,
        NodeKind.layer,
        Props(
          LayerNode.createProps(
            parent: _pageId,
            order: document.orderAtEnd(_pageId),
            name: 'Layer 1',
          ),
        ),
      ),
    );
    _layerId = id;
    return id;
  }

  Vec2? get lastPointerPage => _lastPointerPage;

  Map<String, Map<String, Object?>>? copiedStyle;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final u in _unlisteners) {
      u();
    }
    history.dispose();
    scene.dispose();
    _changes.dispose();
    _requests.dispose();
  }

  T _batched<T>(T Function() body) {
    _batch++;
    try {
      return body();
    } finally {
      _batch--;
      if (_batch == 0) {
        if (_viewMoved) {
          _batch++;
          try {
            _followView();
          } finally {
            _batch--;
          }
        }
        _flush();
      }
    }
  }

  void _mark(EditorChange c) {
    if (c.isEmpty) return;
    _overlay = null;
    _pending |= c.bits | EditorChange.overlay.bits;
    if (_batch == 0) _flush();
  }

  void _flush() {
    if (_pending == 0 || _disposed) return;
    final bits = _pending;
    _pending = 0;
    _changes.emit(EditorChange(bits));
  }

  void _setSelection(Iterable<NodeId> ids) {
    final list = <NodeId>[];
    for (final id in ids) {
      final n = document.node(id);
      if (n == null || !isContentNode(n) || !document.isAttached(id)) continue;
      if (document.pageOf(id)?.id != _pageId) continue;
      list.add(id);
    }
    list.sort(_safeCompareZ);
    final s = Selection(list);
    if (s == _selection) return;
    final t = _textEdit;
    if (t != null && !s.contains(t.nodeId)) commitTextEdit();
    _selection = s;
    _mark(EditorChange.selection);
  }

  int _safeCompareZ(NodeId a, NodeId b) {
    try {
      return document.compareZ(a, b);
    } on ArgumentError {
      return 0;
    }
  }

  NodeId? _defaultLayer(NodeId page) {
    final layers = document.childrenOf(page).whereType<LayerNode>().toList();
    for (final l in layers.reversed) {
      if (!l.locked && !l.hidden) return l.id;
    }
    return layers.isEmpty ? null : layers.last.id;
  }

  List<Op> _liveOps(List<Op> ops) => [
    for (final op in ops)
      if (op is CreateOp ? !document.contains(op.id) : document.contains(op.id))
        op,
  ];

  void _discardTopStep() {
    if (document.isApplying) return;
    history.rollback();
  }

  void _cancelContacts() {
    final ts = {..._contacts.values, _tool};
    _contacts.clear();
    _cancelHold();
    _assist = null;
    _dragEvent = null;
    for (final t in ts) {
      if (t.isBusy) t.cancel(this);
    }
    setToolOverlay(ToolOverlay.none);
  }

  void _endInteractions() {
    if (isBusy) _cancelContacts();
    _contacts.clear();
    _router.reset();
    _waiting.clear();
    _momentum = null;
    if (_insert != null) cancelQuickInsert();
    if (_textEdit != null) commitTextEdit();
  }

  void _onDocumentChange(DocumentChange change) {
    if (_disposed) return;
    final stripBefore = _stripBeforeChange(change);
    var bits = EditorChange.document.bits;
    final profile = document.root.profile;
    if (profile != _profile.id) {
      _profile = ProfileSpec.of(profile);
      bits |= EditorChange.settings.bits | EditorChange.tool.bits;
    }
    if (stripBefore != null) bits |= _stripAfterChange(stripBefore);
    final page = document.node(_pageId);
    if (page is! PageNode || !document.isAttached(_pageId)) {
      _pageId = document.pages.first.id;
      _layerId = _defaultLayer(_pageId);
      _enteredGroup = null;
      bits |= EditorChange.page.bits;
    }
    final l = _layerId;
    if (l == null ||
        document.node(l) is! LayerNode ||
        document.node(l)!.parent != _pageId) {
      final next = _defaultLayer(_pageId);
      if (next != l) {
        _layerId = next;
        bits |= EditorChange.page.bits;
      }
    }
    if (_selection.isNotEmpty) {
      final keep = [
        for (final id in _selection.ids)
          if (document.contains(id) &&
              document.isAttached(id) &&
              document.pageOf(id)?.id == _pageId)
            id,
      ]..sort(_safeCompareZ);
      final s = Selection(keep);
      if (s != _selection) {
        _selection = s;
        bits |= EditorChange.selection.bits;
      }
    }
    final g = _enteredGroup;
    if (g != null && document.node(g) is! GroupNode) _enteredGroup = null;
    final h = _hovered;
    if (h != null && !document.contains(h)) _hovered = null;
    final t = _textEdit;
    if (t != null) {
      final n = document.node(t.nodeId);
      if (n == null || !document.isAttached(t.nodeId)) {
        _textEdit = null;
        _textTx = null;
        bits |= EditorChange.textEdit.bits;
        _restoreEditCamera();
      } else if (change.changes.updated.containsKey(t.nodeId)) {
        _textEdit = _sessionFor(n, t.slot, isNew: t.isNew).withText(t.text);
        bits |= EditorChange.textEdit.bits;
      }
    }
    _mark(EditorChange(bits));
  }

  OverlayState _computeOverlay() {
    final outlines = <PathData>[];
    final sel = [
      for (final id in _selection.ids)
        if (document.contains(id)) document.node(id)!,
    ];
    for (final n in sel) {
      outlines.add(_outlineOf(n));
    }
    SelectionFrame? frame;
    var handles = <Handle>[];
    final zoom = _camera.zoom;
    final touch = touchDensity;
    final hs = handleSizePx;
    final hit = touch ? touchHandleHitPx : null;
    final rotateOffset = touch
        ? touchRotateHandleOffsetPx
        : rotateHandleOffsetPx;
    List<Handle> handlesOf(SelectionFrame f, {Set<HandleKind>? only}) =>
        frameHandles(
          f,
          zoom: zoom,
          handleSizePx: hs,
          only: only,
          hitPx: hit,
          rotateOffsetPx: rotateOffset,
        );
    if (sel.length == 1) {
      final n = sel.single;
      if (n is ConnectorNode) {
        handles = _connectorHandles(n);
      } else if (n is BoxedNode) {
        frame = SelectionFrame.ofBox(n);
        final grow =
            n is ShapeNode &&
            n.textFit == TextFit.grow &&
            shapes.resolve(n.shape).styleRole == StyleRole.text &&
            scene.shapeGeometry(n).textTurns.isEven;
        final tiny =
            touch &&
            frame.width * zoom < touchSmallNodePx &&
            frame.height * zoom < touchSmallNodePx;
        handles = handlesOf(
          frame,
          only: grow
              ? const {HandleKind.resizeE, HandleKind.resizeW}
              : (tiny ? _cornerHandles : null),
        );
        if (touch && _headOf(n) * zoom < touchHandleHitPx) {
          handles.removeWhere((h) => h.kind == HandleKind.resizeN);
        }
        final short = math.min(frame.width, frame.height) * zoom;
        if (n is ShapeNode && (!touch || short >= touchHandleHitPx)) {
          handles.addAll(_paramHandles(n));
        }
      } else {
        frame = SelectionFrame.fromRect(scene.frameOf(n.id));
        handles = handlesOf(frame);
      }
    } else if (sel.length > 1) {
      Rect2? r;
      for (final n in sel) {
        final f = scene.frameOf(n.id);
        r = r == null ? f : r.union(f);
      }
      frame = SelectionFrame.fromRect(r!);
      handles = handlesOf(frame);
    }
    final interactive =
        _tool.id == 'select' &&
        _textEdit == null &&
        !_toolOverlay.hideHandles &&
        !sel.any((n) => document.isLocked(n.id));
    if (!interactive) handles = const [];
    final arrows = <QuickConnectArrow>[];
    if ((_settings.connectorMode || touch) &&
        interactive &&
        !isBusy &&
        sel.length == 1 &&
        sel.single is BoxedNode &&
        isBindable(sel.single)) {
      final f = SelectionFrame.ofBox(sel.single as BoxedNode);
      var halfW = f.width / 2, halfH = f.height / 2;
      final deskGap =
          (rotateHandleOffsetPx + 2 * _settings.handleSizePx) / zoom;
      if (touch) {
        final push = touchHandleHitPx / 2 / zoom;
        if (f.width * zoom < touchHandleHitPx) halfW += push;
        if (f.height * zoom < touchHandleHitPx) halfH += push;
      }
      final own = sel.single.id;
      const ring =
          touchHandleHitPx / 2 + touchArrowGapPx + touchHandleHitPx / 2;
      double touchGap(String side) => side == 'n'
          ? (touchRotateHandleOffsetPx + hs / 2 + ring) / zoom
          : ring / zoom;
      for (final e in quickConnectSides.entries) {
        final d = e.value;
        final gap = touch ? touchGap(e.key) : deskGap;
        final at = f.toPage(Vec2(d.x * (halfW + gap), d.y * (halfH + gap)));
        if (touch && _arrowCoversAnother(own, at)) continue;
        arrows.add(
          QuickConnectArrow(
            node: sel.single.id,
            side: e.key,
            position: at,
            direction: f.axisX * d.x + f.axisY * d.y,
          ),
        );
      }
    }
    final hov = _toolOverlay.into ?? _hovered;
    final showHover =
        hov != null && document.contains(hov) && !_selection.contains(hov);
    return OverlayState(
      selectionOutlines: outlines,
      frame: frame,
      handles: handles,
      marquee: _toolOverlay.marquee,
      loop: _toolOverlay.loop,
      guides: _toolOverlay.guides,
      hovered: showHover ? hov : null,
      hoverOutline: showHover ? _outlineOf(document.node(hov)!) : null,
      ports: _toolOverlay.ports,
      connectorPreview: _toolOverlay.connectorPreview ?? _insert?.preview,
      quickArrows: arrows,
      liveStroke: _toolOverlay.liveStroke,
      trails: _toolOverlay.trails,
      sizeMatch: _toolOverlay.sizeMatch,
      penTip: _toolOverlay.tip ?? _penTip,
    );
  }

  double _headOf(BoxedNode n) => switch (timelineOf(scene, n)) {
    final line? when line.top > n.y => line.top - n.y,
    _ => double.infinity,
  };

  static const Set<HandleKind> _cornerHandles = {
    HandleKind.resizeNW,
    HandleKind.resizeNE,
    HandleKind.resizeSE,
    HandleKind.resizeSW,
  };

  PathData _outlineOf(Node n) => switch (n) {
    ShapeNode() || ConnectorNode() => scene.outlineOf(n.id),
    BoxedNode() => SelectionFrame.ofBox(n).path,
    _ => PathData.rect(scene.frameOf(n.id)),
  };

  List<Handle> _connectorHandles(ConnectorNode c) {
    final out = <Handle>[];
    final start = scene.endpointPosition(c.id, start: true);
    final end = scene.endpointPosition(c.id, start: false);
    out
      ..add(Handle(HandleKind.connectorStart, start))
      ..add(Handle(HandleKind.connectorEnd, end));
    if (c.points.isEmpty && isMessage(document, scene, c.from, c.to)) {
      return out;
    }
    final control = [start, ...c.points, end];
    final touch = touchDensity;
    final minLen =
        3 * (touch ? touchHandleHitPx : _settings.handleSizePx) / _camera.zoom;
    if (touch) {
      var length = 0.0;
      for (var i = 0; i + 1 < control.length; i++) {
        length += control[i].distanceTo(control[i + 1]);
      }
      if (length < minLen) return out;
    }
    for (var i = 0; i < c.points.length; i++) {
      out.add(Handle(HandleKind.waypoint, c.points[i], data: i));
    }
    final route = scene.routeOf(c.id);
    for (var i = 0; i + 1 < control.length; i++) {
      if (control[i].distanceTo(control[i + 1]) < minLen) continue;
      var mid = (control[i] + control[i + 1]) / 2;
      if (c.route != RouteKind.straight) {
        mid = route.path.nearestPoint(mid).point;
      }
      out.add(Handle(HandleKind.segmentMid, mid, data: i));
    }
    return out;
  }

  List<Handle> _paramHandles(ShapeNode n) {
    final def = shapes.resolve(n.shape);
    if (def.params.isEmpty) return const [];
    final values = def.resolveParams(n.props.map(K.params) ?? const {});
    return [
      for (final p in def.params)
        Handle(
          HandleKind.param,
          n.toPage.apply(p.handleAt(n.w, n.h, values[p.key] ?? p.defaultValue)),
          angle: n.rotation,
          data: p.key,
        ),
    ];
  }
}

final class _DocumentAwareIds implements IdGenerator {
  _DocumentAwareIds(this._c);
  final EditorController _c;

  @override
  NodeId next() => _c.newId();
}
