library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

var _pointer = 9000;
var _time = 0;

void previewDrag(
  EditorController c,
  List<Vec2> path, {
  bool lift = true,
  bool rest = false,
  PointerKind kind = PointerKind.touch,
}) {
  _pointer++;
  void send(PointerPhase phase, Vec2 at) => c.pointer(
    PointerInput(
      pointer: _pointer,
      phase: phase,
      position: c.camera.toScreen(at),
      kind: kind,
      timeMs: _time += 12,
    ),
  );
  send(PointerPhase.down, path.first);
  for (final p in path.skip(1)) {
    send(PointerPhase.move, p);
  }
  if (rest) c.tick(drawHoldMs + 100);
  if (lift) send(PointerPhase.up, path.last);
}

void previewScript(
  EditorController c,
  double y, {
  double x = 60,
  double right = 420,
  double height = 11,
}) {
  c.setTool('pen', args: {'brush': 'pen'});
  var at = x;
  var word = 0;
  while (at < right - 30) {
    final letters = 3 + (word * 2) % 4;
    final path = <Vec2>[];
    for (var i = 0; i <= letters * 14; i++) {
      final a = i / 14 * 2 * math.pi;
      final tall = (i ~/ 14 + word) % 3 == 0 ? 1.9 : 1.0;
      path.add(
        Vec2(
          at + i * 0.78 + 3.4 * math.sin(a),
          y - height * tall * (1 - math.cos(a)) / 2,
        ),
      );
    }
    previewDrag(c, path);
    at = path.last.x + 16;
    word++;
  }
}
