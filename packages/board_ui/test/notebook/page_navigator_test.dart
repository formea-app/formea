import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import 'notebook_rig.dart';

void main() {
  group('page pill', () {
    testWidgets('shows the current sheet and follows it', (tester) async {
      final c = notebookController(pages: 3);
      addTearDown(c.dispose);
      var opened = 0;
      await tester.pumpWidget(
        hostCentered(PagePill(controller: c, onOpen: (_) => opened++)),
      );
      expect(find.text('1 / 3'), findsOneWidget);
      c.run('page.goTo', 2);
      await tester.pump();
      expect(find.text('3 / 3'), findsOneWidget);
      c.run('page.add');
      await tester.pump();
      expect(find.text('4 / 4'), findsOneWidget);
      expect(find.byTooltip('Page 4 of 4'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pagePill')));
      expect(opened, 1);
    });

    testWidgets('is absent on a canvas page', (tester) async {
      final c = makeController();
      addTearDown(c.dispose);
      await tester.pumpWidget(hostCentered(PagePill(controller: c)));
      expect(find.byKey(const ValueKey('pagePill')), findsNothing);
    });

    testWidgets('Spanish counter', (tester) async {
      final c = notebookController(pages: 12);
      addTearDown(c.dispose);
      c.run('page.goTo', 2);
      await tester.pumpWidget(
        hostCentered(PagePill(controller: c), locale: const Locale('es')),
      );
      expect(find.text('3 / 12'), findsOneWidget);
      expect(find.byTooltip('Página 3 de 12'), findsOneWidget);
    });
  });

  group('phone list', () {
    late EditorController c;

    Future<void> open(WidgetTester tester, {int pages = 4}) async {
      c = notebookController(pages: pages);
      addTearDown(c.dispose);
      await pumpOpener(tester, (context) => showPageNavigator(context, c));
      await openSurface(tester);
    }

    String rowOf(int i) => 'pages:row:${c.document.pages[i].id.value}';
    String menuOf(int i) => 'pages:menu:${c.document.pages[i].id.value}';

    Future<void> menu(WidgetTester tester, int page, String entry) async {
      await tester.tap(find.byKey(ValueKey(menuOf(page))));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('pageMenu:$entry')));
      await tester.pumpAndSettle();
    }

    testWidgets('every page has a row; the current one is marked', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Pages'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        expect(find.byKey(ValueKey(rowOf(i))), findsOneWidget);
        expect(find.text('Page ${i + 1}'), findsOneWidget);
      }
      expect(find.text('Current page'), findsOneWidget);
      expect(find.byType(PageThumbnail), findsNWidgets(4));
      expect(
        find.byType(RawImage).evaluate().length +
            find.byType(PaperPreview).evaluate().length,
        4,
      );
    });

    testWidgets('a title from the menu of a page shows in its row, with the '
        'number under it; emptied, the number is back', (tester) async {
      await open(tester);
      await menu(tester, 2, 'title');
      final field = find.byKey(const ValueKey('pageTitle:field'));
      await tester.enterText(field, 'Unit 3: waves');
      await tester.tap(find.byKey(const ValueKey('pageTitle:done')));
      await tester.pumpAndSettle();
      expect(c.document.pages[2].title, 'Unit 3: waves');
      expect(find.text('Unit 3: waves'), findsOneWidget);
      expect(find.text('Page 3'), findsOneWidget);
      expect(find.bySemanticsLabel('Page 3, Unit 3: waves'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await menu(tester, 2, 'title');
      await tester.enterText(field, '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(c.document.pages[2].title, isNull);
      expect(find.text('Page 3'), findsOneWidget);
      expect(find.text('Current page'), findsOneWidget);
    });

    testWidgets('a tap goes to the page and closes', (tester) async {
      await open(tester);
      final target = c.document.pages[2].id;
      await tester.tap(find.byKey(ValueKey(rowOf(2))));
      await tester.pumpAndSettle();
      expect(c.pageId, target);
      expect(find.byType(PageNavigator), findsNothing);
    });

    testWidgets('duplicate, move later, move earlier and delete', (
      tester,
    ) async {
      await open(tester, pages: 3);
      final second = c.document.pages[1].id;
      await menu(tester, 1, 'duplicate');
      expect(c.pageCount, 4);
      expect(c.pageIndex, 2);

      await menu(tester, 1, 'later');
      expect(c.document.pages[2].id, second);
      await menu(tester, 2, 'earlier');
      expect(c.document.pages[1].id, second);

      await menu(tester, 1, 'delete');
      expect(c.pageCount, 3);
      expect(c.document.pages.any((p) => p.id == second), isFalse);
      c.run('edit.undo');
      expect(c.pageCount, 4);
    });

    testWidgets('the ends of the notebook disable moving past them', (
      tester,
    ) async {
      await open(tester, pages: 2);
      await tester.tap(find.byKey(ValueKey(menuOf(0))));
      await tester.pumpAndSettle();
      MenuRow row(String k) =>
          tester.widget<MenuRow>(find.byKey(ValueKey('pageMenu:$k')));
      expect(row('earlier').onTap, isNull);
      expect(row('later').onTap, isNotNull);
      expect(row('delete').onTap, isNotNull);
    });

    testWidgets('change paper opens the change paper sheet on that page', (
      tester,
    ) async {
      await open(tester);
      final third = c.document.pages[2].id;
      await menu(tester, 2, 'paper');
      expect(c.pageId, third);
      expect(find.byType(AddPageSheet), findsOneWidget);
      expect(find.text('Change paper'), findsOneWidget);
    });

    testWidgets('dragging a handle reorders', (tester) async {
      await open(tester, pages: 3);
      final first = c.document.pages[0].id;
      final handle = find.descendant(
        of: find.byKey(ValueKey(rowOf(0))),
        matching: find.byType(ReorderableDragStartListener),
      );
      final g = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = 0; i < 10; i++) {
        await g.moveBy(const Offset(0, 25));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await tester.pumpAndSettle();
      expect(c.document.pages.indexWhere((p) => p.id == first), 2);
    });

    testWidgets('"Add page" closes the list and opens the add page sheet', (
      tester,
    ) async {
      await open(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('pages:add')),
        100,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('pages:list')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.byKey(const ValueKey('pages:add')));
      await tester.pumpAndSettle();
      expect(find.byType(PageNavigator), findsNothing);
      expect(find.byType(AddPageSheet), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('addPage:like')));
      await tester.pumpAndSettle();
      expect(c.pageCount, 5);
    });
  });

  group('tablet grid', () {
    testWidgets('a tap goes to the page and keeps the grid open', (
      tester,
    ) async {
      final c = notebookController(pages: 5);
      addTearDown(c.dispose);
      await pumpOpener(
        tester,
        (context) => showPageNavigator(
          context,
          c,
          anchor: const Rect.fromLTWH(900, 20, 44, 44),
        ),
        size: const Size(1024, 768),
      );
      await openSurface(tester);
      expect(find.byKey(const ValueKey('pages:grid')), findsOneWidget);
      final target = c.document.pages[3].id;
      await tester.tap(find.byKey(ValueKey('pages:tile:${target.value}')));
      await tester.pumpAndSettle();
      expect(c.pageId, target);
      expect(find.byType(PageNavigator), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('pages:menu:${target.value}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pageMenu:duplicate')));
      await tester.pumpAndSettle();
      expect(c.pageCount, 6);
      expect(find.text('Page 6'), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('pages:menu:${target.value}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pageMenu:title')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('pageTitle:field')),
        'Waves',
      );
      await tester.tap(find.byKey(const ValueKey('pageTitle:done')));
      await tester.pumpAndSettle();
      expect(find.text('4 · Waves'), findsOneWidget);
    });
  });

  testWidgets('thumbnails are rendered for the pages on screen', (
    tester,
  ) async {
    final c = notebookController(pages: 2);
    addTearDown(c.dispose);
    final thumbs = PageThumbnails(controller: c);
    addTearDown(thumbs.dispose);
    final page = c.document.pages.first;
    await tester.pumpWidget(
      hostCentered(
        SizedBox(
          width: 80,
          height: 110,
          child: PageThumbnail(thumbnails: thumbs, page: page),
        ),
      ),
    );
    expect(find.byType(PaperPreview), findsOneWidget);
    await tester.runAsync(() async {
      for (var i = 0; i < 50 && thumbs.imageOf(page.id) == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
    expect(thumbs.imageOf(page.id), isNotNull);
    expect(find.byType(RawImage), findsOneWidget);
    expect(thumbs.imageOf(c.document.pages[1].id), isNull);
  });

  group('contents', () {
    EditorController titled() {
      final c = notebookController(pages: 4);
      addTearDown(c.dispose);
      final pages = c.document.pages;
      c.apply([
        UpdateOp(pages[1].id, const {K.pageTitle: 'Limits'}),
        UpdateOp(pages[3].id, {
          K.data: {
            pageOutlineKey: encodePageOutline([
              (title: 'Derivatives', depth: 0),
              (title: 'The chain rule', depth: 1),
            ]),
          },
        }),
      ], label: 'test');
      return c;
    }

    testWidgets('lists titles and outline; a tap goes there and closes', (
      tester,
    ) async {
      final c = titled();
      await pumpOpener(tester, (context) => showPageNavigator(context, c));
      await openSurface(tester);
      expect(find.byKey(const ValueKey('pages:list')), findsOneWidget);
      await tester.tap(find.text('Contents'));
      await tester.pumpAndSettle();
      expect(find.text('Limits'), findsOneWidget);
      expect(find.text('Derivatives'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('The chain rule')).dx,
        greaterThan(tester.getTopLeft(find.text('Derivatives')).dx),
      );
      await tester.tap(find.text('The chain rule'));
      await tester.pumpAndSettle();
      expect(c.pageIndex, 3);
      expect(find.byKey(const ValueKey('pages:contents')), findsNothing);
    });

    testWidgets('is not offered where there is nothing to list', (
      tester,
    ) async {
      final c = notebookController(pages: 3);
      addTearDown(c.dispose);
      await pumpOpener(tester, (context) => showPageNavigator(context, c));
      await openSurface(tester);
      expect(find.byKey(const ValueKey('pages:tabs')), findsNothing);
    });
  });
}
