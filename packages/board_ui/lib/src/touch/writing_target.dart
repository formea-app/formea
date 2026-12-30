library;

import 'dart:async';
import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

final class WritingTarget extends ValueNotifier<ViewTransform> {
  WritingTarget(this.controller, {required TickerProvider vsync})
    : super(ViewTransform.identity) {
    _glide = AnimationController(vsync: vsync, duration: glideTime)
      ..addListener(_step);
    _unlisten = controller.changes.listen(_onChange);
  }

  final EditorController controller;

  static const double plainLine = 24;

  static const double linesTall = 1.6;

  static const double _over = 0.72;

  static const double aheadFrom = 0.75;

  static const double aheadBy = 0.6;

  static const Duration aheadAfter = Duration(milliseconds: 500);

  static const Duration glideTime = Duration(milliseconds: 180);

  late final AnimationController _glide;
  late final void Function() _unlisten;
  Timer? _ahead;
  bool _due = false;
  bool _showPending = false;

  double _width = 0, _height = 0;
  NodeId? _page;
  Vec2 _size = Vec2.zero;
  String? _paper;
  double _spacing = plainLine;
  double? _first;
  double _start = 0;
  Vec2 _from = Vec2.zero, _to = Vec2.zero;
  StripInsets _insets = StripInsets.zero;

  bool still = false;

  bool get isReady => _page != null && _width > 0;

  Rect2 get strip => Rect2.fromLTWH(
    value.origin.x,
    value.origin.y,
    _width / value.zoom,
    _height / value.zoom,
  );

  bool resize(double width, double height) {
    if (_disposed || width == _width && height == _height) return false;
    final first = _width == 0;
    _width = width;
    _height = height;
    if (first) {
      _place();
    } else {
      _measure();
      _goTo(_to, glide: false);
    }
    return true;
  }

  void forward() {
    if (_to.x >= _maxX - 0.5) return nextLine();
    _goTo(Vec2(_to.x + strip.width * aheadBy, _to.y));
  }

  void back() {
    _goTo(Vec2(_to.x - strip.width * aheadBy, _to.y));
    _start = math.min(_start, _to.x);
  }

  void nextLine() => _line(1);

  void previousLine() => _line(-1);

  void _line(int by) => _goTo(Vec2(_start, _snapped(_to.y + by * _spacing)));

  void drag(Vec2 delta) {
    hold();
    _goTo(_to + delta, glide: false, show: false);
  }

  void dropped() {
    _goTo(Vec2(_to.x, _snapped(_to.y)));
    _start = _to.x;
  }

  void hold() {
    _ahead?.cancel();
    _ahead = null;
    if (!_glide.isAnimating) return;
    _glide.stop();
    _to = value.origin;
  }

  void lifted(double x) {
    _due |= x > strip.left + strip.width * aheadFrom;
    if (_due && _to.x < _maxX - 0.5) _ahead = Timer(aheadAfter, forward);
  }

  double get _maxX => math.max(0, _size.x - _width / value.zoom);
  double get _maxY => math.max(0, _size.y - _height / value.zoom);

  double _snapped(double top) {
    final first = _first;
    if (first == null) return top;
    final over = _spacing * linesTall * _over;
    final k = math.max(0, ((top + over - first) / _spacing).round());
    return first + k * _spacing - over;
  }

  void _goTo(Vec2 at, {bool glide = true, bool show = true}) {
    _ahead?.cancel();
    _ahead = null;
    _due = false;
    _glide.stop();
    _from = value.origin;
    _to = Vec2(at.x.clamp(0.0, _maxX), at.y.clamp(0.0, _maxY));
    if (still || !glide) {
      value = ViewTransform(origin: _to, zoom: value.zoom);
    } else if (_to != _from) {
      _glide.forward(from: 0);
    }
    if (show) this.show();
  }

  void _step() {
    final t = Curves.easeOutCubic.transform(_glide.value);
    value = ViewTransform(origin: _from + (_to - _from) * t, zoom: value.zoom);
  }

  void _onChange(EditorChange change) {
    if (_width == 0) return;
    if (change.has(EditorChange.page | EditorChange.document)) {
      final page = _sheet;
      if (page?.id != _page) return _place();
      if (page != null && (page.paperSize != _size || page.paper != _paper)) {
        _measure();
        _goTo(_to, glide: false, show: false);
      }
    }
    if (controller.stripInsets != _insets) show();
  }

  PageNode? get _sheet {
    if (controller.strip == null) return null;
    final page = controller.document.node(controller.pageId);
    return page is PageNode ? page : null;
  }

  void _measure() {
    final page = _sheet;
    _page = page?.id;
    if (page == null) return;
    final size = _size = page.paperSize!;
    _paper = page.paper;
    final lines = PaperTemplates.resolve(
      _paper,
    )?.linesOf(PaperContext(size.x, size.y));
    _spacing = lines?.spacing ?? plainLine;
    _first = lines?.first;
    value = ViewTransform(
      origin: value.origin,
      zoom: math.max(_height / (_spacing * linesTall), _width / size.x),
    );
  }

  void _place() {
    _measure();
    if (_page == null) return;
    final c = controller;
    final insets = c.stripInsets;
    final middle = (insets.top + c.viewportSize.y - insets.bottom) / 2;
    final seen = c.camera.toPage(Vec2(0, middle));
    _goTo(
      Vec2(seen.x, _snapped(seen.y - _spacing * linesTall / 2)),
      glide: false,
    );
    _start = _to.x;
  }

  void show() {
    if (_showPending) return;
    _showPending = true;
    scheduleMicrotask(() {
      _showPending = false;
      if (_disposed || _page != controller.pageId || _page == null) return;
      _insets = controller.stripInsets;
      controller.revealRect(
        controller.pageId,
        Rect2.fromLTWH(_to.x, _to.y, _width / value.zoom, _height / value.zoom),
        margin: 0,
      );
    });
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _ahead?.cancel();
    _unlisten();
    _glide.dispose();
    super.dispose();
  }
}
