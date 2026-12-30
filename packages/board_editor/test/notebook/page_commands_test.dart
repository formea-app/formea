import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

import '../support/notebook_rig.dart';
import '../support/test_rig.dart';

final NodeId s1 = rigSheets[0];
final NodeId s2 = rigSheets[1];
final NodeId s3 = rigSheets[2];

List<NodeId> pageIds(EditorController c) => [
  for (final p in c.document.pages) p.id,
];

void expectHeld(EditorController c) {
  final before = c.camera;
  c.camera = Camera(origin: before.origin, zoom: before.zoom);
  expect(c.camera, before);
}

void main() {
  group('names', () {
    String? nameOf(EditorController c) =>
        (c.document.node(c.pageId)! as PageNode).name;

    test('page.rename names the current page in one undo step', () {
      final c = TestRig().c;
      expect(c.canRun('page.rename'), isTrue);
      final before = nameOf(c);
      c.run('page.rename', '  Red \n de  datos ');
      expect(nameOf(c), 'Red de datos');
      c.undo();
      expect(nameOf(c), before);
    });

    test('an empty name, the same one or no name change nothing', () {
      final c = TestRig().c..run('page.rename', 'Network');
      final revision = c.document.revision;
      for (final arg in <Object?>['', '   ', 'Network', ' Network ', null, 3]) {
        c.run('page.rename', arg);
      }
      expect(nameOf(c), 'Network');
      expect(c.document.revision, revision);
    });

    test('a very long name is cut between characters, not through one', () {
      final c = TestRig().c..run('page.rename', '\u{1F600}' * 200);
      expect(nameOf(c)!.runes, hasLength(pageNameLength));
      expect(nameOf(c), '\u{1F600}' * pageNameLength);
    });

    test('page.setTitle gives a sheet a title and takes it away, one undo '
        'step each, and leaves its name alone', () {
      final c = EditorController(
        document: notebookDocument(title: 'Physics'),
        shapes: StandardShapes.registry(),
      );
      addTearDown(c.dispose);
      String? titleOf() => (c.document.node(c.pageId)! as PageNode).title;
      final name = nameOf(c);
      expect(titleOf(), isNull);
      c.run('page.setTitle', '  Unit 3: \n waves ');
      expect(titleOf(), 'Unit 3: waves');
      final revision = c.document.revision;
      for (final arg in <Object?>[' Unit 3: waves', null, 7]) {
        c.run('page.setTitle', arg);
      }
      expect(c.document.revision, revision);
      c.run('page.setTitle', ' ');
      expect(titleOf(), isNull);
      expect(
        c.document.node(c.pageId)!.props.toJson(),
        isNot(contains('title')),
      );
      c.undo();
      expect(titleOf(), 'Unit 3: waves');
      c.run('page.duplicate');
      expect(titleOf(), 'Unit 3: waves');
      c.run('page.add');
      expect(titleOf(), isNull);
      c.run('page.setTitle', '\u{1F600}' * 200);
      expect(titleOf(), '\u{1F600}' * pageNameLength);
      expect(name, 'Page 1');
      expect(TestRig().c.canRun('page.setTitle'), isFalse);
    });

    test('a page added after another was deleted gets a name of its own', () {
      final c = TestRig().c
        ..run('page.add')
        ..run('page.add');
      expect(
        [for (final p in c.document.pages) p.name],
        ['Page 1', 'Page 2', 'Page 3'],
      );
      c
        ..run('page.goTo', 0)
        ..run('page.delete')
        ..run('page.add');
      final names = [for (final p in c.document.pages) p.name];
      expect(names.toSet(), hasLength(3), reason: '$names');
    });
  });

  group('page.add', () {
    test('copies the current sheet, lands after it and shows its top', () {
      final rig = notebookRig();
      final c = rig.c;
      c.run('page.setPaper', {K.paper: 'dots', K.bg: '#FFF4D0'});
      c.run('page.add');
      final added = pageIds(c)[1];
      expect(c.pageId, added);
      final p = c.document.node(added)! as PageNode;
      expect(p.paperSize, rigSheet);
      expect(p.paper, 'dots');
      expect(p.background, const ColorValue(0xFFFFF4D0));
      expect(c.camera.toScreen(Vec2.zero).y, closeTo(16, 1e-9));
      expect(c.document.childrenOf(added).single, isA<LayerNode>());
    });

    test('a map is laid over the copied paper; null removes a key', () {
      final c = notebookRig().c;
      c.run('page.add', {K.paper: null, K.paperW: 300, K.bg: '#000000'});
      final p = c.document.node(c.pageId)! as PageNode;
      expect(p.paperSize, const Vec2(300, 600));
      expect(p.paper, isNull);
      expect(p.background, const ColorValue(0xFF000000));
    });

    test('on a canvas page the profile defaults decide', () {
      final notebook = TestRig(profile: BoardProfile.notebook).c;
      notebook.run('page.add');
      final sheet = notebook.document.node(notebook.pageId)! as PageNode;
      expect(sheet.paper, 'ruled.wide');
      expect(sheet.paperSize, isNotNull);
      expect(notebook.strip, isNotNull);
      expect(notebook.camera.zoom, closeTo(1.6, 1e-9));

      final board = TestRig().c;
      final cam = board.camera;
      board.run('page.add');
      final canvas = board.document.node(board.pageId)! as PageNode;
      expect(canvas.paperSize, isNull);
      expect(board.strip, isNull);
      expect(board.camera, cam);
    });

    test('undo while on the new sheet leaves a valid page and camera', () {
      final rig = notebookRig();
      final c = rig.c..showPage(s2);
      c.run('page.add');
      final added = c.pageId;
      expect(pageIds(c), [s1, s2, added, s3]);
      final s2Screen = c.camera.toScreen(c.stripOffsetOf(s2)!);
      expect(s2Screen, const Vec2(300, -608));
      c.undo();
      expect(pageIds(c), [s1, s2, s3]);
      expect(c.pageId, s2);
      expect(c.camera.toScreen(Vec2.zero), const Vec2(300, -560));
      expectHeld(c);
      c.redo();
      expect(pageIds(c), [s1, s2, added, s3]);
      expect(c.pageId, s2);
      expectHeld(c);
    });
  });

  group('page.duplicate', () {
    test('copies the sheet with its content and remapped bindings', () {
      final rig = notebookRig();
      final c = rig.c;
      final a = c.insertShape('basic.rect', center: const Vec2(100, 100));
      final b = c.insertShape('basic.rect', center: const Vec2(300, 100));
      c.insertConnector(
        BoundEndpoint(
          a,
          anchor: const AutoAnchor(),
          fallback: const Vec2(100, 100),
        ),
        BoundEndpoint(
          b,
          anchor: const AutoAnchor(),
          fallback: const Vec2(300, 100),
        ),
      );
      final before = c.document.allNodes.length;
      c.run('page.duplicate');
      final copy = c.pageId;
      expect(pageIds(c), [s1, copy, s2, s3]);
      final copied = c.document.descendantsOf(copy).toList();
      expect(copied.whereType<ShapeNode>(), hasLength(2));
      final link = copied.whereType<ConnectorNode>().single;
      final shapes = {for (final s in copied.whereType<ShapeNode>()) s.id};
      expect(shapes, contains((link.from as BoundEndpoint).node));
      expect(shapes, contains((link.to as BoundEndpoint).node));
      expect(c.document.allNodes.length, before + copied.length + 1);
      c.undo();
      expect(pageIds(c), [s1, s2, s3]);
      expect(c.pageId, s1);
      expect(c.document.allNodes.length, before);
      c.redo();
      expect(pageIds(c), [s1, copy, s2, s3]);
    });
  });

  group('page.delete, page.move, page.setPaper', () {
    test('delete keeps the neighbour where it was; undo brings it back', () {
      final c = notebookRig().c..showPage(s1);
      c.camera = c.camera.panBy(const Vec2(0, -100));
      final s1Screen = c.camera.toScreen(Vec2.zero);
      expect(s1Screen.y, closeTo(-84, 1e-9));
      c.pageId = s2;
      c.run('page.delete');
      expect(pageIds(c), [s1, s3]);
      expect(c.pageId, s1);
      expect(c.camera.toScreen(Vec2.zero), s1Screen);
      c.undo();
      expect(pageIds(c), [s1, s2, s3]);
      expectHeld(c);
      c.redo();
      expect(pageIds(c), [s1, s3]);
    });

    test('move puts the current sheet at a position, one undo step', () {
      final c = notebookRig().c;
      expect(c.camera.toScreen(Vec2.zero), const Vec2(300, -150));
      c.run('page.move', 2);
      expect(pageIds(c), [s2, s3, s1]);
      expect(c.pageId, s1);
      expect(c.camera.toScreen(Vec2.zero), const Vec2(300, 64));
      expectHeld(c);
      c.run('page.move', 0);
      expect(pageIds(c), [s1, s2, s3]);
      c.undo();
      expect(pageIds(c), [s2, s3, s1]);
      c.undo();
      expect(pageIds(c), [s1, s2, s3]);
      c.redo();
      expect(pageIds(c), [s2, s3, s1]);
    });

    test('setPaper changes the paper in one step; null removes a key', () {
      final c = notebookRig().c;
      c.run('page.setPaper', {K.paper: 'grid.small', K.paperH: 800});
      var p = c.document.node(s1)! as PageNode;
      expect(p.paper, 'grid.small');
      expect(p.paperSize, const Vec2(400, 800));
      expect(c.strip!.entryOf(s2)!.frame.top, 824);
      c.run('page.setPaper', {K.paper: null});
      p = c.document.node(s1)! as PageNode;
      expect(p.paper, isNull);
      c
        ..undo()
        ..undo();
      p = c.document.node(s1)! as PageNode;
      expect(p.paper, 'ruled.wide');
      expect(p.paperSize, rigSheet);
      c.redo();
      expect((c.document.node(s1)! as PageNode).paper, 'grid.small');
    });

    test('setPaper turns a canvas page into a sheet', () {
      final c = TestRig(profile: BoardProfile.notebook).c;
      expect(c.strip, isNull);
      c.run('page.setPaper', {K.paperW: 400, K.paperH: 600});
      expect(c.strip, isNotNull);
      expect(c.paperRect, const Rect2.fromLTWH(0, 0, 400, 600));
      expect(c.camera.zoom, closeTo(1.6, 1e-9));
    });
  });

  group('page.goTo, page.next, page.previous', () {
    test('go to an index or an id and show the top', () {
      final c = notebookRig().c;
      c.run('page.goTo', 1);
      expect(c.pageId, s2);
      expect(c.camera.toScreen(Vec2.zero).y, closeTo(16, 1e-9));
      c.run('page.goTo', 2);
      expect(c.pageId, s3);
      expect(c.camera.toScreen(Vec2.zero).y, closeTo(64, 1e-9));
      c.run('page.goTo', s2.value);
      expect(c.pageId, s2);
      c.run('page.previous');
      expect(c.pageId, s1);
      expect(c.camera.toScreen(Vec2.zero).y, closeTo(16, 1e-9));
      c.run('page.next');
      expect(c.pageId, s2);
      c.run('page.goTo', 9);
      expect(c.pageId, s2);
    });

    test('a board moves between canvas pages as before', () {
      final c = TestRig().c..run('page.add');
      final cam = c.camera;
      c.run('page.previous');
      expect(c.pageId, c.document.pages.first.id);
      expect(c.camera, cam);
    });
  });

  group('editing on a sheet', () {
    test('new content lands inside the sheet', () {
      final rig = notebookRig();
      final c = rig.c;
      final id = c.insertShape('basic.rect', center: const Vec2(-100, 580));
      final b = (c.document.node(id)! as ShapeNode).box;
      expect(b.left, greaterThanOrEqualTo(0));
      expect(b.bottom, lessThanOrEqualTo(600));
      final spot = c.insertShape('basic.rect');
      final r = (c.document.node(spot)! as ShapeNode).box;
      expect(const Rect2.fromLTWH(0, 0, 400, 600).containsRect(r), isTrue);
      final text = c.createTextAt(const Vec2(390, 300));
      c.commitTextEdit();
      final t = c.scene.boundsOf(text);
      expect(t.right, lessThanOrEqualTo(400 + 1e-9));
    });

    test('a picture lands on the paper, shrunk to fit', () {
      final c = notebookRig().c;
      final id = c.insertImage('pic', width: 800, height: 400);
      final img = c.document.node(id)! as ImageNode;
      expect(img.w, closeTo(400, 1e-9));
      expect(img.h, closeTo(200, 1e-9));
      expect(img.x, closeTo(0, 1e-9));
    });

    test('guides know the sheet edges and centre line', () {
      final rig = notebookRig(settings: const EditorSettings(showGrid: false));
      final c = rig.c;
      final engine = c.snapEngine(exclude: const {}, near: Vec2.zero);
      final snapped = engine.move(
        const Rect2.fromLTWH(3, 300, 50, 50),
        Vec2.zero,
      );
      expect(snapped.delta.x, closeTo(-3, 1e-9));
      expect(snapped.guides, isNotEmpty);
      final centred = engine.move(
        const Rect2.fromLTWH(172, 300, 50, 50),
        Vec2.zero,
      );
      expect(centred.delta.x, closeTo(3, 1e-9));
    });

    test('ink is stored whole when it runs off the paper', () {
      final rig = notebookRig();
      rig.drag(const Vec2(500, 400), const Vec2(500, 470));
      final ink = rig.doc.allNodes.whereType<InkNode>().single;
      expect(rig.doc.pageOf(ink.id)!.id, s1);
      expect(rig.c.scene.boundsOf(ink.id).bottom, greaterThan(600));
    });
  });

  group('page.clear', () {
    test('empties the page in one step; Undo brings it all back', () {
      final rig = notebookRig();
      final c = rig.c;
      c.run('page.setPaper', {K.paper: 'dots'});
      final a = rig.addShape(const Vec2(60, 60));
      final b = rig.addShape(const Vec2(160, 160));
      final kept = rig.addShape(
        const Vec2(100, 300),
        props: const {K.locked: true},
      );
      final before = rig.snapshot();

      expect(c.canRun('page.clear'), isTrue);
      c.run('page.clear');
      expect(c.document.node(a), isNull);
      expect(c.document.node(b), isNull);
      expect(c.document.node(kept), isNotNull);
      expect(
        c.document.childrenOf(c.pageId).whereType<LayerNode>(),
        hasLength(1),
      );
      expect((c.document.node(c.pageId)! as PageNode).paper, 'dots');
      expect(c.history.undoLabel, pageClearLabel);

      c.undo();
      expect(rig.snapshot(), before);
    });

    test('is off on a page with nothing it could clear', () {
      final rig = notebookRig();
      expect(rig.c.canRun('page.clear'), isFalse);
      rig.addShape(const Vec2(60, 60), props: const {K.locked: true});
      expect(rig.c.canRun('page.clear'), isFalse);
    });

    test('only the current page is cleared', () {
      final rig = notebookRig();
      final c = rig.c;
      final first = rig.addShape(const Vec2(60, 60));
      c.run('page.add');
      final second = rig.addShape(const Vec2(60, 60));
      c.run('page.clear');
      expect(c.document.node(second), isNull);
      expect(c.document.node(first), isNotNull);
    });
  });
}
