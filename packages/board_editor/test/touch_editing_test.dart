import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';
import 'support/touch_rig.dart';

void main() {
  group('touch handles', () {
    test('follow the last pointer: 12 px drawn, rotate 28 px out', () {
      final rig = TestRig();
      final f = Fingers(rig.c);
      rig.addShape(const Vec2(300, 300), w: 200, h: 200);
      rig.click(const Vec2(300, 300));
      expect(rig.c.handleSizePx, rig.c.settings.handleSizePx);
      expect(rig.c.lastPointerKind, PointerKind.mouse);
      expect(
        rig.handle(HandleKind.rotate).position.y,
        200 - rotateHandleOffsetPx - rig.c.settings.handleSizePx / 2,
      );
      expect(rig.c.overlay.quickArrows, isEmpty);

      rig.changes.clear();
      f.tap(const Vec2(300, 300));
      expect(rig.changes.any((c) => c.has(EditorChange.pointerKind)), isTrue);
      expect(rig.c.lastPointerKind, PointerKind.touch);
      expect(rig.c.handleSizePx, touchHandleDrawPx);
      expect(rig.c.handleHitPx, touchHandleHitPx);
      expect(rig.handle(HandleKind.rotate).position.y, 200 - 28 - 6);
      expect(rig.c.settings.connectorMode, isFalse);
      expect(rig.c.overlay.quickArrows, hasLength(4));
    });

    test('a narrow node pushes its handles out and drops the middle ones', () {
      final rig = TestRig();
      final f = Fingers(rig.c);
      rig.addShape(const Vec2(300, 300), w: 30, h: 200);
      f.tap(const Vec2(300, 300));
      final kinds = rig.c.overlay.handles.map((h) => h.kind).toSet();
      expect(kinds.contains(HandleKind.resizeN), isFalse);
      expect(kinds.contains(HandleKind.resizeE), isTrue);
      expect(rig.handle(HandleKind.resizeNE).position, const Vec2(337, 200));
    });

    test('an ordinary shape keeps its handles on its corners', () {
      final rig = TestRig();
      final f = Fingers(rig.c);
      rig.addShape(const Vec2(300, 300), w: 120, h: 60);
      f.tap(const Vec2(300, 300));
      final kinds = rig.c.overlay.handles.map((h) => h.kind).toSet();
      expect(
        kinds.containsAll({HandleKind.resizeN, HandleKind.resizeS}),
        isTrue,
      );
      expect(kinds.contains(HandleKind.resizeE), isFalse);
      expect(kinds.contains(HandleKind.resizeW), isFalse);
      expect(rig.handle(HandleKind.resizeNE).position, const Vec2(360, 270));
    });

    test('a quick arrow that would sit on another shape is not offered; '
        'on the shape\'s own connector it is', () {
      final rig = TestRig();
      final f = Fingers(rig.c);
      final a = rig.addShape(const Vec2(300, 300), w: 120, h: 60);
      final b = rig.addShape(const Vec2(300, 390), w: 80, h: 40);
      f.tap(const Vec2(300, 300));
      expect(rig.c.selection.ids, [a]);
      expect(
        rig.c.overlay.quickArrows.map((q) => q.side),
        isNot(contains('s')),
      );
      expect(rig.c.overlay.quickArrows, hasLength(3));

      rig.c
        ..select([b])
        ..deleteSelection()
        ..insertConnector(
          BoundEndpoint(a, anchor: const AutoAnchor(), fallback: Vec2.zero),
          const FreeEndpoint(Vec2(300, 600)),
        );
      rig.c.select([a]);
      expect(rig.c.overlay.quickArrows, hasLength(4));
    });

    test('a tiny node shows only corners and moves from around it', () {
      final rig = TestRig();
      final f = Fingers(rig.c);
      final id = rig.addShape(const Vec2(300, 300), w: 10, h: 10);
      f.tap(const Vec2(300, 300));
      final kinds = rig.c.overlay.handles.map((h) => h.kind).toSet();
      expect(kinds, {
        HandleKind.resizeNW,
        HandleKind.resizeNE,
        HandleKind.resizeSE,
        HandleKind.resizeSW,
        HandleKind.rotate,
      });
      f.drag(const Vec2(284, 300), const Vec2(284, 400));
      expect(rig.shape(id).y, 395);
    });

    test('a finger pan keeps the selection; a tap on empty clears it', () {
      final rig = TestRig();
      final f = Fingers(rig.c);
      final id = rig.addShape(const Vec2(300, 300), w: 120, h: 60);
      f.tap(const Vec2(300, 300));
      expect(rig.c.selection.ids, [id]);
      final camera = rig.c.camera;
      f.drag(const Vec2(600, 600), const Vec2(600, 450));
      expect(rig.c.camera, isNot(camera), reason: 'the board moved');
      expect(rig.c.selection.ids, [id]);
      f.tap(const Vec2(700, 100));
      expect(rig.c.selection.isEmpty, isTrue);
    });

    test('a short connector offers only its ends on touch', () {
      final rig = TestRig();
      final f = Fingers(rig.c);
      final id = rig.c.insertConnector(
        const FreeEndpoint(Vec2(300, 300)),
        const FreeEndpoint(Vec2(400, 300)),
      );
      expect(
        rig.c.overlay.handles.map((h) => h.kind),
        contains(HandleKind.segmentMid),
      );
      f.tap(const Vec2(350, 300));
      expect(rig.c.selection.ids, [id]);
      expect(rig.c.overlay.handles.map((h) => h.kind).toSet(), {
        HandleKind.connectorStart,
        HandleKind.connectorEnd,
      });
    });
  });

  group('quick insert', () {
    late TestRig rig;
    late Fingers f;
    late NodeId a;
    late Vec2 east;

    setUp(() {
      rig = TestRig(profile: BoardProfile.diagram);
      f = Fingers(rig.c);
      a = rig.addShape(const Vec2(300, 300));
      f.tap(const Vec2(300, 300));
      east = rig.c.overlay.quickArrows
          .firstWhere((x) => x.side == 'e')
          .position;
    });

    QuickInsertRequest dragToEmpty() {
      f.drag(east, const Vec2(700, 300));
      return rig.requests.whereType<QuickInsertRequest>().single;
    }

    test('an arrow let go on the empty canvas asks, and writes nothing', () {
      final before = rig.snapshot();
      final label = rig.c.history.undoLabel;
      final r = dragToEmpty();
      expect(r.withConnector, isTrue);
      expect(r.pagePosition, const Vec2(700, 300));
      expect(rig.c.pendingQuickInsert, same(r));
      expect(rig.c.overlay.connectorPreview, isNotNull);
      expect(rig.snapshot(), before);
      expect(rig.c.history.undoLabel, label);
    });

    test('completing places the shape and the bound connector as one '
        'step', () {
      final before = rig.snapshot();
      dragToEmpty();
      final id = rig.c.completeQuickInsert('basic.ellipse')!;
      final s = rig.shape(id);
      expect(s.shape, 'basic.ellipse');
      expect(Vec2(s.x + s.w / 2, s.y + s.h / 2), const Vec2(700, 300));
      expect(rig.c.selection.ids, [id]);
      final conn = rig.doc.allNodes.whereType<ConnectorNode>().single;
      expect((conn.from as BoundEndpoint).node, a);
      expect((conn.to as BoundEndpoint).node, id);
      expect(rig.c.pendingQuickInsert, isNull);
      rig.c.undo();
      expect(rig.snapshot(), before);
    });

    test('cancelling leaves the connector with a free end, one step', () {
      final before = rig.snapshot();
      dragToEmpty();
      rig.c.cancelQuickInsert();
      final conn = rig.doc.allNodes.whereType<ConnectorNode>().single;
      expect((conn.from as BoundEndpoint).node, a);
      expect(conn.to, const FreeEndpoint(Vec2(700, 300)));
      expect(rig.c.selection.ids, [conn.id]);
      rig.c.undo();
      expect(rig.snapshot(), before);
    });

    test('undo drops a pending insert without writing', () {
      final before = rig.snapshot();
      dragToEmpty();
      rig.c.undo();
      expect(rig.c.pendingQuickInsert, isNull);
      expect(rig.snapshot(), before);
    });

    test('a double tap on the empty canvas of a diagram asks without a '
        'connector', () {
      f.tap(const Vec2(800, 600));
      f.down(const Vec2(800, 600), clicks: 2);
      f.up(const Vec2(800, 600));
      final r = rig.requests.whereType<QuickInsertRequest>().single;
      expect(r.withConnector, isFalse);
      final id = rig.c.completeQuickInsert('basic.rect')!;
      expect(rig.doc.allNodes.whereType<ConnectorNode>(), isEmpty);
      expect(rig.c.selection.ids, [id]);
    });

    test('a double tap on a board creates a text instead', () {
      final board = TestRig();
      final g = Fingers(board.c);
      g.tap(const Vec2(800, 600));
      g.down(const Vec2(800, 600), clicks: 2);
      g.up(const Vec2(800, 600));
      expect(board.requests.whereType<QuickInsertRequest>(), isEmpty);
      expect(board.c.textEdit, isNotNull);
    });
  });

  group('text above the keyboard', () {
    late TestRig rig;
    late NodeId id;

    setUp(() {
      rig = TestRig();
      id = rig.addShape(const Vec2(500, 700));
      Fingers(rig.c).tap(const Vec2(500, 700));
    });

    double screenBottom() {
      final box = rig.c.textEdit!.box;
      return rig.c.camera.toScreen(box.bottomRight).y;
    }

    test('the camera lifts the text over the keyboard and comes back', () {
      final start = rig.c.camera;
      rig.c.beginTextEdit(id);
      expect(rig.c.camera, start);
      rig.c.obscuredBottom = 400;
      expect(screenBottom(), closeTo(800 - 400 - textEditMarginPx, 1e-6));
      expect(rig.c.camera.zoom, start.zoom);
      rig.c.commitTextEdit();
      expect(rig.c.camera, start);
    });

    group('a note taller than what the keyboard leaves', () {
      const top = 60.0, floor = 800.0 - 665;

      double textY(VAlign align) {
        final note = rig.c.insertShape(
          'note.sticky',
          center: const Vec2(500, 500),
          props: {K.tVAlign: align.id},
        );
        rig.c
          ..stripInsets = const StripInsets(top: 168)
          ..beginTextEdit(note)
          ..obscuredBottom = 665
          ..stripInsets = const StripInsets(top: top);
        final box = rig.c.textEdit!.box;
        expect(box.height, greaterThan(floor - top));
        final cam = rig.c.camera;
        return switch (align) {
          VAlign.top => cam.toScreen(box.topLeft).y,
          VAlign.middle => cam.toScreen(box.center).y,
          VAlign.bottom => cam.toScreen(box.bottomRight).y,
        };
      }

      for (final align in VAlign.values) {
        test('shows the part its text is in: ${align.name}', () {
          final y = textY(align);
          expect(y, inInclusiveRange(top, floor - textEditMarginPx + 1e-6));
        });
      }

      test('and the camera comes back', () {
        final start = rig.c.camera;
        textY(VAlign.middle);
        expect(rig.c.camera, isNot(start));
        rig.c.commitTextEdit();
        expect(rig.c.camera, start);
      });
    });

    test('a camera the person moved during the edit stays', () {
      rig.c.beginTextEdit(id);
      rig.c.obscuredBottom = 400;
      rig.c.camera = rig.c.camera.panBy(const Vec2(0, -30));
      final moved = rig.c.camera;
      rig.c.commitTextEdit();
      expect(rig.c.camera, moved);
    });

    test('small text is zoomed to 16 px for the edit and back', () {
      rig.c.camera = rig.c.camera.zoomAbout(const Vec2(500, 400), 0.5);
      final start = rig.c.camera;
      final fs = rig.shape(id).textStyle.fontSize;
      rig.c.beginTextEdit(id);
      expect(rig.c.camera.zoom * fs, closeTo(textEditZoomPx, 1e-9));
      rig.c.cancelTextEdit();
      expect(rig.c.camera, start);
    });

    test('with a mouse and nothing covering, the camera never moves', () {
      rig.click(const Vec2(500, 700));
      final start = rig.c.camera;
      rig.c.camera = rig.c.camera.zoomAbout(const Vec2(500, 400), 0.5);
      final half = rig.c.camera;
      rig.c.beginTextEdit(id);
      expect(rig.c.camera, half);
      rig.c.commitTextEdit();
      expect(rig.c.camera, half);
      expect(start.zoom, 1);
    });
  });

  group('stylus', () {
    test('draws one stroke in the select tool of a board', () {
      final rig = TestRig();
      final f = Fingers(rig.c);
      expect(rig.c.settings.fingerDraws, isTrue);
      f.drag(
        const Vec2(100, 100),
        const Vec2(200, 150),
        pointer: 7,
        kind: PointerKind.stylus,
      );
      expect(rig.doc.allNodes.whereType<InkNode>(), hasLength(1));
      expect(rig.c.toolId, 'select');
      expect(rig.c.settings.penOnlyDrawing, isTrue);
      expect(rig.c.settings.fingerDraws, isFalse);
    });

    test('is a precise pointer in a diagram', () {
      final rig = TestRig(profile: BoardProfile.diagram);
      final f = Fingers(rig.c);
      final id = rig.addShape(const Vec2(300, 300));
      f.drag(
        const Vec2(150, 150),
        const Vec2(400, 400),
        pointer: 7,
        kind: PointerKind.stylus,
      );
      expect(rig.doc.allNodes.whereType<InkNode>(), isEmpty);
      expect(rig.c.selection.ids, [id]);
    });

    test('hovering shows the tip of the pen it would draw with', () {
      final rig = TestRig();
      final f = Fingers(rig.c);
      f.hover(const Vec2(120, 80));
      final tip = rig.c.overlay.penTip!;
      expect(tip.center, const Vec2(120, 80));
      expect(tip.radius, greaterThan(0));
      f.down(const Vec2(120, 80), pointer: 7, kind: PointerKind.stylus);
      expect(rig.c.overlay.penTip, isNull);
      f.up(const Vec2(120, 80), pointer: 7, kind: PointerKind.stylus);

      final diagram = TestRig(profile: BoardProfile.diagram);
      Fingers(diagram.c).hover(const Vec2(120, 80));
      expect(diagram.c.overlay.penTip, isNull);
    });
  });
}
