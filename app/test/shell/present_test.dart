import 'dart:math' as math;

import 'package:board_app/app/boards_app.dart';
import 'package:board_app/plan/plan.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/platform/screen_awake.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/shell/command_ids.dart';
import 'package:board_app/shell/notices.dart';
import 'package:board_app/shell/shell_bar.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/storage/document_source.dart';
import 'package:board_app/storage/document_versions.dart';
import 'package:board_app/sync/cloud_sync.dart';
import 'package:board_app/templates/templates.dart';
import 'package:board_core/board_core.dart' hide RichText;
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart' show BoardView;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart' show frames;
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/preview.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

const _phone320 = Size(320, 568);
const _phone390 = Size(390, 844);
const _phoneSide = Size(844, 390);
const _tablet = Size(820, 1180);
const _desktop = Size(1440, 900);

const _ios = TargetPlatformVariant({TargetPlatform.iOS});
const _mac = TargetPlatformVariant({TargetPlatform.macOS});

void main() {
  late GlobalKey boundary;

  Future<ShellController> open(
    WidgetTester tester,
    Size size, {
    String language = 'en',
    bool dark = false,
    ManualClock? clock,
    bool fonts = false,
  }) async {
    setPreviewWindow(tester, size, phone: size.shortestSide < 600);
    final account = FakeCloud().account();
    await account.restore();
    final services = await memoryServices(
      clock: clock,
      cloud: account,
      cloudCopy: true,
      plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
    );
    await services.settings.update(
      (s) => s.copyWith(
        languageCode: (value: language),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      ),
    );
    if (fonts || size == _phone320) await tester.runAsync(loadAppFonts);
    final shell = ShellController(services);
    addTearDown(shell.dispose);
    boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: BoardsApp(services: services, shell: shell),
      ),
    );
    await frames(tester, 12);
    return shell;
  }

  EditorController filled(ShellController shell, BoardProfile profile) {
    final template = switch (profile) {
      BoardProfile.diagram => 'flowchart',
      BoardProfile.board => 'brainstorm',
      _ => null,
    };
    final c = shell
        .newDocument(
          profile: profile,
          template: template == null
              ? null
              : documentTemplates.firstWhere((t) => t.id == template),
        )
        .controller;
    if (template == null) {
      c.insertShape('basic.rect', center: const Vec2(200, 150));
    }
    return c;
  }

  void expectOnlyThePage(WidgetTester tester, {bool showAll = true}) {
    expect(find.byType(ShellBar), findsNothing);
    expect(find.byType(WorkspaceTopBar), findsNothing);
    expect(find.byType(ToolDock), findsNothing);
    expect(find.byType(ZoomPill), findsNothing);
    expect(find.byType(ViewToggles), findsNothing);
    expect(find.byType(LibraryPanel), findsNothing);
    expect(find.byType(InspectorPanel), findsNothing);
    expect(find.byType(PagePill), findsNothing);
    expect(find.byType(PageTabs), findsNothing);
    expect(find.textContaining('Formea+'), findsNothing);
    for (final k in ['workspace:plus', 'workspace:ai', 'workspace:share']) {
      expect(_key(k), findsNothing, reason: k);
    }
    for (final k in [
      'pen',
      'eraser',
      'colors',
      'undo',
      if (showAll) 'showAll',
      'feedback',
      'leave',
    ]) {
      expect(_key('present:$k').hitTestable(), findsOneWidget, reason: k);
    }
  }

  final windows = {
    'phone320': _phone320,
    'phone390': _phone390,
    'phone_side': _phoneSide,
    'tablet': _tablet,
    'desktop': _desktop,
  };

  for (final MapEntry(key: where, value: size) in windows.entries) {
    for (final profile in BoardProfile.values) {
      testWidgets(
        'from the menu of the document: ${profile.name} on $where',
        variant: size == _desktop ? _mac : _ios,
        (tester) async {
          final shell = await open(tester, size);
          filled(shell, profile);
          await frames(tester, 12);
          await tester.tap(_key('workspace:actions'));
          await frames(tester, 12);
          await tester.tap(_key('document:present'));
          await frames(tester, 12);
          expect(shell.isPresenting, isTrue);
          expectOnlyThePage(tester);
          await tester.tap(_key('present:leave'));
          await frames(tester, 12);
          expect(shell.isPresenting, isFalse);
          expect(find.byType(PresentBar), findsNothing);
          expect(find.byType(ToolDock), findsOneWidget);
          expect(_key('workspace:feedback'), findsOneWidget);
          expect(_key('workspace:plus'), findsOneWidget);
          expect(_key('workspace:ai'), findsOneWidget);
        },
      );
    }
  }

  testWidgets('everything is back as it was', variant: _mac, (tester) async {
    final shell = await open(tester, _desktop);
    final c = filled(shell, BoardProfile.diagram);
    await frames(tester, 12);
    c
      ..setTool('pen', args: const {'color': '#E03131'})
      ..setTool('select');
    final some = c.document.allNodes.whereType<ShapeNode>().first.id;
    c
      ..select([some])
      ..camera = const Camera(origin: Vec2(40, 30), zoom: 0.8);
    await frames(tester, 12);
    final ink = c.settings.ink;
    final insets = c.stripInsets;
    final rects = {
      for (final t in [WorkspaceTopBar, ToolDock, LibraryPanel, InspectorPanel])
        t: tester.getRect(find.byType(t)),
    };
    final library = tester.element(find.byType(LibraryPanel));

    const mouse = PointerDeviceKind.mouse;
    shell.present(shell.active!);
    await frames(tester, 12);
    expect(c.toolId, 'pen');
    expect(c.selection.isEmpty, isTrue);
    await tester.tap(_key('present:colors'), kind: mouse);
    await frames(tester, 12);
    await tester.tap(
      find
          .descendant(
            of: find.byType(InkColorPanel),
            matching: find.byType(SwatchDot),
          )
          .at(1),
      kind: mouse,
    );
    await frames(tester, 12);
    expect(c.toolId, 'pen');
    await tester.tap(_key('present:showAll'), kind: mouse);
    await frames(tester, 12);
    expect(c.camera, isNot(const Camera(origin: Vec2(40, 30), zoom: 0.8)));
    await tester.tap(_key('present:leave'), kind: mouse);
    await frames(tester, 12);

    expect(c.toolId, 'select');
    expect(c.selection.ids, [some]);
    expect(c.settings.ink.brushes, ink.brushes);
    expect(c.camera, const Camera(origin: Vec2(40, 30), zoom: 0.8));
    expect(c.stripInsets, insets);
    for (final MapEntry(:key, :value) in rects.entries) {
      expect(tester.getRect(find.byType(key)), value, reason: '$key');
    }
    expect(tester.element(find.byType(LibraryPanel)), same(library));
  });

  testWidgets('the sheet of a notebook is where it was', variant: _ios, (
    tester,
  ) async {
    for (final size in [_phone390, _tablet]) {
      final shell = await open(tester, size);
      final c = filled(shell, BoardProfile.notebook);
      await frames(tester, 12);
      c.camera = c.camera.panBy(const Vec2(0, -180));
      await frames(tester, 12);
      final (camera, insets) = (c.camera, c.stripInsets);
      shell.present(shell.active!);
      await frames(tester, 12);
      expect(c.stripInsets.top, lessThan(insets.top));
      expect(c.stripInsets.bottom, greaterThan(40));
      await tester.tap(_key('present:showAll'));
      await frames(tester, 12);
      await tester.tap(_key('present:leave'));
      await frames(tester, 12);
      expect(c.stripInsets, insets);
      expect(c.camera, camera, reason: '$size');
    }
  });

  testWidgets(
    'the pen in the hand offers pen, highlighter, three widths and the hand',
    variant: _ios,
    (tester) async {
      for (final size in [_phone320, _tablet]) {
        final shell = await open(tester, size);
        final c = filled(shell, BoardProfile.notebook);
        final ink = c.settings.ink;
        shell.present(shell.active!);
        await frames(tester, 12);
        expect(c.toolId, 'pen');

        Future<void> choose(String key) async {
          await tester.tap(_key('present:pen'));
          await frames(tester, 12);
          expect(find.byType(InkSizeChoice), findsNWidgets(3));
          final bar = tester.getRect(find.byType(PresentBar));
          final choice = tester.getRect(_key(key));
          expect(choice.bottom, lessThanOrEqualTo(bar.top), reason: '$size');
          expect(choice.left, greaterThanOrEqualTo(0));
          expect(choice.right, lessThanOrEqualTo(size.width));
          await tester.tap(_key(key));
          await frames(tester, 12);
          expect(find.byType(InkSizeChoice), findsNothing);
        }

        await choose('present:brush:highlighter');
        expect(armedInk(c).brush, InkBrush.highlighter);
        await choose('pen:size:22.0');
        expect(armedInk(c).size, 22);
        await choose('present:brush:pen');
        expect(armedInk(c).brush, InkBrush.pen);
        await choose('pen:size:8.0');
        expect(armedInk(c).size, 8);
        expect(c.toolId, 'pen');
        await choose('present:hand');
        expect(c.toolId, 'hand');
        await tester.tap(_key('present:pen'));
        await frames(tester, 12);
        expect(c.toolId, 'pen');
        expect(find.byType(InkSizeChoice), findsNothing);
        await tester.tap(_key('present:leave'));
        await frames(tester, 12);
        expect(c.settings.ink.brushes, ink.brushes);
        expect(c.settings.ink.brush, ink.brush);
      }
    },
  );

  testWidgets('a notebook offers no new sheet meanwhile', variant: _ios, (
    tester,
  ) async {
    final shell = await open(tester, _phone390);
    final c = filled(shell, BoardProfile.notebook);
    void toTheEnd() => c.camera = c.camera.panBy(const Vec2(0, -99999));
    Offset plus() {
      final strip = c.strip!;
      final at = c.camera.toScreen(
        strip.addZone.center - strip.entryOf(c.pageId)!.origin,
      );
      return tester.getTopLeft(find.byType(BoardView)) + Offset(at.x, at.y);
    }

    await frames(tester, 12);
    toTheEnd();
    await frames(tester, 12);
    expect(c.addZoneShown, 1);
    shell.present(shell.active!);
    await frames(tester, 12);
    toTheEnd();
    await frames(tester, 12);
    expect(c.addZoneShown, 0);
    await tester.tapAt(plus());
    await frames(tester, 12);
    expect(c.pageCount, 1);
    await tester.tap(_key('present:leave'));
    await frames(tester, 12);
    toTheEnd();
    await frames(tester, 12);
    expect(c.addZoneShown, 1);
    await tester.tapAt(plus());
    await frames(tester, 12);
    expect(c.pageCount, 2);
  });

  testWidgets(
    'the eraser in the hand is put down with its button',
    variant: _ios,
    (tester) async {
      final shell = await open(tester, _phone390);
      final c = filled(shell, BoardProfile.board);
      shell.present(shell.active!);
      await frames(tester, 12);
      await tester.tap(_key('present:eraser'));
      expect(c.toolId, 'eraser');
      await tester.tap(_key('present:eraser'));
      expect(c.toolId, 'hand');
      c.run('tool.select');
      c.run('edit.selectAll');
      await frames(tester);
      expect(c.toolId, 'hand');
      expect(c.selection.isEmpty, isTrue);
      await tester.tap(_key('present:pen'));
      await frames(tester);
      final before = c.document.allNodes.length;
      await tester.dragFrom(const Offset(120, 300), const Offset(120, 40));
      await frames(tester, 12);
      expect(c.document.allNodes.length, before + 1);
      await tester.tap(_key('present:undo'));
      await frames(tester);
      expect(c.document.allNodes.length, before);
    },
  );

  testWidgets('"Show all" keeps the drawing clear of the bar', variant: _ios, (
    tester,
  ) async {
    for (final size in [_phone320, _phoneSide]) {
      final shell = await open(tester, size);
      final c = filled(shell, BoardProfile.diagram);
      shell.present(shell.active!);
      await frames(tester, 12);
      await tester.tap(_key('present:showAll'));
      await frames(tester, 12);
      final bounds = c.scene.boundsOfAll([
        for (final n in c.document.allNodes.whereType<ShapeNode>()) n.id,
      ])!;
      final low = c.camera.toScreen(Vec2(0, bounds.bottom)).y;
      final canvas = tester.getTopLeft(find.byType(BoardView)).dy;
      expect(
        canvas + low,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(PresentBar)).dy),
        reason: '$size',
      );
    }
  });

  testWidgets('Escape leaves, but first closes the colours', variant: _mac, (
    tester,
  ) async {
    final shell = await open(tester, _desktop);
    final c = filled(shell, BoardProfile.diagram);
    final some = c.document.allNodes.whereType<ShapeNode>().first.id;
    c.select([some]);
    shell.present(shell.active!);
    await frames(tester, 12);
    await tester.tap(_key('present:colors'));
    await frames(tester, 12);
    expect(find.byType(InkColorPanel), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await frames(tester, 12);
    expect(find.byType(InkColorPanel), findsNothing);
    expect(shell.isPresenting, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await frames(tester, 12);
    expect(shell.isPresenting, isFalse);
    expect(c.selection.ids, [some]);
  });

  testWidgets('several pages: the bar and a remote turn them', variant: _ios, (
    tester,
  ) async {
    for (final size in [_phone320, _tablet]) {
      final shell = await open(tester, size);
      final c = filled(shell, BoardProfile.diagram)..run('page.add');
      final first = c.document.pages.first.id;
      c.pageId = first;
      shell.present(shell.active!);
      await frames(tester, 12);
      final narrow = size == _phone320;
      expectOnlyThePage(tester, showAll: !narrow);
      expect(find.text('1 / 2'), findsOneWidget);
      await tester.tap(_key('present:next'));
      await frames(tester, 12);
      expect(c.pageIndex, 1);
      expect(find.text('2 / 2'), findsOneWidget);
      await tester.tap(_key('present:next'));
      await frames(tester, 12);
      expect(c.pageIndex, 1);
      Future<void> list(String key) async {
        await tester.tap(_key('present:page'));
        await frames(tester, 12);
        expect(_key('present:page:1').hitTestable(), findsOneWidget);
        await tester.tap(_key(key));
        await frames(tester, 12);
        expect(_key('present:page:1'), findsNothing);
      }

      await list('present:page:0');
      expect(c.pageIndex, 0);
      await list('present:page:1');
      if (narrow) {
        await list('present:previous');
      } else {
        await tester.tap(_key('present:previous'));
        await frames(tester, 12);
      }
      expect(c.pageIndex, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await frames(tester, 12);
      expect(c.pageIndex, 1);
      await tester.tap(_key('present:leave'));
      await frames(tester, 12);
      expect(c.pageIndex, 1);
    }
  });

  testWidgets('the sheets of a notebook are turned too', variant: _ios, (
    tester,
  ) async {
    final shell = await open(tester, _phone390);
    final c = filled(shell, BoardProfile.notebook);
    await frames(tester, 12);
    for (var i = 0; i < 2; i++) {
      c.run('page.add');
      await frames(tester, 12);
    }
    c.run('page.goTo', 0);
    await frames(tester, 12);
    shell.present(shell.active!);
    await frames(tester, 12);
    expect(find.text('1 / 3'), findsOneWidget);
    await tester.tap(_key('present:next'));
    await frames(tester, 12);
    expect(c.pageIndex, 1);
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets(
    'the pointer writes nothing, and redo brings back what undo took',
    variant: _ios,
    (tester) async {
      for (final size in [_phone320, _phone390, _tablet]) {
        final shell = await open(tester, size);
        final c = filled(shell, BoardProfile.board);
        shell.present(shell.active!);
        await frames(tester, 12);
        final before = c.document.allNodes.length;
        Future<void> line() => tester.dragFrom(
          Offset(size.width / 2, size.height / 2),
          const Offset(60, -120),
        );

        Future<void> press(String key) async {
          if (_key(key).evaluate().isEmpty) {
            await tester.tap(_key('present:pen'));
            await frames(tester, 12);
          }
          final button = tester.getRect(_key(key));
          expect(button.left, greaterThanOrEqualTo(0), reason: '$size');
          expect(button.right, lessThanOrEqualTo(size.width), reason: '$size');
          await tester.tap(_key(key));
          await frames(tester, 12);
        }

        await press('present:pointer');
        expect(c.toolId, PointerTool.toolId, reason: '$size');
        await line();
        await tester.pump();
        expect(c.overlay.trails, isNotEmpty);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 2100));
        expect(c.overlay.trails, isEmpty);
        expect(c.document.allNodes.length, before);

        c.setTool('pen');
        await frames(tester);
        await line();
        await frames(tester);
        expect(c.document.allNodes.length, before + 1);
        await press('present:undo');
        expect(c.document.allNodes.length, before);
        await press('present:redo');
        expect(c.document.allNodes.length, before + 1, reason: '$size');
        shell.stopPresenting();
        await frames(tester, 12);
      }
    },
  );

  group('leaving after writing', () {
    late ShellController shell;
    late EditorController c;
    late int before;

    Future<void> write(WidgetTester tester) async {
      shell = await open(tester, _phone390);
      c = filled(shell, BoardProfile.diagram);
      await frames(tester, 12);
      expect(await tester.runAsync(shell.active!.save), isTrue);
      before = c.document.allNodes.length;
      shell.present(shell.active!);
      await frames(tester, 12);
      await tester.dragFrom(const Offset(120, 400), const Offset(120, 40));
      await frames(tester, 12);
      expect(c.document.allNodes.length, before + 1);
      await tester.tap(_key('present:leave'));
      await frames(tester, 12);
      expect(shell.isPresenting, isTrue);
      expect(find.text('Keep what you wrote?'), findsOneWidget);
    }

    Future<List<DocumentVersion>> versions(WidgetTester tester) async {
      final source = shell.active!.source as LibrarySource;
      return (await tester.runAsync(
        () => shell.services.library.versionsOf(source.id),
      ))!;
    }

    testWidgets('"Keep" leaves it in the document', variant: _ios, (
      tester,
    ) async {
      await write(tester);
      await tester.tap(find.text('Keep'));
      await frames(tester, 12);
      expect(shell.isPresenting, isFalse);
      expect(c.document.allNodes.length, before + 1);
    });

    testWidgets('"Discard" takes it out and keeps it as a version', (
      tester,
    ) async {
      await write(tester);
      const theirs = NodeId('theirs');
      final layer = c.document.childrenOf(c.pageId).first.id;
      c.document.apply(
        Transaction([
          CreateOp(
            theirs,
            NodeKind.shape,
            Props({
              K.parent: layer.value,
              K.order: 'zz',
              K.shape: 'basic.rect',
            }),
          ),
        ], origin: TxOrigin.remote),
      );
      await frames(tester);
      final had = (await versions(tester)).length;
      await tester.tap(find.text('Discard what I wrote'));
      for (var i = 0; i < 20 && shell.isPresenting; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await frames(tester, 2);
      }
      await frames(tester, 12);
      expect(shell.isPresenting, isFalse);
      expect(c.document.allNodes.whereType<InkNode>(), isEmpty);
      expect(c.document.node(theirs), isNotNull);
      final kept = await versions(tester);
      expect(kept.length, greaterThan(had));
      final source = shell.active!.source as LibrarySource;
      final file = await tester.runAsync(
        () => shell.services.library.readVersion(source.id, kept.first.at),
      );
      expect(file!.document.allNodes.whereType<InkNode>(), hasLength(1));
      c.run('edit.undo');
      expect(c.document.allNodes.whereType<InkNode>(), hasLength(1));
    }, variant: _ios);

    testWidgets('closing the question goes on presenting', variant: _ios, (
      tester,
    ) async {
      await write(tester);
      await tester.binding.handlePopRoute();
      await frames(tester, 12);
      expect(find.text('Keep what you wrote?'), findsNothing);
      expect(shell.isPresenting, isTrue);
      await tester.tap(_key('present:undo'));
      await tester.tap(_key('present:leave'));
      await frames(tester, 12);
      expect(shell.isPresenting, isFalse);
    });
  });

  testWidgets('no sheet and no offer to pay', variant: _mac, (tester) async {
    final shell = await open(tester, _desktop);
    filled(shell, BoardProfile.diagram);
    shell.present(shell.active!);
    await frames(tester, 12);
    for (final id in ShellCommand.all) {
      final leaves = {
        ShellCommand.present,
        ShellCommand.save,
        ShellCommand.close,
        ShellCommand.home,
        ShellCommand.showDocument,
      }.contains(id);
      expect(shell.canRun(id), leaves, reason: id);
      if (!leaves) shell.run(id);
    }
    expect(await shell.offerPlus!(PlusFeature.documentTemplates), isFalse);
    shell.notify(
      const CloudCopyNotice(CloudNotice(CloudNoticeKind.ownerNeedsPlus, 'x')),
    );
    await tester.tapAt(const Offset(700, 400), buttons: kSecondaryButton);
    await frames(tester, 12);
    expectOnlyThePage(tester);
    expect(find.byType(BoardNotice), findsNothing);
    expect(
      ModalRoute.of(tester.element(find.byType(PresentBar)))!.isCurrent,
      isTrue,
    );
    shell.stopPresenting();
    await frames(tester, 6);
    expect(find.byType(BoardNotice), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('it ends with the document, the app or a day', variant: _ios, (
    tester,
  ) async {
    final clock = ManualClock();
    final shell = await open(tester, _phone390, clock: clock);
    final c = filled(shell, BoardProfile.board);
    final session = shell.active!;
    void restarted() {
      shell
        ..activate(session)
        ..present(session);
      expect(shell.isPresenting, isTrue);
    }

    c.setTool('select');
    restarted();
    expect(c.toolId, 'pen');
    shell.activate(null);
    expect(shell.isPresenting, isFalse);
    expect(c.toolId, 'select');

    restarted();
    shell.newDocument();
    expect(shell.isPresenting, isFalse);

    restarted();
    await tester.pump();
    final binding = tester.binding;
    for (final (away, still) in [
      (const Duration(minutes: 3), true),
      (const Duration(hours: 14), false),
    ]) {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        binding.handleAppLifecycleStateChanged(s);
      }
      clock.advance(away);
      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        binding.handleAppLifecycleStateChanged(s);
      }
      await frames(tester);
      expect(shell.isPresenting, still, reason: '$away');
    }

    restarted();
    await shell.close(session);
    expect(shell.isPresenting, isFalse);
    await frames(tester, 12);
  });

  testWidgets(
    'the screen stays on all along',
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
    (tester) async {
      final said = <Object?>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockDecodedMessageHandler<Object?>(awakeChannel, (on) async {
        said.add(on);
        return null;
      });
      addTearDown(
        () =>
            messenger.setMockDecodedMessageHandler<Object?>(awakeChannel, null),
      );
      final shell = await open(tester, _tablet);
      filled(shell, BoardProfile.diagram);
      await frames(tester, 12);
      expect(said, isEmpty);
      shell.present(shell.active!);
      await frames(tester);
      expect(said, [true]);
      await tester.pump(const Duration(hours: 2));
      expect(said, [true]);
      shell.stopPresenting();
      await frames(tester);
      expect(said, [true, false]);
    },
  );

  final shots = [
    ('phone320', _phone320, 'es', false, BoardProfile.diagram),
    ('phone320', _phone320, 'de', true, BoardProfile.notebook),
    ('phone390', _phone390, 'en', false, BoardProfile.board),
    ('phone390', _phone390, 'es', true, BoardProfile.diagram),
    ('phone_side', _phoneSide, 'es', false, BoardProfile.diagram),
    ('phone_side', _phoneSide, 'en', true, BoardProfile.notebook),
    ('tablet', _tablet, 'es', false, BoardProfile.notebook),
    ('tablet', _tablet, 'en', true, BoardProfile.board),
    ('desktop', _desktop, 'es', false, BoardProfile.diagram),
    ('desktop', _desktop, 'en', true, BoardProfile.board),
  ];
  for (final (where, size, language, dark, profile) in shots) {
    final name = 'present_${where}_${dark ? 'dark' : 'light'}_$language';
    testWidgets(
      'pictures: $name',
      skip: previewDir == null,
      variant: size == _desktop ? _mac : _ios,
      (tester) async {
        final shell = await open(
          tester,
          size,
          language: language,
          dark: dark,
          fonts: true,
        );
        final c = filled(shell, profile);
        await frames(tester, 20);
        if (size == _phone320) {
          await tester.tap(_key('workspace:actions'));
          await frames(tester, 20);
          await writeShot(tester, boundary, '${name}_menu');
          await tester.tap(_key('document:present'));
        } else {
          shell.present(shell.active!);
        }
        await frames(tester, 20);
        await tester.tap(_key('present:showAll'));
        c.setTool('pen', args: const {'color': '#E03131'});
        await frames(tester, 20);
        await writeShot(tester, boundary, name);
        final (at, camera) = (c.pageId, c.camera);
        for (var i = 0; i < 2; i++) {
          c.run('page.add');
          await frames(tester, 20);
        }
        c.run('page.goTo', 0);
        await frames(tester, 20);
        c
          ..camera = camera
          ..setTool(PointerTool.toolId);
        await frames(tester, 20);
        final from = Offset(size.width * 0.3, size.height * 0.45);
        final hand = await tester.startGesture(from);
        for (var i = 1; i <= 24; i++) {
          await hand.moveTo(
            from +
                Offset(
                  size.width * 0.4 * i / 24,
                  30 * math.sin(i / 24 * 2 * math.pi),
                ),
            timeStamp: Duration(milliseconds: 40 * i),
          );
          await tester.pump(const Duration(milliseconds: 40));
        }
        await hand.up();
        await writeShot(tester, boundary, '${name}_pointer');
        await frames(tester, 80);
        await tester.tap(_key('present:page'));
        await frames(tester, 20);
        await writeShot(tester, boundary, '${name}_pages');
        await tester.tapAt(const Offset(5, 5));
        await frames(tester, 20);
        c
          ..pageId = at
          ..setTool('pen');
        await frames(tester, 20);
        await tester.tap(_key('present:pen'));
        await frames(tester, 20);
        await writeShot(tester, boundary, '${name}_pens');
        await tester.tapAt(const Offset(5, 5));
        await frames(tester, 20);
        await tester.tap(_key('present:colors'));
        await frames(tester, 20);
        await writeShot(tester, boundary, '${name}_colors');
        await tester.tapAt(const Offset(5, 5));
        await frames(tester, 20);
        await tester.drag(find.byType(BoardView), const Offset(60, 20));
        await frames(tester, 20);
        await tester.tap(_key('present:leave'));
        await frames(tester, 20);
        await writeShot(tester, boundary, '${name}_leave');
      },
    );
  }
}
