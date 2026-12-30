library;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../cursor.dart';
import 'tool.dart';

final class HandTool extends Tool {
  HandTool();

  @override
  String get id => 'hand';

  @override
  CursorKind cursorFor(EditorController c, Vec2 pagePoint) => CursorKind.grab;
}
