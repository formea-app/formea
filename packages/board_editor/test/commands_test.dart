import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

const _always = {
  'edit.undo',
  'edit.paste',
  'edit.selectAll',
  'insert.shape',
  'insert.sticky',
  'insert.text',
  'insert.line',
  'insert.arrow',
  'insert.connector',
  'view.zoomIn',
  'view.zoomOut',
  'view.actualSize',
  'view.zoomToFit',
  'view.lockZoom',
  'view.toggleGrid',
  'view.toggleSnap',
  'view.toggleGuides',
  'view.toggleConnectorMode',
  'tool.select',
  'tool.hand',
  'tool.connector',
  'tool.text',
  'tool.pen',
  'tool.eraser',
  'tool.lasso',
  'tool.shape',
  'tool.wire',
  'page.add',
  'page.rename',
  'page.clear',
  'layer.add',
};

const _anySelection = {
  'edit.cut',
  'edit.copy',
  'edit.duplicate',
  'edit.delete',
  'edit.deselect',
  'arrange.lock',
  'arrange.flipH',
  'arrange.flipV',
  'arrange.rotateCW',
  'arrange.rotateCCW',
  'format.bold',
  'format.italic',
  'format.underline',
  'format.strike',
  'format.bigger',
  'format.smaller',
  'format.alignLeft',
  'format.alignCenter',
  'format.alignRight',
  'view.zoomToSelection',
};

const _align = {
  'arrange.alignLeft',
  'arrange.alignCenter',
  'arrange.alignRight',
  'arrange.alignTop',
  'arrange.alignMiddle',
  'arrange.alignBottom',
};

Set<String> _enabled(TestRig r) => {
  for (final c in r.c.commands.all)
    if (c.isEnabled(r.c)) c.id,
};

void main() {
  group('isEnabled', () {
    late TestRig r;
    late NodeId a, b, d;
    setUp(() {
      r = TestRig();
      a = r.addShape(const Vec2(100, 100));
      b = r.addShape(const Vec2(300, 100));
      d = r.addShape(const Vec2(500, 300));
    });

    test('empty selection', () {
      r.c.clearSelection();
      expect(_enabled(r), _always);
    });

    test('one shape (the bottom one)', () {
      r.c.select([a]);
      expect(_enabled(r), {
        ..._always,
        ..._anySelection,
        'edit.editText',
        'format.copyStyle',
        'arrange.bringForward',
        'arrange.bringToFront',
      });
    });

    test('two shapes (the bottom two)', () {
      r.c.select([a, b]);
      expect(_enabled(r), {
        ..._always,
        ..._anySelection,
        ..._align,
        'arrange.group',
        'arrange.bringForward',
        'arrange.bringToFront',
      });
    });

    test('three shapes (everything)', () {
      r.c.select([a, b, d]);
      expect(_enabled(r), {
        ..._always,
        ..._anySelection,
        ..._align,
        'arrange.group',
        'arrange.distributeH',
        'arrange.distributeV',
      });
    });

    test('state-dependent commands light up when their state exists', () {
      r.c.select([d]);
      expect(r.c.canRun('arrange.sendBackward'), isTrue);
      expect(r.c.canRun('arrange.sendToBack'), isTrue);
      r.c.undo();
      expect(r.c.canRun('edit.redo'), isTrue);
      r.c.redo();
      r.c.select([a]);
      r.c.run('format.copyStyle');
      expect(r.c.canRun('format.pasteStyle'), isTrue);
      r.c.run('arrange.lock');
      expect(r.c.canRun('arrange.unlockAll'), isTrue);
      r.c.run('page.add');
      expect(r.c.canRun('page.delete'), isTrue);
      expect(r.c.canRun('page.previous'), isTrue);
      expect(r.c.canRun('page.next'), isFalse);
      final id = r.c.insertConnector(
        const FreeEndpoint(Vec2(0, 0)),
        const FreeEndpoint(Vec2(100, 0)),
      );
      r.c.select([id]);
      for (final cmd in [
        'connector.straight',
        'connector.elbow',
        'connector.curve',
        'connector.cycleRoute',
        'connector.reverse',
      ]) {
        expect(r.c.canRun(cmd), isTrue, reason: cmd);
      }
      expect(r.c.canRun('connector.clearWaypoints'), isFalse);
    });
  });

  group('structure', () {
    test('group and ungroup, each one undo step', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(300, 100));
      r.c.select([a, b]);
      r.c.run('arrange.group');
      final g = r.c.selection.single!;
      expect(r.doc.node(g), isA<GroupNode>());
      expect(r.doc.childrenOf(g).map((n) => n.id), [a, b]);
      expect(r.c.canRun('arrange.ungroup'), isTrue);
      r.c.run('arrange.ungroup');
      expect(r.doc.contains(g), isFalse);
      expect(r.c.selection.ids.toSet(), {a, b});
      expect(r.doc.node(a)!.parent, r.c.activeLayerId);
      r.c.undo();
      expect(r.doc.childrenOf(g).map((n) => n.id), [a, b]);
      r.c.undo();
      expect(r.doc.contains(g), isFalse);
      expect(r.doc.node(a)!.parent, r.c.activeLayerId);
    });

    test('selectParent climbs out of an entered group', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(300, 100));
      r.c.select([a, b]);
      r.c.run('arrange.group');
      final g = r.c.selection.single!;
      r.c.enteredGroup = g;
      r.c.select([a]);
      r.c.run('edit.selectParent');
      expect(r.c.selection.ids, [g]);
      expect(r.c.enteredGroup, isNull);
    });

    test('z-order commands', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(150, 100));
      final d = r.addShape(const Vec2(200, 100));
      List<NodeId> order() => [
        for (final n in r.doc.childrenOf(r.c.activeLayerId)) n.id,
      ];
      r.c.select([a]);
      r.c.run('arrange.bringForward');
      expect(order(), [b, a, d]);
      r.c.run('arrange.bringToFront');
      expect(order(), [b, d, a]);
      r.c.run('arrange.sendToBack');
      expect(order(), [a, b, d]);
      r.c.select([d]);
      r.c.run('arrange.sendBackward');
      expect(order(), [a, d, b]);
      r.c.undo();
      expect(order(), [a, b, d]);
    });

    test('lock, unlock all', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.c.select([a]);
      r.c.run('arrange.lock');
      expect(r.doc.isLocked(a), isTrue);
      expect(r.c.commands['arrange.lock']!.isChecked!(r.c), isTrue);
      r.c.run('arrange.unlockAll');
      expect(r.doc.isLocked(a), isFalse);
    });
  });

  group('transform', () {
    test('align left and distribute horizontally', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(230, 200), w: 40);
      final d = r.addShape(const Vec2(500, 300));
      r.c.select([a, b, d]);
      r.c.run('arrange.distributeH');
      expect(r.shape(a).box.left, 50);
      expect(r.shape(d).box.right, 550);
      expect(r.shape(b).box.left, closeTo(150 + 130, 1e-9));
      r.c.run('arrange.alignLeft');
      for (final id in [a, b, d]) {
        expect(r.shape(id).box.left, 50);
      }
      r.c.undo();
      r.c.undo();
      expect(r.shape(b).box.center, const Vec2(230, 200));
    });

    test('rotate and flip', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.c.select([a]);
      r.c.run('arrange.rotateCW');
      expect(r.shape(a).rotation, 90);
      expect(r.shape(a).box.center, const Vec2(100, 100));
      r.c.run('arrange.rotateCCW');
      expect(r.shape(a).rotation, 0);
      r.c.run('arrange.flipH');
      expect(r.shape(a).flipH, isTrue);
      expect(r.shape(a).box.center, const Vec2(100, 100));
    });
  });

  group('format', () {
    test('bold toggles on every target; copy/paste style', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100), props: {K.fill: '#FF0000'});
      final b = r.addShape(const Vec2(300, 100));
      r.c.select([a, b]);
      r.c.run('format.bold');
      expect(r.shape(a).props[K.bold], true);
      expect(r.shape(b).props[K.bold], true);
      expect(r.c.commands['format.bold']!.isChecked!(r.c), isTrue);
      r.c.run('format.bold');
      expect(r.shape(a).props.has(K.bold), isFalse);
      r.c.select([a]);
      r.c.run('format.copyStyle');
      r.c.select([b]);
      r.c.run('format.pasteStyle');
      expect(r.shape(b).props[K.fill], '#FF0000');
    });
  });

  group('clipboard', () {
    test('copy then paste twice: independent copies, offset, bindings '
        'remapped, each paste one step', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(400, 100));
      final conn = r.c.insertConnector(
        BoundEndpoint(a, fallback: Vec2.zero),
        BoundEndpoint(b, fallback: Vec2.zero),
      );
      r.c.select([a, b, conn]);
      final payload = r.c.copySelection()!;
      expect(
        r.requests.whereType<ClipboardWriteRequest>().single.payload,
        payload,
      );
      r.c.paste(payload);
      final first = r.c.selection.ids.toSet();
      expect(first, hasLength(3));
      expect(first.intersection({a, b, conn}), isEmpty);
      r.c.paste(payload);
      final second = r.c.selection.ids.toSet();
      expect(second.intersection(first), isEmpty);
      ShapeNode copyOf(Set<NodeId> ids, double x) => [
        for (final id in ids)
          if (r.doc.node(id) case final ShapeNode s when s.box.center.y > 0) s,
      ].firstWhere((s) => (s.box.center.x - x).abs() < 40);
      final a1 = copyOf(first, 116), a2 = copyOf(second, 132);
      expect(a1.box.center, const Vec2(116, 116));
      expect(a2.box.center, const Vec2(132, 132));
      final c2 = r.doc.connectorsAttachedTo(a2.id).single;
      expect(second, contains(c2.id));
      expect((c2.from as BoundEndpoint).node, a2.id);
      expect(second, contains((c2.to as BoundEndpoint).node));
      expect(r.c.history.undoLabel, 'Paste');
      r.c.undo();
      expect(second.every((id) => !r.doc.contains(id)), isTrue);
      expect(first.every(r.doc.contains), isTrue);
    });

    test('a copied custom shape carries the asset that draws it', () {
      final r = TestRig();
      const hash =
          '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
      final s = r.addShape(const Vec2(0, 0), shapeId: 'custom.$hash');
      r.c.select([s]);
      expect(r.c.copySelection()!.assets, [hash]);
    });

    test('paste at a point centres the payload there with a custom label; '
        'asset ids are kept', () {
      final r = TestRig();
      final img = r.c.insertImage(
        'asset-1',
        width: 100,
        height: 50,
        center: const Vec2(0, 0),
      );
      final b = r.addShape(const Vec2(200, 0));
      r.c.select([img, b]);
      final payload = r.c.copySelection()!;
      expect(payload.assets, ['asset-1']);
      r.c.paste(payload, at: const Vec2(600, 400), label: 'Drop');
      final ids = r.c.selection.ids;
      expect(ids, hasLength(2));
      expect(r.c.scene.boundsOfAll(ids)!.center, const Vec2(600, 400));
      final image = ids.map(r.doc.node).whereType<ImageNode>().single;
      expect(image.asset, 'asset-1');
      expect(r.c.history.undoLabel, 'Drop');
    });

    test('cut then paste lands in place', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.c.select([a]);
      r.c.run('edit.cut');
      expect(r.doc.contains(a), isFalse);
      r.c.run('edit.paste');
      expect(r.shape(r.c.selection.single!).box.center, const Vec2(100, 100));
      r.c.run('edit.paste');
      expect(r.shape(r.c.selection.single!).box.center, const Vec2(116, 116));
    });

    test('duplicate offsets by 16 and selects the copy', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      r.c.select([a]);
      r.c.run('edit.duplicate');
      final copy = r.c.selection.single!;
      expect(copy, isNot(a));
      expect(r.shape(copy).box.center, const Vec2(116, 116));
    });
  });

  group('profiles and pages', () {
    test('switching profile changes defaults for new nodes only', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final before = r.shape(a).props;
      r.c.setProfile(BoardProfile.diagram);
      expect(r.doc.root.profile, BoardProfile.diagram);
      expect(r.c.profile.id, BoardProfile.diagram);
      expect(r.c.history.undoLabel, 'Change profile');
      expect(r.shape(a).props, before);
      final b = r.addShape(const Vec2(300, 100));
      expect(r.shape(b).props[K.fill], isNot(before[K.fill]));
      final conn = r.c.insertConnector(
        const FreeEndpoint(Vec2(0, 0)),
        const FreeEndpoint(Vec2(100, 0)),
      );
      expect(r.connector(conn).route, RouteKind.elbow);
    });

    test('undoing a profile switch brings back the profile of the editor', () {
      final r = TestRig();
      final start = r.c.profile.id;
      expect(start, isNot(BoardProfile.diagram));
      r.c.setProfile(BoardProfile.diagram);
      r.changes.clear();
      r.c.undo();
      expect(r.doc.root.profile, start);
      expect(r.c.profile.id, start);
      expect(r.changes.any((c) => c.has(EditorChange.settings)), isTrue);
      r.c.redo();
      expect(r.c.profile.id, BoardProfile.diagram);
      r.c.undo();
      final a = r.addShape(const Vec2(100, 100));
      r.c.setProfile(BoardProfile.diagram);
      final b = r.addShape(const Vec2(300, 100));
      expect(r.shape(b).props[K.fill], isNot(r.shape(a).props[K.fill]));
    });

    test('page.add switches to the new page; delete returns', () {
      final r = TestRig();
      final first = r.c.pageId;
      r.c.run('page.add');
      final second = r.c.pageId;
      expect(second, isNot(first));
      expect(r.doc.pages.map((p) => p.id), [first, second]);
      r.c.run('page.previous');
      expect(r.c.pageId, first);
      r.c.run('page.next');
      r.c.run('page.delete');
      expect(r.doc.pages.map((p) => p.id), [first]);
      expect(r.c.pageId, first);
    });

    test('layer.add creates the active layer', () {
      final r = TestRig();
      final old = r.c.activeLayerId;
      r.c.run('layer.add');
      expect(r.c.activeLayerId, isNot(old));
      final a = r.addShape(const Vec2(100, 100));
      expect(r.doc.node(a)!.parent, r.c.activeLayerId);
    });
  });

  group('shortcuts', () {
    test('the standard table runs commands from keys', () {
      final r = TestRig();
      final a = r.addShape(const Vec2(100, 100));
      final b = r.addShape(const Vec2(300, 100));
      expect(r.key('a', modifiers: primary), isTrue);
      expect(r.c.selection.ids.toSet(), {a, b});
      expect(r.key('g', modifiers: primary), isTrue);
      final g = r.c.selection.single!;
      expect(r.doc.node(g), isA<GroupNode>());
      expect(r.key('z', modifiers: primary), isTrue);
      expect(r.doc.contains(g), isFalse);
      expect(
        r.key('z', modifiers: const Modifiers(primary: true, shift: true)),
        isTrue,
      );
      expect(r.doc.contains(g), isTrue);
      r.c.select([g]);
      r.key('Delete');
      expect(r.doc.contains(g), isFalse);
      r.key('p');
      expect(r.c.toolId, 'pen');
      r.key('Escape');
      r.key('v');
      expect(r.c.toolId, 'select');
    });

    test('chords are normalised', () {
      final t = ShortcutTable.standard;
      expect(
        t
            .lookup(const KeyInput('Z', modifiers: Modifiers(primary: true)))
            ?.commandId,
        'edit.undo',
      );
      expect(t.lookup(const KeyInput('q')), isNull);
    });
  });
}
