import 'dart:async';

import 'package:board_app/platform/pencil_channel.dart';
import 'package:board_core/board_core.dart' show InkBrush;
import 'package:board_editor/board_editor.dart' show StylusAction;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

Future<void> _pencil(WidgetTester tester, String preference) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    pencilChannel.name,
    const StringCodec().encodeMessage(preference),
    (_) {},
  );
  await frames(tester, 12);
}

void main() {
  test('each preference of the system is what it says', () {
    expect(stylusActionOf('switchEraser'), StylusAction.swapEraser);
    expect(stylusActionOf('switchPrevious'), StylusAction.lastTool);
    for (final shows in [
      'showColorPalette',
      'showInkAttributes',
      'showContextualPalette',
    ]) {
      expect(stylusActionOf(shows), StylusAction.palette);
    }
    for (final nothing in ['ignore', 'runSystemShortcut', '', null]) {
      expect(stylusActionOf(nothing), isNull);
    }
  });

  testWidgets(
    'the pencil changes to the eraser and back, or to the last tool',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final shell = await pumpApp(tester, await memoryServices(), width: 1024);
      final c = shell.newDocument().controller;
      await frames(tester, 12);
      c.setTool('pen', args: {'brush': InkBrush.marker.id});
      await _pencil(tester, 'switchEraser');
      expect(c.toolId, 'eraser');
      await _pencil(tester, 'switchEraser');
      expect(c.toolId, 'pen');
      expect(c.toolArgs['brush'], InkBrush.marker.id);

      c.setTool('hand');
      await _pencil(tester, 'switchPrevious');
      expect(c.toolId, 'pen');
      await _pencil(tester, 'switchPrevious');
      expect(c.toolId, 'hand');

      await _pencil(tester, 'ignore');
      expect(c.toolId, 'hand');
    },
  );

  testWidgets(
    'the pencil opens the colours and closes them',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final shell = await pumpApp(tester, await memoryServices(), width: 1024);
      final c = shell.newDocument().controller;
      await frames(tester, 12);
      await _pencil(tester, 'showContextualPalette');
      expect(c.toolId, 'pen');
      expect(find.byType(InkColorPanel), findsOneWidget);
      await _pencil(tester, 'showContextualPalette');
      expect(find.byType(InkColorPanel), findsNothing);
    },
  );

  testWidgets(
    'only the document in front obeys, and none does under a dialog',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final shell = await pumpApp(tester, await memoryServices(), width: 1024);
      final behind = shell.newDocument().controller;
      await frames(tester, 12);
      behind.setTool('pen');
      final front = shell.newDocument().controller;
      await frames(tester, 12);
      front.setTool('pen');
      await _pencil(tester, 'switchEraser');
      expect(front.toolId, 'eraser');
      expect(behind.toolId, 'pen');

      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      await _pencil(tester, 'switchEraser');
      expect(front.toolId, 'eraser');
      await _pencil(tester, 'showColorPalette');
      expect(front.toolId, 'eraser');
      expect(find.byType(InkColorPanel), findsNothing);
    },
  );
}
