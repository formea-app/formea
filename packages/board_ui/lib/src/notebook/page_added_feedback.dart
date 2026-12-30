library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_ui.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/notice.dart';

class PageAddedFeedback extends StatefulWidget {
  const PageAddedFeedback({super.key, required this.controller});

  final EditorController controller;

  static const Duration glide = Duration(milliseconds: 420);

  static const Duration glow = Duration(milliseconds: 1100);

  @override
  State<PageAddedFeedback> createState() => _PageAddedFeedbackState();
}

class _PageAddedFeedbackState extends State<PageAddedFeedback>
    with TickerProviderStateMixin {
  void Function()? _unlisten;
  Set<NodeId> _pages = const {};
  NodeId? _page;
  Camera? _camera;

  late final AnimationController _glide = AnimationController(
    vsync: this,
    duration: PageAddedFeedback.glide,
  )..addListener(_step);
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: PageAddedFeedback.glow,
  );

  Camera? _from;
  Camera? _to;

  Camera? _set;

  bool _writing = false;

  @override
  void initState() {
    super.initState();
    _remember();
    _unlisten = widget.controller.changes.listen(_onChange);
  }

  @override
  void didUpdateWidget(PageAddedFeedback old) {
    super.didUpdateWidget(old);
    if (!identical(old.controller, widget.controller)) {
      _unlisten?.call();
      _stop();
      _remember();
      _unlisten = widget.controller.changes.listen(_onChange);
    }
  }

  @override
  void dispose() {
    _unlisten?.call();
    _glide.dispose();
    _glow.dispose();
    super.dispose();
  }

  void _remember() {
    final c = widget.controller;
    _pages = {for (final p in c.document.pages) p.id};
    _page = c.pageId;
    _camera = c.camera;
  }

  void _onChange(EditorChange change) {
    if (!mounted) return;
    final c = widget.controller;
    if (_writing) return;
    if (_glide.isAnimating && change.has(EditorChange.camera)) {
      if (c.isBusy && c.camera != _set) _stop();
    }
    final pages = {for (final p in c.document.pages) p.id};
    final added =
        change.has(EditorChange.document) &&
        pages.length == _pages.length + 1 &&
        !_pages.contains(c.pageId) &&
        pages.contains(c.pageId) &&
        _page != null &&
        pages.contains(_page) &&
        c.strip?.entryOf(c.pageId) != null;
    final before = _camera;
    final from = _page;
    if (added) {
      _pages = pages;
      _page = c.pageId;
      _show(before, from);
      _camera = c.camera;
      return;
    }
    _pages = pages;
    _page = c.pageId;
    if (!_glide.isAnimating) _camera = c.camera;
  }

  void _show(Camera? before, NodeId? from) {
    final c = widget.controller;
    final to = c.camera;
    final number = c.pageIndex + 1;
    final strip = c.strip;
    final fromSheet = from == null ? null : strip?.entryOf(from);
    final toSheet = strip?.entryOf(c.pageId);
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!calm && before != null && fromSheet != null && toSheet != null) {
      _from = Camera(
        origin: before.origin + fromSheet.origin,
        zoom: before.zoom,
      );
      _to = Camera(origin: to.origin + toSheet.origin, zoom: to.zoom);
      _glide.forward(from: 0);
      _step();
    }
    _glow.forward(from: 0);
    _notify(number);
    setState(() {});
  }

  void _step() {
    final a = _from;
    final b = _to;
    final c = widget.controller;
    final here = c.strip?.entryOf(c.pageId)?.origin;
    if (a == null || b == null || here == null) return;
    final t = BoardMotion.settleCurve.transform(_glide.value);
    final next = Camera(
      origin: Vec2(
        a.origin.x + (b.origin.x - a.origin.x) * t - here.x,
        a.origin.y + (b.origin.y - a.origin.y) * t - here.y,
      ),
      zoom: a.zoom + (b.zoom - a.zoom) * t,
    );
    _writing = true;
    try {
      c.camera = next;
    } finally {
      _writing = false;
    }
    _set = c.camera;
    if (_glide.isCompleted) {
      _from = null;
      _to = null;
    }
  }

  void _stop() {
    _glide.stop();
    _from = null;
    _to = null;
  }

  Future<void> _notify(int number) async {
    final host = context.findAncestorStateOfType<BoardNoticeHostState>();
    if (host == null) return;
    final c = widget.controller;
    final l = BoardL10n.of(context);
    final outcome = await host.show(
      message: l.notebookPageAdded(number),
      icon: LucideIcons.filePlus2,
      actionLabel: CommandUi.label(l, 'edit.undo'),
      duration: BoardMotion.notice,
    );
    if (outcome == NoticeOutcome.action && c.canRun('edit.undo')) {
      c.run('edit.undo');
    }
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: Listenable.merge([_glow, _glide]),
      builder: (context, _) {
        if (!_glow.isAnimating) return const SizedBox.expand();
        final c = widget.controller;
        final entry = c.strip?.entryOf(c.pageId);
        if (entry == null) return const SizedBox.expand();
        final cam = c.camera;
        final a = cam.toScreen(Vec2.zero);
        final b = cam.toScreen(Vec2(entry.frame.width, entry.frame.height));
        final fade = 1 - Curves.easeIn.transform(_glow.value);
        return CustomPaint(
          size: Size.infinite,
          painter: _EdgePainter(
            rect: Rect.fromLTRB(a.x, a.y, b.x, b.y),
            color: BoardTheme.of(context).accent.withValues(alpha: fade),
          ),
        );
      },
    ),
  );
}

class _EdgePainter extends CustomPainter {
  _EdgePainter({required this.rect, required this.color});

  final Rect rect;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      rect.inflate(1.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.rect != rect || old.color != color;
}
