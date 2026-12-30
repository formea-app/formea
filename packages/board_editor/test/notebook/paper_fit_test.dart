import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_editor/src/notebook/paper_fit.dart';
import 'package:test/test.dart';

import '../support/notebook_rig.dart';
import '../support/test_rig.dart';

const NodeId layer = NodeId('n2');

const Map<String, Object?> a4 = {
  K.paperW: 595.28,
  K.paperH: 841.89,
  K.paper: 'ruled.wide',
  K.bg: '#FFFFFF',
  K.paperAsset: null,
  K.paperAssetPage: null,
};

NodeId addInk(TestRig r, Rect2 box) {
  final c = r.c;
  final id = c.newId();
  c.apply([
    CreateOp(
      id,
      NodeKind.ink,
      Props(
        InkNode.createProps(
          parent: layer,
          order: c.document.orderAtEnd(layer),
          x: box.left,
          y: box.top,
          w: box.width,
          h: box.height,
          bw: box.width,
          bh: box.height,
          samples: [
            const InkSample(0, 0),
            InkSample(box.width / 2, box.height),
            InkSample(box.width, 0),
          ],
        ),
      ),
    ),
  ], label: 'Ink');
  return id;
}

void toNotebook(TestRig r, [Map<String, Object?> paper = a4]) {
  r.c
    ..setProfile(BoardProfile.notebook)
    ..run('page.setPaper', paper);
}

void expectAllOnPaper(TestRig r) {
  final paper = r.c.paperRect!;
  for (final id in r.content) {
    final b = r.c.scene.boundsOf(id);
    expect(
      paper.containsRect(b),
      isTrue,
      reason: '$id at $b lies outside the paper $paper',
    );
  }
}

void main() {
  group('a canvas page that becomes a sheet', () {
    test('content at negative coordinates moves onto the paper unscaled', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(-250, -130));
      final b = r.addShape(const Vec2(-100, -40));
      toNotebook(r);
      expect(r.c.strip, isNotNull);
      expectAllOnPaper(r);
      final sa = r.shape(a), sb = r.shape(b);
      expect((sa.w, sa.h), (100.0, 60.0));
      expect(sb.x - sa.x, closeTo(150, 1e-9));
      expect(sb.y - sa.y, closeTo(90, 1e-9));
      final all = r.c.scene.boundsOfAll(r.content)!;
      expect(all.left, closeTo(paperFitMargin, 1e-9));
      expect(all.top, closeTo(paperFitMargin, 1e-9));
    });

    test('far-away content and ink are scaled down to fit, never up', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(-500, -300));
      final ink = addInk(r, const Rect2.fromLTWH(3000, 2000, 200, 100));
      final before = r.c.scene.boundsOfAll(r.content)!;
      toNotebook(r);
      expectAllOnPaper(r);
      final after = r.c.scene.boundsOfAll(r.content)!;
      expect(
        after.width / after.height,
        closeTo(before.width / before.height, 0.02),
      );
      expect(after.width, lessThan(before.width));
      final s = r.c.document.node(ink)! as InkNode;
      expect(s.w / s.h, closeTo(2, 1e-9));
      expect(r.shape(a).w / r.shape(a).h, closeTo(100 / 60, 1e-9));
    });

    test('content bigger than the paper fills the room between margins', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(1000, 500), w: 2000, h: 1000);
      toNotebook(r);
      expectAllOnPaper(r);
      final s = r.shape(a);
      expect(s.w / s.h, closeTo(2, 1e-6));
      expect(s.w, closeTo(595.28 - 2 * paperFitMargin, 2));
    });

    test('connectors stay attached and their waypoints follow', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(-800, 100));
      final b = r.addShape(const Vec2(900, 1500));
      final id = r.c.insertConnector(
        BoundEndpoint(a, fallback: const Vec2(-800, 100)),
        BoundEndpoint(b, fallback: const Vec2(900, 1500)),
        props: {
          K.points: [
            [100, 2000],
          ],
        },
      );
      toNotebook(r);
      expectAllOnPaper(r);
      final con = r.connector(id);
      expect((con.from as BoundEndpoint).node, a);
      expect((con.to as BoundEndpoint).node, b);
      expect(r.c.paperRect!.contains(con.points.single), isTrue);
    });

    test('one undo step restores the canvas page and every position', () {
      final r = TestRig();
      r.addShape(const Vec2(-500, -300));
      addInk(r, const Rect2.fromLTWH(3000, 2000, 200, 100));
      r.c.setProfile(BoardProfile.notebook);
      final before = r.snapshot();
      r.c.run('page.setPaper', a4);
      expect(r.snapshot(), isNot(before));
      r.c.undo();
      expect(r.snapshot(), before);
      expect(r.c.strip, isNull);
      r.c.redo();
      expect(r.c.strip, isNotNull);
      expectAllOnPaper(r);
    });

    test('content already on the paper does not move', () {
      final r = TestRig();
      r.addShape(const Vec2(200, 200));
      r.addShape(const Vec2(400, 600));
      r.c.setProfile(BoardProfile.notebook);
      final before = r.snapshot();
      r.c.run('page.setPaper', a4);
      final page = r.c.document.node(r.c.pageId)!;
      expect(
        [
          for (final n in r.snapshot())
            if (n['id'] != page.id.value) n,
        ],
        [
          for (final n in before)
            if (n['id'] != page.id.value) n,
        ],
      );
    });

    test('an empty canvas page just becomes a sheet', () {
      final r = TestRig(profile: BoardProfile.notebook);
      r.c.run('page.setPaper', {K.paperW: 400, K.paperH: 600});
      expect(r.c.paperRect, const Rect2.fromLTWH(0, 0, 400, 600));
      expect(r.content, isEmpty);
    });

    test('a colour alone leaves a canvas page and its content as they are', () {
      final r = TestRig(profile: BoardProfile.notebook);
      final a = r.addShape(const Vec2(-500, -300));
      r.c.run('page.setPaper', {K.bg: '#FFF4D0'});
      expect(r.c.strip, isNull);
      expect(r.shape(a).x, -550);
    });
  });

  test('a page that is already a sheet keeps its content where it is', () {
    final r = notebookRig();
    final a = r.addShape(const Vec2(-300, 900));
    final x = r.shape(a).x, y = r.shape(a).y;
    r.c.run('page.setPaper', {K.paperW: 300, K.paperH: 400});
    expect(r.c.paperRect, const Rect2.fromLTWH(0, 0, 300, 400));
    expect((r.shape(a).x, r.shape(a).y), (x, y));
  });
}
