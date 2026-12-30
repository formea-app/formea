import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

import '../support/notebook_rig.dart';
import '../support/test_rig.dart';

final NodeId s1 = rigSheets[0];
final NodeId s2 = rigSheets[1];
final NodeId s3 = rigSheets[2];

const StripInsets chrome = StripInsets(top: 120, bottom: 80);

double stripScreenY(EditorController c, double y) =>
    c.camera.toScreen(Vec2(0, y) - c.strip!.entryOf(c.pageId)!.origin).y;

double stripTop(EditorController c) => stripScreenY(c, c.strip!.bounds.top);

double addZoneBottom(EditorController c) =>
    stripScreenY(c, c.strip!.addZone.bottom);

void main() {
  group('the add zone and the chrome', () {
    test('whole at the end of the strip, gone under the chrome', () {
      final c = notebookRig().c..stripInsets = chrome;
      c.camera = const Camera(origin: Vec2(-300, 99999));
      expect(c.addZoneShown, 1);
      final end = c.camera;
      c.camera = end.panBy(const Vec2(0, 16));
      expect(c.addZoneShown, closeTo(1, 1e-6));
      c.camera = end.panBy(const Vec2(0, 28));
      expect(c.addZoneShown, closeTo(0.5, 1e-6));
      c.camera = end.panBy(const Vec2(0, 60));
      expect(c.addZoneShown, 0);
    });

    test('a tap adds a sheet where it shows and nowhere else', () {
      final rig = notebookRig();
      final c = rig.c..stripInsets = chrome;
      Vec2 low() => Vec2(500, addZoneBottom(c) - 60);
      void tap(Vec2 at) {
        c
          ..pointer(
            PointerInput(pointer: 1, phase: PointerPhase.down, position: at),
          )
          ..pointer(
            PointerInput(pointer: 1, phase: PointerPhase.up, position: at),
          );
      }

      final sheets = c.pageCount;
      c.camera = const Camera(origin: Vec2(-300, 99999));
      c.camera = c.camera.panBy(const Vec2(0, 60));
      tap(low());
      expect(c.pageCount, sheets);
      c
        ..offersNewSheet = false
        ..camera = const Camera(origin: Vec2(-300, 99999));
      expect(c.addZoneShown, 0);
      tap(low());
      expect(c.pageCount, sheets);
      c.offersNewSheet = true;
      expect(c.addZoneShown, 1);
      tap(low());
      expect(c.pageCount, sheets + 1);
    });
  });

  group('the limits with insets', () {
    for (final zoom in const [0.7, 1.0, 2.0, 4.0]) {
      test('at zoom $zoom the strip stops at the chrome plus 16 px', () {
        final c = notebookRig().c..stripInsets = chrome;
        c.camera = Camera(origin: const Vec2(-300, -99999), zoom: zoom);
        expect(c.camera.zoom, zoom);
        expect(stripTop(c), closeTo(120 + 16, 1e-6));
        c.camera = Camera(origin: const Vec2(-300, 99999), zoom: zoom);
        expect(addZoneBottom(c), closeTo(800 - 80 - 16, 1e-6));
      });
    }

    test('between the limits the camera is free: sheets pass under', () {
      final c = notebookRig().c..stripInsets = chrome;
      c.camera = const Camera(origin: Vec2(-300, -50));
      expect(stripTop(c), closeTo(50, 1e-9));
    });

    test('a strip shorter than the room is centred in it', () {
      final strip = PageStrip.layout([(s1, const Vec2(400, 600))]);
      final cam = constrainStripCamera(
        const Camera(origin: Vec2(0, 5000), zoom: 0.7),
        strip,
        strip.entries.first.origin,
        const Vec2(1000, 800),
        insets: chrome,
      );
      expect(cam.zoom, 0.7);
      expect(cam.toScreen(Vec2.zero).y, closeTo(120 + (600 - 504) / 2, 1e-9));
    });

    test('zero insets give the numbers of a view without chrome', () {
      final strip = notebookRig().c.strip!;
      for (final requested in const [
        Camera(origin: Vec2(5000, -5000)),
        Camera(origin: Vec2(0, 99999), zoom: 2),
        Camera(origin: Vec2(-90, 300), zoom: 0.8),
      ]) {
        expect(
          constrainStripCamera(
            requested,
            strip,
            Vec2.zero,
            const Vec2(1000, 800),
            insets: StripInsets.zero,
          ),
          constrainStripCamera(
            requested,
            strip,
            Vec2.zero,
            const Vec2(1000, 800),
          ),
        );
      }
      final c = notebookRig().c
        ..stripInsets = chrome
        ..stripInsets = StripInsets.zero
        ..showPage(s2, fit: true);
      expect(c.camera.toScreen(Vec2.zero).y, closeTo(16, 1e-9));
    });
  });

  group('resting positions', () {
    test('showPage rests a sheet 16 px under the top inset', () {
      final c = notebookRig().c..stripInsets = chrome;
      c.showPage(s2);
      expect(screenOf(c, s2, Vec2.zero).y, closeTo(136, 1e-9));
      c.showPage(s3, fit: true);
      expect(c.camera.zoom, 1.6);
      expect(screenOf(c, s3, Vec2.zero).y, closeTo(136, 1e-9));
      c.run('page.goTo', 0);
      expect(screenOf(c, s1, Vec2.zero).y, closeTo(136, 1e-9));
    });

    test('insets known before the first size: the sheet opens under them', () {
      final c = EditorController(
        document: notebookRig().doc,
        shapes: StandardShapes.registry(),
        textMeasurer: const FakeTextMeasurer(),
      )..stripInsets = chrome;
      expect(c.camera, const Camera());
      c.viewportSize = const Vec2(1000, 800);
      expect(c.camera.zoom, 1.6);
      expect(c.camera.toScreen(Vec2.zero).y, closeTo(136, 1e-9));
    });

    test('fitPage fits the sheet in the room between the insets', () {
      final c = notebookRig().c..stripInsets = chrome;
      c.showPage(s2);
      c.fitPage();
      expect(c.camera.zoom, closeTo((600 - 32) / 600, 1e-9));
      expect(screenOf(c, s2, Vec2.zero).y, closeTo(136, 1e-6));
      expect(screenOf(c, s2, rigSheet).y, closeTo(800 - 80 - 16, 1e-6));
      expect(screenOf(c, s2, const Vec2(200, 0)).x, closeTo(500, 1e-6));
    });

    test('fitWidth keeps the middle of the room and fits the width', () {
      final c = notebookRig().c..stripInsets = chrome;
      c.camera = const Camera(origin: Vec2(-300, 500));
      final page = c.pageId;
      final before = c.camera.toPage(const Vec2(500, 420));
      c.fitWidth();
      expect(c.pageId, page);
      expect(c.camera.zoom, closeTo((1000 - 32) / 400, 1e-9));
      final after = c.camera.toPage(const Vec2(500, 420));
      expect(after.y, closeTo(before.y, 1e-6));
    });
  });

  group('setting the insets holds the camera', () {
    test('a camera at the top limit rests at the new one', () {
      final c = notebookRig().c;
      c.camera = const Camera(origin: Vec2(-300, -9999), zoom: 1.3);
      expect(stripTop(c), closeTo(16, 1e-9));
      c.stripInsets = chrome;
      expect(stripTop(c), closeTo(136, 1e-9));
      expect(c.camera.zoom, 1.3);
      c.stripInsets = const StripInsets(top: 60, bottom: 80);
      expect(stripTop(c), closeTo(76, 1e-9));
    });

    test('a sheet shown at its resting position stays at rest', () {
      final c = notebookRig().c..showPage(s2);
      expect(screenOf(c, s2, Vec2.zero).y, closeTo(16, 1e-9));
      c.stripInsets = chrome;
      expect(c.pageId, s2);
      expect(screenOf(c, s2, Vec2.zero).y, closeTo(136, 1e-9));
    });

    test('any other camera keeps every page point where it is', () {
      final rig = notebookRig();
      final c = rig.c;
      final before = c.camera;
      c.stripInsets = chrome;
      expect(c.camera, before);
      expect(rig.changes, isEmpty);
      c.camera = const Camera(origin: Vec2(-300, -10));
      c.stripInsets = const StripInsets(top: 200, bottom: 80);
      expect(stripTop(c), closeTo(10, 1e-9));
      c.camera = const Camera(origin: Vec2(-300, 99999));
      expect(addZoneBottom(c), closeTo(800 - 80 - 16, 1e-6));
      c.stripInsets = const StripInsets(top: 200, bottom: 300);
      expect(addZoneBottom(c), closeTo(800 - 80 - 16, 1e-6));
      c.stripInsets = const StripInsets(top: 200);
      expect(addZoneBottom(c), closeTo(800 - 16, 1e-6));
    });

    test('a camera the new limits forbid moves only as far as needed', () {
      final c = notebookRig().c..stripInsets = chrome;
      c.camera = const Camera(origin: Vec2(-300, -100));
      expect(stripTop(c), closeTo(100, 1e-9));
      c.stripInsets = const StripInsets(top: 50, bottom: 80);
      expect(stripTop(c), closeTo(66, 1e-9));
    });

    test('setting them emits a camera change only when the camera moves', () {
      final rig = notebookRig();
      final c = rig.c..camera = const Camera(origin: Vec2(-300, -9999));
      rig.changes.clear();
      c.stripInsets = chrome;
      expect(rig.changes.single.has(EditorChange.camera), isTrue);
      rig.changes.clear();
      c.stripInsets = chrome;
      c.stripInsets = const StripInsets(top: 120, bottom: 90);
      expect(rig.changes, isEmpty);
    });

    test('values that are not finite and positive read as zero', () {
      final c = notebookRig().c
        ..stripInsets = const StripInsets(top: -40, bottom: double.nan);
      expect(c.stripInsets, StripInsets.zero);
    });

    test('a canvas page keeps its free camera', () {
      final rig = TestRig();
      final c = rig.c..camera = const Camera(origin: Vec2(-50, -9999));
      final before = c.camera;
      rig.changes.clear();
      c.stripInsets = chrome;
      expect(c.camera, before);
      expect(rig.changes, isEmpty);
    });

    test('room opened under the keyboard lets the edited text into view', () {
      final c = notebookRig().c..showPage(s3);
      c.createTextAt(const Vec2(100, 560));
      expect(c.textEdit, isNotNull);
      c.obscuredBottom = 400;
      final box = c.textEdit!.box;
      expect(c.camera.toScreen(box.bottomRight).y, greaterThan(400));
      c.stripInsets = const StripInsets(bottom: 400);
      expect(
        c.camera.toScreen(box.bottomRight).y,
        lessThanOrEqualTo(800 - 400 - textEditMarginPx + 1e-6),
      );
    });
  });
}
