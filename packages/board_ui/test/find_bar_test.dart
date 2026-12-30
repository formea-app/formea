import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'notebook/notebook_rig.dart';
import 'support/harness.dart';
import 'support/overflow.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

Rect _rect(WidgetTester t, String k) => t.getRect(_key(k));

final class _Host {
  String text = '';
  int focus = 1, current = -1, count = 0;
  bool reading = false, handwriting = false;
  int? titleOfPage;
  bool open = true;
  final List<String> calls = [];
}

Widget _bar(_Host h, StateSetter set) => BoardFindBar(
  text: h.text,
  onChanged: (v) => set(() {
    h
      ..text = v
      ..calls.add(v);
  }),
  onNext: () => h.calls.add('next'),
  onPrevious: () => h.calls.add('previous'),
  onClose: () => set(() {
    h
      ..open = false
      ..calls.add('close');
  }),
  focusRequests: h.focus,
  current: h.current,
  count: h.count,
  hasQuery: h.text.trim().isNotEmpty,
  isReading: h.reading,
  skipsHandwriting: h.handwriting,
  titleOfPage: h.titleOfPage,
);

Widget _button(String id) => ColoredBox(
  key: ValueKey(id),
  color: const Color(0xFF336699),
  child: const SizedBox.square(dimension: 44),
);

Future<void Function(void Function() change)> _open(
  WidgetTester tester,
  EditorController c,
  _Host h,
  Size size, {
  BoardDensity density = BoardDensity.touch,
  Locale locale = const Locale('en'),
}) async {
  setSurface(tester, size);
  late StateSetter set;
  await tester.pumpWidget(
    host(
      StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return BoardWorkspace(
            controller: c,
            initialDensity: density,
            phoneCornerAction: _button('ai'),
            phoneCornerAbove: _button('feedback'),
            canvasBuilder: (context, hooks) => const FakeCanvas(),
            findBar: h.open ? _bar(h, setState) : null,
          );
        },
      ),
      locale: locale,
    ),
  );
  await tester.pump();
  await tester.pump();
  return (void Function() change) => set(change);
}

void main() {
  setUpAll(initializeDateFormatting);

  const phone = Size(320, 640), desktop = Size(1280, 800);

  group('what it says', () {
    testWidgets('which match and of how many, or that there is none', (
      tester,
    ) async {
      final h = _Host();
      final change = await _open(tester, makeController(), h, desktop);
      expect(find.text('Find in this document'), findsOneWidget);
      expect(_key('find:count'), findsNothing);
      await tester.enterText(_key('find:field'), 'energy');
      await tester.pump();
      expect(find.text('No matches'), findsOneWidget);
      change(
        () => h
          ..current = 1
          ..count = 12,
      );
      await tester.pump();
      expect(find.text('2 / 12'), findsOneWidget);
      expect(find.bySemanticsLabel('Match 2 of 12'), findsOneWidget);
      change(() => h.reading = true);
      await tester.pump();
      expect(find.text('2 / 12+'), findsOneWidget);
      change(
        () => h
          ..current = -1
          ..count = 0,
      );
      await tester.pump();
      expect(_key('find:reading'), findsOneWidget);
      expect(find.text('No matches'), findsNothing);
    });

    testWidgets('that the match is in the title of a page', (tester) async {
      for (final size in [phone, desktop]) {
        final h = _Host()
          ..text = 'waves'
          ..count = 2
          ..current = 0;
        final change = await _open(tester, makeController(), h, size);
        final bar = _rect(tester, 'find:bar');
        change(() => h.titleOfPage = 3);
        await tester.pump();
        expect(find.text('In the title of page 3'), findsOneWidget);
        expect(_rect(tester, 'find:bar'), bar);
        expect(_rect(tester, 'find:title').right, lessThanOrEqualTo(bar.right));
        change(() => h.titleOfPage = null);
        await tester.pump();
        expect(_key('find:title'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('that handwriting was not searched, only when nothing was '
        'found, under the bar and without moving it', (tester) async {
      for (final size in [phone, desktop]) {
        final h = _Host()..handwriting = true;
        final change = await _open(tester, makeController(), h, size);
        expect(_key('find:handwriting'), findsNothing);
        final bar = _rect(tester, 'find:bar');
        await tester.enterText(_key('find:field'), 'energy');
        await tester.pump();
        final line = _rect(tester, 'find:handwriting');
        expect(_rect(tester, 'find:bar'), bar);
        expect(line.top, greaterThan(bar.bottom));
        expect(line.left, greaterThanOrEqualTo(bar.left));
        expect(line.right, lessThanOrEqualTo(bar.right));
        change(() => h.reading = true);
        await tester.pump();
        expect(_key('find:handwriting'), findsNothing);
        change(
          () => h
            ..reading = false
            ..count = 1
            ..current = 0,
        );
        await tester.pump();
        expect(_key('find:handwriting'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('the arrows do nothing without a match', (tester) async {
      final h = _Host();
      final change = await _open(tester, makeController(), h, desktop);
      await tester.tap(_key('find:next'));
      expect(h.calls, isEmpty);
      change(
        () => h
          ..text = 'a'
          ..current = 0
          ..count = 2,
      );
      await tester.pump();
      await tester.tap(_key('find:next'));
      await tester.tap(_key('find:previous'));
      expect(h.calls, ['next', 'previous']);
    });
  });

  group('its keys', () {
    testWidgets('Enter and Shift+Enter go through the matches, Escape '
        'closes', (tester) async {
      final h = _Host()
        ..text = 'a'
        ..count = 3
        ..current = 0;
      await _open(tester, makeController(), h, desktop);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(h.calls, ['next', 'previous', 'close']);
      expect(_key('find:bar'), findsNothing);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the search key of a phone puts the keyboard away', (
      tester,
    ) async {
      final h = _Host()
        ..text = 'a'
        ..count = 3
        ..current = 0;
      await _open(tester, makeController(), h, phone);
      final field = tester.widget<CupertinoTextField>(_key('find:field'));
      expect(field.focusNode!.hasFocus, isTrue);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(field.focusNode!.hasFocus, isFalse);
      expect(h.calls, isEmpty);
    });

    testWidgets('it takes the keyboard when it is asked to, with the words '
        'selected, and not otherwise', (tester) async {
      final h = _Host()
        ..text = 'heat'
        ..focus = 0;
      final change = await _open(tester, makeController(), h, desktop);
      final field = tester.widget<CupertinoTextField>(_key('find:field'));
      expect(field.focusNode!.hasFocus, isFalse);
      change(() => h.focus = 1);
      await tester.pump();
      await tester.pump();
      expect(field.focusNode!.hasFocus, isTrue);
      expect(field.controller!.selection.textInside('heat'), 'heat');
    });
  });

  group('its place', () {
    testWidgets('across a phone, under the title, clear of the bar of the '
        'selection', (tester) async {
      final c = makeController();
      final id = c.insertShape(
        'basic.rect',
        center: const Vec2(160, 220),
        select: false,
      );
      final h = _Host();
      for (final locale in const [Locale('en'), Locale('de')]) {
        await _open(tester, c, h, phone, locale: locale);
        final bar = _rect(tester, 'find:bar');
        expect((bar.left, bar.right), (12, 308));
        expect(
          bar.top,
          greaterThanOrEqualTo(
            tester.getRect(find.byType(WorkspaceTopBar)).bottom,
          ),
        );
        for (final b in ['find:previous', 'find:next', 'find:close']) {
          final r = _rect(tester, b);
          expect(r.width >= 44 && r.height >= 44, isTrue, reason: '$b $r');
        }
        expect(_rect(tester, 'find:field').width, greaterThan(90));
        expect(overflowingFlexes(tester), isEmpty);
      }
      c.select([id]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        _rect(
          tester,
          'find:bar',
        ).overlaps(tester.getRect(find.byType(ContextualBar).first)),
        isFalse,
      );
    });

    testWidgets('at the right of a desktop, under the tools', (tester) async {
      final c = makeController();
      final h = _Host();
      await _open(tester, c, h, desktop, density: BoardDensity.mouse);
      final bar = _rect(tester, 'find:bar');
      expect(bar.width, 360);
      expect(
        bar.top,
        greaterThan(tester.getRect(find.byType(ToolDock)).bottom),
      );
    });

    testWidgets('the sheets of a notebook start under it', (tester) async {
      final c = notebookController();
      final h = _Host()..open = false;
      final change = await _open(tester, c, h, phone);
      final before = c.stripInsets.top;
      change(() => h.open = true);
      await tester.pump();
      await tester.pump();
      expect(c.stripInsets.top, greaterThan(before + 40));
      change(() => h.open = false);
      await tester.pump();
      await tester.pump();
      expect(c.stripInsets.top, before);
    });
  });

  testWidgets('over the keyboard the feedback and the AI stay in sight, and '
      'the tools come back with the page', (tester) async {
    final c = makeController(profile: BoardProfile.diagram)
      ..run('page.add')
      ..run('page.add');
    final h = _Host();
    final change = await _open(tester, c, h, phone);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    await tester.pump();
    final keyboard = phone.height - 300;
    for (final k in ['ai', 'feedback']) {
      final r = _rect(tester, k);
      expect(r.bottom, lessThanOrEqualTo(keyboard), reason: k);
      expect(r.overlaps(_rect(tester, 'find:bar')), isFalse, reason: k);
      expect(_key(k).hitTestable(), findsOneWidget, reason: k);
    }
    expect(find.byType(ToolDock).hitTestable(), findsNothing);
    change(() => h.open = false);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump();
    await tester.pump();
    expect(find.byType(ToolDock), findsOneWidget);
    expect(_rect(tester, 'ai').bottom, greaterThan(keyboard));
    expect(tester.takeException(), isNull);
  });
}
