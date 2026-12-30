library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/services.dart';

MouseCursor mouseCursorFor(CursorKind kind) => switch (kind) {
  CursorKind.basic => SystemMouseCursors.basic,
  CursorKind.click => SystemMouseCursors.click,
  CursorKind.move => SystemMouseCursors.move,
  CursorKind.grab => SystemMouseCursors.grab,
  CursorKind.grabbing => SystemMouseCursors.grabbing,
  CursorKind.crosshair => SystemMouseCursors.precise,
  CursorKind.text => SystemMouseCursors.text,
  CursorKind.resizeUpDown => SystemMouseCursors.resizeUpDown,
  CursorKind.resizeLeftRight => SystemMouseCursors.resizeLeftRight,
  CursorKind.resizeUpLeftDownRight => SystemMouseCursors.resizeUpLeftDownRight,
  CursorKind.resizeUpRightDownLeft => SystemMouseCursors.resizeUpRightDownLeft,
  CursorKind.rotate => SystemMouseCursors.grab,
  CursorKind.pen => SystemMouseCursors.precise,
  CursorKind.eraser => SystemMouseCursors.precise,
  CursorKind.notAllowed => SystemMouseCursors.forbidden,
};
