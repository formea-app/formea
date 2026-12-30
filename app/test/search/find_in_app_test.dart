import 'dart:async';

import 'package:board_app/cloud/account_sheet.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/search/find_marks.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/shell/system_back.dart';
import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart' hide RichText;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../pdf/fake_pdf_engine.dart';
import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/overflow.dart';
import 'library_search_test.dart' show TestSheet, documentBytes, sheet;

Finder _key(String k) => find.byKey(ValueKey(k));

Future<(ShellController, Map<String, String>)> _app(
  WidgetTester tester,
  Map<String, List<TestSheet>> documents, {
  double width = 390,
  String language = 'en',
}) async {
  final engine = FakePdfEngine([
    for (var i = 0; i < 5; i++) (width: 400, height: 600, quarterTurns: 0),
  ])..words = {for (var i = 0; i < 5; i++) i: 'Entropy on page ${i + 1}'};
  final services = await memoryServices(
    pdfEngine: engine,
    plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
    cloud: FakeCloud().account(),
  );
  final ids = <String, String>{};
  for (final e in documents.entries) {
    final id = services.library.newId();
    await services.library.save(
      id,
      documentBytes(e.value),
      title: e.key,
      profile: BoardProfile.notebook,
    );
    ids[e.key] = id;
  }
  final shell = await pumpApp(
    tester,
    services,
    width: width,
    language: language,
  );
  await frames(tester);
  return (shell, ids);
}

Future<void> _search(WidgetTester tester, String text) async {
  await tester.enterText(_key('home:search'), text);
  await frames(tester, 12);
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting();
  });

  group('the home search', () {
    testWidgets('finds the words inside the documents, page by page, and a '
        'result opens at its page with the match in sight', (tester) async {
      final (shell, ids) = await _app(tester, {
        'Physics': [
          sheet(['Kinematics']),
          sheet(['The entropy of an isolated system never falls']),
        ],
        'Shopping': [
          sheet(['Milk']),
        ],
      });
      await _search(tester, 'entropy');
      expect(find.text('Inside your documents'), findsOneWidget);
      expect(find.text('Page 2'), findsOneWidget);
      expect(_key('inside:${ids['Shopping']}'), findsNothing);
      expect(
        find.textContaining('The entropy of an', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(find.text('Page 2'));
      await frames(tester, 12);
      final session = shell.active!;
      expect(session.controller.pageId, const NodeId('p1'));
      expect(session.find.typed, 'entropy');
      expect(find.text('1 / 1'), findsOneWidget);
      final field = tester.widget<CupertinoTextField>(_key('find:field'));
      expect(field.focusNode!.hasFocus, isFalse);
      final marks = marksInSight(session.controller, session.find);
      final canvas = tester.getRect(find.byType(FindMarks));
      for (final p in marks.single.quads.first) {
        expect(canvas.size.contains(Offset(p.x, p.y)), isTrue, reason: '$p');
        expect(p.y, greaterThan(tester.getRect(_key('find:bar')).bottom));
      }

      shell.activate(null);
      await frames(tester, 12);
      expect(find.text('Page 2'), findsOneWidget);
      await tester.enterText(_key('home:search'), '');
      await frames(tester);
      expect(find.text('Inside your documents'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('lists three pages of a long PDF and says how many more, in '
        'every language and width without overflowing', (tester) async {
      for (final language in testLanguages) {
        for (final width in const [320.0, 390.0, 1400.0]) {
          await tester.pumpWidget(const SizedBox());
          final (_, ids) = await _app(
            tester,
            {
              'Handout': [for (var i = 0; i < 5; i++) sheet([], pdf: i)],
            },
            width: width,
            language: language,
          );
          await _search(tester, 'entropy');
          expect(_key('inside:${ids['Handout']}'), findsOneWidget);
          expect(_key('inside:page:p2'), findsOneWidget);
          expect(_key('inside:page:p3'), findsNothing);
          expect(overflowingFlexes(tester), isEmpty);
          for (var i = 0; i < 3; i++) {
            final r = tester.getRect(_key('inside:page:p$i'));
            expect(r.height, greaterThanOrEqualTo(width < 700 ? 44 : 28));
          }
          if (language == 'en') {
            expect(find.text('2 more pages'), findsOneWidget);
          }
        }
      }
    });

    testWidgets('what was just written in an open document is found', (
      tester,
    ) async {
      final (shell, _) = await _app(tester, {
        'Notes': [
          sheet(['Milk']),
        ],
      });
      final id = shell.services.library.documents.single.id;
      unawaited(shell.openLibraryDocument(id));
      await frames(tester);
      shell.active!.controller.apply([
        UpdateOp(const NodeId('p0t0'), {
          K.text: RichText.plain('Oat milk').toJson(),
        }),
      ]);
      shell.activate(null);
      await frames(tester);
      await _search(tester, 'oat');
      expect(find.text('Page 1'), findsOneWidget);
    });

    testWidgets('a title and the words inside both count; only when neither '
        'does it says that nothing matches', (tester) async {
      await _app(tester, {
        'Mechanics': [
          sheet(['Force']),
        ],
      });
      await _search(tester, 'mecanics');
      expect(find.text('Nothing matches “mecanics”.'), findsOneWidget);
      await _search(tester, 'mechanics');
      expect(find.text('Mechanics'), findsOneWidget);
      expect(find.textContaining('Nothing matches'), findsNothing);
      await _search(tester, 'force');
      expect(find.text('Inside your documents'), findsOneWidget);
      expect(find.textContaining('Nothing matches'), findsNothing);
    });

    testWidgets('says that handwriting is not searched when nothing is found '
        'and there is some, and nowhere else', (tester) async {
      const line = 'Handwriting is not searched.';
      await _app(tester, {
        'Mechanics': [
          sheet(['Force'], ink: InkBrush.pen),
        ],
      });
      expect(find.text(line), findsNothing);
      await _search(tester, 'force');
      expect(find.text(line), findsNothing);
      await _search(tester, 'mechanics');
      expect(find.text(line), findsNothing);
      await _search(tester, 'torque');
      expect(find.text('Nothing matches “torque”.'), findsOneWidget);
      expect(find.text(line), findsOneWidget);
    });

    testWidgets('does not speak of handwriting where there is none', (
      tester,
    ) async {
      await _app(tester, {
        'Mechanics': [
          sheet(['Force']),
        ],
      });
      await _search(tester, 'torque');
      expect(find.text('Nothing matches “torque”.'), findsOneWidget);
      expect(_key('inside:handwriting'), findsNothing);
    });

    testWidgets('documents in the trash are not searched', (tester) async {
      final (shell, ids) = await _app(tester, {
        'Old': [
          sheet(['Force']),
        ],
        'New': [
          sheet(['Milk']),
        ],
      });
      await shell.services.library.moveToTrash(ids['Old']!);
      await _search(tester, 'force');
      expect(find.text('Nothing matches “force”.'), findsOneWidget);
    });
  });

  group('Find in a document', () {
    testWidgets('opens from the menu of the document, with the feedback, '
        'Formea+ and the AI still in sight over the keyboard', (tester) async {
      final (shell, ids) = await _app(tester, {
        'Notes': [
          sheet(['Force', 'work and force']),
        ],
      });
      unawaited(shell.openLibraryDocument(ids['Notes']!));
      await frames(tester, 12);
      await tester.tap(_key('workspace:actions'));
      await frames(tester, 10);
      await tester.tap(_key('document:edit.find'));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await frames(tester, 10);
      final field = tester.widget<CupertinoTextField>(_key('find:field'));
      expect(field.focusNode!.hasFocus, isTrue);
      await tester.enterText(_key('find:field'), 'force');
      await frames(tester);
      expect(find.text('1 / 2'), findsOneWidget);
      for (final k in ['workspace:ai', 'workspace:feedback']) {
        expect(_key(k).hitTestable(), findsOneWidget, reason: k);
      }
      final c = shell.active!.controller;
      final shown = marksInSight(
        c,
        shell.active!.find,
      ).firstWhere((m) => m.isCurrent).quads.first;
      expect(
        shown.first.y,
        greaterThan(tester.getRect(_key('find:bar')).bottom),
      );
      expect(overflowingFlexes(tester), isEmpty);
      await tester.tap(_key('find:close'));
      await frames(tester);
      expect(_key('find:bar'), findsNothing);
      expect(find.byType(AccountSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('that finds nothing says that handwriting is not searched, '
        'when the document has some', (tester) async {
      for (final (ink, says) in [
        (InkBrush.pen, findsOneWidget),
        (null, findsNothing),
      ]) {
        final (shell, ids) = await _app(tester, {
          'Notes': [
            sheet(['Force'], ink: ink),
          ],
        });
        unawaited(shell.openLibraryDocument(ids['Notes']!));
        await frames(tester, 12);
        shell.active!.find.open();
        await frames(tester);
        await tester.enterText(_key('find:field'), 'force');
        await frames(tester);
        expect(find.text('Handwriting is not searched.'), findsNothing);
        await tester.enterText(_key('find:field'), 'torque');
        await frames(tester);
        expect(find.text('Handwriting is not searched.'), says);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('opens and closes with the keys, and the canvas has them '
        'again', (tester) async {
      final (shell, ids) = await _app(tester, {
        'Notes': [
          sheet(['Force']),
        ],
      }, width: 1400);
      unawaited(shell.openLibraryDocument(ids['Notes']!));
      await frames(tester, 12);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await frames(tester);
      expect(_key('find:bar'), findsOneWidget);
      expect(find.byType(ToolDock), findsOneWidget);
      await tester.enterText(_key('find:field'), 'force');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await frames(tester);
      expect(_key('find:bar'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
      await tester.pump();
      expect(shell.active!.controller.toolId, 'hand');
    });

    testWidgets('the back button of Android closes the search before it '
        'leaves the document', (tester) async {
      final (shell, ids) = await _app(tester, {
        'Notes': [
          sheet(['Force']),
        ],
      });
      unawaited(shell.openLibraryDocument(ids['Notes']!));
      await frames(tester, 12);
      shell.active!.find.open();
      await frames(tester);
      expect(handleSystemBack(shell), isTrue);
      await frames(tester);
      expect(_key('find:bar'), findsNothing);
      expect(shell.active, isNotNull);
      handleSystemBack(shell);
      expect(shell.active, isNull);
    });
  });
}
