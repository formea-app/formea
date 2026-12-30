import 'package:board_app/packs/library_manager.dart';
import 'package:board_app/shell/app_menu.dart';
import 'package:board_core/board_core.dart' show BoardProfile;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';

ValueKey<String> _k(String key) => ValueKey(key);

const List<String> _tools = ['notebook', 'board', 'diagram', 'sketch'];

Future<void> _settle(WidgetTester tester) => frames(tester, 12);

List<double> _tops(WidgetTester tester, List<String> keys) => [
  for (final k in keys) tester.getTopLeft(find.byKey(_k(k))).dy,
];

void main() {
  for (final width in [320.0, 390.0]) {
    for (final language in testLanguages) {
      testWidgets(
        '${width.toInt()} px, $language: four whole cards, no sideways scroll',
        (tester) async {
          await tester.runAsync(loadAppFonts);
          final services = await memoryServices();
          await pumpApp(tester, services, width: width, language: language);
          await frames(tester);
          expect(tester.takeException(), isNull);
          final cards = [
            for (final p in _tools)
              tester.getRect(find.byKey(_k('home:new:$p'))),
          ];
          for (final c in cards) {
            expect(c.left, greaterThanOrEqualTo(0));
            expect(c.right, lessThanOrEqualTo(width));
            expect(c.size, cards.first.size);
          }
          expect(cards[1].top, cards[0].top);
          expect(cards[2].top, greaterThan(cards[0].bottom));
          expect(cards[3].bottom, lessThanOrEqualTo(760));
          for (final p in _tools) {
            final words = find.descendant(
              of: find.byKey(_k('home:new:$p')),
              matching: find.byType(RichText),
            );
            expect(words, findsAtLeast(2));
            for (final e in words.evaluate()) {
              final text = e.renderObject! as RenderParagraph;
              expect(text.didExceedMaxLines, isFalse, reason: '$p is cut');
            }
          }
        },
      );
    }
  }

  testWidgets('each card makes its own kind of document', (tester) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 390);
    for (final p in [
      BoardProfile.board,
      BoardProfile.diagram,
      BoardProfile.sketch,
    ]) {
      await tester.tap(find.byKey(_k('home:new:${p.id}')));
      await _settle(tester);
      expect(shell.active!.document.root.profile, p);
      shell.activate(null);
      await _settle(tester);
    }
    await tester.tap(find.byKey(_k('home:new:notebook')));
    await _settle(tester);
    await tester.tap(find.byKey(_k('notebook:create')));
    await _settle(tester);
    expect(shell.active!.document.root.profile, BoardProfile.notebook);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"+" lists the four ways first; a diagram is two taps away', (
    tester,
  ) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 390);
    await tester.tap(find.byKey(_k('home:new')));
    await _settle(tester);
    expect(find.byType(AppMenu), findsOneWidget);
    final tops = _tops(tester, [
      'new:notebook',
      'new:board',
      'new:diagram',
      'new:sketch',
      'new:quickPage',
      'menu:file.importPdf:',
      'menu:file.open:',
      'menu:file.importDrawio:',
      'new:templates',
    ]);
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i], greaterThan(tops[i - 1]));
    }
    await tester.tap(find.byKey(_k('new:diagram')));
    await _settle(tester);
    expect(shell.active!.document.root.profile, BoardProfile.diagram);
    expect(find.byType(AppMenu), findsNothing);
  });

  testWidgets('"+" makes a quick page and a template', (tester) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 390);
    await tester.tap(find.byKey(_k('home:new')));
    await _settle(tester);
    await tester.tap(find.byKey(_k('new:quickPage')));
    await _settle(tester);
    expect(shell.active!.document.root.profile, BoardProfile.notebook);
    shell.activate(null);
    await _settle(tester);
    await tester.tap(find.byKey(_k('home:new')));
    await _settle(tester);
    await tester.tap(find.byKey(_k('new:templates')));
    await _settle(tester);
    final template = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('new:template:'),
    );
    expect(template, findsWidgets);
    final before = shell.sessions.length;
    await tester.tap(template.first);
    await _settle(tester);
    expect(shell.sessions, hasLength(before + 1));
  });

  testWidgets('the ellipsis holds opening, importing and the app menu', (
    tester,
  ) async {
    final services = await memoryServices();
    await services.packs.load();
    await pumpApp(tester, services, width: 390);
    await tester.tap(find.byKey(_k('home:more')));
    await _settle(tester);
    for (final key in [
      'menu:file.open:',
      'menu:file.importDrawio:',
      'menu:file.importPdf:',
      'home:libraries',
      'menu:app.settings:',
      'menu:help.about:',
    ]) {
      expect(find.byKey(_k(key)), findsOneWidget, reason: key);
    }
    await tester.tap(find.byKey(_k('home:libraries')));
    await _settle(tester);
    expect(find.byType(LibraryManagerDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
