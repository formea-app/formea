import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';
import 'support/touch_rig.dart';

void main() {
  late TestRig rig;
  late Fingers f;
  setUp(() {
    rig = TestRig();
    rig.c.setTool(PointerTool.toolId);
    f = Fingers(rig.c);
  });

  test('what it draws thins out and is gone in two seconds', () {
    final before = rig.snapshot();
    f.drag(const Vec2(100, 100), const Vec2(200, 100));
    final fresh = rig.c.overlay.trails.single;
    expect(fresh.length, greaterThan(5));
    expect(fresh.last.left, closeTo(1, 0.01));
    expect(fresh.first.left, lessThan(fresh.last.left));
    expect(rig.c.wantsTicks, isTrue);
    f.wait(1000);
    expect(rig.c.overlay.trails.single.last.left, closeTo(0.5, 0.01));
    f.wait(1000);
    expect(rig.c.overlay.trails, isEmpty);
    expect(rig.c.wantsTicks, isFalse);
    expect(rig.snapshot(), before);
    expect(rig.c.canUndo, isFalse);
  });

  test('several strokes fade each in its turn', () {
    f.drag(const Vec2(100, 100), const Vec2(200, 100));
    f.wait(1200);
    f.drag(const Vec2(100, 200), const Vec2(200, 200));
    expect(rig.c.overlay.trails, hasLength(2));
    f.wait(900);
    expect(rig.c.overlay.trails, hasLength(1));
    expect(rig.c.overlay.trails.single.last.at, const Vec2(200, 200));
  });

  test('held still it goes on pointing', () {
    f.drag(const Vec2(100, 100), const Vec2(200, 100), release: false);
    f.wait(5000);
    expect(rig.c.overlay.trails.single.single.at, const Vec2(200, 100));
    expect(rig.c.overlay.trails.single.single.left, 1);
    f.up(const Vec2(200, 100));
    f.wait(2100);
    expect(rig.c.overlay.trails, isEmpty);
  });

  test('another tool or another page takes it away', () {
    f.drag(const Vec2(100, 100), const Vec2(200, 100));
    rig.c.setTool('pen');
    expect(rig.c.overlay.trails, isEmpty);
    rig.c.setTool(PointerTool.toolId);
    f.drag(const Vec2(100, 100), const Vec2(200, 100));
    rig.c.run('page.add');
    f.wait(16);
    expect(rig.c.overlay.trails, isEmpty);
  });

  test('a second finger moves the page', () {
    final camera = rig.c.camera;
    f.down(const Vec2(100, 300));
    f.down(const Vec2(300, 300), pointer: 2);
    for (var i = 1; i <= 6; i++) {
      f.move(Vec2(100, 300.0 + 20 * i));
      f.move(Vec2(300, 300.0 + 20 * i), pointer: 2);
    }
    f.up(const Vec2(100, 420));
    f.up(const Vec2(300, 420), pointer: 2);
    expect(rig.c.camera, isNot(camera));
    expect(rig.c.overlay.trails, isEmpty);
  });
}
