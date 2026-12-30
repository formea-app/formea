import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/overflow.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

Widget _workspace(
  EditorController c, {
  Locale locale = const Locale('en'),
  ValueChanged<WorkspaceCanvasHooks>? hooks,
  BoardDensity density = BoardDensity.touch,
}) => host(
  BoardWorkspace(
    controller: c,
    initialDensity: density,
    canvasBuilder: (context, h) {
      hooks?.call(h);
      return const FakeCanvas();
    },
    title: const Text('Plan'),
  ),
  locale: locale,
);

Finder _inBar(Finder f) =>
    find.descendant(of: find.byType(ContextualBar), matching: f);

Future<void> _drag(
  WidgetTester tester,
  EditorController c,
  Vec2 from,
  Vec2 to,
) async {
  c.pointer(
    PointerInput(
      pointer: 3,
      phase: PointerPhase.down,
      position: c.camera.toScreen(from),
    ),
  );
  c.pointer(
    PointerInput(
      pointer: 3,
      phase: PointerPhase.move,
      position: c.camera.toScreen(to),
    ),
  );
  await tester.pump();
  c.pointer(
    PointerInput(
      pointer: 3,
      phase: PointerPhase.up,
      position: c.camera.toScreen(to),
      buttons: 0,
    ),
  );
}

void main() {
  final l = l10nOf('en');

  group('contextual bar', () {
    testWidgets('on touch it starts with cut, copy, duplicate and delete', (
      tester,
    ) async {
      setSurface(tester, const Size(1024, 768));
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      addRect(c);
      await tester.pump();
      for (final id in touchEditIds) {
        expect(_inBar(_key('cmd:$id')), findsOneWidget, reason: id);
      }
      expect(_inBar(_key('bar:more')), findsOneWidget);
      await tester.tap(_inBar(_key('cmd:edit.duplicate')));
      await tester.pump();
      expect(c.document.allNodes.whereType<ShapeNode>().length, 2);
    });

    testWidgets('with a mouse it is the desktop bar', (tester) async {
      setSurface(tester, const Size(1400, 900));
      final c = makeController();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_workspace(c, density: BoardDensity.mouse));
      addRect(c);
      await tester.pump();
      expect(_inBar(_key('cmd:edit.cut')), findsNothing);
      expect(_inBar(_key('bar:more')), findsNothing);
      expect(_inBar(find.byType(MoreButton)), findsOneWidget);
    });

    testWidgets('on a phone it keeps two format controls', (tester) async {
      setSurface(tester, const Size(390, 844));
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      addRect(c);
      await tester.pump();
      final format = [
        FillButton,
        StrokeButton,
        TextColorButton,
        RouteButton,
        MarkerButton,
        InkColorButton,
        InkSizeButton,
        TextAlignButton,
      ];
      var count = 0;
      for (final type in format) {
        count += _inBar(find.byType(type)).evaluate().length;
      }
      expect(count, 2);
      expect(_inBar(find.byType(FillButton)), findsOneWidget);
    });

    testWidgets('after a touch gesture it waits 200 ms before showing', (
      tester,
    ) async {
      setSurface(tester, const Size(1024, 768));
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      addRect(c, center: const Vec2(300, 300));
      await tester.pump();
      expect(find.byType(ContextualBar), findsOneWidget);
      await _drag(tester, c, const Vec2(300, 300), const Vec2(340, 320));
      await tester.pump();
      expect(find.byType(ContextualBar), findsNothing);
      await tester.pump(contextualBarSettle - const Duration(milliseconds: 20));
      expect(find.byType(ContextualBar), findsNothing);
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.byType(ContextualBar), findsOneWidget);
    });

    test('flips to the other side of the selection to clear the finger', () {
      const anchor = Rect.fromLTWH(100, 300, 200, 100);
      const size = Size(1000, 800);
      const child = Size(240, 44);
      const plain = PopoverLayoutDelegate(
        anchor: anchor,
        preferAbove: true,
        gap: 12,
      );
      final above = plain.getPositionForChild(size, child);
      expect(above.dy + child.height, lessThanOrEqualTo(anchor.top));
      final finger = Offset(above.dx + 20, above.dy + 20);
      final avoiding = PopoverLayoutDelegate(
        anchor: anchor,
        preferAbove: true,
        gap: 12,
        avoid: finger,
      ).getPositionForChild(size, child);
      expect(avoiding.dy, greaterThanOrEqualTo(anchor.bottom));
    });

    testWidgets('More opens the More sheet with style and arrangement', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      addRect(c, center: const Vec2(200, 200));
      addRect(c, center: const Vec2(400, 300));
      c.run('edit.selectAll');
      await tester.pump();
      await tester.tap(_inBar(_key('bar:more')));
      await tester.pumpAndSettle();
      expect(find.byType(MoreSheet), findsOneWidget);
      expect(find.byType(BoardSheet), findsOneWidget);
      expect(find.byType(StyleTab), findsOneWidget);
      final align = find.descendant(
        of: find.byType(MoreSheet),
        matching: _key('cmd:arrange.alignLeft'),
      );
      await tester.ensureVisible(align);
      await tester.pumpAndSettle();
      await tester.tap(align);
      await tester.pumpAndSettle();
      final nodes = c.document.allNodes.whereType<ShapeNode>().toList();
      expect(nodes.map((n) => n.x).toSet().length, 1);
    });
  });

  group('phone top bar', () {
    testWidgets('undo, redo, insert and more; Done while editing text', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      for (final k in [
        'cmd:edit.undo',
        'cmd:edit.redo',
        'topbar:insert',
        'topbar:menu',
      ]) {
        expect(_key(k), findsOneWidget, reason: k);
      }
      expect(_key('topbar:done'), findsNothing);

      await tester.tap(_key('topbar:insert'));
      await tester.pumpAndSettle();
      expect(find.byType(BoardSheet), findsOneWidget);
      await tester.tap(_key('insert:sticky'));
      await tester.pumpAndSettle();
      expect(c.selection.length, 1);
      final sticky = c.selection.single!;
      expect(c.textEdit?.nodeId, sticky);
      await tester.tap(_key('topbar:done'));
      await tester.pump();
      await tester.tap(_key('cmd:edit.undo'));
      await tester.pump();
      expect(c.document.node(sticky), isNull);
      await tester.tap(_key('cmd:edit.redo'));
      await tester.pump();
      expect(c.document.node(sticky), isNotNull);

      c.select({sticky});
      c.run('edit.editText');
      await tester.pump();
      expect(_key('topbar:done'), findsOneWidget);
      expect(_key('topbar:insert'), findsNothing);
      await tester.tap(_key('topbar:done'));
      await tester.pump();
      expect(c.textEdit, isNull);
    });

    testWidgets('the overflow menu has profiles, pages and page settings', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      await tester.tap(_key('topbar:menu'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileSwitch), findsOneWidget);
      expect(find.text(l.pagesAndLayersLabel), findsOneWidget);
      final add = find.text(CommandUi.label(l, 'page.add'));
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(c.document.pages.length, 2);

      await tester.tap(_key('topbar:menu'));
      await tester.pumpAndSettle();
      final settings = _key('menu:pageSettings');
      await tester.ensureVisible(settings);
      await tester.pumpAndSettle();
      await tester.tap(settings);
      await tester.pumpAndSettle();
      expect(find.byType(PageSettings), findsOneWidget);
    });
  });

  group('text controls above the keyboard', () {
    testWidgets('replace the contextual bar on a phone while editing', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      addRect(c);
      await tester.pump();
      expect(_key('textbar'), findsNothing);
      c.run('edit.editText');
      await tester.pump();
      expect(_key('textbar'), findsOneWidget);
      expect(find.byType(ContextualBar), findsNothing);
      final bold = find.descendant(
        of: find.byType(TextEditBar),
        matching: find.byWidgetPredicate(
          (w) => w is ChromeButton && w.icon == CommandUi.icon('format.bold'),
        ),
      );
      await tester.tap(bold);
      await tester.pump();
      expect(c.commands['format.bold']!.isChecked!(c), isTrue);
    });

    testWidgets('sit on top of the keyboard', (tester) async {
      setSurface(tester, const Size(390, 844));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      addRect(c);
      c.run('edit.editText');
      await tester.pump();
      expect(tester.getRect(_key('textbar')).bottom, closeTo(844 - 300, 0.5));
    });

    testWidgets('stay out on a tablet', (tester) async {
      setSurface(tester, const Size(1024, 768));
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      addRect(c);
      c.run('edit.editText');
      await tester.pump();
      expect(_key('textbar'), findsNothing);
    });
  });

  group('sheets', () {
    testWidgets('report what they cover of the canvas, 0 when closed', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      final c = makeController();
      WorkspaceCanvasHooks? last;
      await tester.pumpWidget(_workspace(c, hooks: (h) => last = h));
      addRect(c);
      await tester.pump();
      expect(last!.obscuredBottom, 0);
      await tester.tap(_inBar(_key('bar:more')));
      await tester.pumpAndSettle();
      final canvas = tester.getRect(_key('fake-canvas'));
      final sheet = tester.getRect(find.byType(BoardSheet));
      final cardFinder = find
          .descendant(
            of: find.byType(BoardSheet),
            matching: find.byType(AnimatedContainer),
          )
          .first;
      final card = tester.getRect(cardFinder);
      expect(sheet.bottom, 844);
      expect(last!.obscuredBottom, closeTo(canvas.bottom - card.top, 1));
      expect(last!.obscuredBottom, greaterThan(100));

      await tester.drag(_key('sheet:handle'), const Offset(0, -500));
      await tester.pumpAndSettle();
      final full = tester.getRect(cardFinder);
      expect(full.top, lessThan(card.top));
      expect(last!.obscuredBottom, closeTo(canvas.bottom - full.top, 1));

      expect(overflowingFlexes(tester), isEmpty);

      await tester.tap(_key('sheet:handle'));
      await tester.pumpAndSettle();
      expect(tester.getRect(cardFinder).top, closeTo(card.top, 1));
      await tester.fling(_key('sheet:handle'), const Offset(0, 300), 2000);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(BoardSheet), findsNothing);
      expect(last!.obscuredBottom, 0);
    });

    testWidgets('a drag down past a third closes a half sheet', (tester) async {
      setSurface(tester, const Size(390, 844));
      final c = makeController();
      await tester.pumpWidget(_workspace(c));
      addRect(c);
      await tester.pump();
      await tester.tap(_inBar(_key('bar:more')));
      await tester.pumpAndSettle();
      await tester.drag(_key('sheet:handle'), const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(find.byType(BoardSheet), findsNothing);
    });
  });

  group('quick insert', () {
    test('frequent shapes: most used first, then the profile defaults', () {
      final c = makeController();
      addRect(c);
      for (var i = 0; i < 3; i++) {
        c.insertShape('basic.ellipse', center: Vec2(100.0 * i, 500));
      }
      final ids = frequentShapeIds(c);
      expect(ids.length, 8);
      expect(ids.take(2), ['basic.ellipse', 'basic.rect']);
      expect(ids.toSet().length, ids.length);
    });

    for (final viaHook in [false, true]) {
      final how = viaHook ? 'through the hook' : 'from the request stream';
      testWidgets('answers a request $how: insert, then cancel', (
        tester,
      ) async {
        setSurface(tester, const Size(390, 844));
        final c = makeController();
        WorkspaceCanvasHooks? hooks;
        await tester.pumpWidget(
          viaHook
              ? _workspace(c, hooks: (h) => hooks = h)
              : host(
                  BoardWorkspace(
                    controller: c,
                    canvas: const FakeCanvas(),
                    initialDensity: BoardDensity.touch,
                  ),
                ),
        );
        Future<void> request(Vec2 page) async {
          c.requestQuickInsert(
            screenPosition: c.camera.toScreen(page),
            pagePosition: page,
          );
          if (viaHook) hooks!.onQuickInsert(c.pendingQuickInsert!);
          await tester.pumpAndSettle();
          expect(find.byType(QuickInsertPicker), findsOneWidget);
        }

        await request(const Vec2(150, 200));
        await tester.tap(_key('quick:basic.rect'));
        await tester.pumpAndSettle();
        expect(find.byType(QuickInsertPicker), findsNothing);
        expect(c.pendingQuickInsert, isNull);
        final id = c.selection.single!;
        final b = c.scene.boundsOfAll({id})!;
        expect((b.left + b.right) / 2, closeTo(150, 1));

        final before = c.document.allNodes.whereType<ShapeNode>().length;
        await request(const Vec2(300, 200));
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.byType(QuickInsertPicker), findsNothing);
        expect(c.pendingQuickInsert, isNull);
        expect(c.document.allNodes.whereType<ShapeNode>().length, before);
      });
    }
  });

  testWidgets('touch zoom menu offers 50, 100 and 200 %', (tester) async {
    setSurface(tester, const Size(1024, 768));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    for (final (label, zoom) in [
      (l.cmd_view_zoomTo50, 0.5),
      (l.cmd_view_zoomTo200, 2.0),
      (l.cmd_view_actualSize, 1.0),
    ]) {
      await tester.tap(find.textContaining('%').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(c.camera.zoom, closeTo(zoom, 1e-9));
    }
  });

  testWidgets('the menu of saved pens switches drawing with a finger', (
    tester,
  ) async {
    setSurface(tester, const Size(1024, 768));
    final c = makeController();
    await tester.pumpWidget(_workspace(c));
    c.setTool('pen');
    await tester.pump();
    expect(c.settings.fingerDraws, isTrue);
    await tester.tap(_key('pen:saved'));
    await tester.pumpAndSettle();
    expect(tester.widget<MenuRow>(_key('pen:fingerDraws')).checked, isTrue);
    await tester.tap(_key('pen:fingerDraws'));
    await tester.pumpAndSettle();
    expect(c.settings.fingerDraws, isFalse);
    expect(tester.widget<MenuRow>(_key('pen:fingerDraws')).checked, isFalse);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_workspace(c, density: BoardDensity.mouse));
    await tester.pump();
    await tester.tap(_key('pen:saved'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(_key('pen:save'), findsOneWidget);
    expect(_key('pen:fingerDraws'), findsNothing);
  });
}
