import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

PointerInput _pen(
  PointerPhase phase,
  Vec2 at,
  int timeMs, [
  List<PointerSample> samples = const [],
]) => PointerInput(
  pointer: 7,
  phase: phase,
  position: at,
  kind: PointerKind.stylus,
  pressure: 0.4,
  hasPressure: true,
  timeMs: timeMs,
  samples: samples,
);

PointerSample _s(double x, double y, int timeMs, double pressure) =>
    PointerSample(position: Vec2(x, y), timeMs: timeMs, pressure: pressure);

void main() {
  InkNode drawn(TestRig r) => r.doc.node(r.content.single)! as InkNode;

  test('ink goes through every position the pen measured', () {
    final r = TestRig();
    final c = r.c..camera = const Camera(zoom: 2);
    c.setTool('pen');
    c
      ..pointer(_pen(PointerPhase.down, const Vec2(0, 0), 100))
      ..pointer(
        _pen(PointerPhase.move, const Vec2(40, 0), 116, [
          _s(10, 8, 104, 0.2),
          _s(20, 12, 108, 0.3),
          _s(30, 8, 112, 0.5),
          _s(40, 0, 116, 0.6),
        ]),
      );
    expect(c.overlay.liveStroke!.samples, hasLength(5));
    c.pointer(
      _pen(PointerPhase.up, const Vec2(50, -4), 124, [_s(50, -4, 124, 0.1)]),
    );
    final ink = drawn(r);
    expect(ink.samples, hasLength(6));
    expect(ink.x, closeTo(0, 0.06));
    expect(ink.w, closeTo(25, 0.1));
    expect(ink.h, closeTo(8, 0.1));
    expect([for (final s in ink.samples) s.timeMs], [0, 4, 8, 12, 16, 24]);
    expect(ink.samples[1].pressure, closeTo(0.2, 1e-3));
  });

  test('an event with its position only draws as ever', () {
    final r = TestRig();
    final c = r.c..setTool('pen');
    c
      ..pointer(_pen(PointerPhase.down, const Vec2(0, 0), 0))
      ..pointer(_pen(PointerPhase.move, const Vec2(10, 5), 16))
      ..pointer(_pen(PointerPhase.move, const Vec2(10, 5), 32))
      ..pointer(_pen(PointerPhase.up, const Vec2(12, 6), 40));
    expect(drawn(r).samples, hasLength(2));
  });
}
