import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart'
    hide kPrimaryButton, kSecondaryButton;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Finder _dock(String id) => find.byKey(ValueKey('dock:$id'));

bool _selected(WidgetTester tester, String id) =>
    tester.widget<ChromeButton>(_dock(id)).selected;

void main() {
  testWidgets('buttons follow the profile toolbar', (tester) async {
    final c = makeController();
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    for (final id in c.profile.toolbar) {
      expect(_dock(id), findsOneWidget, reason: id);
    }
    c.setProfile(BoardProfile.sketch);
    await tester.pump();
    await tester.pump();
    for (final id in c.profile.toolbar) {
      expect(_dock(id), findsOneWidget, reason: id);
    }
    expect(_dock('insert.sticky'), findsNothing);
    expect(_dock('tool.eraser'), findsOneWidget);
  });

  testWidgets('on a whiteboard the eraser sits beside the pen and rubs out '
      'a stroke with a finger, leaving the sticky note under it', (
    tester,
  ) async {
    final c = makeController();
    expect(c.profile.id, BoardProfile.board);
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    expect(
      tester.getTopLeft(_dock('tool.eraser')),
      tester.getTopRight(_dock('tool.pen')),
    );

    final note = c.insertShape(stickyShapeId, center: const Vec2(300, 300));
    var pointer = 0;
    void drag(Vec2 from, Vec2 to) {
      pointer++;
      for (final (phase, at) in [
        (PointerPhase.down, from),
        (PointerPhase.move, (from + to) * 0.5),
        (PointerPhase.move, to),
        (PointerPhase.up, to),
      ]) {
        c.pointer(
          PointerInput(
            pointer: pointer,
            phase: phase,
            position: c.camera.toScreen(at),
            kind: PointerKind.touch,
          ),
        );
      }
    }

    await tester.tap(_dock('tool.pen'));
    await tester.pump();
    drag(const Vec2(200, 300), const Vec2(400, 300));
    expect(c.document.allNodes.whereType<InkNode>(), hasLength(1));

    await tester.tap(_dock('tool.eraser'));
    await tester.pump();
    expect(_selected(tester, 'tool.eraser'), isTrue);
    expect(find.byType(EraserRow), findsOneWidget);
    drag(const Vec2(300, 200), const Vec2(300, 400));
    expect(
      c.document.allNodes.whereType<InkNode>(),
      hasLength(2),
      reason: 'both ends stay',
    );
    expect(c.document.node(note), isNotNull);

    c.run('edit.undo');
    expect(c.document.allNodes.whereType<InkNode>(), hasLength(1));
  });

  testWidgets('the pen comes back from the eraser as it was left', (
    tester,
  ) async {
    final c = makeController(profile: BoardProfile.notebook);
    setSurface(tester, const Size(1200, 800));
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    await tester.tap(_dock('tool.pen'));
    await tester.pump();
    final l = l10nOf('en');
    await tester.tap(find.byTooltip(l.colorLabel('#2F6FED')));
    await tester.pump();
    await tester.tap(_dock('tool.eraser'));
    await tester.pump();
    await tester.tap(_dock('tool.pen'));
    await tester.pump();
    expect(c.toolArgs[ToolArgs.color], '#2F6FED');
    await tester.tap(find.byTooltip(brushLabel(l, InkBrush.highlighter)));
    await tester.pump();
    expect(c.toolArgs[ToolArgs.color], InkMemory.highlighterColor.toHex());
    await tester.tap(find.byTooltip(brushLabel(l, InkBrush.pen)));
    await tester.pump();
    expect(c.toolArgs[ToolArgs.color], '#2F6FED');
  });

  testWidgets('a notebook arms the lasso from its dock', (tester) async {
    final c = makeController(profile: BoardProfile.notebook);
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    await tester.tap(_dock('tool.lasso'));
    await tester.pump();
    expect(c.lassoArmed, isTrue);
    expect(_selected(tester, 'tool.lasso'), isTrue);
    expect(_selected(tester, 'tool.select'), isFalse);
    await tester.tap(_dock('tool.select'));
    await tester.pump();
    expect(c.lassoArmed, isFalse);
    expect(_selected(tester, 'tool.lasso'), isFalse);
    expect(_selected(tester, 'tool.select'), isTrue);
  });

  for (final width in const [320.0, 360.0, 375.0, 390.0, 430.0]) {
    testWidgets('every tool of the dock shows on a ${width.toInt()} px phone', (
      tester,
    ) async {
      setSurface(tester, Size(width, 700));
      for (final profile in BoardProfile.values) {
        final c = makeController(profile: profile);
        await tester.pumpWidget(
          host(
            BoardWorkspace(
              key: ValueKey(profile),
              controller: c,
              canvas: const FakeCanvas(),
              initialDensity: BoardDensity.touch,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final dock = tester.getRect(find.byType(ToolDock));
        for (final id in c.profile.toolbar) {
          final box = tester.getRect(_dock(id));
          final reason = '$id, ${profile.name}';
          expect(box.left, greaterThanOrEqualTo(dock.left), reason: reason);
          expect(box.right, lessThanOrEqualTo(dock.right), reason: reason);
          expect(box.height, 44, reason: reason);
          expect(
            box.width,
            width >= 390 ? 44 : greaterThanOrEqualTo(dockMinSlot),
            reason: reason,
          );
        }
        if (c.profile.toolbar.last == 'tool.eraser') {
          await tester.tap(_dock('tool.eraser'));
          await tester.pumpAndSettle();
          expect(c.toolId, 'eraser');
        }
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('a click sets the tool and the dock reflects it', (tester) async {
    final c = makeController();
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    expect(_selected(tester, 'tool.select'), isTrue);

    await tester.tap(_dock('tool.pen'));
    await tester.pump();
    expect(c.toolId, 'pen');
    expect(_selected(tester, 'tool.pen'), isTrue);
    expect(_selected(tester, 'tool.select'), isFalse);
    expect(find.byType(PenRow), findsOneWidget);

    c.setTool('select');
    await tester.pump();
    expect(_selected(tester, 'tool.select'), isTrue);
    expect(find.byType(PenRow), findsNothing);
  });

  testWidgets('the sticky button puts a sticky note on the page at once', (
    tester,
  ) async {
    final c = makeController();
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    await tester.tap(_dock('insert.sticky'));
    await tester.pump();
    final note = c.document.node(c.selection.single!)! as ShapeNode;
    expect(note.shape, stickyShapeId);
    expect(c.toolId, 'select');

    await tester.tap(_dock('insert.sticky'));
    await tester.pump();
    final first = c.scene.boundsOf(note.id);
    final second = c.scene.boundsOf(c.selection.single!);
    expect(second.overlaps(first), isFalse);
  });

  testWidgets('the shapes button opens the shapes popover; a tile inserts '
      'its shape', (tester) async {
    final c = makeController(profile: BoardProfile.diagram);
    setSurface(tester, const Size(1200, 900));
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    await tester.tap(_dock('insert.shape'));
    await tester.pumpAndSettle();
    expect(find.byType(ShapesPopover), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('flow.decision')));
    await tester.pumpAndSettle();
    final placed = c.document.node(c.selection.single!)! as ShapeNode;
    expect(placed.shape, 'flow.decision');
    expect(find.byType(ShapesPopover), findsNothing);
  });

  testWidgets('the shapes start right under the tabs on a notched phone', (
    tester,
  ) async {
    tester.view.padding = FakeViewPadding(
      top: 59 * tester.view.devicePixelRatio,
      bottom: 34 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetPadding);
    final c = makeController();
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    await tester.tap(_dock('insert.shape'));
    await tester.pumpAndSettle();
    final tabs = tester.getRect(find.byType(FilterCapsule).last);
    final first = tester.getRect(find.byType(ShapeTile).first);
    expect(first.top - tabs.bottom, lessThan(24));
  });

  testWidgets('tooltips show the shortcut of their command', (tester) async {
    final c = makeController();
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    final pen = tester.widget<ChromeButton>(_dock('tool.pen'));
    final l = l10nOf('en');
    final chord = CommandUi.shortcut(c, 'tool.pen', l);
    expect(chord, isNotNull);
    expect(pen.tooltip, contains(chord));
    expect(pen.tooltip, contains(CommandUi.label(l, 'tool.pen')));
  });

  testWidgets('tooltips are Spanish in Spanish', (tester) async {
    final c = makeController();
    await tester.pumpWidget(
      hostCentered(ToolDock(controller: c), locale: const Locale('es')),
    );
    final pen = tester.widget<ChromeButton>(_dock('tool.pen'));
    expect(pen.tooltip, contains(CommandUi.label(l10nOf('es'), 'tool.pen')));
  });

  testWidgets('every dock button is reachable with Tab and runs with Enter', (
    tester,
  ) async {
    final c = makeController();
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    final enabled = c.profile.toolbar
        .where((id) => c.commands[id] != null)
        .toSet();
    expect(enabled, isNot(contains('insert.image')));
    final reached = <String>{};
    for (var i = 0; i < 20; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (final id in enabled) {
        final focus = Focus.of(
          tester.element(
            find.descendant(of: _dock(id), matching: find.byType(Icon)).first,
          ),
        );
        if (focus.hasFocus) reached.add(id);
      }
      if (reached.length == enabled.length) break;
    }
    expect(reached, enabled);

    for (var i = 0; i < 20; i++) {
      final focus = Focus.of(
        tester.element(
          find
              .descendant(of: _dock('tool.text'), matching: find.byType(Icon))
              .first,
        ),
      );
      if (focus.hasFocus) break;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(c.toolId, 'text');
    expect(c.textEdit, isNull);
    expect(tester.widget<ChromeButton>(_dock('tool.text')).selected, isTrue);
  });

  testWidgets('"All shapes" opens the browser, which closes on use', (
    tester,
  ) async {
    final c = makeController();
    setSurface(tester, const Size(1200, 900));
    await tester.pumpWidget(hostCentered(ToolDock(controller: c)));
    await tester.tap(_dock('insert.shape'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(l10nOf('en').allShapes));
    await tester.pumpAndSettle();
    expect(find.byType(ShapesPopover), findsNothing);
    expect(find.byType(ShapeLibraryView), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'actor');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ShapeTile).first);
    await tester.pumpAndSettle();
    expect(find.byType(ShapeLibraryView), findsNothing);
    expect(c.selection.single, isNotNull);
  });

  testWidgets('the eraser clears the page after a warning; Undo restores it', (
    tester,
  ) async {
    final c = makeController();
    c.setProfile(BoardProfile.sketch);
    final shape = c.insertShape(
      'basic.rect',
      center: Vec2.zero,
      w: 100,
      h: 60,
      select: false,
    );
    await tester.pumpWidget(
      host(
        BoardNoticeHost(
          child: Center(child: ToolDock(controller: c)),
        ),
      ),
    );
    expect(find.byType(EraserRow), findsNothing);

    await tester.tap(_dock('tool.eraser'));
    await tester.pump();
    expect(find.byType(EraserRow), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('eraser:clearPage')));
    await tester.pumpAndSettle();
    expect(find.text('Clear everything on this page?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(c.document.node(shape), isNotNull);

    await tester.tap(find.byKey(const ValueKey('eraser:clearPage')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BoardAlert<bool>),
        matching: find.text('Clear page'),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(c.document.node(shape), isNull);
    expect(find.text('Page cleared'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(c.document.node(shape), isNotNull);
    c.undo();
    await tester.pump();
    expect(
      tester
          .widget<ChromeButton>(find.byKey(const ValueKey('eraser:clearPage')))
          .onPressed,
      isNull,
    );
  });
}
