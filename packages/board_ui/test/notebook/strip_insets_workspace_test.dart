import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import 'notebook_rig.dart';

EditorController freshNotebook({int pages = 3}) {
  final seed = notebookController(pages: pages);
  final doc = seed.document;
  seed.dispose();
  return EditorController(
    document: doc,
    shapes: StandardShapes.registry(),
    textMeasurer: const FakeTextMeasurer(),
    ids: SequentialIdGenerator(prefix: 'f'),
    settings: quietSettings,
  );
}

Future<void> pumpWorkspace(
  WidgetTester tester,
  EditorController c, {
  required Size size,
  required BoardDensity density,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        controller: c,
        canvas: BoardView(controller: c),
        initialDensity: density,
        title: const Text('Biology'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final class Scene {
  Scene(this.tester, this.c);

  final WidgetTester tester;

  final EditorController c;

  Rect get canvas => tester.getRect(find.byType(BoardView));

  Rect get dock => tester.getRect(find.byType(ToolDock));

  bool get dockAtTop => dock.top < canvas.center.dy;

  double get topControlsBottom =>
      tester.getRect(find.byType(WorkspaceTopBar)).bottom;

  double get bottomChromeTop => [
    tester.getRect(find.byType(ZoomPill)).top,
    if (find.byType(ViewToggles).evaluate().isNotEmpty)
      tester.getRect(find.byType(ViewToggles)).top,
    tester.getRect(find.byType(PagePill)).top,
  ].reduce((a, b) => a < b ? a : b);

  Offset stripPoint(Vec2 p) {
    final s = c.camera.toScreen(p - c.strip!.entryOf(c.pageId)!.origin);
    return canvas.topLeft + Offset(s.x, s.y);
  }

  Offset sheetTopLeft(int index) =>
      stripPoint(c.strip!.entries[index].frame.topLeft);

  double get addZoneBottom => stripPoint(Vec2(0, c.strip!.addZone.bottom)).dy;
}

const List<(String, Size, BoardDensity)> windows = [
  ('phone', Size(390, 844), BoardDensity.touch),
  ('tablet', Size(820, 1180), BoardDensity.touch),
  ('wide', Size(1280, 800), BoardDensity.mouse),
];

void main() {
  for (final (name, size, density) in windows) {
    group('$name ${size.width.toInt()}×${size.height.toInt()}', () {
      testWidgets('page 1 rests below the dock after the first layout', (
        tester,
      ) async {
        final c = freshNotebook();
        addTearDown(c.dispose);
        await pumpWorkspace(tester, c, size: size, density: density);
        final s = Scene(tester, c);
        expect(c.pageIndex, 0);
        final top = s.sheetTopLeft(0).dy;
        expect(top, closeTo(s.canvas.top + c.stripInsets.top + 16, 1e-6));
        expect(s.canvas.top, 0);
        expect(s.canvas.bottom, size.height);
        expect(top, greaterThan(s.topControlsBottom));
        if (s.dockAtTop) {
          expect(top, greaterThanOrEqualTo(s.dock.bottom));
        } else {
          expect(s.dock.bottom, lessThanOrEqualTo(s.canvas.bottom));
          expect(c.stripInsets.bottom, greaterThan(size.height - s.dock.top));
        }
        expect(tester.binding.hasScheduledFrame, isFalse);
      });

      testWidgets('the end of the strip stops above the bottom chrome', (
        tester,
      ) async {
        final c = freshNotebook();
        addTearDown(c.dispose);
        await pumpWorkspace(tester, c, size: size, density: density);
        c.camera = Camera(
          origin: Vec2(c.camera.origin.x, 1e9),
          zoom: c.camera.zoom,
        );
        await tester.pumpAndSettle();
        final s = Scene(tester, c);
        expect(s.addZoneBottom, lessThanOrEqualTo(s.bottomChromeTop));
        expect(s.addZoneBottom, closeTo(s.bottomChromeTop - 16, 1));
      });

      testWidgets('switching between the pen and selection moves no paper', (
        tester,
      ) async {
        final c = freshNotebook();
        addTearDown(c.dispose);
        await pumpWorkspace(tester, c, size: size, density: density);
        final s = Scene(tester, c);
        expect(c.toolId, 'pen');
        final rest = s.sheetTopLeft(0);
        final insets = c.stripInsets;
        for (final tool in const ['tool.select', 'tool.pen', 'tool.select']) {
          c.run(tool);
          await tester.pumpAndSettle();
          expect(s.sheetTopLeft(0), rest, reason: tool);
          expect(c.stripInsets, insets, reason: tool);
        }
        c.camera = Camera(
          origin: Vec2(c.camera.origin.x, 1e9),
          zoom: c.camera.zoom,
        );
        await tester.pumpAndSettle();
        final end = s.sheetTopLeft(2);
        final bottomInset = c.stripInsets.bottom;
        for (final tool in const ['tool.select', 'tool.pen', 'tool.select']) {
          c.run(tool);
          await tester.pumpAndSettle();
          expect(s.sheetTopLeft(2), end, reason: tool);
          expect(c.stripInsets.bottom, bottomInset, reason: tool);
        }
      });

      testWidgets('page.goTo rests another sheet below the dock', (
        tester,
      ) async {
        final c = freshNotebook();
        addTearDown(c.dispose);
        await pumpWorkspace(tester, c, size: size, density: density);
        c.run('page.goTo', 1);
        await tester.pumpAndSettle();
        final s = Scene(tester, c);
        expect(c.pageIndex, 1);
        final top = s.sheetTopLeft(1).dy;
        expect(top, closeTo(s.canvas.top + c.stripInsets.top + 16, 1e-6));
        if (s.dockAtTop) expect(top, greaterThanOrEqualTo(s.dock.bottom));
      });
    });
  }

  testWidgets('rotating a tablet keeps page 1 at rest below the dock', (
    tester,
  ) async {
    final c = freshNotebook();
    addTearDown(c.dispose);
    await pumpWorkspace(
      tester,
      c,
      size: const Size(820, 1180),
      density: BoardDensity.touch,
    );
    tester.view.physicalSize = const Size(1180, 820);
    await tester.pumpAndSettle();
    final s = Scene(tester, c);
    expect(s.sheetTopLeft(0).dy, greaterThanOrEqualTo(s.dock.bottom));
    expect(
      s.sheetTopLeft(0).dy,
      closeTo(s.canvas.top + c.stripInsets.top + 16, 1e-6),
    );
  });

  testWidgets('docked panels leave the rest below the dock', (tester) async {
    final c = freshNotebook();
    addTearDown(c.dispose);
    await pumpWorkspace(
      tester,
      c,
      size: const Size(1280, 800),
      density: BoardDensity.mouse,
    );
    final insets = c.stripInsets;
    await tester.tap(
      find.byKey(const ValueKey('topbar:library')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('topbar:inspector')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    final s = Scene(tester, c);
    expect(c.stripInsets, insets);
    expect(s.sheetTopLeft(0).dy, greaterThanOrEqualTo(s.dock.bottom));
  });

  testWidgets('the keyboard joins the bottom inset and leaves with it', (
    tester,
  ) async {
    final c = freshNotebook();
    addTearDown(c.dispose);
    await pumpWorkspace(
      tester,
      c,
      size: const Size(390, 844),
      density: BoardDensity.touch,
    );
    final without = c.stripInsets;
    final s = Scene(tester, c);
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(c.stripInsets.bottom, closeTo(s.canvas.bottom - (844 - 336), 1e-6));
    expect(c.stripInsets.top, without.top);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(c.stripInsets, without);
  });

  testWidgets('a canvas page keeps its free camera', (tester) async {
    final c = makeController();
    addTearDown(c.dispose);
    await pumpWorkspace(
      tester,
      c,
      size: const Size(820, 1180),
      density: BoardDensity.touch,
    );
    const free = Camera(origin: Vec2(-4000, -90000), zoom: 0.05);
    c.camera = free;
    await tester.pumpAndSettle();
    expect(c.camera, free);
    expect(c.strip, isNull);
  });
}
