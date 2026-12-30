library;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../cursor.dart';
import '../input.dart';
import 'tool.dart';

final class TextTool extends Tool {
  TextTool();

  DragTracker? _press;

  @override
  String get id => 'text';

  @override
  bool get isBusy => _press != null;

  @override
  CursorKind cursorFor(EditorController c, Vec2 pagePoint) => CursorKind.text;

  @override
  void pointer(EditorController c, PointerInput e, Vec2 page) {
    switch (e.phase) {
      case PointerPhase.down:
        _press = DragTracker(e, page);
      case PointerPhase.move:
        _press?.update(e);
      case PointerPhase.up:
        final p = _press;
        _press = null;
        if (p == null) return;
        final at = p.startPage;
        final hit = c.hitAt(at, kind: e.kind);
        final n = hit == null ? null : c.document.node(hit.id);
        c.setTool('select');
        if (n is ShapeNode && c.shapes.resolve(n.shape).hasText) {
          c.beginTextEdit(n.id);
        } else {
          c.createTextAt(at);
        }
      case PointerPhase.cancel:
        _press = null;
      case PointerPhase.hover:
        break;
    }
  }

  @override
  void cancel(EditorController c) => _press = null;
}
