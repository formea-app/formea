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
    f = Fingers(rig.c);
  });

  Vec2 centerOf(NodeId id) {
    final s = rig.shape(id);
    return Vec2(s.x + s.w / 2, s.y + s.h / 2);
  }

  group('long press', () {
    test('opens the node menu at 500 ms of rest, not before', () {
      final id = rig.addShape(const Vec2(300, 300));
      f.down(const Vec2(300, 300));
      f.wait(499);
      expect(rig.requests.whereType<ContextMenuRequest>(), isEmpty);
      expect(rig.c.isBusy, isTrue);
      f.wait(2);
      expect(
        rig.requests.whereType<HapticRequest>().single.kind,
        HapticKind.menu,
      );
      f.up(const Vec2(300, 300));
      final menu = rig.requests.whereType<ContextMenuRequest>().single;
      expect(menu.target, id);
      expect(rig.c.selection.ids, [id]);
    });

    test('on the empty canvas opens the canvas menu', () {
      f.down(const Vec2(600, 600));
      f.wait(600);
      f.up(const Vec2(600, 600));
      expect(
        rig.requests.whereType<ContextMenuRequest>().single.target,
        isNull,
      );
    });

    test('then a drag moves the node, one undo step, no menu', () {
      final id = rig.addShape(const Vec2(300, 300));
      final before = rig.snapshot();
      f.down(const Vec2(300, 300));
      f.wait(600);
      f.move(const Vec2(340, 300));
      f.move(const Vec2(400, 350));
      f.up(const Vec2(400, 350));
      expect(centerOf(id), const Vec2(400, 350));
      expect(rig.requests.whereType<ContextMenuRequest>(), isEmpty);
      expect(rig.c.history.undoLabel, 'Move');
      rig.c.undo();
      expect(rig.snapshot(), before);
    });

    test('then a drag on the empty canvas draws a marquee', () {
      final a = rig.addShape(const Vec2(300, 300));
      rig.addShape(const Vec2(700, 300));
      f.down(const Vec2(200, 200));
      f.wait(600);
      f.move(const Vec2(250, 250));
      f.move(const Vec2(400, 400));
      expect(rig.c.overlay.marquee, isNotNull);
      f.up(const Vec2(400, 400));
      expect(rig.c.selection.ids, [a]);
      expect(rig.c.camera.origin, Vec2.zero);
    });

    test('a second finger tapping other nodes while holding one toggles '
        'them', () {
      final a = rig.addShape(const Vec2(200, 300));
      final b = rig.addShape(const Vec2(500, 300));
      final c = rig.addShape(const Vec2(800, 300));
      f.down(const Vec2(200, 300));
      f.wait(600);
      f.tap(const Vec2(500, 300), pointer: 2);
      f.tap(const Vec2(800, 300), pointer: 3);
      expect(rig.c.selection.ids, [a, b, c]);
      f.tap(const Vec2(500, 300), pointer: 4);
      expect(rig.c.selection.ids, [a, c]);
      f.up(const Vec2(200, 300));
      expect(rig.requests.whereType<ContextMenuRequest>(), isEmpty);
    });

    test('a mouse that rests never becomes a long press', () {
      rig.addShape(const Vec2(300, 300));
      rig.down(const Vec2(300, 300));
      rig.c.tick(1000);
      rig.up(const Vec2(300, 300));
      expect(rig.requests.whereType<ContextMenuRequest>(), isEmpty);
    });
  });

  group('one-finger pan', () {
    test('a finger dragging the empty canvas pans; a mouse draws a '
        'marquee', () {
      f.drag(const Vec2(500, 400), const Vec2(400, 350));
      expect(rig.c.camera.origin, const Vec2(100, 50));
      expect(rig.c.overlay.marquee, isNull);

      final before = rig.c.camera;
      rig.drag(const Vec2(500, 400), const Vec2(400, 350), release: false);
      expect(rig.c.overlay.marquee, isNotNull);
      rig.up(const Vec2(400, 350));
      expect(rig.c.camera, before);
    });

    test('glides after a fling and stops below 20 px/s', () {
      f.drag(const Vec2(500, 400), const Vec2(200, 400), steps: 6);
      final atLift = rig.c.camera.origin;
      expect(rig.c.wantsTicks, isTrue);
      var frames = 0;
      while (rig.c.wantsTicks && frames < 2000) {
        f.wait(16);
        frames++;
      }
      expect(rig.c.wantsTicks, isFalse);
      expect(frames, lessThan(2000));
      expect(rig.c.camera.origin.x, greaterThan(atLift.x + 50));
      expect(rig.c.camera.origin.y, atLift.y);
    });

    test('a finger that stopped before lifting does not glide', () {
      f.drag(const Vec2(500, 400), const Vec2(200, 400), release: false);
      f.wait(200);
      f.up(const Vec2(200, 400));
      expect(rig.c.wantsTicks, isFalse);
    });

    test('a new touch stops the glide', () {
      f.drag(const Vec2(500, 400), const Vec2(200, 400));
      f.wait(16);
      f.down(const Vec2(700, 700));
      final cam = rig.c.camera;
      f.wait(16);
      expect(rig.c.camera, cam);
      f.up(const Vec2(700, 700));
    });

    test('momentum loses 13.5 % per 60 Hz frame and stops below 20 px/s', () {
      final m = Momentum(const Vec2(1000, 0));
      expect(m.step(1000 / 60), const Vec2(1000 / 60, 0));
      expect(m.velocity.x, closeTo(865, 1e-9));
      var n = 0;
      while (!m.isDone) {
        m.step(1000 / 60);
        n++;
      }
      expect(m.velocity.length, lessThan(20));
      expect(n, 26);
    });
  });

  group('finger taps', () {
    test('two fingers undo, three redo; the touch does not stick', () {
      final id = rig.addShape(const Vec2(300, 300));
      f.step = 10;
      f.down(const Vec2(300, 300));
      f.down(const Vec2(400, 300), pointer: 2);
      f.up(const Vec2(300, 300));
      f.up(const Vec2(400, 300), pointer: 2);
      expect(rig.doc.contains(id), isFalse);
      expect(rig.c.selection.isEmpty, isTrue);

      f.down(const Vec2(100, 100));
      f.down(const Vec2(200, 100), pointer: 2);
      f.down(const Vec2(300, 100), pointer: 3);
      f.up(const Vec2(100, 100));
      f.up(const Vec2(200, 100), pointer: 2);
      f.up(const Vec2(300, 100), pointer: 3);
      expect(rig.doc.contains(id), isTrue);
      expect(rig.c.camera.origin, Vec2.zero);
    });

    test('a fresh finger is fresh even when the ticks ran ahead of the '
        'event timestamps', () {
      final id = rig.addShape(const Vec2(300, 300));
      rig.c.tick(60000);
      f
        ..time = 0
        ..step = 0;
      f.down(const Vec2(600, 500));
      f.down(const Vec2(640, 500), pointer: 2);
      expect(rig.requests.whereType<ContextMenuRequest>(), isEmpty);
      f.up(const Vec2(600, 500));
      f.up(const Vec2(640, 500), pointer: 2);
      expect(rig.requests.whereType<ContextMenuRequest>(), isEmpty);
      expect(rig.doc.contains(id), isFalse, reason: 'the insert was undone');
    });

    test('a pinch never undoes', () {
      final id = rig.addShape(const Vec2(300, 300));
      f.step = 10;
      f.down(const Vec2(500, 300));
      f.down(const Vec2(600, 300), pointer: 2);
      f.move(const Vec2(650, 300), pointer: 2);
      f.up(const Vec2(500, 300));
      f.up(const Vec2(650, 300), pointer: 2);
      expect(rig.doc.contains(id), isTrue);
      expect(rig.c.camera.zoom, greaterThan(1));
    });
  });

  group('resting second finger', () {
    test('constrains a move to horizontal, vertical or 45°', () {
      final id = rig.addShape(const Vec2(300, 300));
      f.tap(const Vec2(300, 300));
      f.down(const Vec2(300, 300));
      f.move(const Vec2(320, 300));
      f.down(const Vec2(700, 600), pointer: 2);
      expect(rig.c.touchAssist, isNotNull);
      f.move(const Vec2(400, 330));
      expect(centerOf(id), const Vec2(400, 300));
      f.move(const Vec2(400, 390));
      expect(centerOf(id), const Vec2(395, 395));
      f.up(const Vec2(700, 600), pointer: 2);
      f.move(const Vec2(400, 390));
      expect(centerOf(id), const Vec2(400, 390));
      f.up(const Vec2(400, 390));
    });

    test('a resize snaps to the size of the node under it', () {
      final a = rig.addShape(const Vec2(300, 300), w: 200, h: 200);
      final b = rig.addShape(const Vec2(700, 300), w: 260, h: 150);
      f.tap(const Vec2(300, 300));
      final before = rig.snapshot();
      final east = rig.handle(HandleKind.resizeE).position;
      f.down(east);
      f.down(const Vec2(700, 300), pointer: 2);
      f.move(east + const Vec2(20, 0));
      f.move(east + const Vec2(55, 0));
      expect(rig.shape(a).w, 260);
      final hint = rig.c.overlay.sizeMatch!;
      expect(hint.match.id, 'sameWidth');
      expect(hint.target, b);
      expect(
        rig.requests.whereType<HapticRequest>().last.kind,
        HapticKind.snap,
      );
      f.move(east + const Vec2(80, 0));
      expect(rig.shape(a).w, 280);
      expect(rig.c.overlay.sizeMatch, isNull);
      f.move(east + const Vec2(57, 0));
      f.up(east + const Vec2(57, 0));
      f.up(const Vec2(700, 300), pointer: 2);
      expect(rig.shape(a).w, 260);
      expect(rig.c.history.undoLabel, 'Resize');
      rig.c.undo();
      expect(rig.snapshot(), before);
    });

    test('moving the second finger turns the gesture into a pinch and '
        'undoes it', () {
      final id = rig.addShape(const Vec2(300, 300));
      f.tap(const Vec2(300, 300));
      final before = rig.snapshot();
      f.down(const Vec2(300, 300));
      f.move(const Vec2(340, 300));
      f.down(const Vec2(700, 600), pointer: 2);
      f.move(const Vec2(720, 600), pointer: 2);
      expect(rig.snapshot(), before);
      expect(rig.doc.contains(id), isTrue);
    });
  });

  group('edge auto-pan', () {
    test('a drag 30 px into the edge band pans at 450 px/s and the node '
        'keeps up', () {
      final id = rig.addShape(const Vec2(300, 300));
      f.tap(const Vec2(300, 300));
      f.down(const Vec2(300, 300));
      f.move(const Vec2(320, 300));
      f.move(const Vec2(990, 300));
      expect(centerOf(id), const Vec2(990, 300));
      expect(rig.c.wantsTicks, isTrue);
      f.wait(100);
      expect(rig.c.camera.origin.x, closeTo(45, 1e-9));
      expect(centerOf(id).x, closeTo(1035, 1e-9));
      f.move(const Vec2(500, 300));
      expect(rig.c.wantsTicks, isFalse);
      f.up(const Vec2(500, 300));
    });

    test('a mouse drag at the edge does not pan', () {
      rig.addShape(const Vec2(300, 300));
      rig.click(const Vec2(300, 300));
      rig.drag(const Vec2(300, 300), const Vec2(990, 300), release: false);
      expect(rig.c.wantsTicks, isFalse);
      rig.c.tick(100);
      expect(rig.c.camera.origin, Vec2.zero);
      rig.up(const Vec2(990, 300));
    });
  });

  group('the hand beside a stylus the screen takes for a finger', () {
    List<InkNode> ink() => rig.doc.allNodes.whereType<InkNode>().toList();

    setUp(() => rig.c.setTool('pen'));

    test('that lands first leaves no ink, and the pen writes from where it '
        'landed', () {
      f.down(const Vec2(500, 500));
      f.wait(300);
      final before = rig.c.camera;
      f.down(const Vec2(300, 300), pointer: 2);
      for (var x = 304.0; x <= 380; x += 4) {
        f.move(Vec2(x, 300), pointer: 2);
        f.move(Vec2(500, 500 + (x - 300) / 20));
      }
      f.up(const Vec2(380, 300), pointer: 2);
      final n = ink().single;
      expect(n.box.left, lessThan(302));
      expect(n.box.right, greaterThan(378));
      expect(n.box.bottom, lessThan(320));
      expect(rig.c.camera, before);
      f.drag(const Vec2(300, 350), const Vec2(380, 350), pointer: 3);
      expect(ink(), hasLength(2));
      f.up(const Vec2(500, 504));
      expect(ink(), hasLength(2));
      expect(rig.c.camera, before);
    });

    test('that lands during a stroke neither cuts it nor moves the page', () {
      final before = rig.c.camera;
      f.down(const Vec2(300, 300));
      for (var x = 304.0; x <= 340; x += 4) {
        f.move(Vec2(x, 300));
      }
      f.down(const Vec2(500, 500), pointer: 2);
      for (var x = 344.0; x <= 400; x += 4) {
        f.move(Vec2(x, 300));
        f.move(Vec2(500 + x - 340, 500), pointer: 2);
      }
      f.up(const Vec2(400, 300));
      f.up(const Vec2(560, 500), pointer: 2);
      expect(ink().single.box.right, greaterThan(398));
      expect(rig.c.camera, before);
    });

    test('that touches during a stroke asks to let it rest, once the stroke '
        'is over', () {
      Iterable<RestHandRequest> asked() =>
          rig.requests.whereType<RestHandRequest>();
      f.down(const Vec2(300, 300));
      f.move(const Vec2(340, 300));
      f.down(const Vec2(500, 500), pointer: 2);
      f.move(const Vec2(380, 300));
      expect(asked(), isEmpty);
      f.up(const Vec2(380, 300));
      expect(asked(), hasLength(1));
      f.up(const Vec2(500, 500), pointer: 2);
      f.drag(const Vec2(300, 340), const Vec2(380, 340));
      f.tap(const Vec2(500, 500));
      expect(asked(), hasLength(1));
      rig.c.updateSettings((s) => s.copyWith(restHand: true));
      f.drag(const Vec2(300, 380), const Vec2(380, 380), release: false);
      f.down(const Vec2(500, 500), pointer: 2);
      f.up(const Vec2(380, 380));
      expect(asked(), hasLength(1));
    });

    test('that lies down and lifts leaves no dot; a tap does', () {
      f.down(const Vec2(500, 500));
      f.wait(600);
      f.up(const Vec2(500, 500));
      expect(ink(), isEmpty);
      f.tap(const Vec2(300, 300));
      expect(ink(), hasLength(1));
      f.down(const Vec2(500, 500));
      f.wait(300);
      f.tap(const Vec2(320, 300), pointer: 2);
      f.up(const Vec2(500, 500));
      expect(ink(), hasLength(2));
      expect(ink().last.box.center.x, closeTo(320, 3));
    });

    test('two fingers together zoom, and leave nothing', () {
      f.down(const Vec2(300, 300));
      f.down(const Vec2(400, 300), pointer: 2);
      f.move(const Vec2(250, 300));
      f.move(const Vec2(450, 300), pointer: 2);
      f.up(const Vec2(250, 300));
      f.up(const Vec2(450, 300), pointer: 2);
      expect(rig.c.camera.zoom, greaterThan(1.5));
      expect(ink(), isEmpty);
    });

    test('"rest your hand": the hand and the pen may land together', () {
      rig.c.updateSettings((s) => s.copyWith(restHand: true));
      final before = rig.c.camera;
      f.down(const Vec2(500, 500));
      f.down(const Vec2(300, 300), pointer: 2);
      for (var x = 304.0; x <= 380; x += 4) {
        f.move(Vec2(x, 300), pointer: 2);
      }
      f.up(const Vec2(380, 300), pointer: 2);
      f.up(const Vec2(500, 500));
      expect(ink().single.box.right, greaterThan(378));
      expect(rig.c.camera, before);
    });
  });

  group('the hand lands before the pen', () {
    List<InkNode> ink() => rig.doc.allNodes.whereType<InkNode>().toList();

    void penSeen() {
      f.hover(const Vec2(10, 10));
      f.wait(1000);
    }

    void handSlides({int pointer = 1, double by = 40}) {
      f.down(const Vec2(500, 500), pointer: pointer);
      for (var d = by / 5; d <= by; d += by / 5) {
        f.move(Vec2(500 - d, 500 - d), pointer: pointer);
      }
    }

    void penWrites({PointerKind kind = PointerKind.stylus}) {
      f.down(const Vec2(300, 300), pointer: 9, kind: kind);
      for (var x = 310.0; x <= 380; x += 10) {
        f.move(Vec2(x, 300), pointer: 9, kind: kind);
        f.move(Vec2(460 + (x - 300) / 2, 460));
      }
      f.up(const Vec2(380, 300), pointer: 9, kind: kind);
    }

    test('the pen: the page goes back and stays', () {
      rig.c.setTool('pen');
      penSeen();
      final before = rig.c.camera;
      handSlides();
      expect(rig.c.camera, isNot(before));
      penWrites();
      f.up(const Vec2(500, 460));
      expect(rig.c.camera, before);
      expect(rig.c.wantsTicks, isFalse, reason: 'no glide either');
      expect(ink().single.box.left, closeTo(300, 4));
      expect(ink().single.box.right, closeTo(380, 4));
    });

    test('the eraser: the page goes back and it erases where it touches', () {
      rig.c.setTool('pen');
      f.drag(
        const Vec2(300, 300),
        const Vec2(380, 300),
        kind: PointerKind.stylus,
      );
      f.wait(1000);
      expect(ink(), hasLength(1));
      final before = rig.c.camera;
      handSlides();
      penWrites(kind: PointerKind.eraser);
      f.up(const Vec2(500, 460));
      expect(rig.c.camera, before);
      expect(ink(), isEmpty);
      rig.c.undo();
      rig.c.setTool('eraser');
      f.wait(1000);
      handSlides();
      penWrites();
      f.up(const Vec2(500, 460));
      expect(rig.c.camera, before);
      expect(ink(), isEmpty);
    });

    test('two contacts of the hand: the page neither slides nor zooms', () {
      rig.c.setTool('pen');
      penSeen();
      final before = rig.c.camera;
      f.down(const Vec2(500, 500));
      f.down(const Vec2(560, 540), pointer: 2);
      f.move(const Vec2(480, 480));
      f.move(const Vec2(590, 560), pointer: 2);
      expect(rig.c.camera, isNot(before));
      penWrites();
      f.up(const Vec2(500, 460));
      f.up(const Vec2(590, 560), pointer: 2);
      expect(rig.c.camera, before);
      expect(ink(), hasLength(1));
    });

    test('a hand that lands while the pen writes does not move the page', () {
      rig.c.setTool('pen');
      penSeen();
      final before = rig.c.camera;
      f.down(const Vec2(300, 300), pointer: 9, kind: PointerKind.stylus);
      f.move(const Vec2(340, 300), pointer: 9, kind: PointerKind.stylus);
      handSlides();
      f.move(const Vec2(380, 300), pointer: 9, kind: PointerKind.stylus);
      f.up(const Vec2(380, 300), pointer: 9, kind: PointerKind.stylus);
      f.move(const Vec2(430, 430));
      f.up(const Vec2(430, 430));
      expect(rig.c.camera, before);
      expect(rig.c.wantsTicks, isFalse);
      expect(ink().single.box.right, closeTo(380, 4));
    });

    test('with the finger drawing: the hand leaves no ink, the pen does', () {
      rig.c.setTool('pen');
      penSeen();
      rig.c.updateSettings((s) => s.copyWith(fingerDraws: true));
      final before = rig.c.camera;
      handSlides(by: 20);
      penWrites();
      f.up(const Vec2(500, 460));
      expect(rig.c.camera, before);
      expect(ink().single.box.left, closeTo(300, 4));
    });

    test('a finger that has moved the page for long keeps what it moved', () {
      rig.c.setTool('pen');
      penSeen();
      f.down(const Vec2(500, 500));
      for (var i = 1; i <= 100; i++) {
        f.move(Vec2(500 - i * 2.0, 500));
      }
      final there = rig.c.camera;
      penWrites();
      f.up(const Vec2(500, 460));
      expect(rig.c.camera, there);
      expect(ink(), hasLength(1));
    });

    test('a stylus the screen takes for a finger, "rest your hand" on', () {
      rig.c.setTool('pen');
      rig.c.updateSettings((s) => s.copyWith(restHand: true));
      final before = rig.c.camera;
      f.down(const Vec2(500, 500));
      f.move(const Vec2(496, 496));
      f.down(const Vec2(300, 300), pointer: 2);
      for (var x = 310.0; x <= 380; x += 10) {
        f.move(Vec2(x, 300), pointer: 2);
        f.move(Vec2(500 + (x - 300) / 2, 500));
      }
      f.up(const Vec2(380, 300), pointer: 2);
      f.up(const Vec2(540, 500));
      expect(rig.c.camera, before);
      expect(ink().single.box.left, closeTo(300, 4));
    });
  });
}
