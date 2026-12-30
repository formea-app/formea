import 'package:board_ui/board_ui.dart';
import 'package:board_ui/src/notebook/notebook_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/overflow.dart';
import 'notebook_rig.dart';

const List<Size> _sizes = [Size(360, 640), Size(390, 844), Size(1024, 768)];

void _checkLayout(WidgetTester tester, String where) {
  expect(tester.takeException(), isNull, reason: where);
  expect(overflowingFlexes(tester), isEmpty, reason: where);
  for (final e in find.byType(ChromeButton).evaluate()) {
    var inWell = false;
    e.visitAncestorElements((a) {
      inWell = a.widget is BoardSegmented;
      return !inWell;
    });
    if (inWell) continue;
    final size = (e.renderObject! as RenderBox).size;
    expect(size.height, greaterThanOrEqualTo(44), reason: '$where ${e.widget}');
    expect(size.width, greaterThanOrEqualTo(44), reason: '$where ${e.widget}');
  }
  for (final e in find.byType(NotebookTile).evaluate()) {
    final size = (e.renderObject! as RenderBox).size;
    expect(size.shortestSide, greaterThanOrEqualTo(44), reason: where);
  }
}

Future<void> _scrollThrough(
  WidgetTester tester,
  String key,
  String where,
) async {
  final scrollable = find
      .descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(Scrollable),
      )
      .first;
  final position = tester.state<ScrollableState>(scrollable).position;
  while (position.pixels < position.maxScrollExtent) {
    position.jumpTo(position.pixels + 300);
    await tester.pump();
    _checkLayout(tester, '$where @${position.pixels}');
  }
}

void main() {
  for (final size in _sizes) {
    for (final locale in const [Locale('en'), Locale('es')]) {
      final where =
          '${size.width.toInt()}×${size.height.toInt()} '
          '${locale.languageCode}';

      testWidgets('new notebook sheet, $where', (tester) async {
        await pumpOpener(
          tester,
          (context) => showNewNotebookSheet(
            context,
            initial: const NotebookSetup(
              title: 'A notebook with a rather long name for a subject',
            ),
          ),
          size: size,
          locale: locale,
          safeArea: size.width < 700
              ? const EdgeInsets.only(top: 24, bottom: 34)
              : EdgeInsets.zero,
        );
        await openSurface(tester);
        _checkLayout(tester, '$where cover');
        await _scrollThrough(tester, 'notebook:scroll', '$where cover');
        await tester.tap(
          find.text(locale.languageCode == 'es' ? 'Papel' : 'Paper'),
        );
        await tester.pumpAndSettle();
        _checkLayout(tester, '$where paper');
        await _scrollThrough(tester, 'notebook:scroll', '$where paper');
        final create = tester.getRect(
          find.byKey(const ValueKey('notebook:create')),
        );
        final bottomSafe = size.width < 700 ? 34 : 0;
        expect(
          create.bottom,
          lessThanOrEqualTo(size.height - bottomSafe),
          reason: where,
        );
      });

      testWidgets('add page sheet, $where', (tester) async {
        final c = notebookController(pages: 2);
        addTearDown(c.dispose);
        await pumpOpener(
          tester,
          (context) => showAddPageSheet(context, c),
          size: size,
          locale: locale,
        );
        await openSurface(tester);
        _checkLayout(tester, '$where add page');
        await _scrollThrough(tester, 'addPage:scroll', '$where add page');
      });

      testWidgets('page navigator, $where', (tester) async {
        final c = notebookController(pages: 14);
        addTearDown(c.dispose);
        c.run('page.goTo', 9);
        await pumpOpener(
          tester,
          (context) => showPageNavigator(
            context,
            c,
            anchor: size.width < 700
                ? null
                : const Rect.fromLTWH(900, 8, 44, 44),
          ),
          size: size,
          locale: locale,
        );
        await openSurface(tester);
        _checkLayout(tester, '$where pages');
        await tester.tap(
          find.byKey(ValueKey('pages:menu:${c.document.pages[9].id.value}')),
        );
        await tester.pumpAndSettle();
        _checkLayout(tester, '$where page menu');
      });
    }
  }

  testWidgets('the keyboard hides neither the name nor Create', (tester) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.resetViewInsets);
    await pumpOpener(
      tester,
      showNewNotebookSheet,
      size: const Size(360, 640),
      safeArea: const EdgeInsets.only(top: 24),
    );
    await openSurface(tester);
    const visible = 640.0 - 320;
    final name = tester.getRect(find.byKey(const ValueKey('notebook:name')));
    final create = tester.getRect(
      find.byKey(const ValueKey('notebook:create')),
    );
    expect(name.top, greaterThanOrEqualTo(24));
    expect(name.bottom, lessThanOrEqualTo(visible));
    expect(create.bottom, lessThanOrEqualTo(visible));
    expect(create.top, greaterThan(name.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tablet keeps the Create button above the keyboard', (
    tester,
  ) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 360);
    addTearDown(tester.view.resetViewInsets);
    await pumpOpener(tester, showNewNotebookSheet, size: const Size(1024, 768));
    await openSurface(tester);
    final create = tester.getRect(
      find.byKey(const ValueKey('notebook:create')),
    );
    expect(create.bottom, lessThanOrEqualTo(768.0 - 360));
    expect(tester.takeException(), isNull);
    expect(overflowingFlexes(tester), isEmpty);
    expect(find.byType(NewNotebookSheet), findsOneWidget);
    expect(find.byType(AddPageSheet), findsNothing);
    expect(find.byType(PageNavigator), findsNothing);
  });
}
