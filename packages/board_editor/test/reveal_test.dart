import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/notebook_rig.dart';
import 'support/test_rig.dart';

Rect2 onScreen(EditorController c, NodeId page, Rect2 r) {
  final o = c.stripOffsetOf(page) ?? Vec2.zero;
  return Rect2.fromPoints([
    c.camera.toScreen(r.topLeft + o),
    c.camera.toScreen(r.bottomRight + o),
  ]);
}

void main() {
  const chrome = StripInsets(top: 120, bottom: 80);

  group('on a canvas page', () {
    test('what is in sight moves nothing', () {
      final c = TestRig().c;
      final before = c.camera;
      c.revealRect(c.pageId, const Rect2.fromLTWH(100, 200, 80, 20));
      expect(c.camera, before);
    });

    test('what is out of sight goes to the middle of the free part', () {
      final c = TestRig().c..stripInsets = chrome;
      const r = Rect2.fromLTWH(3000, 4000, 80, 20);
      c.revealRect(c.pageId, r);
      final s = onScreen(c, c.pageId, r);
      expect(s.center.y, closeTo(120 + 600 / 2, 0.01));
      expect(s.right, lessThanOrEqualTo(1000 - revealMarginPx + 0.01));
      expect(c.camera.zoom, 1);
    });

    test('what the chrome covers is not in sight', () {
      final c = TestRig().c..stripInsets = chrome;
      const r = Rect2.fromLTWH(100, 60, 80, 20);
      c.revealRect(c.pageId, r);
      expect(onScreen(c, c.pageId, r).top, greaterThan(120));
    });

    test('text too small to read is brought closer, readable text is not', () {
      final c = TestRig().c..camera = const Camera(zoom: 0.2);
      const r = Rect2.fromLTWH(500, 500, 80, 20);
      c.revealRect(c.pageId, r, lineHeight: 20);
      expect(c.camera.zoom, closeTo(revealLinePx / 20, 1e-9));
      final s = onScreen(c, c.pageId, r);
      expect(s.left, greaterThanOrEqualTo(revealMarginPx - 0.01));

      c.camera = const Camera(zoom: 0.5);
      c.revealRect(c.pageId, r, lineHeight: 20);
      expect(c.camera.zoom, 0.5);
    });

    test('a place wider than the view shows its beginning', () {
      final c = TestRig().c;
      const r = Rect2.fromLTWH(2000, 100, 4000, 20);
      c.revealRect(c.pageId, r);
      expect(onScreen(c, c.pageId, r).left, closeTo(revealMarginPx, 0.01));
    });
  });

  group('on the sheets of a notebook', () {
    test('goes to the sheet and shows the place clear of the chrome', () {
      final c = notebookRig().c..stripInsets = chrome;
      const r = Rect2.fromLTWH(40, 300, 100, 16);
      c.revealRect(rigSheets[2], r);
      expect(c.pageId, rigSheets[2]);
      final s = onScreen(c, rigSheets[2], r);
      expect(s.top, greaterThan(120));
      expect(s.bottom, lessThan(800 - 80));
    });

    test('a place in sight on the next sheet only makes it current', () {
      final c = notebookRig().c;
      const r = Rect2.fromLTWH(40, 60, 100, 16);
      final before = onScreen(c, rigSheets[1], r);
      c.revealRect(rigSheets[1], r);
      expect(c.pageId, rigSheets[1]);
      expect(onScreen(c, rigSheets[1], r).top, closeTo(before.top, 1e-6));
    });
  });

  test('an id that is not a page does nothing', () {
    final c = TestRig().c;
    final before = (c.pageId, c.camera);
    c.revealRect(const NodeId('nope'), const Rect2.fromLTWH(0, 0, 1, 1));
    expect((c.pageId, c.camera), before);
  });
}
