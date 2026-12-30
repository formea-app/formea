import 'package:board_app/platform/screen_awake.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

const _touch = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
});

List<Object?> _watch(WidgetTester tester) {
  final said = <Object?>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockDecodedMessageHandler<Object?>(awakeChannel, (on) async {
    said.add(on);
    return null;
  });
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<Object?>(awakeChannel, null),
  );
  return said;
}

Future<ShellController> _open(WidgetTester tester, BoardProfile profile) async {
  final shell = await pumpApp(tester, await memoryServices(), width: 1024);
  shell.newDocument(profile: profile);
  await frames(tester, 12);
  return shell;
}

void main() {
  testWidgets('a board opens with the pen on touch', variant: _touch, (
    tester,
  ) async {
    final shell = await _open(tester, BoardProfile.board);
    expect(shell.active!.controller.toolId, 'pen');
  });

  testWidgets(
    'a diagram opens to move things, and so does a board with a mouse',
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
    (tester) async {
      final mouse = debugDefaultTargetPlatformOverride == TargetPlatform.macOS;
      final shell = await _open(
        tester,
        mouse ? BoardProfile.board : BoardProfile.diagram,
      );
      expect(shell.active!.controller.toolId, 'select');
    },
  );

  testWidgets(
    'the screen stays on with the pen or the eraser and not without',
    variant: _touch,
    (tester) async {
      final said = _watch(tester);
      final shell = await _open(tester, BoardProfile.notebook);
      final c = shell.active!.controller;
      expect(said, [true]);
      c.setTool('eraser');
      await tester.pump();
      expect(said, [true]);
      c.setTool('select');
      await tester.pump();
      expect(said, [true, false]);
      c.setTool('pen');
      await tester.pump();
      shell.activate(null);
      await frames(tester, 12);
      expect(said, [true, false, true, false]);
    },
  );

  testWidgets('a tablet left on the desk goes to sleep', variant: _touch, (
    tester,
  ) async {
    final said = _watch(tester);
    final shell = await _open(tester, BoardProfile.notebook);
    final c = shell.active!.controller;
    await tester.pump(screenAwakeFor - const Duration(minutes: 1));
    c.zoomTo(c.camera.zoom * 1.1);
    await tester.pump(const Duration(minutes: 2));
    expect(said, [true]);
    await tester.pump(screenAwakeFor);
    expect(said, [true, false]);
    c.zoomTo(c.camera.zoom * 1.1);
    await tester.pump();
    expect(said, [true, false, true]);
  });

  testWidgets(
    'a computer is not told anything',
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (tester) async {
      final said = _watch(tester);
      await _open(tester, BoardProfile.notebook);
      expect(said, isEmpty);
    },
  );
}
