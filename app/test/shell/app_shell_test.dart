import 'dart:async';

import 'package:board_app/shell/command_ids.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';

void main() {
  for (final width in testWidths) {
    for (final language in testLanguages) {
      testWidgets('lays out without overflow: ${width.toInt()} px, $language', (
        tester,
      ) async {
        final services = await memoryServices();
        final shell = await pumpApp(
          tester,
          services,
          width: width,
          language: language,
        );
        final first = shell.newDocument(profile: BoardProfile.board);
        first.rename('A document with a rather long title to ellipsise');
        shell.newDocument(profile: BoardProfile.diagram);
        await frames(tester);
        expect(tester.takeException(), isNull);
        expect(overflowingFlexes(tester), isEmpty);
        final compact = width < 700;
        expect(find.byKey(const ValueKey('shell:menu')), findsNothing);
        expect(find.byKey(const ValueKey('shell:menubar')), findsNothing);
        expect(
          find.byKey(const ValueKey('workspace:back')),
          compact ? findsOneWidget : findsNothing,
        );
        expect(
          find.byKey(const ValueKey('tab:home')),
          compact ? findsNothing : findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('workspace:actions')));
        await frames(tester, 8);
        expect(find.byKey(const ValueKey('document:file.save')), findsOne);
        expect(overflowingFlexes(tester), isEmpty);
        await tester.tapAt(const Offset(4, 400));
        await frames(tester, 8);
        await tester.tap(
          find.byKey(ValueKey(compact ? 'workspace:back' : 'tab:home')),
        );
        await frames(tester, 8);
        expect(shell.active, isNull);
        expect(overflowingFlexes(tester), isEmpty);
        for (final menu in ['home:new', 'home:more']) {
          await tester.tap(find.byKey(ValueKey(menu)));
          await frames(tester, 8);
          expect(tester.takeException(), isNull);
          expect(overflowingFlexes(tester), isEmpty);
          await tester.tapAt(const Offset(4, 400));
          await frames(tester, 8);
        }
      });
    }
  }

  for (final width in [800.0, 1400.0]) {
    testWidgets(
      'with a mouse, a glass menu bar runs commands: ${width.toInt()} px',
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
      (tester) async {
        final services = await memoryServices();
        final shell = await pumpApp(tester, services, width: width);
        expect(find.byKey(const ValueKey('shell:menubar')), findsOneWidget);
        expect(find.byKey(const ValueKey('shell:menu')), findsNothing);
        await tester.tap(find.text('File'));
        await frames(tester);
        await tester.tap(find.text('New'));
        await frames(tester);
        await tester.tap(find.byKey(const ValueKey('menu:file.new:diagram')));
        await frames(tester);
        expect(shell.active!.document.root.profile, BoardProfile.diagram);
        expect(find.byKey(const ValueKey('workspace:title')), findsOneWidget);
        expect(find.byKey(const ValueKey('tab:home')), findsOneWidget);
        expect(
          find.byKey(ValueKey('tab:${shell.active!.source.key}')),
          findsOneWidget,
        );
        expect(overflowingFlexes(tester), isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('system back steps out of a document, never out of the app', (
    tester,
  ) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 390);
    final session = shell.newDocument(profile: BoardProfile.board);
    await frames(tester);
    final c = session.controller;
    c.insertShape('basic.rect');
    await frames(tester);
    expect(c.selection.isEmpty, isFalse);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await frames(tester);
    expect(c.selection.isEmpty, isTrue);
    expect(shell.active, same(session));

    await tester.binding.handlePopRoute();
    await frames(tester, 8);
    expect(shell.active, isNull);
    expect(shell.sessions, contains(session));
  });

  testWidgets(
    'on a phone the text controls sit on the keyboard, not over the text',
    (tester) async {
      final services = await memoryServices();
      final shell = await pumpApp(tester, services, width: 390);
      final session = shell.newDocument(profile: BoardProfile.board);
      await frames(tester);
      final c = session.controller;
      c.insertShape('basic.rect');
      c.beginTextEdit(c.selection.ids.single);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await frames(tester, 8);

      final bar = tester.getRect(find.byKey(const ValueKey('textbar')));
      expect(bar.bottom, closeTo(760 - 300, 16));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('the file chords work from the home screen', (tester) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 1400);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await frames(tester);
    expect(shell.active, isNotNull);
    expect(shell.canRun(ShellCommand.save), isTrue);
  });

  testWidgets('the Delete key says what went with a container', (tester) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 1400);
    final c = shell.newDocument(profile: BoardProfile.diagram).controller;
    await frames(tester);
    final zone = c.insertShape(
      'net.zone',
      center: const Vec2(300, 300),
      w: 300,
      h: 200,
    );
    c.insertShape('basic.rect', center: const Vec2(300, 300), w: 60, h: 40);
    await tester.tapAt(tester.getCenter(find.byType(BoardView)));
    c.select([zone]);
    await frames(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await frames(tester);
    expect(c.document.contains(zone), isFalse);
    expect(find.text('2 elements deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await frames(tester);
    expect(c.document.childrenOf(zone), hasLength(1));
  });

  testWidgets('a failed save shows a banner that offers to retry', (
    tester,
  ) async {
    final fs = MemoryStorageFs();
    final services = await memoryServices(fs: fs);
    final shell = await pumpApp(tester, services, width: 800);
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await frames(tester);
    s.controller.insertShape('basic.rect');
    fs.failure = StateError('disk full');
    unawaited(shell.save(s));
    await frames(tester);
    expect(find.byKey(const ValueKey('workspace:saveFailed')), findsOneWidget);
    expect(overflowingFlexes(tester), isEmpty);

    fs.failure = null;
    await tester.tap(find.byKey(const ValueKey('banner:retry')));
    await frames(tester);
    expect(s.isDirty, isFalse);
    expect(find.byKey(const ValueKey('workspace:saveFailed')), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });
}
