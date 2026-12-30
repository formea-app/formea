library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

final class Fingers {
  Fingers(this.c);

  final EditorController c;

  int time = 1000;

  int step = 16;

  void _send(
    PointerPhase phase,
    int pointer,
    Vec2 at,
    PointerKind kind,
    int clicks,
  ) {
    time += step;
    c.pointer(
      PointerInput(
        pointer: pointer,
        phase: phase,
        position: at,
        kind: kind,
        buttons: phase == PointerPhase.up || phase == PointerPhase.hover
            ? 0
            : kPrimaryButton,
        clickCount: clicks,
        timeMs: time,
      ),
    );
  }

  void down(
    Vec2 at, {
    int pointer = 1,
    PointerKind kind = PointerKind.touch,
    int clicks = 1,
  }) => _send(PointerPhase.down, pointer, at, kind, clicks);

  void move(Vec2 at, {int pointer = 1, PointerKind kind = PointerKind.touch}) =>
      _send(PointerPhase.move, pointer, at, kind, 1);

  void up(Vec2 at, {int pointer = 1, PointerKind kind = PointerKind.touch}) =>
      _send(PointerPhase.up, pointer, at, kind, 1);

  void hover(Vec2 at, {PointerKind kind = PointerKind.stylus}) =>
      _send(PointerPhase.hover, 99, at, kind, 1);

  void tap(Vec2 at, {int pointer = 1, PointerKind kind = PointerKind.touch}) {
    down(at, pointer: pointer, kind: kind);
    up(at, pointer: pointer, kind: kind);
  }

  void drag(
    Vec2 from,
    Vec2 to, {
    int pointer = 1,
    PointerKind kind = PointerKind.touch,
    int steps = 6,
    bool release = true,
  }) {
    down(from, pointer: pointer, kind: kind);
    for (var i = 1; i <= steps; i++) {
      move(from + (to - from) * (i / steps), pointer: pointer, kind: kind);
    }
    if (release) up(to, pointer: pointer, kind: kind);
  }

  void wait(int ms) {
    c.tick(ms.toDouble());
    time += ms;
  }
}
