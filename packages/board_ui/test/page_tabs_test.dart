import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_ui/src/pages/page_tabs.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

Finder _tab(EditorController c, int i) =>
    _key('pageTab:${c.document.pages[i].id.value}');

List<String?> _names(EditorController c) => [
  for (final p in c.document.pages) p.name,
];

EditorController _four({BoardProfile profile = BoardProfile.diagram}) {
  final c = makeController(profile: profile)..run('page.rename', 'Context');
  c.insertShape('basic.rect', center: const Vec2(100, 300), select: false);
  for (final name in ['Containers', 'Network', 'Deployment']) {
    c
      ..run('page.add')
      ..run('page.rename', name);
    c.insertShape(
      'basic.rect',
      center: name == 'Deployment'
          ? const Vec2(9000, 9000)
          : const Vec2(100, 300),
      select: false,
    );
  }
  c.run('page.goTo', 0);
  return c;
}

Future<void> _open(
  WidgetTester tester,
  EditorController c,
  Size size, {
  BoardDensity density = BoardDensity.touch,
  Locale locale = const Locale('en'),
}) async {
  setSurface(tester, size);
  await tester.pumpWidget(
    host(
      BoardNoticeHost(
        child: BoardWorkspace(
          controller: c,
          initialDensity: density,
          canvasBuilder: (context, hooks) => const FakeCanvas(),
        ),
      ),
      locale: locale,
    ),
  );
  await tester.pump();
  await tester.pump();
}

const _phone = Size(320, 640), _desktop = Size(1280, 800);

void main() {
  group('the widths', () {
    double sum(List<double> w) => w.reduce((a, b) => a + b);

    test('as wide as the names when they fit', () {
      expect(tabWidths([80, 60, 120], 0, 300), [80, 60, 120]);
    });

    test('the current one keeps its name, the short ones give room', () {
      final w = tabWidths([100, 60, 150, 150], 0, 320);
      expect(w[0], 100);
      expect(w[1], 60);
      expect(w[2], w[3]);
      expect(sum(w), closeTo(320, 1e-9));
    });

    test('the current one leaves room for all the others', () {
      final w = tabWidths([120, 100, 90, 130], 0, 244);
      expect(w, [244 - 3 * tabShort, tabShort, tabShort, tabShort]);
    });

    test('a row that would leave nothing to read keeps the names whole and '
        'scrolls', () {
      final names = List.filled(12, 90.0);
      expect(tabWidths(names, 3, 280), names);
    });
  });

  group('when they show', () {
    testWidgets('a diagram on a desktop from its first page; a board from '
        'the second', (tester) async {
      final diagram = makeController(profile: BoardProfile.diagram);
      await _open(tester, diagram, _desktop, density: BoardDensity.mouse);
      expect(_key('pageTabs'), findsOneWidget);

      final board = makeController();
      await _open(tester, board, _desktop, density: BoardDensity.mouse);
      expect(_key('pageTabs'), findsNothing);
      board.run('page.add');
      await tester.pumpAndSettle();
      expect(_key('pageTabs'), findsOneWidget);
    });

    testWidgets('a phone from the second page; never on the sheets of a '
        'notebook', (tester) async {
      final c = makeController(profile: BoardProfile.diagram);
      await _open(tester, c, _phone);
      expect(_key('pageTabs'), findsNothing);
      c.run('page.add');
      await tester.pumpAndSettle();
      expect(_key('pageTabs'), findsOneWidget);

      final notebook = makeController(profile: BoardProfile.notebook)
        ..run('page.add');
      expect(notebook.strip, isNotNull);
      await _open(tester, notebook, _phone);
      expect(_key('pageTabs'), findsNothing);
    });
  });

  for (final size in [
    _phone,
    const Size(390, 844),
    const Size(820, 1180),
    _desktop,
  ]) {
    testWidgets('four pages: every name in sight and one tap away at '
        '${size.width.toInt()}', (tester) async {
      final c = _four();
      await _open(tester, c, size);
      final all = tester.getRect(_key('pageTabs'));
      for (var i = 0; i < 4; i++) {
        final r = tester.getRect(_tab(c, i));
        expect(r.left, greaterThanOrEqualTo(all.left - 0.5));
        expect(r.right, lessThanOrEqualTo(all.right + 0.5));
        expect(r.height, greaterThanOrEqualTo(44));
        expect(r.width, greaterThanOrEqualTo(tabMin));
        expect(
          find.descendant(of: _tab(c, i), matching: find.text(_names(c)[i]!)),
          findsOneWidget,
        );
      }
      for (var i = 3; i >= 0; i--) {
        await tester.tap(_tab(c, i));
        await tester.pumpAndSettle();
        expect(c.pageIndex, i);
      }
      if (_key('pageTabs:add').evaluate().isEmpty) {
        await tester.tap(_tab(c, 0));
        await tester.pumpAndSettle();
        await tester.tap(_key('pageTab:add'));
      } else {
        await tester.tap(_key('pageTabs:add'));
      }
      await tester.pumpAndSettle();
      expect(c.document.pages, hasLength(5));
      expect(c.pageIndex, 1);
      final row = tester.getRect(find.byType(PageTabs));
      for (final other in [ToolDock, ZoomPill]) {
        final r = tester.getRect(find.byType(other).first);
        if (other == ZoomPill || size.width < 700) {
          expect(all.overlaps(r), isFalse, reason: '$other $r $row');
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('twelve pages: the row scrolls and shows the current one', (
    tester,
  ) async {
    final c = makeController(profile: BoardProfile.diagram);
    for (var i = 0; i < 11; i++) {
      c.run('page.add');
    }
    await _open(tester, c, _phone);
    await tester.pumpAndSettle();
    final all = tester.getRect(_key('pageTabs'));
    final last = tester.getRect(_tab(c, 11));
    expect(last.right, lessThanOrEqualTo(all.right + 0.5));
    c.run('page.goTo', 0);
    await tester.pumpAndSettle();
    expect(tester.getRect(_tab(c, 0)).left, closeTo(all.left, 0.5));
  });

  testWidgets('a mouse wheel moves a long row sideways', (tester) async {
    final c = makeController(profile: BoardProfile.diagram);
    for (var i = 0; i < 19; i++) {
      c.run('page.add');
    }
    c.run('page.goTo', 0);
    await _open(tester, c, const Size(900, 700), density: BoardDensity.mouse);
    await tester.pumpAndSettle();
    final before = tester.getRect(_tab(c, 1)).left;
    final mouse = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(_tab(c, 1)));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 60)));
    await tester.pump();
    expect(tester.getRect(_tab(c, 1)).left, closeTo(before - 60, 0.5));
  });

  group('rename in place', () {
    testWidgets('double click on a desktop; Enter keeps it, Escape does not', (
      tester,
    ) async {
      var now = DateTime(2026);
      DoubleClick.clock = () => now;
      addTearDown(() => DoubleClick.clock = DateTime.now);
      final c = _four();
      await _open(tester, c, _desktop, density: BoardDensity.mouse);
      Future<void> doubleClick(int i) async {
        for (var k = 0; k < 2; k++) {
          await tester.tap(_tab(c, i), kind: PointerDeviceKind.mouse);
          now = now.add(const Duration(milliseconds: 150));
          await tester.pump();
        }
        now = now.add(const Duration(seconds: 2));
        await tester.pump();
      }

      await doubleClick(1);
      expect(c.pageIndex, 1);
      final field = _key('pageTabs:name');
      expect(field, findsOneWidget);
      await tester.enterText(field, 'Containers of the shop');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      expect(_names(c)[1], 'Containers of the shop');
      expect(
        find.descendant(
          of: _tab(c, 1),
          matching: find.text('Containers of the shop'),
        ),
        findsWidgets,
      );
      c.undo();
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: _tab(c, 1), matching: find.text('Containers')),
        findsWidgets,
      );

      await doubleClick(2);
      await tester.enterText(field, 'something else');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      expect(_names(c)[2], 'Network');
    });

    testWidgets('on a phone from the menu of the current tab, over the '
        'keyboard', (tester) async {
      final c = _four();
      await _open(tester, c, _phone);
      await tester.tap(_tab(c, 0));
      await tester.pumpAndSettle();
      await tester.tap(_key('pageTab:rename'));
      await tester.pumpAndSettle();
      final field = _key('pageTabs:name');
      expect(field, findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.getRect(field).bottom, lessThanOrEqualTo(640 - 280));
      expect(find.byType(ToolDock), findsNothing);
      await tester.enterText(field, 'Mapa');
      await tester.tapAt(const Offset(160, 200));
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      expect(_names(c).first, 'Mapa');
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.byType(ToolDock), findsOneWidget);
    });
  });

  group('the order', () {
    testWidgets('dragging a tab with the mouse', (tester) async {
      final c = _four();
      await _open(tester, c, _desktop, density: BoardDensity.mouse);
      final from = tester.getCenter(_tab(c, 0));
      final to = tester.getRect(_tab(c, 2)).right - 4;
      final g = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
      for (var i = 1; i <= 10; i++) {
        await g.moveTo(Offset(from.dx + (to - from.dx) * i / 10, from.dy));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await tester.pumpAndSettle();
      await g.up();
      await tester.pumpAndSettle();
      expect(_names(c), ['Containers', 'Network', 'Context', 'Deployment']);
      expect(c.pageIndex, 2);
      c.undo();
      expect(_names(c).first, 'Context');
    });

    testWidgets('dragging a held tab with a finger, or from its menu', (
      tester,
    ) async {
      final c = _four();
      await _open(tester, c, const Size(390, 844));
      final from = tester.getCenter(_tab(c, 3));
      final to = tester.getRect(_tab(c, 0)).left + 4;
      final g = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 600));
      for (var i = 1; i <= 10; i++) {
        await g.moveTo(Offset(from.dx + (to - from.dx) * i / 10, from.dy));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await tester.pumpAndSettle();
      await g.up();
      await tester.pumpAndSettle();
      expect(_names(c).first, 'Deployment');

      await tester.tap(_tab(c, 0));
      await tester.pumpAndSettle();
      await tester.tap(_key('pageTab:later'));
      await tester.pumpAndSettle();
      expect(_names(c).take(2), ['Context', 'Deployment']);
    });
  });

  testWidgets('a page deleted from its tab comes back with Undo', (
    tester,
  ) async {
    final c = _four();
    await _open(tester, c, _phone);
    await tester.tap(_tab(c, 0));
    await tester.pumpAndSettle();
    await tester.tap(_key('pageTab:delete'));
    await tester.pumpAndSettle();
    expect(_names(c), ['Containers', 'Network', 'Deployment']);
    expect(find.text('Page deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(_names(c), hasLength(4));
  });

  testWidgets('a page keeps the view it was left with; one seen for the '
      'first time shows its drawing', (tester) async {
    final c = _four()..viewportSize = const Vec2(320, 640);
    await _open(tester, c, _phone);
    c.camera = const Camera(origin: Vec2(40, 60), zoom: 0.8);
    final left = c.camera;
    await tester.tap(_tab(c, 3));
    await tester.pumpAndSettle();
    final far = c.scene.boundsOf(
      c.scene
          .nodesInRect(c.pageId, const Rect2.fromLTRB(0, 0, 1e5, 1e5))
          .single,
    );
    expect(c.camera.visibleRect(c.viewportSize).containsRect(far), isTrue);
    await tester.tap(_tab(c, 0));
    await tester.pumpAndSettle();
    expect(c.camera, left);
  });

  testWidgets('the names a document is born with are shown in the language '
      'of the app and stay as they are in the file', (tester) async {
    final c = makeController(profile: BoardProfile.diagram)..run('page.add');
    await _open(tester, c, _phone, locale: const Locale('es'));
    expect(find.text('Página 1'), findsOneWidget);
    expect(find.text('Página 2'), findsOneWidget);
    expect(_names(c), ['Page 1', 'Page 2']);
  });
}
