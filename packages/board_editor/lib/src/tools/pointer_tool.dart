library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../cursor.dart';
import '../input.dart';
import '../overlay.dart';
import 'tool.dart';

final class PointerTool extends Tool {
  PointerTool();

  static const String toolId = 'pointer';

  static const double fadeMs = 2000;

  final List<List<({Vec2 at, double ms})>> _strokes = [];
  bool _down = false;
  double _now = 0;
  NodeId? _page;

  @override
  String get id => toolId;

  @override
  bool get isBusy => _down;

  @override
  CursorKind cursorFor(EditorController c, Vec2 pagePoint) =>
      CursorKind.crosshair;

  @override
  void pointer(EditorController c, PointerInput e, Vec2 page) {
    final at = e.timeMs.toDouble();
    _now = _strokes.isEmpty ? at : math.max(_now, at);
    switch (e.phase) {
      case PointerPhase.down:
        if (_page != c.pageId) _strokes.clear();
        _page = c.pageId;
        _down = true;
        _strokes.add([(at: page, ms: _now)]);
      case PointerPhase.move:
        if (!_down) return;
        _strokes.last.add((at: page, ms: _now));
      case PointerPhase.up:
      case PointerPhase.cancel:
        _down = false;
      case PointerPhase.hover:
        return;
    }
    _show(c);
  }

  @override
  bool wantsTicks(EditorController c) => _strokes.isNotEmpty;

  @override
  void tick(EditorController c, double nowMs) {
    if (_strokes.isEmpty) return;
    _now = math.max(_now, nowMs);
    if (_page != c.pageId) {
      _clear(c);
      return;
    }
    if (_down) {
      final s = _strokes.last;
      s.last = (at: s.last.at, ms: _now);
    }
    for (final s in _strokes) {
      s.removeWhere((p) => _now - p.ms >= fadeMs);
    }
    _strokes.removeWhere((s) => s.isEmpty);
    _show(c);
  }

  @override
  void cancel(EditorController c) => _clear(c);

  @override
  void deactivate(EditorController c) => _clear(c);

  void _clear(EditorController c) {
    _down = false;
    if (_strokes.isEmpty) return;
    _strokes.clear();
    _show(c);
  }

  void _show(EditorController c) => c.setToolOverlay(
    _strokes.isEmpty
        ? ToolOverlay.none
        : ToolOverlay(
            trails: [
              for (final s in _strokes)
                [
                  for (final p in s)
                    TrailPoint(p.at, 1 - (_now - p.ms) / fadeMs),
                ],
            ],
          ),
  );
}
