import 'dart:async';

import 'package:board_core/board_core.dart' show BoardProfile, Vec2;
import 'package:board_editor/board_editor.dart'
    show PointerInput, PointerKind, PointerPhase;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  testWidgets(
    'draw and hold has a switch in Settings, on, with a line that explains it',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final shell = await pumpApp(tester, await memoryServices(), width: 390);
      final doc = shell.newDocument();
      await frames(tester, 12);
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      await tester.scrollUntilVisible(
        _key('settings:hold'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await frames(tester, 4);
      expect(find.text('Draw and hold'), findsOneWidget);
      expect(
        find.text(
          'Hold still at the end of a stroke and a rough line or shape '
          'becomes a neat one.',
        ),
        findsOneWidget,
      );
      expect(doc.controller.settings.drawAndHold, isTrue);
      await tester.tap(_key('settings:hold'));
      await frames(tester, 6);
      expect(shell.services.settings.value.drawAndHold, isFalse);
      expect(doc.controller.settings.drawAndHold, isFalse);
      expect(shell.services.settings.value.penOnlyDrawing, isTrue);
      await tester.tap(_key('settings:hold'));
      await frames(tester, 6);
      expect(doc.controller.settings.drawAndHold, isTrue);

      await tester.scrollUntilVisible(
        _key('settings:rest'),
        -100,
        scrollable: find.byType(Scrollable).last,
      );
      await frames(tester, 4);
      expect(doc.controller.settings.restHand, isFalse);
      await tester.tap(_key('settings:rest'));
      await frames(tester, 6);
      expect(shell.services.settings.value.restHand, isTrue);
      expect(doc.controller.settings.restHand, isTrue);

      await tester.scrollUntilVisible(
        _key('settings:scribble'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await frames(tester, 4);
      expect(doc.controller.settings.scribbleErases, isTrue);
      await tester.tap(_key('settings:scribble'));
      await frames(tester, 6);
      expect(doc.controller.settings.scribbleErases, isFalse);
      expect(doc.controller.settings.drawAndHold, isTrue);
    },
  );

  testWidgets(
    'a hand on the screen during a stroke is offered to rest, once',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final shell = await pumpApp(tester, await memoryServices(), width: 390);
      final c = shell.newDocument(profile: BoardProfile.notebook).controller;
      await frames(tester, 12);
      c.setTool('pen');
      var t = 1000;
      void touch(PointerPhase phase, int pointer, double x, double y) =>
          c.pointer(
            PointerInput(
              pointer: pointer,
              phase: phase,
              position: Vec2(x, y),
              kind: PointerKind.touch,
              timeMs: t += 16,
            ),
          );
      void strokeWithHand() {
        touch(PointerPhase.down, 1, 100, 300);
        touch(PointerPhase.move, 1, 140, 300);
        touch(PointerPhase.down, 2, 200, 500);
        touch(PointerPhase.up, 1, 180, 300);
        touch(PointerPhase.up, 2, 200, 500);
      }

      const offer = 'Your hand can rest on the screen while you write.';
      strokeWithHand();
      await frames(tester, 12);
      expect(find.text(offer), findsOneWidget);
      expect(shell.services.settings.value.restHandOffered, isTrue);
      await tester.tap(find.text('Turn on'));
      await frames(tester, 30);
      expect(shell.services.settings.value.restHand, isTrue);
      expect(c.settings.restHand, isTrue);
      expect(
        find.text('To move the page, choose Select first.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 6));
      await frames(tester, 30);

      c.updateSettings((s) => s.copyWith(restHand: false));
      await frames(tester, 4);
      expect(shell.services.settings.value.restHand, isFalse);
      strokeWithHand();
      await frames(tester, 12);
      expect(find.text(offer), findsNothing);
    },
  );
}
