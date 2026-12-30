import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import '../support/overflow.dart';
import 'notebook_rig.dart';

Future<void> _pump(
  WidgetTester tester,
  EditorController c, {
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  EdgeInsets safeArea = EdgeInsets.zero,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: safeArea.top, bottom: safeArea.bottom);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        controller: c,
        canvas: const FakeCanvas(),
        initialDensity: BoardDensity.touch,
        leading: const SizedBox(width: 44, height: 44),
        title: const Text('Biology, second term notes'),
        actions: [
          ChromeButton(
            tooltip: 'Export',
            icon: Icons.ios_share,
            onPressed: () {},
          ),
        ],
      ),
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tablet: the bar opens the add page sheet and the pages', (
    tester,
  ) async {
    final c = notebookController(pages: 3);
    addTearDown(c.dispose);
    await _pump(tester, c, size: const Size(1024, 768));
    expect(tester.takeException(), isNull);
    expect(overflowingFlexes(tester), isEmpty);
    await tester.tap(find.byKey(const ValueKey('topbar:pages')));
    await tester.pumpAndSettle();
    expect(find.byType(PageNavigator), findsOneWidget);
    expect(find.byKey(const ValueKey('pages:grid')), findsOneWidget);
    await tester.tapAt(const Offset(20, 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('topbar:addPage')));
    await tester.pumpAndSettle();
    expect(find.byType(AddPageSheet), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('addPage:like')));
    await tester.pumpAndSettle();
    expect(c.pageCount, 4);
    expect(find.text('2 / 4'), findsOneWidget);
  });

  for (final size in const [Size(360, 640), Size(390, 844), Size(700, 900)]) {
    for (final locale in const [Locale('en'), Locale('es')]) {
      testWidgets(
        'the bar never overflows, ${size.width.toInt()} ${locale.languageCode}',
        (tester) async {
          final c = notebookController(pages: 2);
          addTearDown(c.dispose);
          await _pump(tester, c, size: size, locale: locale);
          expect(tester.takeException(), isNull);
          expect(overflowingFlexes(tester), isEmpty);
          final title = find.text('Biology, second term notes');
          expect(tester.getSize(title).width, greaterThanOrEqualTo(60));
          if (size.width < 700) {
            expect(find.byKey(const ValueKey('topbar:pages')), findsNothing);
            expect(find.byKey(const ValueKey('topbar:addPage')), findsNothing);
          } else {
            expect(find.byKey(const ValueKey('topbar:pages')), findsOneWidget);
          }
          if (size.width < 700) {
            await tester.tap(find.byKey(const ValueKey('topbar:menu')));
            await tester.pumpAndSettle();
            final names = find.descendant(
              of: find.byKey(const ValueKey('profile:switch')),
              matching: find.byType(Text),
            );
            expect(names, findsNWidgets(4));
            for (final e in names.evaluate()) {
              final p = e.renderObject! as RenderParagraph;
              expect(
                p.didExceedMaxLines,
                isFalse,
                reason: '${(e.widget as Text).data} is cut',
              );
            }
            expect(overflowingFlexes(tester), isEmpty);
          }
        },
      );
    }
  }

  testWidgets('phone: the overflow menu reaches the pages and adds a page', (
    tester,
  ) async {
    final c = notebookController(pages: 2);
    addTearDown(c.dispose);
    await _pump(tester, c);
    await tester.tap(find.byKey(const ValueKey('topbar:menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('menu:pages')), findsOneWidget);
    expect(find.text('Add page'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('menu:addPage')));
    await tester.pumpAndSettle();
    expect(find.byType(AddPageSheet), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('addPage:like')));
    await tester.pumpAndSettle();
    expect(c.pageCount, 3);

    await tester.tap(find.byKey(const ValueKey('topbar:menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu:pages')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pages:list')), findsOneWidget);
  });

  testWidgets('phone: the page pill floats above the dock and opens pages', (
    tester,
  ) async {
    final c = notebookController(pages: 3);
    addTearDown(c.dispose);
    await _pump(
      tester,
      c,
      safeArea: const EdgeInsets.only(top: 47, bottom: 34),
    );
    final pill = tester.getRect(find.byKey(const ValueKey('pagePill')));
    final dock = tester.getRect(find.byType(ToolDock));
    final zoom = tester.getRect(find.byType(ZoomPill));
    expect(find.text('1 / 3'), findsOneWidget);
    expect(pill.center.dx, closeTo(195, 1));
    expect(pill.bottom, lessThan(dock.top));
    expect(zoom.center.dy, closeTo(pill.center.dy, 1));
    expect(zoom.right, lessThan(pill.left));
    expect(dock.bottom, lessThanOrEqualTo(844 - 34));
    expect(pill.height, greaterThanOrEqualTo(44));
    expect(zoom.height, greaterThanOrEqualTo(44));
    await tester.tap(find.byKey(const ValueKey('pagePill')));
    await tester.pumpAndSettle();
    expect(find.byType(PageNavigator), findsOneWidget);
  });

  testWidgets('a canvas page shows none of it', (tester) async {
    final c = makeController();
    addTearDown(c.dispose);
    await _pump(tester, c, size: const Size(1024, 768));
    expect(find.byKey(const ValueKey('pagePill')), findsNothing);
    expect(find.byKey(const ValueKey('topbar:pages')), findsNothing);
    expect(find.byKey(const ValueKey('topbar:addPage')), findsNothing);
    await _pump(tester, c);
    await tester.tap(find.byKey(const ValueKey('topbar:menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('menu:pages')), findsNothing);
    expect(find.byKey(const ValueKey('menu:addPage')), findsNothing);
    expect(find.text('Add page'), findsOneWidget);
  });

  testWidgets('leaving the sheets hides the pill and the buttons', (
    tester,
  ) async {
    final c = notebookController(pages: 1);
    addTearDown(c.dispose);
    await _pump(tester, c, size: const Size(1024, 768));
    expect(find.byKey(const ValueKey('pagePill')), findsOneWidget);
    c.run('page.setPaper', {K.paperW: null, K.paperH: null});
    await tester.pumpAndSettle();
    expect(c.strip, isNull);
    expect(find.byKey(const ValueKey('pagePill')), findsNothing);
    expect(find.byKey(const ValueKey('topbar:pages')), findsNothing);
  });
}
