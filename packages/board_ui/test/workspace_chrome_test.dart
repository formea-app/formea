import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'notebook/notebook_rig.dart' show notebookController;
import 'support/harness.dart';
import 'support/overflow.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

const EdgeInsets _phoneSafe = EdgeInsets.only(top: 47, bottom: 34);

Future<void> _pump(
  WidgetTester tester,
  EditorController c, {
  required Size size,
  EdgeInsets safe = EdgeInsets.zero,
  Locale locale = const Locale('en'),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: safe.top, bottom: safe.bottom);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        controller: c,
        canvas: const FakeCanvas(),
        initialDensity: BoardDensity.touch,
        leading: ChromeButton(
          key: const ValueKey('host:back'),
          tooltip: 'Back',
          icon: LucideIcons.chevronLeft,
          onPressed: () {},
        ),
        title: const Text('Biology, second term notes'),
        actions: [
          ChromeButton(
            key: const ValueKey('host:share'),
            tooltip: 'Share',
            icon: LucideIcons.share,
            onPressed: () {},
          ),
        ],
      ),
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [Size(390, 844), Size(820, 1180), Size(1280, 800)]) {
    testWidgets('the bar of a selection at the top of the page stays clear of '
        'the controls above it, ${size.width.toInt()} px', (tester) async {
      final c = makeController();
      addTearDown(c.dispose);
      await _pump(tester, c, size: size, safe: _phoneSafe);
      final tool = _key('dock:tool.select');
      final under = size.width < 700
          ? tester.getRect(_key('host:back')).bottom
          : tester.getRect(tool).bottom;
      final at = c.camera.toPage(Vec2(size.width / 2, under + 110));
      c.insertShape('basic.rect', center: at, w: 40, h: 20);
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(ContextualBar));
      expect(bar.top, greaterThanOrEqualTo(under));
      expect(tester.takeException(), isNull);
    });
  }

  for (final locale in testLocales) {
    testWidgets('320 px, ${locale.languageCode}: the top controls in one row, '
        'Redo and Insert in the menu', (tester) async {
      final c = makeController();
      addTearDown(c.dispose);
      await _pump(
        tester,
        c,
        size: const Size(320, 640),
        safe: _phoneSafe,
        locale: locale,
      );
      expect(tester.takeException(), isNull);
      expect(overflowingFlexes(tester), isEmpty);
      final slots = ['host:back', 'cmd:edit.undo', 'host:share', 'topbar:menu'];
      final row = tester.getRect(find.byType(WorkspaceTopBar));
      expect(row.top, _phoneSafe.top + 8);
      for (final k in slots) {
        final r = tester.getRect(_key(k));
        expect(r.width, greaterThanOrEqualTo(44), reason: k);
        expect(r.height, greaterThanOrEqualTo(44), reason: k);
        expect(r.center.dy, closeTo(row.center.dy, 0.5), reason: k);
        expect(r.right, lessThanOrEqualTo(320 - 12), reason: k);
      }
      final xs = [for (final k in slots) tester.getRect(_key(k)).left];
      expect(xs, orderedEquals([...xs]..sort()));
      final title = tester.getRect(find.text('Biology, second term notes'));
      expect(title.left, greaterThan(tester.getRect(_key('host:back')).right));
      expect(title.right, lessThan(tester.getRect(_key('cmd:edit.undo')).left));
      expect(title.width, greaterThanOrEqualTo(80));
      expect(_key('cmd:edit.redo'), findsNothing);
      expect(_key('topbar:insert'), findsNothing);

      addRect(c);
      c.run('edit.undo');
      await tester.pump();
      expect(c.document.allNodes.whereType<ShapeNode>(), isEmpty);
      await tester.tap(_key('topbar:menu'));
      await tester.pumpAndSettle();
      final l = l10nOf(locale.languageCode);
      await tester.tap(find.text(CommandUi.label(l, 'edit.redo')));
      await tester.pumpAndSettle();
      expect(c.document.allNodes.whereType<ShapeNode>(), hasLength(1));
    });
  }

  testWidgets('phone: the canvas runs edge to edge, the dock floats above '
      'the home indicator', (tester) async {
    final c = makeController();
    addTearDown(c.dispose);
    await _pump(tester, c, size: const Size(390, 844), safe: _phoneSafe);
    expect(
      tester.getRect(find.byType(FakeCanvas)),
      Offset.zero & const Size(390, 844),
    );
    final dock = tester.getRect(find.byType(ToolDock));
    expect(dock.bottom, 844 - _phoneSafe.bottom);
    expect(dock.left, greaterThanOrEqualTo(12));
    expect(dock.right, lessThanOrEqualTo(390 - 12));
    expect(
      find.descendant(
        of: find.byType(ToolDock),
        matching: find.byType(GlassPanel),
      ),
      findsWidgets,
    );
    expect(find.byType(ViewToggles), findsNothing);
    await tester.tap(_key('topbar:menu'));
    await tester.pumpAndSettle();
    for (final id in viewToggleIds) {
      expect(
        find.text(CommandUi.label(l10nOf('en'), id)),
        findsOneWidget,
        reason: id,
      );
    }
  });

  testWidgets('phone notebook: the bottom inset keeps the dock\'s tallest '
      'room whatever the tool', (tester) async {
    final c = notebookController(pages: 2);
    addTearDown(c.dispose);
    await _pump(tester, c, size: const Size(390, 844), safe: _phoneSafe);
    final pill = tester.getRect(_key('pagePill'));
    final insets = c.stripInsets;
    expect(insets.bottom, closeTo(844 - pill.top, 0.5));
    expect(
      insets.top,
      closeTo(tester.getRect(find.byType(WorkspaceTopBar)).bottom, 0.5),
    );
    for (final tool in const ['tool.select', 'tool.pen', 'tool.eraser']) {
      c.run(tool);
      await tester.pumpAndSettle();
      expect(c.stripInsets, insets, reason: tool);
      expect(tester.getRect(_key('pagePill')), pill, reason: tool);
      expect(
        tester.getRect(find.byType(ToolDock)).top,
        greaterThan(pill.bottom),
        reason: tool,
      );
    }
  });

  testWidgets('phone notebook: the dock is only as tall as the rows it has', (
    tester,
  ) async {
    final c = notebookController(pages: 2);
    addTearDown(c.dispose);
    await _pump(tester, c, size: const Size(390, 844), safe: _phoneSafe);
    const row = 44 + 2 * dockPadding;
    for (final (tool, height) in const [
      ('tool.select', row),
      ('tool.pen', row + 44 + BoardSpace.xs),
      ('tool.lasso', row),
    ]) {
      c.run(tool);
      await tester.pumpAndSettle();
      final dock = tester.getRect(find.byType(ToolDock));
      expect(dock.height, height, reason: tool);
      expect(dock.bottom, 844 - _phoneSafe.bottom, reason: tool);
    }
  });

  testWidgets('tablet: a floating panel starts below the dock\'s tallest '
      'state', (tester) async {
    final c = makeController(profile: BoardProfile.diagram);
    addTearDown(c.dispose);
    await _pump(
      tester,
      c,
      size: const Size(820, 1180),
      safe: const EdgeInsets.only(top: 24, bottom: 20),
    );
    await tester.tap(_key('topbar:library'));
    await tester.pumpAndSettle();
    final panel = tester.getRect(_key('workspace:library'));
    c.run('tool.pen');
    await tester.pumpAndSettle();
    final dock = tester.getRect(find.byType(ToolDock));
    expect(dock.bottom, lessThanOrEqualTo(panel.top));
    expect(
      panel.bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(ZoomPill)).top),
    );
  });

  group('sheet endings', () {
    testWidgets('new notebook ends in a prominent capsule above the home '
        'indicator', (tester) async {
      final c = makeController();
      addTearDown(c.dispose);
      await _pump(tester, c, size: const Size(390, 844), safe: _phoneSafe);
      unawaited(
        showNewNotebookSheet(tester.element(find.byType(WorkspaceTopBar))),
      );
      await tester.pumpAndSettle();
      final create = tester.widget<BoardButton>(_key('notebook:create'));
      expect(create.style, BoardButtonStyle.prominent);
      final r = tester.getRect(_key('notebook:create'));
      expect(r.bottom, lessThanOrEqualTo(844 - _phoneSafe.bottom));
      expect(r.width, greaterThan(300));
      expect(_key('sheet:close'), findsOneWidget);
    });

    testWidgets('add page closes with the close button, change paper with '
        'a plain Done', (tester) async {
      final c = notebookController(pages: 2);
      addTearDown(c.dispose);
      await _pump(tester, c, size: const Size(390, 844), safe: _phoneSafe);
      final context = tester.element(find.byType(WorkspaceTopBar));
      unawaited(showAddPageSheet(context, c));
      await tester.pumpAndSettle();
      expect(_key('sheet:close'), findsOneWidget);
      expect(_key('addPage:done'), findsNothing);
      await tester.tap(_key('sheet:close'));
      await tester.pumpAndSettle();

      unawaited(showAddPageSheet(context, c, mode: AddPageMode.changePaper));
      await tester.pumpAndSettle();
      expect(_key('sheet:close'), findsNothing);
      final done = tester.widget<BoardButton>(_key('addPage:done'));
      expect(done.style, BoardButtonStyle.plain);
      await tester.tap(_key('addPage:done'));
      await tester.pumpAndSettle();
      expect(find.byType(AddPageSheet), findsNothing);
    });

    testWidgets('the page navigator closes with a plain Done', (tester) async {
      final c = notebookController(pages: 2);
      addTearDown(c.dispose);
      await _pump(tester, c, size: const Size(390, 844), safe: _phoneSafe);
      await tester.tap(_key('pagePill'));
      await tester.pumpAndSettle();
      expect(_key('sheet:close'), findsNothing);
      await tester.tap(_key('pages:done'));
      await tester.pumpAndSettle();
      expect(find.byType(PageNavigator), findsNothing);
    });
  });
}
