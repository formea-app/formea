import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

void main() {
  group('SnapEngine', () {
    test('grid: the moved box lands on the nearest intersection', () {
      const e = SnapEngine(candidates: [], threshold: 6, gridSize: 20);
      final r = e.move(
        const Rect2.fromLTWH(50, 70, 100, 60),
        const Vec2(13, 4),
      );
      expect(r.delta, const Vec2(10, 10));
      expect(r.guides, isEmpty);
      expect(e.snapPoint(const Vec2(29, 31)), const Vec2(20, 40));
    });

    test('centre alignment snaps within the threshold and draws a guide', () {
      const e = SnapEngine(
        candidates: [Rect2.fromLTWH(0, 0, 100, 60)],
        threshold: 6,
        settings: EditorSettings(
          edgeGuides: false,
          spacingGuides: false,
          sizeGuides: false,
        ),
      );
      final r = e.move(const Rect2.fromLTWH(200, 4, 100, 60), Vec2.zero);
      expect(r.delta, const Vec2(0, -4));
      expect(r.guides, [
        const GuideLine(Vec2(0, 30), Vec2(300, 30), GuideKind.center),
      ]);
      final far = e.move(const Rect2.fromLTWH(200, 40, 100, 60), Vec2.zero);
      expect(far.delta, Vec2.zero);
      expect(far.guides, isEmpty);
    });

    test('equal spacing on a row', () {
      const e = SnapEngine(
        candidates: [
          Rect2.fromLTWH(0, 0, 50, 50),
          Rect2.fromLTWH(100, 0, 50, 50),
        ],
        threshold: 6,
        settings: EditorSettings(
          edgeGuides: false,
          centerGuides: false,
          sizeGuides: false,
        ),
      );
      final r = e.move(const Rect2.fromLTWH(197, 0, 50, 50), Vec2.zero);
      expect(r.delta, const Vec2(3, 0));
      expect(r.guides.every((g) => g.kind == GuideKind.spacing), isTrue);
      expect(r.guides, hasLength(2));
    });

    test('resize: the moving side snaps to a neighbour, the other stays', () {
      const e = SnapEngine(
        candidates: [Rect2.fromLTWH(0, 0, 100, 60)],
        threshold: 6,
      );
      final r = e.resize(
        const Rect2.fromLTRB(103, 200, 300, 260),
        ax: -1,
        ay: 0,
      );
      expect(r.rect, const Rect2.fromLTRB(100, 200, 300, 260));
    });
  });

  group('snapping while dragging', () {
    test('snap to grid moves the box onto the grid', () {
      final r = TestRig(settings: quietSettings.copyWith(snapToGrid: true));
      final a = r.addShape(const Vec2(100, 100));
      r.drag(const Vec2(100, 100), const Vec2(113, 104));
      expect(r.shape(a).box, const Rect2.fromLTWH(60, 80, 100, 60));
    });

    test(
      'a neighbour centre pulls the box and shows a guide until release',
      () {
        final r = TestRig(settings: quietSettings.copyWith(centerGuides: true));
        r.addShape(const Vec2(100, 100));
        final b = r.addShape(const Vec2(300, 200));
        r.drag(const Vec2(300, 200), const Vec2(300, 104), release: false);
        expect(r.shape(b).box.center, const Vec2(300, 100));
        expect(r.c.overlay.guides, [
          const GuideLine(Vec2(50, 100), Vec2(350, 100), GuideKind.center),
        ]);
        r.up(const Vec2(300, 104));
        expect(r.c.overlay.guides, isEmpty);
        expect(r.shape(b).box.center, const Vec2(300, 100));
      },
    );

    test('holding primary disables snapping', () {
      final r = TestRig(settings: quietSettings.copyWith(snapToGrid: true));
      final a = r.addShape(const Vec2(100, 100));
      r.drag(const Vec2(100, 100), const Vec2(113, 104), modifiers: primary);
      expect(r.shape(a).box, const Rect2.fromLTWH(63, 74, 100, 60));
    });

    test('resizing snaps the dragged side to a neighbour edge', () {
      final r = TestRig(settings: quietSettings.copyWith(edgeGuides: true));
      r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(300, 300));
      r.c.select([b]);
      final w = r.handle(HandleKind.resizeW);
      r.drag(w.position, const Vec2(153, 300), release: false);
      expect(r.shape(b).box.left, 150);
      expect(r.shape(b).box.right, 350);
      expect(r.c.overlay.guides, isNotEmpty);
      r.up(const Vec2(153, 300));
      expect(r.shape(b).box.left, 150);
    });
  });
}
