import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

PointerInput _p(
  PointerPhase phase, {
  int pointer = 1,
  PointerKind kind = PointerKind.mouse,
  int buttons = kPrimaryButton,
  Vec2 at = Vec2.zero,
}) => PointerInput(
  pointer: pointer,
  phase: phase,
  position: at,
  kind: kind,
  buttons: buttons,
);

RouterContext _ctx({
  String tool = 'select',
  bool penOnly = true,
  bool space = false,
}) => RouterContext(toolId: tool, penOnlyDrawing: penOnly, spaceHeld: space);

void main() {
  group('camera', () {
    test('toPage and toScreen are inverse; zoomAbout keeps the focus', () {
      const cam = Camera(origin: Vec2(10, 20), zoom: 2);
      expect(cam.toPage(const Vec2(100, 50)), const Vec2(60, 45));
      expect(cam.toScreen(const Vec2(60, 45)), const Vec2(100, 50));
      final z = cam.zoomAbout(const Vec2(100, 50), 5);
      expect(z.toPage(const Vec2(100, 50)), const Vec2(60, 45));
      expect(cam.zoomAbout(Vec2.zero, 1000).zoom, Camera.maxZoom);
    });

    test('fit centres the rect with padding, at most maxZoom', () {
      final c = Camera.fit(
        const Rect2.fromLTWH(0, 0, 100, 100),
        const Vec2(296, 296),
        maxZoom: 10,
      );
      expect(c.zoom, 2);
      expect(c.toScreen(const Vec2(50, 50)), const Vec2(148, 148));
    });
  });

  group('pointer routing', () {
    test('middle button, Space and the hand tool pan', () {
      final r = PointerRouter();
      expect(
        r.route(_p(PointerPhase.down, buttons: kMiddleButton), _ctx()).owner,
        PointerOwner.pan,
      );
      r.reset();
      expect(
        r.route(_p(PointerPhase.down), _ctx(space: true)).owner,
        PointerOwner.pan,
      );
      r.reset();
      expect(
        r.route(_p(PointerPhase.down), _ctx(tool: 'hand')).owner,
        PointerOwner.pan,
      );
    });

    test('two touches pinch and cancel the tool contact', () {
      final r = PointerRouter();
      expect(
        r.route(_p(PointerPhase.down, kind: PointerKind.touch), _ctx()).owner,
        PointerOwner.tool,
      );
      final second = r.route(
        _p(PointerPhase.down, pointer: 2, kind: PointerKind.touch),
        _ctx(),
      );
      expect(second.owner, PointerOwner.pinch);
      expect(second.cancelPointers, [1]);
      expect(r.ownerOf(1), PointerOwner.pinch);
    });

    test('stylus goes to the tool; eraser end and barrel force the eraser', () {
      final r = PointerRouter();
      expect(
        r.route(_p(PointerPhase.down, kind: PointerKind.stylus), _ctx()).owner,
        PointerOwner.tool,
      );
      r.reset();
      expect(
        r.route(_p(PointerPhase.down, kind: PointerKind.eraser), _ctx()).owner,
        PointerOwner.eraser,
      );
      r.reset();
      expect(
        r
            .route(
              _p(
                PointerPhase.down,
                kind: PointerKind.stylus,
                buttons: kPrimaryButton | kSecondaryButton,
              ),
              _ctx(),
            )
            .owner,
        PointerOwner.eraser,
      );
    });

    test('pen-only: a finger pans with pen/eraser once a stylus was seen', () {
      final r = PointerRouter();
      final touch = _p(PointerPhase.down, kind: PointerKind.touch);
      expect(r.route(touch, _ctx(tool: 'pen')).owner, PointerOwner.tool);
      r.reset();
      r.route(_p(PointerPhase.hover, kind: PointerKind.stylus), _ctx());
      expect(r.route(touch, _ctx(tool: 'pen')).owner, PointerOwner.pan);
      r.reset();
      expect(r.route(touch, _ctx(tool: 'eraser')).owner, PointerOwner.pan);
      r.reset();
      expect(r.route(touch, _ctx(tool: 'select')).owner, PointerOwner.tool);
      r.reset();
      expect(
        r.route(touch, _ctx(tool: 'pen', penOnly: false)).owner,
        PointerOwner.tool,
      );
    });

    test('secondary button requests a context menu, after selecting', () {
      final rig = TestRig();
      final a = rig.addShape(const Vec2(100, 100));
      rig.down(const Vec2(100, 100), buttons: kSecondaryButton);
      rig.up(const Vec2(100, 100));
      expect(rig.c.selection.ids, [a]);
      final req = rig.requests.whereType<ContextMenuRequest>().single;
      expect(req.target, a);
      expect(req.pagePosition, const Vec2(100, 100));
    });

    test('anything else goes to the tool', () {
      final r = PointerRouter();
      expect(r.route(_p(PointerPhase.down), _ctx()).owner, PointerOwner.tool);
    });
  });

  group('scroll and pinch maths', () {
    test('scroll pans; primary zooms about the pointer; Shift pans x', () {
      final r = TestRig();
      r.c.scroll(const ScrollInput(position: Vec2(10, 10), delta: Vec2(0, 40)));
      expect(r.c.camera.origin, const Vec2(0, 40));
      r.c.scroll(
        const ScrollInput(
          position: Vec2(10, 10),
          delta: Vec2(0, 30),
          modifiers: shift,
        ),
      );
      expect(r.c.camera.origin, const Vec2(30, 40));
      const focus = Vec2(300, 200);
      final page = r.c.camera.toPage(focus);
      r.c.scroll(
        const ScrollInput(
          position: focus,
          delta: Vec2(0, -150),
          modifiers: primary,
        ),
      );
      expect(r.c.camera.zoom, closeTo(math.exp(0.5), 1e-12));
      final after = r.c.camera.toPage(focus);
      expect(after.x, closeTo(page.x, 1e-9));
      expect(after.y, closeTo(page.y, 1e-9));
    });

    test('pinch keeps the page point under the focal point', () {
      final r = TestRig();
      const start = Vec2(400, 300);
      final page = r.c.camera.toPage(start);
      r.c.scale(const ScaleInput(focal: start, phase: ScalePhase.start));
      r.c.scale(
        const ScaleInput(
          focal: Vec2(450, 320),
          scale: 2,
          phase: ScalePhase.update,
        ),
      );
      expect(r.c.camera.zoom, 2);
      final under = r.c.camera.toPage(const Vec2(450, 320));
      expect(under.x, closeTo(page.x, 1e-9));
      expect(under.y, closeTo(page.y, 1e-9));
      r.c.scale(const ScaleInput(focal: Vec2(450, 320), phase: ScalePhase.end));
    });

    test('the hand tool, Space and the middle button pan the camera', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.c.setTool('hand');
      r.drag(const Vec2(100, 100), const Vec2(140, 130));
      expect(r.c.camera.origin, const Vec2(-40, -30));
      r.c.setTool('select');
      r.c.key(const KeyInput('Space'));
      r.drag(const Vec2(100, 100), const Vec2(110, 100));
      r.c.key(const KeyInput('Space', isDown: false));
      expect(r.c.camera.origin, const Vec2(-50, -30));
      r.down(const Vec2(100, 100), buttons: kMiddleButton);
      r.move(const Vec2(100, 120));
      r.up(const Vec2(100, 120));
      expect(r.c.camera.origin, const Vec2(-50, -50));
      expect(r.shape(a).box.center, const Vec2(100, 100));
      expect(r.c.canUndo, isTrue);
      expect(r.c.history.undoLabel, isNot(contains('Move')));
    });

    test('two-finger touch pinch zooms about the centroid', () {
      final r = TestRig();
      r.down(const Vec2(100, 100), kind: PointerKind.touch, pointer: 1);
      r.down(const Vec2(300, 100), kind: PointerKind.touch, pointer: 2);
      final mid = r.c.camera.toPage(const Vec2(200, 100));
      r.move(const Vec2(400, 100), kind: PointerKind.touch, pointer: 2);
      expect(r.c.camera.zoom, closeTo(1.5, 1e-9));
      final under = r.c.camera.toPage(const Vec2(250, 100));
      expect(under.x, closeTo(mid.x, 1e-9));
      expect(under.y, closeTo(mid.y, 1e-9));
      expect(r.content, isEmpty);
    });
  });

  group('with the zoom locked', () {
    late TestRig r;
    setUp(() {
      r = TestRig();
      r.c.run('view.lockZoom');
      expect(r.c.commands['view.lockZoom']!.isChecked!(r.c), isTrue);
    });

    test('two fingers move the page and nothing else', () {
      r.down(const Vec2(100, 100), kind: PointerKind.touch, pointer: 1);
      r.down(const Vec2(300, 100), kind: PointerKind.touch, pointer: 2);
      r.move(const Vec2(400, 100), kind: PointerKind.touch, pointer: 2);
      expect(r.c.camera.zoom, 1);
      expect(r.c.camera.origin, const Vec2(-50, 0));
    });

    test('so do a trackpad and the wheel', () {
      r.c
        ..scale(const ScaleInput(focal: Vec2(9, 9), phase: ScalePhase.start))
        ..scale(
          const ScaleInput(
            focal: Vec2(19, 9),
            scale: 2,
            phase: ScalePhase.update,
          ),
        )
        ..scale(const ScaleInput(focal: Vec2(19, 9), phase: ScalePhase.end));
      expect(r.c.camera.zoom, 1);
      expect(r.c.camera.origin, const Vec2(-10, 0));
      r.c.scroll(
        const ScrollInput(
          position: Vec2(10, 10),
          delta: Vec2(0, -150),
          modifiers: primary,
        ),
      );
      expect(r.c.camera, const Camera(origin: Vec2(-10, 0)));
    });

    test('writing in small text does not come closer by itself', () {
      final id = r.addShape(const Vec2(200, 200));
      r.c
        ..assumePointerKind(PointerKind.touch)
        ..zoomTo(0.25)
        ..beginTextEdit(id);
      expect(r.c.camera.zoom, 0.25);
    });

    test('what is asked for by name still zooms, and it comes off', () {
      r.c.run('view.zoomIn');
      expect(r.c.camera.zoom, greaterThan(1));
      r.c.run('view.lockZoom');
      expect(r.c.settings.zoomLocked, isFalse);
    });
  });

  group('pen and eraser', () {
    test('a mouse stroke creates one ink node without pressure', () {
      final r = TestRig();
      r.c.setTool('pen');
      r.down(const Vec2(100, 100));
      r.move(const Vec2(120, 110));
      expect(r.c.overlay.liveStroke!.samples, hasLength(2));
      expect(r.content, isEmpty, reason: 'no document writes per event');
      r.move(const Vec2(160, 130));
      r.up(const Vec2(160, 130));
      final ink = r.doc.node(r.content.single)! as InkNode;
      expect(ink.box, const Rect2.fromLTRB(100, 100, 160, 130));
      expect(ink.samples, hasLength(3));
      expect(ink.samples.first.x, 0);
      expect(ink.props.has(K.prs), isFalse);
      expect(r.c.overlay.liveStroke, isNull);
      r.c.undo();
      expect(r.content, isEmpty);
    });

    test('a stylus stroke records pressure; a single sample is a dot', () {
      final r = TestRig();
      r.c.setTool('pen');
      r.drag(
        const Vec2(10, 10),
        const Vec2(60, 10),
        kind: PointerKind.stylus,
        pressure: 0.4,
        hasPressure: true,
      );
      final ink = r.doc.node(r.content.single)! as InkNode;
      expect(ink.samples.every((s) => (s.pressure - 0.4).abs() < 0.01), isTrue);
      r.click(const Vec2(300, 300));
      final dot = r.doc.node(r.content.last)! as InkNode;
      expect(dot.samples, hasLength(1));
      expect(dot.w, 1);
      expect(dot.h, 1);
    });

    test('the eraser cuts every stroke it crosses as one undo step', () {
      final r = TestRig();
      r.c.setTool('pen');
      r.drag(const Vec2(100, 100), const Vec2(100, 200));
      r.drag(const Vec2(200, 100), const Vec2(200, 200));
      r.drag(const Vec2(300, 100), const Vec2(300, 200));
      expect(r.content, hasLength(3));
      r.c.setTool('eraser');
      r.drag(const Vec2(50, 150), const Vec2(250, 150));
      expect(r.content, hasLength(5), reason: 'two in two pieces, one whole');
      r.c.undo();
      expect(r.content, hasLength(3));
    });

    test('the eraser end of a stylus erases with the pen tool active', () {
      final r = TestRig();
      r.c.setTool('pen');
      r.drag(const Vec2(100, 100), const Vec2(100, 200));
      r.drag(
        const Vec2(50, 150),
        const Vec2(150, 150),
        kind: PointerKind.eraser,
      );
      expect(r.content, hasLength(2));
      expect(r.c.toolId, 'pen');
    });

    test('pen-only drawing: a finger pans after a stylus was seen', () {
      final r = TestRig();
      r.c.setTool('pen');
      r.hover(const Vec2(0, 0), kind: PointerKind.stylus);
      r.drag(
        const Vec2(100, 100),
        const Vec2(150, 100),
        kind: PointerKind.touch,
      );
      expect(r.content, isEmpty);
      expect(r.c.camera.origin, const Vec2(-50, 0));
    });
  });
}
