import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

void main() {
  group('shape tool', () {
    test('click places the default size centred on the pointer', () {
      final r = TestRig();
      r.c.setTool('shape', args: {'shape': 'basic.ellipse'});
      r.click(const Vec2(300, 200));
      final id = r.c.selection.single!;
      final s = r.shape(id);
      expect(s.shape, 'basic.ellipse');
      expect(s.box, Rect2.fromCenter(const Vec2(300, 200), 120, 80));
      expect(r.c.toolId, 'select');
      expect(s.props[K.fill], '#2F6FED');
      expect(r.c.history.canUndo, isTrue);
      r.c.undo();
      expect(r.doc.contains(id), isFalse);
    });

    test('drag sizes from corner to corner as one undo step', () {
      final r = TestRig();
      r.c.setTool('shape', args: {'shape': 'basic.rect'});
      r.drag(const Vec2(100, 100), const Vec2(260, 190));
      final id = r.c.selection.single!;
      expect(r.shape(id).box, const Rect2.fromLTRB(100, 100, 260, 190));
      r.c.undo();
      expect(r.content, isEmpty);
      expect(r.c.canUndo, isFalse);
      expect(r.c.canRedo, isTrue);
    });

    test('Shift keeps the aspect, Alt grows from the centre', () {
      final r = TestRig();
      r.c.setTool('shape', args: {'shape': 'basic.rect'});
      r.drag(const Vec2(100, 100), const Vec2(160, 300), modifiers: shift);
      final a = r.shape(r.c.selection.single!);
      expect(a.w / a.h, closeTo(120 / 80, 1e-9));
      r.c.setTool('shape', args: {'shape': 'basic.rect'});
      r.drag(const Vec2(500, 500), const Vec2(540, 520), modifiers: alt);
      final b = r.shape(r.c.selection.single!);
      expect(b.box, const Rect2.fromLTRB(460, 480, 540, 520));
    });

    test('sticky keeps the tool armed', () {
      final r = TestRig();
      r.c.setTool('shape', args: {'shape': 'basic.rect', 'sticky': true});
      r.click(const Vec2(100, 100));
      r.click(const Vec2(400, 100));
      expect(r.c.toolId, 'shape');
      expect(r.content, hasLength(2));
    });
  });

  test('Alt+click and a command go to the page a shape links to', () {
    final r = TestRig();
    r.c.setTool('shape', args: {'shape': 'basic.rect'});
    r.click(const Vec2(300, 200));
    final id = r.c.selection.single!, first = r.c.pageId;
    expect(r.c.canRun('page.goToLinked'), isFalse);
    r.c.run('page.add');
    final second = r.c.pageId;
    r.c.pageId = first;
    r.c.apply([
      UpdateOp(id, {
        K.data: {pageLinkKey: second.value},
      }),
    ]);
    r.click(const Vec2(300, 200), modifiers: alt);
    expect(r.c.pageId, second);
    r.c.pageId = first;
    r.c.select([id]);
    r.c.run('page.goToLinked');
    expect(r.c.pageId, second);
    r.c.pageId = first;
    r.c.apply([DeleteOp(second)]);
    r.c.select([id]);
    expect(r.c.canRun('page.goToLinked'), isFalse);
  });

  test('Alt+click and a command ask the host to open a web link', () async {
    final r = TestRig();
    r.c.setTool('shape', args: {'shape': 'basic.rect'});
    r.click(const Vec2(300, 200));
    final id = r.c.selection.single!;
    final asked = <String>[];
    r.c.requests.listen((e) {
      if (e is OpenLinkRequest) asked.add(e.url);
    });
    expect(r.c.canRun('edit.openLink'), isFalse);
    for (final other in const [
      'javascript:alert(1)',
      'file:///etc/passwd',
      'mailto:a@example.com',
    ]) {
      r.c.apply([
        UpdateOp(id, {K.link: other}),
      ]);
      r.c.select([id]);
      expect(r.c.canRun('edit.openLink'), isFalse, reason: other);
      r.click(const Vec2(300, 200), modifiers: alt);
    }
    r.c.apply([
      UpdateOp(id, const {K.link: 'https://example.com/a'}),
    ]);
    r.click(const Vec2(300, 200), modifiers: alt);
    r.c.select([id]);
    r.c.run('edit.openLink');
    await Future<void>.delayed(Duration.zero);
    expect(asked, ['https://example.com/a', 'https://example.com/a']);
  });

  group('selection', () {
    test('click selects, shift-click toggles, click on empty clears', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(300, 100));
      r.click(const Vec2(100, 100));
      expect(r.c.selection.ids, [a]);
      r.click(const Vec2(300, 100), modifiers: shift);
      expect(r.c.selection.ids, [a, b]);
      r.click(const Vec2(100, 100), modifiers: primary);
      expect(r.c.selection.ids, [b]);
      r.click(const Vec2(600, 600));
      expect(r.c.selection.isEmpty, isTrue);
    });

    test('marquee selects touched nodes, Alt only contained ones', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(300, 100));
      r.drag(const Vec2(20, 20), const Vec2(260, 200));
      expect(r.c.selection.ids, [a, b]);
      expect(r.c.overlay.marquee, isNull);
      r.drag(const Vec2(20, 20), const Vec2(260, 200), modifiers: alt);
      expect(r.c.selection.ids, [a]);
    });

    test('marquee draws a rectangle in the overlay while dragging', () {
      final r = TestRig();
      r.drag(const Vec2(20, 20), const Vec2(200, 150), release: false);
      expect(r.c.overlay.marquee, const Rect2.fromLTRB(20, 20, 200, 150));
      r.up(const Vec2(200, 150));
    });

    test('a group is selected whole; double click enters it', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(300, 100));
      r.c.select([a, b]);
      r.c.run('arrange.group');
      final g = r.c.selection.single!;
      r.c.clearSelection();
      r.click(const Vec2(100, 100));
      expect(r.c.selection.ids, [g]);
      r.doubleClick(const Vec2(100, 100));
      expect(r.c.selection.ids, [a]);
      expect(r.c.enteredGroup, g);
      r.click(const Vec2(300, 100));
      expect(r.c.selection.ids, [b]);
      r.click(const Vec2(700, 700));
      expect(r.c.enteredGroup, isNull);
    });

    test('locked nodes cannot be selected from the canvas', () {
      final r = TestRig();
      r.addShape(const Vec2(100, 100), props: {K.locked: true});
      r.click(const Vec2(100, 100));
      expect(r.c.selection.isEmpty, isTrue);
    });
  });

  group('move', () {
    test('drag moves; undo restores exactly; redo re-applies', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final before = r.snapshot();
      r.drag(const Vec2(100, 100), const Vec2(150, 130));
      expect(r.shape(a).box, Rect2.fromCenter(const Vec2(150, 130), 100, 60));
      final after = r.snapshot();
      r.c.undo();
      expect(r.snapshot(), before);
      r.c.redo();
      expect(r.snapshot(), after);
    });

    test('Shift constrains to the dominant axis', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.drag(const Vec2(100, 100), const Vec2(170, 120), modifiers: shift);
      expect(r.shape(a).x, 120);
      expect(r.shape(a).y, 70);
    });

    test('Alt-drag duplicates and moves the copy', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.click(const Vec2(100, 100));
      r.drag(const Vec2(100, 100), const Vec2(100, 300), modifiers: alt);
      final copy = r.c.selection.single!;
      expect(copy, isNot(a));
      expect(r.shape(a).box, Rect2.fromCenter(const Vec2(100, 100), 100, 60));
      expect(
        r.shape(copy).box,
        Rect2.fromCenter(const Vec2(100, 300), 100, 60),
      );
      r.c.undo();
      expect(r.doc.contains(copy), isFalse);
      expect(r.content, [a]);
    });

    test('moving a group moves its descendants in one transaction', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(300, 100));
      r.c.select([a, b]);
      r.c.run('arrange.group');
      var count = 0;
      r.doc.changes.listen((_) => count++);
      r.c.moveSelectionBy(const Vec2(10, 20));
      expect(count, 1);
      expect(r.shape(a).x, 60);
      expect(r.shape(b).y, 90);
    });

    test('arrow keys nudge by 1, 10 with Shift, as one merged step', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.c.select([a]);
      r.key('ArrowRight');
      r.key('ArrowRight');
      r.key('ArrowDown', modifiers: shift);
      expect(r.shape(a).x, 52);
      expect(r.shape(a).y, 80);
      r.c.undo();
      expect(r.shape(a).x, 50);
      expect(r.shape(a).y, 70);
    });
  });

  group('resize', () {
    for (final kind in resizeHandleKinds) {
      test('${kind.name} on a rotated shape keeps the opposite point', () {
        final r = TestRig();
        final a = r.addShape(
          const Vec2(300, 300),
          w: 120,
          h: 80,
          props: {K.rot: 30},
        );
        r.c.select([a]);
        final role = resizeRole(kind);
        Vec2 opposite(ShapeNode n) => SelectionFrame.ofBox(
          n,
        ).toPage(Vec2(-role.ax * n.w / 2, -role.ay * n.h / 2));
        final fixed = opposite(r.shape(a));
        final h = r.handle(kind);
        r.drag(h.position, h.position + const Vec2(23, 17));
        final n = r.shape(a);
        expect(n.rotation, 30);
        final now = opposite(n);
        expect(now.x, closeTo(fixed.x, 1e-6));
        expect(now.y, closeTo(fixed.y, 1e-6));
        expect(n.w != 120 || n.h != 80, isTrue);
      });
    }

    test('dragging a side past the other mirrors the shape', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(300, 300), w: 100, h: 60);
      r.c.select([a]);
      final h = r.handle(HandleKind.resizeE);
      r.drag(h.position, h.position - const Vec2(150, 0));
      final n = r.shape(a);
      expect(n.flipH, isTrue);
      expect(n.box, const Rect2.fromLTRB(200, 270, 250, 330));
    });

    test('multi-selection scales boxes and positions proportionally', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(150, 130), w: 100, h: 60);
      final b = r.addShape(const Vec2(350, 230), w: 100, h: 60);
      r.c.select([a, b]);
      final h = r.handle(HandleKind.resizeSE);
      expect(h.position, const Vec2(400, 260));
      r.drag(h.position, const Vec2(700, 420));
      expect(r.shape(a).box, const Rect2.fromLTRB(100, 100, 300, 220));
      expect(r.shape(b).box, const Rect2.fromLTRB(500, 300, 700, 420));
      r.c.undo();
      expect(r.shape(b).box, Rect2.fromCenter(const Vec2(350, 230), 100, 60));
    });
  });

  group('rotate', () {
    test('Shift snaps the rotation to 15°', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(300, 300), w: 100, h: 60);
      r.c.select([a]);
      final h = r.handle(HandleKind.rotate);
      final target = const Vec2(300, 300) + const Vec2(0.6018, -0.7986) * 100;
      r.drag(h.position, target, modifiers: shift);
      expect(r.shape(a).rotation, 30);
      expect(r.shape(a).box.center, const Vec2(300, 300));
    });

    test('several nodes orbit the common centre', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100), w: 40, h: 40);
      final b = r.addShape(const Vec2(300, 100), w: 40, h: 40);
      r.c.select([a, b]);
      r.c.run('arrange.rotateCW');
      expect(r.shape(a).rotation, 90);
      final ca = r.shape(a).box.center;
      expect(ca.x, closeTo(200, 1e-9));
      expect(ca.y, closeTo(0, 1e-9));
    });
  });

  group('cancelled gestures', () {
    test('Escape during a move restores everything and leaves no step', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.c.history.clear();
      final before = r.snapshot();
      r.drag(const Vec2(100, 100), const Vec2(200, 200), release: false);
      expect(r.shape(a).x, isNot(50));
      expect(r.key('Escape'), isTrue);
      expect(r.snapshot(), before);
      expect(r.c.canUndo, isFalse);
      expect(r.c.canRedo, isFalse);
      r.up(const Vec2(200, 200));
      expect(r.snapshot(), before);
    });

    test('a cancelled gesture gives back what could be redone before it', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.drag(const Vec2(100, 100), const Vec2(300, 100));
      final moved = r.snapshot();
      r.c.undo();
      final before = r.snapshot();
      expect(r.c.canRedo, isTrue);
      r.drag(const Vec2(100, 100), const Vec2(100, 260), release: false);
      expect(r.c.canRedo, isFalse);
      expect(r.key('Escape'), isTrue);
      r.up(const Vec2(100, 260));
      expect(r.snapshot(), before);
      expect(r.c.canRedo, isTrue);
      r.c.redo();
      expect(r.snapshot(), moved);
      expect(r.shape(a).y, isNot(260));
    });

    test('pointer cancel during a resize restores the document', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.c.select([a]);
      final before = r.snapshot();
      final steps = r.c.history.undoLabel;
      final h = r.handle(HandleKind.resizeSE);
      r.drag(h.position, h.position + const Vec2(80, 80), release: false);
      r.cancel(h.position + const Vec2(80, 80));
      expect(r.snapshot(), before);
      expect(r.c.history.undoLabel, steps);
      expect(r.c.canRedo, isFalse);
      r.c.redo();
      expect(r.snapshot(), before);
    });

    test('a second finger cancels a touch drag and pinches instead', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final before = r.snapshot();
      r.down(const Vec2(100, 100), kind: PointerKind.touch);
      r.move(const Vec2(160, 100), kind: PointerKind.touch);
      expect(r.shape(a).x, isNot(50));
      r.down(const Vec2(400, 400), kind: PointerKind.touch, pointer: 2);
      expect(r.snapshot(), before);
      expect(r.c.canRedo, isFalse);
    });

    test('undo during a gesture only cancels the gesture', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.drag(const Vec2(100, 100), const Vec2(200, 200), release: false);
      r.c.run('edit.undo');
      expect(r.doc.contains(a), isTrue);
      expect(r.shape(a).x, 50);
    });
  });
}
