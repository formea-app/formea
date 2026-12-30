import 'dart:math' as math;

import 'package:board_app/home/home_page.dart';
import 'package:board_app/home/subject_cells.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_shapes/board_shapes.dart' show CoverDesigns;
import 'package:board_ui/board_ui.dart' show BoardButton;
import 'package:board_view/board_view.dart' show CoverView;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/home_seed.dart';
import '../support/overflow.dart';

ValueKey<String> _k(String key) => ValueKey(key);

Future<void> _sheet(WidgetTester tester) => frames(tester, 12);

double _top(WidgetTester tester, String key) =>
    tester.getTopLeft(find.byKey(_k(key))).dy;

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await frames(tester, 2);
}

const List<String> _tools = ['notebook', 'board', 'diagram', 'sketch'];

List<Rect> _cards(WidgetTester tester) => [
  for (final p in _tools) tester.getRect(find.byKey(_k('home:new:$p'))),
];

void _expectEqualCards(WidgetTester tester, double width) {
  final cards = _cards(tester);
  for (final c in cards) {
    expect(c.size.width, closeTo(cards.first.size.width, 0.5));
    expect(c.size.height, closeTo(cards.first.size.height, 0.5));
    expect(c.left, greaterThanOrEqualTo(0));
    expect(c.right, lessThanOrEqualTo(width));
    expect(c.height, greaterThanOrEqualTo(44));
  }
}

Future<(HomeSeed, LibraryStore)> _pump(
  WidgetTester tester, {
  required double width,
  String language = 'en',
  bool seeded = true,
}) async {
  final clock = ManualClock(DateTime.utc(2026, 11, 20, 9));
  final services = await memoryServices(clock: clock);
  final seed = seeded
      ? await seedHome(services, clock, language: language)
      : HomeSeed(const [], const {});
  await pumpApp(tester, services, width: width, language: language);
  await frames(tester);
  return (seed, services.library);
}

void main() {
  setUpAll(initializeDateFormatting);

  for (final width in [320.0, 360.0, 390.0, 820.0]) {
    for (final language in testLanguages) {
      testWidgets(
        'touch, ${width.toInt()} px, $language: the four tools lead',
        (tester) async {
          final (seed, _) = await _pump(
            tester,
            width: width,
            language: language,
          );
          expect(tester.takeException(), isNull);
          expect(overflowingFlexes(tester), isEmpty);
          final cards = _cards(tester);
          expect(_top(tester, 'screen:largeTitle'), lessThan(cards.first.top));
          _expectEqualCards(tester, width);
          expect(cards.map((c) => c.top).toSet(), hasLength(1));
          for (var i = 1; i < cards.length; i++) {
            expect(cards[i].left, greaterThan(cards[i - 1].right));
          }
          expect(find.byKey(_k('home:quickPage')), findsNothing);
          final lastCard = cards.map((c) => c.bottom).reduce(math.max);
          expect(_top(tester, 'home:search'), greaterThan(lastCard));
          expect(
            _top(tester, 'home:search'),
            lessThan(_top(tester, 'subject:all')),
          );
          expect(
            _top(tester, 'subject:all'),
            lessThan(_top(tester, 'entry:${seed.ids['calculus']}')),
          );
          if (width < 560) {
            expect(find.byKey(_k('home:templates')), findsNothing);
          } else {
            final lastBook = _top(tester, 'entry:${seed.ids['exam']}');
            expect(_top(tester, 'home:templates'), greaterThan(lastBook));
          }
          for (final role in ['calculus', 'history', 'chemistry']) {
            final cover = find.byKey(_k('entry:cover:${seed.ids[role]}'));
            expect(tester.widget(cover), isA<CoverView>());
            final book = tester.getSize(
              find.byKey(_k('entry:${seed.ids[role]}')),
            );
            expect(tester.getSize(cover).width, closeTo(book.width, 0.5));
          }
          expect(
            find.byKey(_k('entry:cover:${seed.ids['quick']}')),
            findsNothing,
          );
          for (final s in seed.subjects) {
            expect(
              tester.getSize(find.byKey(_k('subject:chip:${s.id}'))).height,
              greaterThanOrEqualTo(44),
            );
          }
        },
      );
    }
  }

  for (final language in testLanguages) {
    testWidgets(
      'mouse, 1280 px, $language: the four cards in one row',
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
      (tester) async {
        final (seed, _) = await _pump(tester, width: 1280, language: language);
        expect(tester.takeException(), isNull);
        expect(overflowingFlexes(tester), isEmpty);
        final cards = _cards(tester);
        expect(cards.map((c) => c.top).toSet(), hasLength(1));
        for (var i = 1; i < cards.length; i++) {
          expect(cards[i].left, greaterThan(cards[i - 1].right));
        }
        _expectEqualCards(tester, 1280);
        expect(find.byKey(_k('home:quickPage')), findsNothing);
        final cover = find.byKey(_k('entry:cover:${seed.ids['history']}'));
        expect(cover, findsOneWidget);
        final box = tester.getRect(
          find.byKey(_k('entry:${seed.ids['history']}')),
        );
        expect(box.width, greaterThan(tester.getSize(cover).width));
        expect(box.top, greaterThan(cards.first.bottom));
      },
    );
  }

  for (final width in [390.0, 820.0]) {
    testWidgets('the keyboard stays while a search is typed and erased, '
        '${width.round()} pt', (tester) async {
      await _pump(tester, width: width);
      await _reveal(tester, find.byKey(_k('home:search')));
      final field = find.descendant(
        of: find.byKey(_k('home:search')),
        matching: find.byType(EditableText),
      );
      await tester.tap(field);
      await frames(tester, 2);
      final focus = tester.widget<EditableText>(field).focusNode;
      expect(focus.hasFocus, isTrue);
      for (final typed in ['C', 'Ca', 'C', '', 'H']) {
        tester.testTextInput.enterText(typed);
        await frames(tester, 2);
        expect(tester.widget<EditableText>(field).focusNode, same(focus));
        expect(focus.hasFocus, isTrue, reason: 'after "$typed"');
        expect(tester.testTextInput.isVisible, isTrue);
        expect(tester.widget<EditableText>(field).controller.text, typed);
      }
    });
  }

  testWidgets('a chip filters the documents and names the section', (
    tester,
  ) async {
    final (seed, _) = await _pump(tester, width: 390);
    bool shown(String role) =>
        find.byKey(_k('entry:${seed.ids[role]}')).evaluate().isNotEmpty;
    expect(seed.ids.keys.where(shown), hasLength(6));
    await _reveal(tester, find.byKey(_k('subject:chip:${seed.maths.id}')));
    await tester.tap(find.byKey(_k('subject:chip:${seed.maths.id}')));
    await frames(tester);
    expect(seed.ids.keys.where(shown).toSet(), {'calculus', 'quick'});
    expect(find.text('Maths'), findsWidgets);
    await _reveal(tester, find.byKey(_k('subject:chip:${seed.chemistry.id}')));
    await frames(tester);
    await tester.tap(find.byKey(_k('subject:chip:${seed.chemistry.id}')));
    await frames(tester);
    expect(seed.ids.keys.where(shown).toSet(), {'chemistry', 'cell'});
    await tester.tap(find.byKey(_k('subject:chip:${seed.chemistry.id}')));
    await frames(tester);
    expect(seed.ids.keys.where(shown), hasLength(6));
    expect(overflowingFlexes(tester), isEmpty);
  });

  testWidgets('a screen reader opens a card and picks a chip', (tester) async {
    final (seed, _) = await _pump(tester, width: 820);
    bool shown(String role) =>
        find.byKey(_k('entry:${seed.ids[role]}')).evaluate().isNotEmpty;
    Future<void> press(Finder control) async {
      await _reveal(tester, control);
      final node = tester.getSemantics(control);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      for (SemanticsNode? up = node.parent; up != null; up = up.parent) {
        expect(up.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      }
      tester.semantics.tap(find.semantics.byPredicate((n) => n == node));
      await frames(tester, 12);
    }

    await press(find.byKey(_k('subject:chip:${seed.maths.id}')));
    expect(seed.ids.keys.where(shown).toSet(), {'calculus', 'quick'});
    await press(find.byKey(_k('entry:${seed.ids['quick']}')));
    expect(find.byType(HomePage), findsNothing);
  });

  testWidgets('empty states are one line each', (tester) async {
    final (_, library) = await _pump(tester, width: 390, seeded: false);
    const line = 'Pick a card above to make your first document.';
    expect(find.text(line), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(line)).dy,
      greaterThan(tester.getRect(find.byKey(_k('home:new:sketch'))).bottom),
    );
    expect(find.byKey(_k('subject:all')), findsNothing);
    await library.createSubject('Art');
    await frames(tester);
    final art = library.subjects.single;
    await _reveal(tester, find.byKey(_k('subject:chip:${art.id}')));
    await frames(tester);
    await tester.tap(find.byKey(_k('subject:chip:${art.id}')));
    await frames(tester);
    expect(find.text(line), findsOneWidget);
  });

  testWidgets('a subject without documents says where new ones go', (
    tester,
  ) async {
    final (_, library) = await _pump(tester, width: 820, language: 'es');
    final s = await library.createSubject('Arte');
    await frames(tester);
    await _reveal(tester, find.byKey(_k('subject:chip:${s.id}')));
    await tester.tap(find.byKey(_k('subject:chip:${s.id}')));
    await frames(tester);
    expect(find.text('Crea algo ahora y quedará en Arte.'), findsOneWidget);
  });

  testWidgets('adding a subject from its chip selects it', (tester) async {
    final (_, library) = await _pump(tester, width: 390);
    await _reveal(tester, find.byKey(_k('subject:add')));
    await tester.tap(find.byKey(_k('subject:add')));
    await _sheet(tester);
    final confirm = find.byKey(_k('subject:confirm'));
    expect(tester.widget<BoardButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byKey(_k('subject:name')), ' Physics ');
    await tester.tap(find.byKey(_k('subject:icon:atom')));
    final violet = CoverDesigns.palette[6];
    await tester.tap(find.byKey(_k('subject:color:${violet.toHex()}')));
    await frames(tester);
    expect(find.byType(SubjectColourCell), findsNWidgets(8));
    expect(find.byType(SubjectIconCell), findsNWidgets(12));
    expect(overflowingFlexes(tester), isEmpty);
    await tester.tap(confirm);
    await _sheet(tester);
    final s = library.subjects.last;
    expect(s.name, 'Physics');
    expect(s.icon, SubjectIcons.atom);
    expect(s.color, violet);
    expect(find.byKey(_k('subject:confirm')), findsNothing);
    expect(
      find.text('Make something now and it goes into Physics.'),
      findsOneWidget,
    );
  });

  testWidgets('the chip menu renames and deletes, keeping the documents', (
    tester,
  ) async {
    final (seed, library) = await _pump(tester, width: 390);
    final chip = find.byKey(_k('subject:chip:${seed.history.id}'));
    await _reveal(tester, chip);
    await tester.longPress(chip);
    await frames(tester);
    await tester.tap(find.byKey(_k('subject:rename:${seed.history.id}')));
    await _sheet(tester);
    await tester.enterText(find.byKey(_k('subject:name')), 'World history');
    await tester.tap(find.byKey(_k('subject:confirm')));
    await _sheet(tester);
    expect(library.subject(seed.history.id)!.name, 'World history');

    await tester.tap(chip);
    await frames(tester);
    await tester.longPress(chip);
    await frames(tester);
    await tester.tap(find.byKey(_k('subject:delete:${seed.history.id}')));
    await _sheet(tester);
    await tester.tap(find.byKey(_k('actions:Delete')));
    await _sheet(tester);
    expect(library.subject(seed.history.id), isNull);
    expect(library.entry(seed.ids['history']!)!.subject, isNull);
    expect(library.documents, hasLength(6));
    expect(find.byKey(_k('entry:${seed.ids['exam']}')), findsOneWidget);
  });

  testWidgets('"Move to subject" files a document, or takes it out', (
    tester,
  ) async {
    final (seed, library) = await _pump(tester, width: 1280);
    final id = seed.ids['exam']!;
    Future<void> move(String item) async {
      await _reveal(tester, find.byKey(_k('entry:menu:$id')));
      await tester.tap(find.byKey(_k('entry:menu:$id')));
      await frames(tester);
      await tester.tap(find.byKey(_k('entry:move:$id')));
      await frames(tester);
      await tester.tap(find.byKey(_k(item)));
      await _sheet(tester);
    }

    await move('entry:subject:${seed.history.id}:$id');
    expect(library.entry(id)!.subject, seed.history.id);
    await move('entry:nosubject:$id');
    expect(library.entry(id)!.subject, isNull);
    await move('entry:newsubject:$id');
    await tester.enterText(find.byKey(_k('subject:name')), 'Planning');
    await frames(tester, 1);
    await tester.tap(find.byKey(_k('subject:confirm')));
    await _sheet(tester);
    final planning = library.subjects.last;
    expect(planning.name, 'Planning');
    expect(library.entry(id)!.subject, planning.id);
  });
}
