import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

Future<void> _pump(WidgetTester tester, EditorController c, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    host(
      BoardNoticeHost(
        child: BoardWorkspace(
          controller: c,
          canvas: const FakeCanvas(),
          initialDensity: BoardDensity.touch,
          title: const Text('Untitled'),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

PageNode _page(EditorController c) => c.document.node(c.pageId)! as PageNode;

void main() {
  testWidgets('switching a board to Notebook opens the paper choices', (
    tester,
  ) async {
    final c = makeController();
    addTearDown(c.dispose);
    await _pump(tester, c, const Size(1280, 800));
    expect(_page(c).paperSize, isNull);
    expect(_key('topbar:paper'), findsNothing);

    await tester.tap(
      find.descendant(
        of: _key('profile:switch'),
        matching: find.text('Notebook'),
      ),
    );
    await tester.pumpAndSettle();
    expect(c.profile.id, BoardProfile.notebook);
    expect(find.byType(AddPageSheet), findsOneWidget);

    await tester.tap(_key('addPage:paper:dots'));
    await tester.pumpAndSettle();
    expect(find.byType(AddPageSheet), findsNothing);
    expect(_page(c).paperSize, isNotNull);
    expect(_page(c).paper, 'dots');

    expect(_key('topbar:paper'), findsOneWidget);
    await tester.tap(_key('topbar:paper'));
    await tester.pumpAndSettle();
    expect(find.byType(AddPageSheet), findsOneWidget);
  });

  testWidgets('switching to a profile other than Notebook asks nothing', (
    tester,
  ) async {
    final c = makeController();
    addTearDown(c.dispose);
    await _pump(tester, c, const Size(1280, 800));
    await tester.tap(
      find.descendant(
        of: _key('profile:switch'),
        matching: find.text('Sketch'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AddPageSheet), findsNothing);
  });

  testWidgets('"Clear page" in the menu warns, clears and can be undone', (
    tester,
  ) async {
    final c = makeController();
    addTearDown(c.dispose);
    final shape = c.insertShape(
      'basic.rect',
      center: const Vec2(200, 200),
      w: 100,
      h: 60,
      select: false,
    );
    await _pump(tester, c, const Size(390, 844));

    await tester.tap(_key('topbar:menu'));
    await tester.pumpAndSettle();
    await tester.tap(_key('menu:clearPage'));
    await tester.pumpAndSettle();
    expect(find.text('Clear everything on this page?'), findsOneWidget);
    expect(c.document.node(shape), isNotNull);

    await tester.tap(find.text('Clear page').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(c.document.node(shape), isNull);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(c.document.node(shape), isNotNull);
  });
}
