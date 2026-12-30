import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

void main() {
  late TestRig rig;

  setUp(() => rig = TestRig());

  void clickOn(NodeId id) {
    final s = rig.shape(id);
    rig.click(Vec2(s.x + s.w / 2, s.y + s.h / 2));
  }

  Set<HandleKind> resizeKinds() => {
    for (final h in rig.c.overlay.handles)
      if (h.kind != HandleKind.rotate) h.kind,
  };

  test('a class offers all eight handles; a text box only the sides', () {
    clickOn(
      rig.addShape(const Vec2(300, 300), shapeId: 'uml.class', w: 160, h: 110),
    );
    expect(resizeKinds(), containsAll(resizeHandleKinds));

    rig.c.deleteSelection();
    clickOn(
      rig.addShape(const Vec2(600, 300), shapeId: 'basic.text', w: 160, h: 40),
    );
    expect(resizeKinds(), {HandleKind.resizeE, HandleKind.resizeW});
  });

  test('dragging the bottom of a class makes it taller and it stops '
      'following its text; it never gets shorter than the text', () {
    final id = rig.addShape(
      const Vec2(300, 300),
      shapeId: 'uml.class',
      w: 160,
      h: 110,
    );
    clickOn(id);
    final textHeight = rig.c.scene.sizeForText(rig.shape(id), width: 160).h;
    final south = rig.handle(HandleKind.resizeS).position;
    rig.drag(south, south + const Vec2(0, 200));
    expect(rig.shape(id).h, greaterThan(textHeight + 100));
    expect(rig.shape(id).textFit, TextFit.none);

    final south2 = rig.handle(HandleKind.resizeS).position;
    rig.drag(south2, south2 - Vec2(0, rig.shape(id).h - 5));
    expect(rig.shape(id).h, closeTo(textHeight, 1e-6));
    expect(rig.shape(id).textFit, TextFit.grow);
  });
}
