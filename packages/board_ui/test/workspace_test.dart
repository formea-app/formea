import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart' as ed;
import 'package:board_editor/board_editor.dart'
    hide kPrimaryButton, kSecondaryButton;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/overflow.dart';

Widget _workspace(
  EditorController c, {
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
}) => host(
  BoardWorkspace(
    controller: c,
    canvas: const FakeCanvas(),
    leading: const BackButtonIcon(),
    title: const Text('Quarterly architecture review of the platform'),
  ),
  locale: locale,
  brightness: brightness,
);

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  const widths = [360.0, 699.0, 700.0, 800.0, 1099.0, 1100.0, 1400.0, 2560.0];

  for (final width in widths) {
    for (final locale in testLocales) {
      for (final brightness in Brightness.values) {
        for (final profile in BoardProfile.values) {
          final name =
              '${width.toInt()} px, ${locale.languageCode}, '
              '${brightness.name}, ${profile.id}';
          testWidgets('lays out without overflow: $name', (tester) async {
            setSurface(tester, Size(width, width < 700 ? 760 : 900));
            final c = makeController(profile: profile);
            await tester.pumpWidget(
              _workspace(c, locale: locale, brightness: brightness),
            );
            await tester.pump();
            addRect(c);
            await tester.pump();
            expect(tester.takeException(), isNull);
            expect(overflowingFlexes(tester), isEmpty);
            c.run('tool.select');
            await tester.pump();
            expect(tester.takeException(), isNull);
            expect(overflowingFlexes(tester), isEmpty);

            final layout = BoardLayout.of(width);
            final compact = layout == BoardLayout.compact;
            expect(_key('topbar:menu'), findsOneWidget);
            expect(
              _key('topbar:library'),
              compact ? findsNothing : findsOneWidget,
            );
            final dock = tester.widget<ToolDock>(find.byType(ToolDock));
            expect(dock.spanWidth, compact);

            final docked = layout == BoardLayout.wide;
            final spec = c.profile;
            expect(
              find.byType(LibraryPanel),
              docked && spec.showLibraryPanel ? findsOneWidget : findsNothing,
            );
            expect(
              find.byType(InspectorPanel),
              docked && spec.showInspector ? findsOneWidget : findsNothing,
            );
            expect(find.byType(ContextualBar), findsOneWidget);
          });
        }
      }
    }
  }

  testWidgets('medium: panels float over the canvas from the top bar', (
    tester,
  ) async {
    setSurface(tester, const Size(900, 800));
    final c = makeController(profile: BoardProfile.diagram);
    await tester.pumpWidget(_workspace(c));
    expect(find.byType(LibraryPanel), findsNothing);
    await tester.tap(_key('topbar:library'));
    await tester.pump();
    expect(find.byType(LibraryPanel), findsOneWidget);
    expect(find.byType(DockedPanel), findsNothing);
    await tester.tap(_key('topbar:inspector'));
    await tester.pump();
    expect(find.byType(InspectorPanel), findsOneWidget);
    expect(overflowingFlexes(tester), isEmpty);
    await tester.tap(_key('topbar:library'));
    await tester.pump();
    expect(find.byType(LibraryPanel), findsNothing);
  });

  testWidgets('wide: a profile switch resets the panels to its defaults', (
    tester,
  ) async {
    setSurface(tester, const Size(1400, 900));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    expect(find.byType(LibraryPanel), findsNothing);
    await tester.tap(find.text('Diagram'), kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.pump();
    expect(c.profile.id, BoardProfile.diagram);
    expect(find.byType(LibraryPanel), findsOneWidget);
    expect(find.byType(InspectorPanel), findsOneWidget);
    await tester.tap(find.text('Board'), kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.pump();
    expect(c.profile.id, BoardProfile.board);
    expect(find.byType(LibraryPanel), findsNothing);
  });

  testWidgets('compact: the overflow menu opens the panels as sheets', (
    tester,
  ) async {
    setSurface(tester, const Size(360, 760));
    final c = makeController(profile: BoardProfile.diagram);
    await tester.pumpWidget(_workspace(c, locale: const Locale('es')));
    await tester.tap(_key('topbar:menu'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileSwitch), findsOneWidget);
    await tester.tap(_key('menu:library'));
    await tester.pumpAndSettle();
    expect(find.byType(LibraryPanel), findsOneWidget);
    expect(find.byType(BoardSheet), findsOneWidget);
    expect(overflowingFlexes(tester), isEmpty);

    await tester.tap(find.byType(ShapeTile).first);
    await tester.pumpAndSettle();
    expect(find.byType(BoardSheet), findsNothing);
    expect(c.selection.single, isNotNull);

    await tester.tap(_key('topbar:menu'));
    await tester.pumpAndSettle();
    await tester.tap(_key('menu:inspector'));
    await tester.pumpAndSettle();
    expect(find.byType(InspectorPanel), findsOneWidget);
    expect(overflowingFlexes(tester), isEmpty);
  });

  testWidgets('a tile dropped on the canvas inserts its shape there', (
    tester,
  ) async {
    setSurface(tester, const Size(1400, 900));
    final c = makeController(profile: BoardProfile.diagram);
    await tester.pumpWidget(_workspace(c));
    final canvas = tester.getRect(_key('fake-canvas'));
    final target = canvas.topLeft + const Offset(400, 300);
    final tile = find.byKey(const ValueKey('flow.process'));
    final g = await tester.startGesture(tester.getCenter(tile));
    await g.moveBy(const Offset(20, 0));
    await tester.pump();
    await g.moveTo(target);
    await tester.pump();
    await g.up();
    await tester.pump();

    final id = c.selection.single;
    expect(id, isNotNull);
    final n = c.document.node(id!)! as ShapeNode;
    expect(n.shape, 'flow.process');
    final center = c.camera.toPage(const Vec2(400, 300));
    expect(n.x + n.w / 2, closeTo(center.x, 1));
    expect(n.y + n.h / 2, closeTo(center.y, 1));
  });

  testWidgets('a right click on the canvas opens the context menu', (
    tester,
  ) async {
    setSurface(tester, const Size(1400, 900));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    final id = addRect(c, center: const Vec2(300, 300));
    c.clearSelection();
    await tester.pump();
    for (final phase in [PointerPhase.down, PointerPhase.up]) {
      c.pointer(
        PointerInput(
          pointer: 9,
          phase: phase,
          position: c.camera.toScreen(const Vec2(300, 300)),
          buttons: phase == PointerPhase.down ? ed.kSecondaryButton : 0,
        ),
      );
    }
    await tester.pumpAndSettle();
    expect(find.byType(BoardContextMenu), findsOneWidget);
    expect(c.selection.single, id);
    final menu = tester.getRect(find.byType(BoardContextMenu));
    final canvas = tester.getRect(_key('fake-canvas'));
    final at = c.camera.toScreen(const Vec2(300, 300));
    expect(menu.left, closeTo(canvas.left + at.x, 2));

    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    expect(find.byType(BoardContextMenu), findsNothing);
    expect(c.document.node(id), isNull);
  });

  testWidgets('undo and redo in the top bar run the history', (tester) async {
    setSurface(tester, const Size(1400, 900));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    final id = addRect(c);
    await tester.pump();
    await tester.tap(_key('cmd:edit.undo'));
    await tester.pump();
    expect(c.document.node(id), isNull);
    await tester.tap(_key('cmd:edit.redo'));
    await tester.pump();
    expect(c.document.node(id), isNotNull);
  });

  testWidgets('zoom pill: steps, the menu and a localized level', (
    tester,
  ) async {
    setSurface(tester, const Size(1400, 900));
    final c = makeController();
    await tester.pumpWidget(_workspace(c, locale: const Locale('es')));
    expect(find.textContaining(RegExp(r'^100\s%$')), findsOneWidget);
    final zoomIn = find.descendant(
      of: find.byType(ZoomPill),
      matching: find.byType(ChromeButton),
    );
    await tester.tap(zoomIn.last);
    await tester.pump();
    expect(c.camera.zoom, greaterThan(1));
    await tester.tap(find.textContaining('%'));
    await tester.pumpAndSettle();
    expect(find.byType(CommandMenu), findsOneWidget);
    await tester.tap(
      find.text(CommandUi.label(l10nOf('es'), 'view.actualSize')),
    );
    await tester.pumpAndSettle();
    expect(c.camera.zoom, 1);
  });

  testWidgets('the zoom menu locks the zoom and the pill says so', (
    tester,
  ) async {
    setSurface(tester, const Size(1400, 900));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    expect(find.byKey(const ValueKey('zoom:locked')), findsNothing);
    await tester.tap(find.textContaining('%'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lock zoom'));
    await tester.pumpAndSettle();
    expect(c.settings.zoomLocked, isTrue);
    expect(find.byKey(const ValueKey('zoom:locked')), findsOneWidget);
  });

  testWidgets('view toggles reflect and change the settings', (tester) async {
    setSurface(tester, const Size(1400, 900));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    final snap = find.descendant(
      of: find.byType(ViewToggles),
      matching: find.byWidgetPredicate(
        (w) => w is ChromeButton && w.icon == CommandUi.icon('view.toggleSnap'),
      ),
    );
    expect(tester.widget<ChromeButton>(snap).selected, isFalse);
    await tester.tap(snap);
    await tester.pump();
    expect(c.settings.snapToGrid, isTrue);
    expect(tester.widget<ChromeButton>(snap).selected, isTrue);
  });

  testWidgets('disposing the workspace stops listening', (tester) async {
    setSurface(tester, const Size(1400, 900));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    await tester.pumpWidget(host(const SizedBox()));
    c.setProfile(BoardProfile.diagram);
    addRect(c);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('host actions wider than assumed move the profile switch to '
      'the menu instead of overflowing the bar', (tester) async {
    setSurface(tester, const Size(1000, 800));
    Future<void> pumpWith(double extra) async {
      await tester.pumpWidget(
        host(
          BoardWorkspace(
            controller: makeController(profile: BoardProfile.board),
            canvas: const FakeCanvas(),
            title: const Text('Plan'),
            actions: [SizedBox(width: extra, height: 10)],
            extraActionsWidth: extra,
          ),
        ),
      );
      await tester.pump();
    }

    await pumpWith(0);
    expect(find.byType(ProfileSwitch), findsOneWidget);
    await pumpWith(300);
    expect(find.byType(ProfileSwitch), findsNothing);
    expect(overflowingFlexes(tester), isEmpty);
    expect(tester.takeException(), isNull);
  });
}
