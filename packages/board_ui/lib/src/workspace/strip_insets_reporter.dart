library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../theme/board_theme.dart';
import '../theme/density.dart';

final class StripChromeKeys {
  final GlobalKey topBar = GlobalKey(debugLabel: 'top controls');

  final GlobalKey topDock = GlobalKey(debugLabel: 'dock over the canvas');

  final GlobalKey findBar = GlobalKey(debugLabel: 'find bar');

  final GlobalKey bottomDock = GlobalKey(debugLabel: 'dock at the bottom');

  final GlobalKey bottomBar = GlobalKey(debugLabel: 'corner controls');

  final GlobalKey pagePill = GlobalKey(debugLabel: 'page pill');

  final GlobalKey presentBar = GlobalKey(debugLabel: 'present bar');
}

double tallestDockHeight(double height, double row) =>
    height > 2 * row ? height : height + BoardSpace.xs + row;

StripInsets measureStripInsets({
  required RenderBox canvas,
  RenderBox? topBar,
  RenderBox? topDock,
  RenderBox? findBar,
  RenderBox? bottomDock,
  required double dockRow,
  Iterable<RenderBox> bottom = const [],
  double windowHeight = 0,
  double keyboard = 0,
  double covered = 0,
}) {
  final h = canvas.size.height;
  final canvasTop = canvas.localToGlobal(Offset.zero).dy;
  final canvasBottom = canvasTop + h;
  var top = 0.0;
  if (topBar != null && topBar.size.height > 0) {
    top = topBar.localToGlobal(Offset(0, topBar.size.height)).dy - canvasTop;
  }
  if (findBar != null && findBar.size.height > 0) {
    final find =
        findBar.localToGlobal(Offset(0, findBar.size.height)).dy - canvasTop;
    if (find > top) top = find;
  }
  if (topDock != null && topDock.size.height > 0) {
    final dock =
        topDock.localToGlobal(Offset.zero).dy -
        canvasTop +
        tallestDockHeight(topDock.size.height, dockRow);
    if (dock > top) top = dock;
  }
  var low = 0.0;
  if (bottomDock != null && bottomDock.size.height > 0) {
    final dockBottom = bottomDock
        .localToGlobal(Offset(0, bottomDock.size.height))
        .dy;
    low =
        canvasBottom -
        dockBottom +
        tallestDockHeight(bottomDock.size.height, dockRow);
  }
  for (final b in bottom) {
    if (b.size.height <= 0) continue;
    final cover = canvasBottom - b.localToGlobal(Offset.zero).dy;
    if (cover > low) low = cover;
  }
  if (keyboard > 0 || covered > 0) {
    final byKeyboard = keyboard <= 0
        ? 0.0
        : (canvasBottom - (windowHeight - keyboard)).clamp(0.0, h);
    if (byKeyboard + covered > low) low = byKeyboard + covered;
  }
  return StripInsets(top: top.clamp(0.0, h), bottom: low.clamp(0.0, h));
}

class StripInsetsReporter extends StatefulWidget {
  const StripInsetsReporter({
    super.key,
    required this.controller,
    required this.canvasKey,
    required this.builder,
    this.covered,
  });

  final EditorController controller;

  final GlobalKey canvasKey;

  final ValueListenable<double>? covered;

  final Widget Function(BuildContext context, StripChromeKeys keys) builder;

  @override
  State<StripInsetsReporter> createState() => _StripInsetsReporterState();
}

class _StripInsetsReporterState extends State<StripInsetsReporter> {
  final StripChromeKeys _keys = StripChromeKeys();
  void Function()? _unlisten;
  bool _pending = false;

  double _keyboard = 0;
  double _window = 0;
  double _row = BoardDensity.mouse.minTarget;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(StripInsetsReporter old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller || old.covered != widget.covered) {
      _stopListening(old);
      _listen();
    }
  }

  @override
  void dispose() {
    _stopListening(widget);
    super.dispose();
  }

  static final EditorChange _chromeChanges =
      EditorChange.page |
      EditorChange.document |
      EditorChange.tool |
      EditorChange.settings;

  void _listen() {
    _unlisten = widget.controller.changes.listen((change) {
      if (change.has(_chromeChanges)) _schedule(newFrame: true);
    });
    widget.covered?.addListener(_onCovered);
  }

  void _stopListening(StripInsetsReporter w) {
    _unlisten?.call();
    _unlisten = null;
    w.covered?.removeListener(_onCovered);
  }

  void _onCovered() => _schedule(newFrame: true);

  void _schedule({bool newFrame = false}) {
    if (_pending) return;
    _pending = true;
    SchedulerBinding.instance.addPostFrameCallback((_) => _report());
    if (newFrame) SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _report() {
    _pending = false;
    if (!mounted) return;
    final canvas = _box(widget.canvasKey);
    if (canvas == null) return;
    final presenting = _box(_keys.presentBar);
    RenderBox? chrome(GlobalKey key) => presenting == null ? _box(key) : null;
    final next = measureStripInsets(
      canvas: canvas,
      topBar: chrome(_keys.topBar),
      topDock: chrome(_keys.topDock),
      findBar: chrome(_keys.findBar),
      bottomDock: chrome(_keys.bottomDock),
      dockRow: _row,
      bottom: [?presenting, ?chrome(_keys.bottomBar), ?chrome(_keys.pagePill)],
      windowHeight: _window,
      keyboard: _keyboard,
      covered: widget.covered?.value ?? 0,
    );
    final c = widget.controller;
    final now = c.stripInsets;
    if ((next.top - now.top).abs() < 0.5 &&
        (next.bottom - now.bottom).abs() < 0.5) {
      return;
    }
    c.stripInsets = next;
  }

  static RenderBox? _box(GlobalKey key) {
    final o = key.currentContext?.findRenderObject();
    return o is RenderBox && o.attached && o.hasSize ? o : null;
  }

  @override
  Widget build(BuildContext context) {
    _keyboard = MediaQuery.viewInsetsOf(context).bottom;
    _window = MediaQuery.sizeOf(context).height;
    _row = BoardDensity.of(context).minTarget;
    _schedule();
    return widget.builder(context, _keys);
  }
}
