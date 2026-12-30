import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import 'notebook_rig.dart';

const _phone = Size(390, 844);

Future<void> _pump(
  WidgetTester tester,
  EditorController c, {
  bool calm = false,
}) async {
  tester.view
    ..physicalSize = _phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  c.viewportSize = Vec2(_phone.width, _phone.height);
  await tester.pumpWidget(
    host(
      MediaQuery(
        data: const MediaQueryData(
          size: _phone,
        ).copyWith(disableAnimations: calm),
        child: BoardNoticeHost(
          child: BoardWorkspace(
            controller: c,
            canvas: const FakeCanvas(),
            initialDensity: BoardDensity.touch,
            leading: const SizedBox(width: 44, height: 44),
            title: const Text('Notes'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  c.showPage(c.pageId, fit: true);
  await tester.pumpAndSettle();
}

double _stripTop(EditorController c) =>
    c.camera.origin.y + c.strip!.entryOf(c.pageId)!.origin.y;

void main() {
  testWidgets('the view glides to the new sheet and the notice names it', (
    tester,
  ) async {
    final c = notebookController(pages: 2);
    addTearDown(c.dispose);
    await _pump(tester, c);
    final start = _stripTop(c);

    c.run('page.add');
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    final early = _stripTop(c);
    final target = c.strip!.entryOf(c.pageId)!.origin.y;
    expect(early, greaterThan(start));
    expect(early, lessThan(target - 100));

    await tester.pump(const Duration(milliseconds: 600));
    expect(c.pageIndex, 1);
    expect(find.text('Page 2 added'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(_stripTop(c), lessThan(target));
    expect(_stripTop(c), greaterThan(target - 200));
  });

  testWidgets('Undo on the notice takes the page back out', (tester) async {
    final c = notebookController(pages: 2);
    addTearDown(c.dispose);
    await _pump(tester, c);
    c.run('page.add');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(c.pageCount, 3);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(c.pageCount, 2);
  });

  testWidgets('with reduced motion the view goes straight there', (
    tester,
  ) async {
    final c = notebookController(pages: 2);
    addTearDown(c.dispose);
    await _pump(tester, c, calm: true);
    c.run('page.add');
    final target = _stripTop(c);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(_stripTop(c), closeTo(target, 0.5));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Page 2 added'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('moving between existing pages announces nothing', (
    tester,
  ) async {
    final c = notebookController(pages: 3);
    addTearDown(c.dispose);
    await _pump(tester, c);
    c.run('page.goTo', 2);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('added'), findsNothing);
    await tester.pumpAndSettle();
  });
}
