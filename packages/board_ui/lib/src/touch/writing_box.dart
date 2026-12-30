library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart' hide kPrimaryButton;
import 'package:board_view/board_view.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kPrimaryButton;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/canvas_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/glass.dart';
import 'writing_target.dart';

bool canUseWritingBox(EditorController c) => c.strip != null;

void toggleWritingBox(EditorController c) =>
    c.updateSettings((s) => s.copyWith(writingBox: !s.writingBox));

class WritingBoxHost extends StatefulWidget {
  const WritingBoxHost({
    super.key,
    required this.controller,
    required this.enabled,
    required this.builder,
  });

  final EditorController controller;

  final bool enabled;

  final Widget Function(BuildContext context, WritingTarget? target) builder;

  @override
  State<WritingBoxHost> createState() => _WritingBoxHostState();
}

class _WritingBoxHostState extends State<WritingBoxHost>
    with TickerProviderStateMixin {
  WritingTarget? _target;

  bool get _open {
    final c = widget.controller;
    return widget.enabled &&
        c.settings.writingBox &&
        canUseWritingBox(c) &&
        c.textEdit == null &&
        (c.toolId == 'pen' || c.toolId == 'eraser');
  }

  @override
  void dispose() {
    _target?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: widget.controller,
    flags:
        EditorChange.settings |
        EditorChange.tool |
        EditorChange.page |
        EditorChange.textEdit,
    builder: (context, c, _) {
      final old = _target;
      if (old != null && (!_open || old.controller != c)) {
        _target = null;
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
      if (_open) _target ??= WritingTarget(c, vsync: this);
      _target?.still = MediaQuery.disableAnimationsOf(context);
      return widget.builder(context, _target);
    },
  );
}

class WritingFrame extends StatelessWidget {
  const WritingFrame({super.key, required this.target});

  final WritingTarget target;

  static const double _grip = 24;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final c = target.controller;
    return LayoutBuilder(
      builder: (context, box) => EditorBuilder(
        controller: c,
        flags: EditorChange.camera,
        builder: (context, _, _) => ValueListenableBuilder(
          valueListenable: target,
          builder: (context, _, _) {
            if (!target.isReady) return const SizedBox.shrink();
            final strip = target.strip;
            final at = Rect.fromPoints(
              toUiOffset(c.camera.toScreen(strip.topLeft)),
              toUiOffset(c.camera.toScreen(strip.bottomRight)),
            );
            const reach = 44.0;
            final x = (at.right + _grip / 2 + BoardSpace.xs).clamp(
              reach / 2,
              (box.maxWidth - reach / 2).clamp(reach / 2, double.infinity),
            );
            return Stack(
              children: [
                Positioned.fromRect(
                  rect: at,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: t.accent.withValues(alpha: 0.05),
                        border: Border.all(color: t.accent, width: 1.5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: x - reach / 2,
                  top: at.center.dy - reach / 2,
                  width: reach,
                  height: reach,
                  child: Semantics(
                    label: BoardL10n.of(context).writingMoveLabel,
                    child: GestureDetector(
                      key: const ValueKey('writing:grip'),
                      behavior: HitTestBehavior.opaque,
                      onPanUpdate: (d) => target.drag(
                        Vec2(d.delta.dx, d.delta.dy) * (1 / c.camera.zoom),
                      ),
                      onPanEnd: (_) => target.dropped(),
                      onPanCancel: target.dropped,
                      child: Center(
                        child: Container(
                          width: _grip,
                          height: _grip,
                          decoration: BoxDecoration(
                            color: t.accent,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            LucideIcons.move,
                            size: 14,
                            color: t.onAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class WritingBox extends StatelessWidget {
  const WritingBox({
    super.key,
    required this.target,
    this.images,
    this.backdrops,
  });

  final WritingTarget target;

  final AssetImages? images;

  final PageBackdrops? backdrops;

  static const double areaHeight = 104;

  void _fit(Size size) {
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      if (!target.resize(size.width, size.height)) return;
      binding
        ..addPostFrameCallback((_) => target.show())
        ..scheduleFrame();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    Widget button(String key, String label, IconData icon, VoidCallback run) =>
        ChromeButton(
          key: ValueKey('writing:$key'),
          tooltip: label,
          icon: icon,
          onPressed: run,
        );
    return Listener(
      behavior: HitTestBehavior.opaque,
      child: GlassPanel(
        key: const ValueKey('writing:box'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                button(
                  'back',
                  l.writingBackLabel,
                  LucideIcons.arrowLeft,
                  target.back,
                ),
                button(
                  'forward',
                  l.writingForwardLabel,
                  LucideIcons.arrowRight,
                  target.forward,
                ),
                button(
                  'previousLine',
                  l.writingPreviousLineLabel,
                  LucideIcons.arrowUp,
                  target.previousLine,
                ),
                button(
                  'nextLine',
                  l.writingNextLineLabel,
                  LucideIcons.cornerDownLeft,
                  target.nextLine,
                ),
                const Spacer(),
                button(
                  'close',
                  l.writingBoxCloseLabel,
                  LucideIcons.x,
                  () => toggleWritingBox(target.controller),
                ),
              ],
            ),
            SizedBox(
              height: areaHeight,
              child: Semantics(
                label: l.writingBoxLabel,
                child: LayoutBuilder(
                  builder: (context, box) {
                    _fit(box.biggest);
                    return _WritingArea(
                      key: ObjectKey(target),
                      target: target,
                      images: images,
                      backdrops: backdrops,
                      theme: boardCanvasThemeOf(context),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WritingArea extends StatefulWidget {
  const _WritingArea({
    super.key,
    required this.target,
    required this.images,
    required this.backdrops,
    required this.theme,
  });

  final WritingTarget target;
  final AssetImages? images;
  final PageBackdrops? backdrops;
  final BoardViewTheme theme;

  @override
  State<_WritingArea> createState() => _WritingAreaState();
}

class _WritingAreaState extends State<_WritingArea> {
  late final EditorController _c = widget.target.controller;
  late final InputBridge _bridge = InputBridge(_c);
  late final SceneChanges _changes = SceneChanges(_c.scene);
  late final void Function() _unlisten;
  late NodePictureCache _cache;
  final ValueNotifier<SheetStrip?> _sheets = ValueNotifier(null);
  final ValueNotifier<LiveStroke?> _stroke = ValueNotifier(null);
  final PaperArtCache _art = PaperArtCache();

  PointerInput? _writing;

  @override
  void initState() {
    super.initState();
    _cache = _newCache();
    _sheets.value = SheetStrip.of(_c);
    _unlisten = _c.changes.listen(_onChange);
  }

  @override
  void didUpdateWidget(_WritingArea old) {
    super.didUpdateWidget(old);
    if (identical(old.images, widget.images)) return;
    _cache.dispose();
    _cache = _newCache();
  }

  @override
  void dispose() {
    final open = _writing;
    if (open != null) {
      final c = _c;
      scheduleMicrotask(
        () => c.pointer(open.copyWith(phase: PointerPhase.cancel)),
      );
    }
    _unlisten();
    _changes.dispose();
    _cache.dispose();
    _art.dispose();
    _sheets.dispose();
    _stroke.dispose();
    super.dispose();
  }

  ColorValue get _paper {
    final page = _c.document.node(_c.pageId);
    return page is PageNode
        ? page.background ?? ColorValue.white
        : ColorValue.white;
  }

  NodePictureCache _newCache() => NodePictureCache(
    _c.scene,
    context: PaintContext(background: _paper, images: widget.images),
  );

  void _onChange(EditorChange change) {
    if (change.has(EditorChange.overlay)) {
      _stroke.value = _c.toolOverlay.liveStroke;
    }
    if (change.has(EditorChange.page | EditorChange.document)) {
      _cache.background = _paper;
      _sheets.value = SheetStrip.of(_c);
    }
    if (change.has(EditorChange.page) && mounted) setState(() {});
  }

  void _onPointer(PointerEvent e) {
    final writing = _writing;
    if (e is PointerDownEvent
        ? writing != null
        : writing?.pointer != e.pointer) {
      return;
    }
    if (e is PointerDownEvent) {
      if (e.buttons & ~kPrimaryButton != 0 &&
          e.kind == PointerDeviceKind.mouse) {
        return;
      }
      final s = _c.settings;
      if (e.kind == PointerDeviceKind.touch &&
          s.penOnlyDrawing &&
          !s.fingerDraws) {
        return;
      }
      widget.target.hold();
    }
    final read = _bridge.toPointerInput(e);
    if (read == null) return;
    final input = _onCanvas(read);
    _writing = e is PointerDownEvent || e is PointerMoveEvent ? input : null;
    _c.pointer(input);
    if (_writing != null) return;
    if (read.kind == PointerKind.touch) _c.assumePointerKind(PointerKind.touch);
    if (e is PointerUpEvent && _c.toolId == 'pen') {
      widget.target.lifted(
        widget.target.value.toPage(toUiOffset(read.position)).x,
      );
    }
  }

  PointerInput _onCanvas(PointerInput e) {
    final view = widget.target.value;
    Vec2 at(Vec2 p) => _c.camera.toScreen(view.toPage(toUiOffset(p)));
    return PointerInput(
      pointer: e.pointer,
      phase: e.phase,
      kind: e.kind == PointerKind.touch ? PointerKind.mouse : e.kind,
      position: at(e.position),
      buttons: e.buttons,
      pressure: e.pressure,
      hasPressure: e.hasPressure,
      altitude: e.altitude,
      azimuth: e.azimuth,
      timeMs: e.timeMs,
      samples: [
        for (final s in e.samples)
          PointerSample(
            position: at(s.position),
            timeMs: s.timeMs,
            pressure: s.pressure,
            altitude: s.altitude,
            azimuth: s.azimuth,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.target;
    final theme = widget.theme;
    final accent = BoardTheme.of(context).accent;
    return Listener(
      key: const ValueKey('writing:area'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onPointer,
      onPointerMove: _onPointer,
      onPointerUp: _onPointer,
      onPointerCancel: _onPointer,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: PaperPainter(
                  document: _c.document,
                  sheets: _sheets,
                  view: target,
                  art: _art,
                  backdrops: widget.backdrops,
                  desk: theme.desk,
                  shadow: theme.sheetShadow,
                  deskInk: theme.deskInk,
                  devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                ),
              ),
            ),
            IgnorePointer(
              child: Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 1 - WritingTarget.aheadFrom,
                  heightFactor: 1,
                  child: ColoredBox(color: accent.withValues(alpha: 0.07)),
                ),
              ),
            ),
            RepaintBoundary(
              child: CustomPaint(
                painter: ScenePainter(
                  scene: _c.scene,
                  page: _c.pageId,
                  view: target,
                  cache: _cache,
                  changes: _changes,
                  sheets: _sheets,
                ),
              ),
            ),
            RepaintBoundary(
              child: CustomPaint(
                painter: LiveInkPainter(
                  stroke: _stroke,
                  view: target,
                  sheets: _sheets,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
