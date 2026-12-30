import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'support/harness.dart';
import 'support/overflow.dart';

const List<(Size, double)> _phones = [
  (Size(844, 390), 200),
  (Size(844, 340), 200),
  (Size(932, 380), 209),
  (Size(667, 375), 206),
];

Finder _key(String k) => find.byKey(ValueKey(k));

Rect _rect(WidgetTester t, String k) => t.getRect(_key(k));

Widget _button(String id) => ColoredBox(
  key: ValueKey(id),
  color: const Color(0xFF336699),
  child: const SizedBox.square(dimension: 44),
);

Future<void> _open(
  WidgetTester tester,
  EditorController c,
  Size size, {
  bool finding = false,
}) async {
  setSurface(tester, size);
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        controller: c,
        initialDensity: BoardDensity.touch,
        phoneCornerAction: _button('ai'),
        phoneCornerAbove: _button('feedback'),
        canvasBuilder: (context, hooks) => const FakeCanvas(),
        findBar: !finding
            ? null
            : BoardFindBar(
                text: 'heat',
                onChanged: (_) {},
                onNext: () {},
                onPrevious: () {},
                onClose: () {},
                focusRequests: 1,
                current: 0,
                count: 2,
                hasQuery: true,
                isReading: false,
              ),
      ),
    ),
  );
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

void _keyboard(WidgetTester tester, double height) {
  tester.view.viewInsets = FakeViewPadding(bottom: height);
  addTearDown(tester.view.resetViewInsets);
}

void main() {
  setUpAll(initializeDateFormatting);

  for (final (size, keyboard) in _phones) {
    final at = '${size.width.toInt()}x${size.height.toInt()}';
    final floor = size.height - keyboard;

    testWidgets('$at: the find bar is over the keyboard, with nothing on '
        'it, and the tools come back when the keyboard goes', (tester) async {
      final c = makeController();
      c.insertShape('basic.rect', center: const Vec2(300, 80));
      await _open(tester, c, size, finding: true);
      _keyboard(tester, keyboard);
      await _settle(tester);

      final bar = _rect(tester, 'find:bar');
      expect(bar.bottom, lessThanOrEqualTo(floor));
      final top = tester.getRect(find.byType(WorkspaceTopBar));
      expect(bar.top, greaterThanOrEqualTo(top.bottom));
      for (final k in ['find:field', 'find:next', 'find:close']) {
        expect(_key(k).hitTestable(), findsOneWidget, reason: k);
      }
      expect(find.byType(ToolDock).hitTestable(), findsNothing);
      final selection = find.byType(ContextualBar);
      if (selection.evaluate().isNotEmpty) {
        final r = tester.getRect(selection);
        expect(r.overlaps(bar), isFalse);
        expect(r.bottom, lessThanOrEqualTo(floor));
      }
      if (_key('ai').evaluate().isNotEmpty) {
        for (final k in ['ai', 'feedback']) {
          final r = _rect(tester, k);
          expect(r.bottom, lessThanOrEqualTo(floor), reason: k);
          expect(r.overlaps(bar), isFalse, reason: '$k $r on $bar');
          expect(r.overlaps(top), isFalse, reason: '$k $r on $top');
          expect(_key(k).hitTestable(), findsOneWidget, reason: k);
        }
        expect(
          _rect(tester, 'ai').overlaps(_rect(tester, 'feedback')),
          isFalse,
        );
      }
      expect(overflowingFlexes(tester), isEmpty);
      expect(tester.takeException(), isNull);

      _keyboard(tester, 0);
      await _settle(tester);
      expect(find.byType(ToolDock).hitTestable(), findsOneWidget);
    });

    testWidgets('$at: nothing lies over the canvas but the top controls '
        'while a text is typed, and the bar comes back', (tester) async {
      final c = makeController();
      final id = c.insertShape('basic.rect', center: const Vec2(300, 150));
      await _open(tester, c, size);
      c.beginTextEdit(id);
      _keyboard(tester, keyboard);
      await _settle(tester);

      expect(overflowingFlexes(tester), isEmpty);
      expect(tester.takeException(), isNull);
      expect(find.byType(ContextualBar), findsNothing);
      expect(find.byType(ToolDock).hitTestable(), findsNothing);
      expect(_key('topbar:done').hitTestable(), findsOneWidget);

      c.commitTextEdit();
      _keyboard(tester, 0);
      await _settle(tester);
      expect(find.byType(ContextualBar), findsOneWidget);
      expect(find.byType(ToolDock).hitTestable(), findsOneWidget);
      expect(overflowingFlexes(tester), isEmpty);
    });

    testWidgets('$at: a page tab is renamed in sight', (tester) async {
      final c = makeController(profile: BoardProfile.diagram)
        ..run('page.add')
        ..run('page.rename', 'Network')
        ..run('page.add');
      await _open(tester, c, size);
      final tab = _key('pageTab:${c.document.pages.last.id.value}');
      await tester.tap(tab);
      await _settle(tester);
      await tester.tap(_key('pageTab:rename'));
      _keyboard(tester, keyboard);
      await _settle(tester);

      final name = _key('pageTabs:name');
      final field = tester.getRect(name);
      expect(field.bottom, lessThanOrEqualTo(floor));
      final top = tester.getRect(find.byType(WorkspaceTopBar));
      expect(field.top, greaterThanOrEqualTo(top.bottom));
      expect(name.hitTestable(), findsOneWidget);
      final dock = find.byType(ToolDock);
      if (dock.evaluate().isNotEmpty) {
        expect(field.overlaps(tester.getRect(dock)), isFalse);
      }
      for (final k in ['ai', 'feedback']) {
        if (_key(k).evaluate().isEmpty) continue;
        final r = _rect(tester, k);
        expect(r.overlaps(field), isFalse, reason: k);
        expect(r.overlaps(top), isFalse, reason: k);
      }
      expect(overflowingFlexes(tester), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}
