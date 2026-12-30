import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/src/commands/page_file_commands.dart';
import 'package:board_ui/src/notebook/add_page_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notebook_rig.dart';

void main() {
  testWidgets('"Like this page" adds a page with the same paper', (
    tester,
  ) async {
    final c = notebookController(pages: 2, paper: 'cornell');
    addTearDown(c.dispose);
    await pumpOpener(tester, (context) => showAddPageSheet(context, c));
    await openSurface(tester);
    expect(find.text('Add page'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('addPage:like')));
    await tester.pumpAndSettle();
    expect(c.pageCount, 3);
    expect(c.pageIndex, 1);
    expect(currentPage(c).paper, 'cornell');
    expect(currentPage(c).paperSize, const Vec2(595.28, 841.89));
    expect(find.byKey(const ValueKey('addPage:like')), findsNothing);
    c.run('edit.undo');
    expect(c.pageCount, 2);
  });

  group('pages from a file', () {
    final ids = [addPdfPagesCommand, addPicturePagesCommand];

    List<String> register(EditorController c) {
      final ran = <String>[];
      for (final id in ids) {
        c.commands.register(
          Command(id: id, isEnabled: (_) => true, run: (_, _) => ran.add(id)),
        );
      }
      return ran;
    }

    testWidgets('are offered beside "Like this page", and close the sheet', (
      tester,
    ) async {
      for (final id in ids) {
        final c = notebookController(pages: 1);
        addTearDown(c.dispose);
        final ran = register(c);
        await pumpOpener(
          tester,
          (context) => showAddPageSheet(context, c),
          size: const Size(320, 640),
        );
        await openSurface(tester);
        final like = tester.getRect(find.byKey(const ValueKey('addPage:like')));
        final tile = find.byKey(ValueKey('addPage:$id'));
        expect(tester.getRect(tile).top, like.top, reason: 'in the same row');
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(ran, [id]);
        expect(tile, findsNothing);
        expect(c.pageCount, 1, reason: 'the host adds them, not the sheet');
      }
    });

    testWidgets('are not offered where the host cannot, nor for a paper', (
      tester,
    ) async {
      final bare = notebookController(pages: 1);
      addTearDown(bare.dispose);
      await pumpOpener(tester, (context) => showAddPageSheet(context, bare));
      await openSurface(tester);
      expect(find.byKey(const ValueKey('addPage:like')), findsOneWidget);
      for (final id in ids) {
        expect(find.byKey(ValueKey('addPage:$id')), findsNothing);
      }
      Navigator.of(
        tester.element(find.byKey(const ValueKey('addPage:like'))),
      ).pop();
      await tester.pumpAndSettle();

      final c = notebookController(pages: 1);
      addTearDown(c.dispose);
      register(c);
      await pumpOpener(
        tester,
        (context) =>
            showAddPageSheet(context, c, mode: AddPageMode.changePaper),
      );
      await openSurface(tester);
      for (final id in ids) {
        expect(find.byKey(ValueKey('addPage:$id')), findsNothing);
      }
    });
  });

  testWidgets('a ruling and a colour add a page of that paper', (tester) async {
    final c = notebookController(pages: 1);
    addTearDown(c.dispose);
    await pumpOpener(tester, (context) => showAddPageSheet(context, c));
    await openSurface(tester);
    final cream = PaperColors.cream.color;
    await scrollAndTap(
      tester,
      find.byKey(ValueKey('addPage:color:${cream.toHex()}')),
      scrollKey: 'addPage:scroll',
    );
    expect(c.pageCount, 1);
    await scrollAndTap(
      tester,
      find.byKey(const ValueKey('addPage:paper:grid.small')),
      scrollKey: 'addPage:scroll',
    );
    expect(c.pageCount, 2);
    final p = currentPage(c);
    expect(p.paper, 'grid.small');
    expect(p.background, cream);
    expect(p.paperSize, const Vec2(595.28, 841.89));
  });

  testWidgets('plain paper adds a page without a ruling', (tester) async {
    final c = notebookController(pages: 1);
    addTearDown(c.dispose);
    await pumpOpener(tester, (context) => showAddPageSheet(context, c));
    await openSurface(tester);
    await scrollAndTap(
      tester,
      find.byKey(const ValueKey('addPage:paper:blank')),
      scrollKey: 'addPage:scroll',
    );
    expect(c.pageCount, 2);
    expect(currentPage(c).paper, isNull);
  });

  testWidgets('change paper recolours at once and changes the ruling', (
    tester,
  ) async {
    final c = notebookController(pages: 2);
    addTearDown(c.dispose);
    await pumpOpener(
      tester,
      (context) => showAddPageSheet(context, c, mode: AddPageMode.changePaper),
    );
    await openSurface(tester);
    expect(find.text('Change paper'), findsOneWidget);
    expect(find.byKey(const ValueKey('addPage:like')), findsNothing);
    final dark = PaperColors.dark.color;
    await scrollAndTap(
      tester,
      find.byKey(ValueKey('addPage:color:${dark.toHex()}')),
      scrollKey: 'addPage:scroll',
    );
    expect(currentPage(c).background, dark);
    expect(c.pageCount, 2);
    await scrollAndTap(
      tester,
      find.byKey(const ValueKey('addPage:paper:music.staff')),
      scrollKey: 'addPage:scroll',
    );
    expect(c.pageCount, 2);
    expect(currentPage(c).paper, 'music.staff');
    expect(currentPage(c).background, dark);
    c.run('edit.undo');
    expect(currentPage(c).paper, 'dots');
    c.run('edit.undo');
    expect(currentPage(c).background, isNot(dark));
  });
}
