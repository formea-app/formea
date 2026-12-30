import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

import '../support/notebook_rig.dart';
import '../support/test_rig.dart';
import '../support/touch_rig.dart';

final NodeId s1 = rigSheets[0];
final NodeId s2 = rigSheets[1];
final NodeId s3 = rigSheets[2];

void main() {
  group('the strip on the controller', () {
    test('answers the strip, offsets, index, count and paper', () {
      final c = notebookRig().c;
      expect(c.strip, isNotNull);
      expect(c.strip!.length, 3);
      expect(c.pageIndex, 0);
      expect(c.pageCount, 3);
      expect(c.paperRect, const Rect2.fromLTWH(0, 0, 400, 600));
      expect(c.stripOffsetOf(s1), Vec2.zero);
      expect(c.stripOffsetOf(s2), const Vec2(0, 624));
      expect(c.stripOffsetOf(s3), const Vec2(0, 1248));
    });

    test('a board has no strip and keeps its free camera', () {
      final c = TestRig().c;
      expect(c.strip, isNull);
      expect(c.paperRect, isNull);
      c.camera = const Camera(origin: Vec2(-90000, 5000), zoom: 0.03);
      expect(c.camera, const Camera(origin: Vec2(-90000, 5000), zoom: 0.03));
    });

    test('the strip is cached until a page changes', () {
      final c = notebookRig().c;
      final first = c.strip;
      c.insertShape('basic.rect', center: const Vec2(100, 100));
      expect(identical(c.strip, first), isTrue);
      c.run('page.setPaper', {K.paper: 'dots'});
      expect(identical(c.strip, first), isFalse);
    });
  });

  group('a press chooses the sheet', () {
    test('a stroke on sheet 2 while sheet 1 is current lands on sheet 2', () {
      final rig = notebookRig();
      final c = rig.c;
      expect(c.toolId, 'pen');
      final origin2 = screenOf(c, s2, Vec2.zero);
      expect(origin2, const Vec2(300, 474));
      rig.drag(
        const Vec2(350, 550),
        const Vec2(450, 600),
        kind: PointerKind.stylus,
      );
      expect(c.pageId, s2);
      expect(c.camera.toScreen(Vec2.zero), origin2);
      final ink = rig.doc.allNodes.whereType<InkNode>().single;
      expect(rig.doc.pageOf(ink.id)!.id, s2);
      final b = c.scene.boundsOf(ink.id);
      expect(b.left, closeTo(50, 3));
      expect(b.top, closeTo(76, 3));
      expect(b.right, closeTo(150, 3));
      expect(b.bottom, closeTo(126, 3));
    });

    test('a press on the current sheet does not switch', () {
      final rig = notebookRig();
      rig.drag(const Vec2(350, 100), const Vec2(400, 150));
      expect(rig.c.pageId, s1);
    });

    test('a press on the desk pans whatever the tool', () {
      final rig = notebookRig();
      final c = rig.c;
      final before = screenOf(c, s1, Vec2.zero);
      rig.drag(const Vec2(100, 400), const Vec2(100, 300));
      expect(rig.doc.allNodes.whereType<InkNode>(), isEmpty);
      expect(screenOf(c, s1, Vec2.zero), before - const Vec2(0, 100));
    });

    test('a tap on the add zone adds a sheet; a drag there only pans', () {
      final rig = notebookRig();
      final c = rig.c;
      c.camera = const Camera(origin: Vec2(-300, 1184));
      rig.drag(const Vec2(500, 700), const Vec2(500, 640));
      expect(c.pageCount, 3);
      rig.click(const Vec2(500, 720));
      expect(c.pageCount, 4);
      expect(c.pageIndex, 3);
      expect(c.strip!.length, 4);
    });

    test('a palm on another sheet does not move the page under the pen', () {
      final rig = notebookRig();
      final c = rig.c;
      final f = Fingers(c);
      f
        ..down(const Vec2(500, 100), kind: PointerKind.stylus)
        ..up(const Vec2(500, 100), kind: PointerKind.stylus);
      final strokes = rig.doc.allNodes.whereType<InkNode>().length;
      f
        ..wait(400)
        ..down(const Vec2(500, 600), pointer: 7)
        ..down(const Vec2(400, 100), pointer: 2, kind: PointerKind.stylus)
        ..move(const Vec2(450, 150), pointer: 2, kind: PointerKind.stylus)
        ..up(const Vec2(450, 150), pointer: 2, kind: PointerKind.stylus)
        ..up(const Vec2(500, 600), pointer: 7);
      expect(rig.doc.allNodes.whereType<InkNode>().length, strokes + 1);
      final ink = rig.doc.allNodes.whereType<InkNode>().last;
      expect(rig.doc.pageOf(ink.id)!.id, s1);
    });

    test('a two-finger tap on another sheet undoes without a jump', () {
      final rig = notebookRig();
      final c = rig.c;
      final f = Fingers(c);
      final origin2 = screenOf(c, s2, Vec2.zero);
      f
        ..down(const Vec2(400, 500))
        ..down(const Vec2(600, 500), pointer: 2)
        ..up(const Vec2(400, 500))
        ..up(const Vec2(600, 500), pointer: 2);
      expect(c.pageCount, 2);
      expect(screenOf(c, s2, Vec2.zero), origin2);
    });
  });

  group('the view chooses the sheet', () {
    test('scrolling onto another sheet makes it current, nothing moves', () {
      final rig = notebookRig();
      final c = rig.c;
      c.scroll(
        const ScrollInput(position: Vec2(500, 400), delta: Vec2(0, 800)),
      );
      expect(c.pageId, s3);
      expect(screenOf(c, s1, Vec2.zero), const Vec2(300, -950));
      c.scroll(
        const ScrollInput(position: Vec2(500, 400), delta: Vec2(0, -800)),
      );
      expect(c.pageId, s1);
      expect(c.camera, const Camera(origin: Vec2(-300, 150)));
    });

    test('the centre over the gap keeps the page', () {
      final rig = notebookRig();
      final c = rig.c;
      c.camera = const Camera(origin: Vec2(-300, 212));
      expect(c.pageId, s1);
    });

    test('a selection pins the page until it is cleared', () {
      final rig = notebookRig();
      final c = rig.c;
      final id = c.insertShape('basic.rect', center: const Vec2(200, 400));
      expect(c.selection.ids, [id]);
      c.scroll(
        const ScrollInput(position: Vec2(500, 400), delta: Vec2(0, 800)),
      );
      expect(c.pageId, s1);
      c.clearSelection();
      expect(c.pageId, s3);
    });

    test('a finger pan switches only once it lifts', () {
      final rig = notebookRig();
      final c = rig.c;
      final f = Fingers(c);
      f
        ..down(const Vec2(100, 700))
        ..move(const Vec2(100, 500))
        ..move(const Vec2(100, 300))
        ..wait(300)
        ..move(const Vec2(100, 300));
      expect(c.pageId, s1);
      final before = screenOf(c, s1, Vec2.zero);
      f.up(const Vec2(100, 300));
      expect(c.pageId, s2);
      expect(screenOf(c, s1, Vec2.zero), before);
    });

    test('a text edit pins the page', () {
      final rig = notebookRig();
      final c = rig.c;
      c.createTextAt(const Vec2(100, 400));
      expect(c.textEdit, isNotNull);
      c.scroll(
        const ScrollInput(position: Vec2(500, 400), delta: Vec2(0, 800)),
      );
      expect(c.pageId, s1);
    });
  });

  group('camera on a strip', () {
    test('zoom stays between a quarter of fit width and 16', () {
      final c = notebookRig().c;
      c.zoomTo(100);
      expect(c.camera.zoom, 16);
      c.zoomTo(0.01);
      expect(c.camera.zoom, closeTo((1000 - 32) / 400 / 4, 1e-9));
    });

    test('a narrow strip is centred; the view stops at its ends', () {
      final c = notebookRig().c;
      c.camera = const Camera(origin: Vec2(5000, -5000));
      expect(c.camera.origin, const Vec2(-300, -16));
      c.camera = const Camera(origin: Vec2(0, 99999));
      expect(c.camera.origin.y, closeTo(1968 + 16 - 800 - 1248, 1e-9));
    });

    test('a wide view of a zoomed sheet may leave it by 16 px only', () {
      final c = notebookRig().c;
      c.camera = const Camera(origin: Vec2(-5000, 0), zoom: 4);
      expect(c.camera.origin.x, closeTo(-16 / 4, 1e-9));
      c.camera = const Camera(origin: Vec2(5000, 0), zoom: 4);
      expect(c.camera.origin.x, closeTo(400 + 16 / 4 - 1000 / 4, 1e-9));
    });

    test('showPage scrolls to a sheet top, fit sets the reading zoom', () {
      final c = notebookRig().c;
      c.showPage(s2, fit: true);
      expect(c.pageId, s2);
      expect(c.camera.zoom, 1.6);
      expect(c.camera.toScreen(Vec2.zero).y, closeTo(16, 1e-9));
      expect(c.camera.toScreen(const Vec2(200, 0)).x, closeTo(500, 1e-9));
      c.showPage(s3);
      expect(c.pageId, s3);
      expect(c.camera.zoom, 1.6);
      expect(c.camera.toScreen(Vec2.zero).y, closeTo(16, 1e-9));
    });

    test('a document that opens on a sheet is shown at the reading zoom', () {
      final rig = notebookRig();
      expect(rig.c, isNotNull);
      final fresh = TestRig(document: rig.doc).c;
      expect(fresh.camera.zoom, 1.6);
      expect(fresh.camera.toScreen(Vec2.zero).y, closeTo(16, 1e-9));
    });

    test('a first viewport of the default size also sets the reading zoom', () {
      final c = EditorController(
        document: notebookRig().doc,
        shapes: StandardShapes.registry(),
        textMeasurer: const FakeTextMeasurer(),
      );
      final size = c.viewportSize;
      c.viewportSize = size;
      expect(c.camera.zoom, 1.6);
      expect(c.camera.toScreen(Vec2.zero).y, closeTo(16, 1e-9));
    });

    test('zoomToFit, fitWidth and fitPage on a strip', () {
      final c = notebookRig().c;
      c.run('view.zoomToFit');
      expect(c.camera.zoom, 1.6);
      c.run('view.fitWidth');
      expect(c.camera.zoom, closeTo((1000 - 32) / 400, 1e-9));
      c.run('view.fitPage');
      expect(c.camera.zoom, closeTo((800 - 32) / 600, 1e-9));
      expect(c.pageId, s1);
      expect(TestRig().c.canRun('view.fitWidth'), isFalse);
    });

    test('a pinch past the limit stops about its focal point', () {
      final c = notebookRig().c;
      c.camera = const Camera(origin: Vec2(0, 300), zoom: 12);
      final anchor = c.camera.toPage(const Vec2(500, 400));
      c
        ..scale(
          const ScaleInput(focal: Vec2(500, 400), phase: ScalePhase.start),
        )
        ..scale(
          const ScaleInput(
            focal: Vec2(500, 400),
            phase: ScalePhase.update,
            scale: 3,
          ),
        );
      expect(c.camera.zoom, 16);
      final now = c.camera.toPage(const Vec2(500, 400));
      expect(now.x, closeTo(anchor.x, 1e-6));
      expect(now.y, closeTo(anchor.y, 1e-6));
    });
  });
}
