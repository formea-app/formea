library;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../cursor.dart';
import '../input.dart';
import '../touch.dart';

abstract class Tool {
  const Tool();

  String get id;

  bool get isBusy => false;

  bool get acceptsHold => false;

  bool get acceptsAssist => false;

  bool get autoPans => false;

  CursorKind cursorFor(EditorController c, Vec2 pagePoint) => CursorKind.basic;

  void activate(EditorController c, Map<String, Object?> args) {}

  void deactivate(EditorController c) {}

  void pointer(EditorController c, PointerInput e, Vec2 page) {}

  bool key(EditorController c, KeyInput e) => false;

  bool wantsTicks(EditorController c) => false;

  void tick(EditorController c, double nowMs) {}

  void cancel(EditorController c) {}
}

final class DragTracker {
  DragTracker(PointerInput down, this.startPage)
    : pointer = down.pointer,
      kind = down.kind,
      start = down.position,
      downTimeMs = down.timeMs,
      clickCount = down.clickCount,
      modifiers = down.modifiers;

  final int pointer;

  final PointerKind kind;

  final Vec2 start;

  final Vec2 startPage;

  final int downTimeMs;

  final int clickCount;

  final Modifiers modifiers;

  bool _dragging = false;

  bool get dragging => _dragging;

  static double thresholdFor(PointerKind kind) =>
      kind == PointerKind.touch ? touchSlopPx : 4;

  bool update(PointerInput e) {
    if (!_dragging &&
        (e.position - start).length >= thresholdFor(kind) - 1e-9) {
      _dragging = true;
    }
    return _dragging;
  }
}
