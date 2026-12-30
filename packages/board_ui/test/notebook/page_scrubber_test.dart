import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_ui/src/notebook/page_scrubber.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import 'notebook_rig.dart';

const _phone = Size(390, 844);

Future<void> _pump(
  WidgetTester tester,
  EditorController c, {
  Widget canvas = const FakeCanvas(),
}) async {
  tester.view
    ..physicalSize = _phone
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 47, bottom: 34);
  addTearDown(tester.view.reset);
  c.viewportSize = Vec2(_phone.width, _phone.height);
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        controller: c,
        canvas: canvas,
        initialDensity: BoardDensity.touch,
        leading: const SizedBox(width: 44, height: 44),
        title: const Text('Notes'),
      ),
    ),
  );
  await tester.pumpAndSettle();
  c.showPage(c.pageId, fit: true);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('one finger on the handle runs through every page', (
    tester,
  ) async {
    final c = notebookController(pages: 8);
    addTearDown(c.dispose);
    await _pump(tester, c);
    final before = c.document;
    final scrubber = find.byKey(const ValueKey('pageScrubber'));
    expect(scrubber, findsOneWidget);
    final track = tester.getRect(scrubber);
    expect(track.right, closeTo(_phone.width, 1));
    expect(track.width, greaterThanOrEqualTo(PageScrubber.hitWidth));
    expect(c.pageIndex, 0);

    final gesture = await tester.startGesture(
      Offset(track.center.dx, track.top + 20),
    );
    for (var i = 1; i <= 20; i++) {
      await gesture.moveTo(
        Offset(track.center.dx, track.top + 20 + (track.height) * i / 20),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.textContaining('of 8'), findsWidgets);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(c.pageIndex, 7);
    expect(StripScrollPosition.of(c)!.fraction, closeTo(1, 0.01));

    await tester.tapAt(Offset(track.center.dx, track.top + 4));
    await tester.pumpAndSettle();
    expect(c.pageIndex, 0);

    expect(identical(c.document, before), isTrue);
  });

  testWidgets('the mapping is the same both ways', (tester) async {
    final c = notebookController(pages: 5);
    addTearDown(c.dispose);
    await _pump(tester, c);
    for (final f in const [0.0, 0.25, 0.5, 0.8, 1.0]) {
      StripScrollPosition.moveTo(c, f);
      expect(StripScrollPosition.of(c)!.fraction, closeTo(f, 0.001));
    }
  });

  testWidgets('a single page that fits shows no handle', (tester) async {
    final c = notebookController(pages: 1);
    addTearDown(c.dispose);
    await _pump(tester, c);
    c.camera = Camera(origin: c.camera.origin, zoom: 0.2);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pageScrubber')), findsNothing);
  });

  testWidgets(
    'with the pen, a held drag keeps the page in step and draws nothing',
    (tester) async {
      final c = notebookController(pages: 4);
      addTearDown(c.dispose);
      c.setTool('pen');
      await _pump(
        tester,
        c,
        canvas: BoardView(controller: c, theme: BoardTheme.canvas),
      );
      final before = c.document;
      final track = tester.getRect(find.byKey(const ValueKey('pageScrubber')));
      final g = await tester.startGesture(
        Offset(track.center.dx, track.top + track.height * 0.6),
      );
      for (var i = 1; i <= 8; i++) {
        await g.moveTo(
          Offset(track.center.dx, track.top + track.height * (0.6 + 0.04 * i)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(c.pageIndex, greaterThan(0));
      await g.up();
      await tester.pumpAndSettle();
      expect(c.pageIndex, greaterThan(0));
      expect(identical(c.document, before), isTrue);
    },
  );
}
