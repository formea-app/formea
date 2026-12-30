library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../render/asset_images.dart';
import '../render/convert.dart';
import '../render/grid_painter.dart';
import '../render/page_backdrops.dart';
import '../render/paint_context.dart';
import '../render/paper_paint.dart';
import '../render/paper_painter.dart';
import '../render/picture_cache.dart';
import '../render/scene_painter.dart';
import '../render/sheet_strip.dart';
import '../render/text_layout.dart';
import '../render/view_transform.dart';
import 'board_view_theme.dart';
import 'cursors.dart';
import 'input_bridge.dart';
import 'layer_painter.dart';
import 'live_ink_painter.dart';
import 'overlay_painter.dart';
import 'text_edit_overlay.dart';

typedef BoardContextMenuCallback =
    void Function(ContextMenuRequest request, Offset globalPosition);

typedef BoardQuickInsertCallback =
    void Function(QuickInsertRequest request, Offset globalPosition);

class BoardView extends StatefulWidget {
  const BoardView({
    super.key,
    required this.controller,
    this.background,
    this.focusNode,
    this.autofocus = false,
    this.theme = BoardViewTheme.standard,
    this.assetImages,
    this.onContextMenu,
    this.onOpenLink,
    this.onClipboardWrite,
    this.onHistoryNotice,
    this.onQuickInsert,
    this.obscuredBottom = 0,
    this.backdrops,
  });

  final EditorController controller;

  final Color? background;

  final FocusNode? focusNode;

  final bool autofocus;

  final BoardViewTheme theme;

  final AssetImages? assetImages;

  final BoardContextMenuCallback? onContextMenu;

  final ValueChanged<OpenLinkRequest>? onOpenLink;

  final ValueChanged<ClipboardWriteRequest>? onClipboardWrite;

  final ValueChanged<HistoryNoticeRequest>? onHistoryNotice;

  final BoardQuickInsertCallback? onQuickInsert;

  final PageBackdrops? backdrops;

  final double obscuredBottom;

  @override
  State<BoardView> createState() => _BoardViewState();
}

@immutable
final class _PageLook {
  const _PageLook(
    this.page,
    this.grid,
    this.spacing,
    this.background, {
    this.sheet = false,
  });

  final NodeId page;
  final GridKind grid;
  final double spacing;
  final ColorValue? background;

  final bool sheet;

  @override
  bool operator ==(Object other) =>
      other is _PageLook &&
      other.page == page &&
      other.grid == grid &&
      other.spacing == spacing &&
      other.background == background &&
      other.sheet == sheet;

  @override
  int get hashCode => Object.hash(page, grid, spacing, background, sheet);
}

final class _Tick extends ChangeNotifier {
  void fire() => notifyListeners();
}

class _BoardViewState extends State<BoardView>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<ViewTransform> _view = ValueNotifier(
    ViewTransform.identity,
  );
  final _Tick _overlayTick = _Tick();
  final ValueNotifier<LiveStroke?> _stroke = ValueNotifier(null);
  final ValueNotifier<TextEditSession?> _session = ValueNotifier(null);
  final ValueNotifier<NodeId?> _suppressed = ValueNotifier(null);
  final ValueNotifier<CursorKind> _cursor = ValueNotifier(CursorKind.basic);
  final ValueNotifier<SheetStrip?> _sheets = ValueNotifier(null);
  final ValueNotifier<double> _addZone = ValueNotifier(1);
  final PaperArtCache _art = PaperArtCache();
  Object? _sheetSource;
  final FocusNode _textFocus = FocusNode(debugLabel: 'BoardView text');
  FocusNode? _ownFocus;

  late InputBridge _bridge;
  late SceneChanges _sceneChanges;
  late NodePictureCache _cache;
  late _PageLook _look;
  final List<void Function()> _unlisten = [];
  Size? _reportedSize;

  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  double _keyboardCover = 0;

  LayerPainter? _grid;
  Object? _gridConfig;
  LayerPainter? _paper;
  Object? _paperConfig;
  LayerPainter? _scene;
  LayerPainter? _ink;
  LayerPainter? _overlay;

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'BoardView'));

  EditorController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _textFocus.addListener(_onTextFocus);
    PaintingBinding.instance.systemFonts.addListener(_onFonts);
    _attach();
  }

  bool _fontsPending = false;

  void _onFonts() {
    if (_fontsPending) return;
    _fontsPending = true;
    SchedulerBinding.instance.scheduleFrameCallback((_) {
      _fontsPending = false;
      if (!mounted) return;
      if (_c.scene.textMeasurer case final FlutterTextMeasurer m) m.clear();
      _cache.clear();
      _c.scene.invalidateAll();
      _sceneChanges.refresh();
    });
  }

  @override
  void didUpdateWidget(BoardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      _detach();
      _attach();
      return;
    }
    if (!identical(oldWidget.assetImages, widget.assetImages)) {
      _cache.dispose();
      _cache = _newCache();
      _scene = null;
    } else if (oldWidget.background != widget.background ||
        oldWidget.theme.canvas != widget.theme.canvas) {
      _cache.background = fromUiColor(_canvasColor);
    }
    if (oldWidget.theme != widget.theme) _overlay = null;
    if (!identical(oldWidget.backdrops, widget.backdrops)) _paper = null;
    if (oldWidget.obscuredBottom != widget.obscuredBottom) _reportObscured();
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onFonts);
    _ticker.dispose();
    _detach();
    _textFocus
      ..removeListener(_onTextFocus)
      ..dispose();
    _ownFocus?.dispose();
    _view.dispose();
    _overlayTick.dispose();
    _stroke.dispose();
    _session.dispose();
    _suppressed.dispose();
    _cursor.dispose();
    _sheets.dispose();
    _addZone.dispose();
    _art.dispose();
    super.dispose();
  }

  void _attach() {
    final c = _c;
    _bridge = InputBridge(c);
    _look = _lookOf(c);
    _sceneChanges = SceneChanges(c.scene);
    _cache = _newCache();
    _view.value = ViewTransform(origin: c.camera.origin, zoom: c.camera.zoom);
    _stroke.value = c.toolOverlay.liveStroke;
    _session.value = c.textEdit;
    _suppressed.value = c.textEdit?.nodeId;
    _cursor.value = c.cursor;
    _sheetSource = null;
    _syncSheets();
    _addZone.value = c.addZoneShown;
    _scene = _ink = _overlay = _paper = null;
    _unlisten
      ..add(c.changes.listen(_onChange))
      ..add(c.requests.listen(_onRequest));
    final size = _reportedSize;
    if (size != null) {
      _reportedSize = null;
      _reportSize(size);
    }
    _reportObscured();
  }

  void _detach() {
    if (_ticker.isActive) _ticker.stop();
    for (final u in _unlisten) {
      u();
    }
    _unlisten.clear();
    _cache.dispose();
    _sceneChanges.dispose();
  }

  NodePictureCache _newCache() => NodePictureCache(
    _c.scene,
    context: PaintContext(
      background: fromUiColor(_canvasColor),
      images: widget.assetImages,
    ),
  );

  _PageLook _lookOf(EditorController c) {
    final page = c.document.node(c.pageId);
    if (page is! PageNode) {
      return _PageLook(c.pageId, GridKind.none, 20, null);
    }
    if (c.strip != null) {
      return _PageLook(
        page.id,
        GridKind.none,
        page.gridSize,
        page.background ?? ColorValue.white,
        sheet: true,
      );
    }
    return _PageLook(
      page.id,
      c.settings.showGrid ? page.grid : GridKind.none,
      page.gridSize,
      page.background,
    );
  }

  Color get _canvasColor {
    final own = _look.background;
    if (own != null) return toUiColor(own);
    return widget.background ?? widget.theme.canvas;
  }

  void _onChange(EditorChange change) {
    final c = _c;
    if (change.has(EditorChange.camera)) {
      _view.value = ViewTransform(origin: c.camera.origin, zoom: c.camera.zoom);
    }
    if (change.has(
      EditorChange.camera | EditorChange.document | EditorChange.page,
    )) {
      _addZone.value = c.addZoneShown;
    }
    if (change.has(EditorChange.overlay)) {
      _overlayTick.fire();
      _stroke.value = c.toolOverlay.liveStroke;
      _cursor.value = c.cursor;
    }
    if (change.has(EditorChange.textEdit)) _onTextEdit();
    _syncTicker();
    if (change.has(
      EditorChange.document | EditorChange.page | EditorChange.settings,
    )) {
      _syncSheets();
      final look = _lookOf(c);
      if (look != _look) {
        _rebuild(() {
          final pageChanged = look.page != _look.page;
          _look = look;
          _cache.background = fromUiColor(_canvasColor);
          if (pageChanged) _scene = null;
        });
      }
    }
  }

  void _onTextEdit() {
    final s = _c.textEdit;
    final before = _session.value;
    _session.value = s;
    _suppressed.value = s?.nodeId;
    if (s != null &&
        (before == null ||
            before.nodeId != s.nodeId ||
            before.slot != s.slot)) {
      _textFocus.requestFocus();
    } else if (s == null && before != null && _textFocus.hasFocus) {
      _focus.requestFocus();
    }
  }

  void _onTextFocus() {
    if (!_textFocus.hasFocus && _c.textEdit != null) _c.commitTextEdit();
  }

  void _onRequest(EditorRequest request) {
    scheduleMicrotask(() {
      if (!mounted) return;
      switch (request) {
        case ContextMenuRequest():
          final cb = widget.onContextMenu;
          if (cb == null) return;
          final box = context.findRenderObject();
          final local = toUiOffset(request.screenPosition);
          cb(request, box is RenderBox ? box.localToGlobal(local) : local);
        case OpenLinkRequest():
          widget.onOpenLink?.call(request);
        case ClipboardWriteRequest():
          widget.onClipboardWrite?.call(request);
        case HistoryNoticeRequest():
          widget.onHistoryNotice?.call(request);
        case ContentsDeletedRequest() ||
            PenPaletteRequest() ||
            RestHandRequest():
          break;
        case QuickInsertRequest():
          final cb = widget.onQuickInsert;
          if (cb == null) return;
          final box = context.findRenderObject();
          final local = toUiOffset(request.screenPosition);
          cb(request, box is RenderBox ? box.localToGlobal(local) : local);
        case HapticRequest(:final kind):
          switch (kind) {
            case HapticKind.snap:
              unawaited(HapticFeedback.selectionClick());
            case HapticKind.menu:
              unawaited(HapticFeedback.mediumImpact());
          }
      }
    });
  }

  void _syncTicker() {
    if (!mounted) return;
    final wants = _c.wantsTicks;
    if (wants && !_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    } else if (!wants && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = elapsed - _lastTick;
    _lastTick = elapsed;
    if (dt > Duration.zero) _c.tick(dt.inMicroseconds / 1000);
    _syncTicker();
  }

  void _onKeyboardInset(double inset) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      var cover = 0.0;
      final box = context.findRenderObject();
      if (inset > 0 && box is RenderBox && box.hasSize) {
        final screen = MediaQuery.maybeSizeOf(context);
        final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
        if (screen != null) {
          cover = (bottom - (screen.height - inset)).clamp(0, box.size.height);
        }
      }
      if (cover == _keyboardCover) return;
      _keyboardCover = cover;
      _reportObscured();
    });
  }

  void _reportObscured() {
    if (_c.obscuredBottom == _keyboardCover + widget.obscuredBottom) return;
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      _c.obscuredBottom = _keyboardCover + widget.obscuredBottom;
      return;
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _c.obscuredBottom = _keyboardCover + widget.obscuredBottom;
    });
  }

  void _rebuild(VoidCallback change) {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      change();
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
      return;
    }
    setState(change);
  }

  void _reportSize(Size size) {
    if (size == _reportedSize) return;
    _reportedSize = size;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _reportedSize == size) {
        _c.viewportSize = Vec2(size.width, size.height);
      }
    });
  }

  void _onPointerDown(PointerDownEvent e) {
    final taken = _bridge.pointer(e);
    _syncTicker();
    if (!taken) return;
    if (_c.textEdit != null) {
      _textFocus.requestFocus();
    } else {
      _focus.requestFocus();
    }
  }

  void _onPointer(PointerEvent e) {
    _bridge.pointer(e);
    _syncTicker();
  }

  void _onExit(PointerExitEvent e) => _c.endHover();

  KeyEventResult _onKey(FocusNode node, KeyEvent e) => _bridge.key(e);

  void _onFocusChange(bool focused) {
    if (!focused) _bridge.releaseKeys();
  }

  void _syncSheets() {
    final c = _c;
    final source = c.strip;
    if (identical(source, _sheetSource) && c.pageId == _sheets.value?.current) {
      return;
    }
    _sheetSource = source;
    _sheets.value = source == null ? null : SheetStrip.of(c);
  }

  LayerPainter _gridPainter(double dpr) {
    final theme = widget.theme;
    final config = (
      _look.grid,
      _look.spacing,
      theme.grid,
      theme.gridMajor,
      dpr,
    );
    final existing = _grid;
    if (existing != null && config == _gridConfig) return existing;
    _gridConfig = config;
    return _grid = LayerPainter(
      BoardLayer.grid,
      GridPainter(
        view: _view,
        kind: _look.grid,
        spacing: _look.spacing,
        color: theme.grid,
        majorColor: theme.gridMajor,
        devicePixelRatio: dpr,
      ),
      repaint: _view,
    );
  }

  LayerPainter _paperPainter(double dpr) {
    final theme = widget.theme;
    final config = (theme.desk, theme.sheetShadow, theme.deskInk, dpr);
    final existing = _paper;
    if (existing != null && config == _paperConfig) return existing;
    _paperConfig = config;
    final backdrops = widget.backdrops;
    return _paper = LayerPainter(
      BoardLayer.grid,
      PaperPainter(
        document: _c.document,
        sheets: _sheets,
        view: _view,
        art: _art,
        backdrops: backdrops,
        addZone: _addZone,
        desk: theme.desk,
        shadow: theme.sheetShadow,
        deskInk: theme.deskInk,
        devicePixelRatio: dpr,
      ),
      repaint: Listenable.merge([_view, _sheets, backdrops, _addZone]),
    );
  }

  LayerPainter _scenePainter() => _scene ??= LayerPainter(
    BoardLayer.scene,
    ScenePainter(
      scene: _c.scene,
      page: _look.page,
      view: _view,
      cache: _cache,
      changes: _sceneChanges,
      textSuppressed: _suppressed,
      sheets: _sheets,
    ),
    repaint: Listenable.merge([
      _view,
      _sceneChanges,
      _suppressed,
      _sheets,
      widget.assetImages,
    ]),
  );

  LayerPainter _inkPainter() => _ink ??= LayerPainter(
    BoardLayer.ink,
    LiveInkPainter(stroke: _stroke, view: _view, sheets: _sheets),
    repaint: Listenable.merge([_stroke, _view, _sheets]),
  );

  LayerPainter _overlayPainter() => _overlay ??= LayerPainter(
    BoardLayer.overlay,
    OverlayPainter(
      controller: _c,
      view: _view,
      theme: widget.theme,
      repaint: _overlayTick,
    ),
    repaint: _overlayTick,
  );

  @override
  Widget build(BuildContext context) {
    final dpr =
        MediaQuery.maybeDevicePixelRatioOf(context) ??
        View.maybeOf(context)?.devicePixelRatio ??
        1.0;
    final drawing = Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          key: const ValueKey(BoardLayer.grid),
          child: _look.sheet
              ? CustomPaint(painter: _paperPainter(dpr))
              : ColoredBox(
                  color: _canvasColor,
                  child: CustomPaint(painter: _gridPainter(dpr)),
                ),
        ),
        RepaintBoundary(
          key: const ValueKey(BoardLayer.scene),
          child: CustomPaint(painter: _scenePainter()),
        ),
        RepaintBoundary(
          key: const ValueKey(BoardLayer.ink),
          child: CustomPaint(painter: _inkPainter()),
        ),
        RepaintBoundary(
          key: const ValueKey(BoardLayer.overlay),
          child: CustomPaint(painter: _overlayPainter()),
        ),
      ],
    );
    final layers = Stack(
      fit: StackFit.expand,
      children: [
        _CanvasSemantics(focus: _focus, child: drawing),
        RepaintBoundary(
          key: const ValueKey(BoardLayer.text),
          child: TextEditOverlay(
            controller: _c,
            session: _session,
            view: _view,
            focusNode: _textFocus,
            theme: widget.theme,
            onFieldPointer: _bridge.claimPointer,
          ),
        ),
      ],
    );
    return Focus(
      focusNode: _focus,
      autofocus: widget.autofocus,
      onKeyEvent: _onKey,
      onFocusChange: _onFocusChange,
      includeSemantics: false,
      child: ValueListenableBuilder<CursorKind>(
        valueListenable: _cursor,
        builder: (context, cursor, child) => MouseRegion(
          cursor: mouseCursorFor(cursor),
          onExit: _onExit,
          child: child,
        ),
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointer,
          onPointerUp: _onPointer,
          onPointerCancel: _onPointer,
          onPointerHover: _onPointer,
          onPointerSignal: (e) => _bridge.signal(e),
          onPointerPanZoomStart: (e) => _bridge.panZoomStart(e),
          onPointerPanZoomUpdate: (e) => _bridge.panZoomUpdate(e),
          onPointerPanZoomEnd: (e) => _bridge.panZoomEnd(e),
          child: ClipRect(
            child: LayoutBuilder(
              builder: (context, constraints) {
                assert(
                  constraints.hasBoundedWidth && constraints.hasBoundedHeight,
                  'BoardView needs a bounded size (put it in an Expanded or a '
                  'SizedBox).',
                );
                _reportSize(constraints.biggest);
                return _KeyboardInset(onInset: _onKeyboardInset, child: layers);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CanvasSemantics extends StatelessWidget {
  const _CanvasSemantics({required this.focus, required this.child});

  final FocusNode focus;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: focus,
    builder: (context, child) => Semantics(
      container: true,
      focusable: focus.canRequestFocus,
      focused: focus.hasPrimaryFocus,
      onFocus:
          defaultTargetPlatform != TargetPlatform.iOS && focus.canRequestFocus
          ? focus.requestFocus
          : null,
      child: child,
    ),
    child: child,
  );
}

class _KeyboardInset extends StatefulWidget {
  const _KeyboardInset({required this.onInset, required this.child});

  final ValueChanged<double> onInset;
  final Widget child;

  @override
  State<_KeyboardInset> createState() => _KeyboardInsetState();
}

class _KeyboardInsetState extends State<_KeyboardInset> {
  double? _last;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.maybeViewInsetsOf(context)?.bottom ?? 0;
    if (inset != _last) {
      _last = inset;
      widget.onInset(inset);
    }
    return widget.child;
  }
}
