library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../cursor.dart';
import '../input.dart';
import '../overlay.dart';
import 'attach.dart';
import 'tool.dart';

part 'pen_figure.dart';
part 'pen_scribble.dart';

final class PenTool extends Tool {
  PenTool();

  List<InkSample>? _samples;
  Rect2 _bounds = Rect2.zero;
  _PenRest? _rest;

  NodeId? _startsOn;

  bool _drewFigure = false;
  int _t0 = 0;
  InkBrush _brush = InkBrush.pen;
  ColorValue _color = ColorValue.ink;
  double _size = 3;

  @override
  String get id => 'pen';

  InkBrush get brush => _brush;

  ColorValue get color => _color;

  double get size => _size;

  @override
  bool get isBusy => _samples != null || _drewFigure;

  @override
  CursorKind cursorFor(EditorController c, Vec2 pagePoint) => CursorKind.pen;

  @override
  void activate(EditorController c, Map<String, Object?> args) {
    final ink = c.settings.ink.resolve(c.profile.inkDefaults, asked: args);
    _brush = ink.brush;
    _color = ink.color;
    _size = ink.size;
  }

  @override
  void pointer(EditorController c, PointerInput e, Vec2 page) {
    switch (e.phase) {
      case PointerPhase.down:
        _t0 = e.timeMs;
        _samples = [_sample(e, page, e.pressure, e.altitude, e.azimuth, _t0)];
        _bounds = Rect2.fromPoints([page]);
        _rest = _PenRest(e);
        _startsOn = _brush == InkBrush.highlighter
            ? null
            : _landing(c, page).node;
        _drewFigure = false;
        _show(c);
      case PointerPhase.move:
        final s = _samples;
        if (s == null) return;
        if (_extend(c, s, e, page)) _show(c);
        _bounds = _bounds.union(Rect2.fromPoints([page]));
        _rest?.move(e, s.length);
      case PointerPhase.up:
        final s = _samples;
        if (s != null && e.samples.isNotEmpty) _extend(c, s, e, page);
        _samples = null;
        _rest = null;
        _drewFigure = false;
        c.setToolOverlay(ToolOverlay.none);
        if (s == null) return;
        final ink = _commit(c, s);
        if (!c.settings.scribbleErases || !_scratches(_brush)) return;
        final gone = _scratchedOut(c, ink, s, _size);
        if (gone.isEmpty) return;
        c
          ..apply([for (final id in gone) DeleteOp(id)], label: 'Erase')
          ..snapFeedback(ink)
          ..snapFeedback(null);
      case PointerPhase.cancel:
        cancel(c);
      case PointerPhase.hover:
        break;
    }
  }

  @override
  void cancel(EditorController c) {
    _samples = null;
    _rest = null;
    _drewFigure = false;
    c.setToolOverlay(ToolOverlay.none);
  }

  bool _extend(
    EditorController c,
    List<InkSample> s,
    PointerInput e,
    Vec2 page,
  ) {
    final before = s.length;
    void add(Vec2 at, double pressure, double? alt, double? az, int timeMs) {
      if (at.x == s.last.x && at.y == s.last.y) return;
      final t = math.max(timeMs, _t0 + (s.last.timeMs ?? 0));
      s.add(_sample(e, at, pressure, alt, az, t));
    }

    if (e.samples.isEmpty) {
      add(page, e.pressure, e.altitude, e.azimuth, e.timeMs);
    } else {
      for (final m in e.samples) {
        final at = c.camera.toPage(m.position);
        add(at, m.pressure, m.altitude, m.azimuth, m.timeMs);
      }
    }
    return s.length > before;
  }

  InkSample _sample(
    PointerInput e,
    Vec2 page,
    double pressure,
    double? altitude,
    double? azimuth,
    int timeMs,
  ) {
    final stylus = e.kind == PointerKind.stylus || e.kind == PointerKind.eraser;
    double? deg(double? r) => r == null ? null : r * 180 / math.pi;
    return InkSample(
      page.x,
      page.y,
      pressure: e.hasPressure ? pressure.clamp(0.0, 1.0) : 1,
      altitude: stylus ? deg(altitude) : null,
      azimuth: stylus ? deg(azimuth) : null,
      timeMs: timeMs - _t0,
    );
  }

  void _show(EditorController c) => c.setToolOverlay(
    ToolOverlay(
      liveStroke: LiveStroke(
        samples: List.unmodifiable(_samples!),
        brush: _brush,
        color: _color,
        size: _size,
      ),
    ),
  );

  bool _isDrawing(EditorController c) => _sizePx(c) >= drawHoldMinPx;

  double _sizePx(EditorController c) =>
      math.max(_bounds.width, _bounds.height) * c.camera.zoom;

  bool _isJoin(EditorController c) {
    final from = _startsOn;
    if (from == null || _sizePx(c) < drawHoldJoinMinPx) return false;
    final end = _samples!.last;
    final to = _landing(c, Vec2(end.x, end.y)).node;
    return to != null && to != from;
  }

  @override
  bool wantsTicks(EditorController c) =>
      _samples != null &&
      c.settings.drawAndHold &&
      (_rest?.pending ?? false) &&
      (_isDrawing(c) || _isJoin(c));

  @override
  void tick(EditorController c, double nowMs) {
    final s = _samples;
    final rest = _rest;
    if (s == null || rest == null || !wantsTicks(c) || !rest.due(nowMs)) {
      return;
    }
    final drawn = s.sublist(0, rest.drawn);
    final figure = readInkFigure([for (final p in drawn) Vec2(p.x, p.y)]);
    if (figure == null) return;
    if (figure is InkOutline && !_isDrawing(c)) return;
    if (figure is InkOutline && _brush == InkBrush.highlighter) return;
    _samples = null;
    _rest = null;
    _drewFigure = true;
    c.setToolOverlay(ToolOverlay.none);
    final ink = _commit(c, s);
    final (kind, props) = _figureNode(
      c,
      figure,
      layer: c.document.node(ink)!.parent!,
      brush: _brush,
      color: _color,
      size: _size,
      pressure: _weightOf(drawn),
    );
    c
      ..apply([
        DeleteOp(ink),
        CreateOp(c.newId(), kind, Props(props)),
      ], label: 'Draw shape')
      ..snapFeedback(figure)
      ..snapFeedback(null);
  }

  double _weightOf(List<InkSample> s) {
    final p = strokePressures(s, StrokeOutlineOptions.forBrush(_brush, _size));
    return p.reduce((a, b) => a + b) / p.length;
  }

  NodeId _commit(EditorController c, List<InkSample> s) {
    final ops = <Op>[];
    final layer = c.ensureLayer(ops);
    final id = c.newId();
    ops.add(
      CreateOp(
        id,
        NodeKind.ink,
        Props(
          _inkProps(
            c,
            layer: layer,
            brush: _brush,
            color: _color,
            size: _size,
            samples: s,
          ),
        ),
      ),
    );
    c.apply(ops, label: 'Draw');
    return id;
  }
}
