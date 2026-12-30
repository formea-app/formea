import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart' as ed;
import 'package:board_editor/board_editor.dart'
    hide kPrimaryButton, kSecondaryButton;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Widget _workspace(
  EditorController c, {
  Locale locale = const Locale('en'),
  InsertPictureCallback? onInsertPicture,
}) => host(
  BoardWorkspace(
    controller: c,
    canvas: const FakeCanvas(),
    initialDensity: BoardDensity.touch,
    onInsertPicture: onInsertPicture,
    title: const Text('Plan'),
  ),
  locale: locale,
);

Finder _key(String k) => find.byKey(ValueKey(k));

void _press(EditorController c, Vec2 page) {
  for (final phase in [PointerPhase.down, PointerPhase.up]) {
    c.pointer(
      PointerInput(
        pointer: 7,
        phase: phase,
        position: c.camera.toScreen(page),
        buttons: phase == PointerPhase.down ? ed.kSecondaryButton : 0,
      ),
    );
  }
}

List<(String, Object?)> _spy(EditorController c, Iterable<String> ids) {
  final ran = <(String, Object?)>[];
  for (final id in ids) {
    final old = c.commands[id];
    c.commands.register(
      Command(
        id: id,
        isEnabled: (_) => true,
        isChecked: old?.isChecked,
        run: (_, argument) => ran.add((id, argument)),
      ),
    );
  }
  return ran;
}

Future<void> _tapRow(WidgetTester tester, String label) async {
  final row = find.text(label).last;
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

void main() {
  final l = l10nOf('en');

  for (final size in const [Size(390, 844), Size(1024, 768)]) {
    final phone = size.width < 700;
    final where = phone ? 'phone' : 'tablet';

    testWidgets('$where: every entry of the node menu runs its command', (
      tester,
    ) async {
      setSurface(tester, size);
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      addRect(c, center: const Vec2(300, 300));
      c.run('edit.copy');
      await tester.pump();
      final ids = [for (final id in touchNodeMenuIds(hasClipboard: true)) ?id];
      final ran = _spy(c, ids);
      for (final id in ids) {
        _press(c, const Vec2(300, 300));
        await tester.pumpAndSettle();
        expect(find.byType(TouchContextMenu), findsOneWidget);
        expect(find.byType(BoardContextMenu), findsNothing);
        expect(find.byType(BoardSheet), phone ? findsOneWidget : findsNothing);
        await _tapRow(tester, CommandUi.label(l, id));
        expect(find.byType(TouchContextMenu), findsNothing, reason: id);
        expect(ran.last.$1, id);
      }
      expect([for (final r in ran) r.$1], ids);
    });

    testWidgets('$where: every entry of the canvas menu runs its command', (
      tester,
    ) async {
      setSurface(tester, size);
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      addRect(c, center: const Vec2(300, 300));
      c.run('edit.copy');
      c.clearSelection();
      await tester.pump();
      const spot = Vec2(600, 450);
      final tail = [for (final id in touchCanvasMenuTailIds) ?id];
      final ran = _spy(c, [pasteHereCommand, ...tail]);
      for (final id in [pasteHereCommand, ...tail]) {
        _press(c, spot);
        await tester.pumpAndSettle();
        expect(_key('touchmenu:insert'), findsOneWidget);
        await _tapRow(tester, CommandUi.label(l, id));
        expect(find.byType(TouchContextMenu), findsNothing);
        expect(ran.last.$1, id);
      }
      expect(ran.first.$2, spot);
    });
  }

  testWidgets('Paste here pastes centred on the pressed point', (tester) async {
    setSurface(tester, const Size(390, 844));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    final id = addRect(c, center: const Vec2(100, 100));
    c.run('edit.copy');
    c.clearSelection();
    await tester.pump();
    _press(c, const Vec2(250, 400));
    await tester.pumpAndSettle();
    await _tapRow(tester, l.cmd_edit_pasteHere);
    final pasted = c.selection.single!;
    expect(pasted, isNot(id));
    final b = c.scene.boundsOfAll({pasted})!;
    expect((b.left + b.right) / 2, closeTo(250, 1));
    expect((b.top + b.bottom) / 2, closeTo(400, 1));
  });

  testWidgets('without a clipboard Paste is left out of both menus', (
    tester,
  ) async {
    setSurface(tester, const Size(1024, 768));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    addRect(c, center: const Vec2(300, 300));
    await tester.pump();
    _press(c, const Vec2(300, 300));
    await tester.pumpAndSettle();
    expect(find.text(l.cmd_edit_paste), findsNothing);
    await tester.tapAt(const Offset(5, 760));
    await tester.pumpAndSettle();
    _press(c, const Vec2(700, 500));
    await tester.pumpAndSettle();
    expect(find.text(l.cmd_edit_pasteHere), findsNothing);
  });

  testWidgets('a shape that links to a page offers to go there, first', (
    tester,
  ) async {
    setSurface(tester, const Size(390, 844));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    final id = addRect(c, center: const Vec2(200, 300));
    final first = c.pageId;
    c.run('page.add');
    final second = c.pageId;
    c.pageId = first;
    await tester.pump();
    _press(c, const Vec2(200, 300));
    await tester.pumpAndSettle();
    expect(find.text(l.cmd_page_goToLinked), findsNothing);
    await tester.tapAt(const Offset(195, 60));
    await tester.pumpAndSettle();
    c.apply([
      UpdateOp(id, {
        K.data: {pageLinkKey: second.value},
      }),
    ]);
    _press(c, const Vec2(200, 300));
    await tester.pumpAndSettle();
    await _tapRow(tester, l.cmd_page_goToLinked);
    expect(c.pageId, second);

    c
      ..pageId = first
      ..apply([
        UpdateOp(id, const {K.data: null, K.link: 'https://example.com'}),
      ]);
    final asked = <EditorRequest>[];
    c.requests.listen(asked.add);
    _press(c, const Vec2(200, 300));
    await tester.pumpAndSettle();
    expect(find.text(l.cmd_page_goToLinked), findsNothing);
    await _tapRow(tester, l.cmd_edit_openLink);
    expect(asked.whereType<OpenLinkRequest>(), hasLength(1));
  });

  testWidgets('entries without a command in the editor stay hidden', (
    tester,
  ) async {
    setSurface(tester, const Size(1024, 768));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    addRect(c, center: const Vec2(300, 300));
    await tester.pump();
    _press(c, const Vec2(300, 300));
    await tester.pumpAndSettle();
    for (final id in [selectSameKindCommand, addLinkCommand]) {
      expect(find.text(CommandUi.label(l, id)), findsNothing);
    }
    expect(find.text(l.cmd_edit_cut), findsOneWidget);
  });

  testWidgets('Insert ▸ drills in and inserts at the pressed point', (
    tester,
  ) async {
    setSurface(tester, const Size(390, 844));
    final c = makeController();
    final pictures = <(PictureSource, Vec2?)>[];
    await tester.pumpWidget(
      _workspace(c, onInsertPicture: (s, at) => pictures.add((s, at))),
    );
    const spot = Vec2(200, 250);

    Future<void> drill() async {
      c.run('edit.selectAll');
      if (c.selection.isNotEmpty) c.run('edit.delete');
      _press(c, spot);
      await tester.pumpAndSettle();
      await tester.tap(_key('touchmenu:insert'));
      await tester.pumpAndSettle();
      expect(find.byType(InsertMenu), findsOneWidget);
    }

    await drill();
    await tester.tap(_key('menu:back'));
    await tester.pumpAndSettle();
    expect(find.byType(InsertMenu), findsNothing);
    expect(_key('touchmenu:insert'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await drill();
    await tester.tap(_key('insert:sticky'));
    await tester.pumpAndSettle();
    final sticky = c.selection.single!;
    final b = c.scene.boundsOfAll({sticky})!;
    expect((b.left + b.right) / 2, closeTo(spot.x, 1));
    expect((b.top + b.bottom) / 2, closeTo(spot.y, 1));

    for (final (key, source) in const [
      ('insert:photos', PictureSource.photos),
      ('insert:files', PictureSource.files),
      ('insert:camera', PictureSource.camera),
    ]) {
      await drill();
      await tester.tap(_key(key));
      await tester.pumpAndSettle();
      expect(pictures.last, (source, spot));
    }

    await drill();
    await tester.tap(_key('insert:text'));
    await tester.pumpAndSettle();
    final edit = c.textEdit;
    expect(edit, isNotNull);
    final box = c.scene.boundsOfAll({edit!.nodeId})!;
    expect(box.left, closeTo(spot.x, 1));
    expect((box.top + box.bottom) / 2, closeTo(spot.y, 1));
    c.commitTextEdit();
    await tester.pumpAndSettle();

    await drill();
    await tester.tap(_key('insert:shape'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: _key('quick:search'),
        matching: find.byType(EditableText),
      ),
      'ellipse',
    );
    await tester.pumpAndSettle();
    await tester.tap(_key('quick:basic.ellipse'));
    await tester.pumpAndSettle();
    final shape = c.document.node(c.selection.single!);
    expect(shape, isA<ShapeNode>());
    expect((shape! as ShapeNode).shape, 'basic.ellipse');

    await drill();
    await tester.tap(_key('insert:libraries'));
    await tester.pumpAndSettle();
    expect(find.byType(LibraryPanel), findsOneWidget);
  });

  testWidgets('Text from the top bar arms the text tool; the next tap '
      'places the box there', (tester) async {
    setSurface(tester, const Size(390, 844));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    await tester.tap(_key('topbar:insert'));
    await tester.pumpAndSettle();
    await tester.tap(_key('insert:text'));
    await tester.pumpAndSettle();
    expect(find.byType(InsertMenu), findsNothing);
    expect(c.toolId, 'text');
    expect(c.textEdit, isNull);
    expect(c.document.allNodes.whereType<ShapeNode>(), isEmpty);

    const spot = Vec2(180, 320);
    for (final phase in [PointerPhase.down, PointerPhase.up]) {
      c.pointer(
        PointerInput(
          pointer: 8,
          phase: phase,
          position: c.camera.toScreen(spot),
          buttons: phase == PointerPhase.down ? ed.kPrimaryButton : 0,
        ),
      );
    }
    await tester.pumpAndSettle();
    final edit = c.textEdit;
    expect(edit, isNotNull);
    final box = c.scene.boundsOfAll({edit!.nodeId})!;
    expect(box.left, closeTo(spot.x, 1));
    expect((box.top + box.bottom) / 2, closeTo(spot.y, 1));
  });

  testWidgets('picture entries need the host callback', (tester) async {
    setSurface(tester, const Size(390, 844));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    _press(c, const Vec2(200, 250));
    await tester.pumpAndSettle();
    await tester.tap(_key('touchmenu:insert'));
    await tester.pumpAndSettle();
    for (final k in ['insert:photos', 'insert:files', 'insert:camera']) {
      expect(_key(k), findsNothing);
    }
    expect(_key('insert:sticky'), findsOneWidget);
  });

  testWidgets('a mouse right click still opens the desktop menu', (
    tester,
  ) async {
    setSurface(tester, const Size(1400, 900));
    final c = makeController();
    await tester.pumpWidget(
      host(BoardWorkspace(controller: c, canvas: const FakeCanvas())),
    );
    addRect(c, center: const Vec2(300, 300));
    await tester.pump();
    _press(c, const Vec2(300, 300));
    await tester.pumpAndSettle();
    expect(find.byType(BoardContextMenu), findsOneWidget);
    expect(find.byType(TouchContextMenu), findsNothing);
  });
}
