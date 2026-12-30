import 'dart:async';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/app/boards_app.dart';
import 'package:board_app/cloud/sign_in_sheet.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const String _provider = String.fromEnvironment('FORMEA_SIGNIN_PROVIDER');

Future<void> _wait(WidgetTester tester, int ms) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 16));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 16)),
    );
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  await _wait(tester, 400);
  // ignore: avoid_print
  print('SHOT $name');
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
}

Finder _key(String k) => find.byKey(ValueKey(k));

List<String> _order(WidgetTester tester) {
  final found = [
    for (final k in ['apple', 'google', 'withEmail'])
      if (_key('account:$k').evaluate().isNotEmpty)
        (k, tester.getTopLeft(_key('account:$k')).dy),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final (k, _) in found) k];
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Settings, Sign in, the three ways in, and closing the sheet', (
    tester,
  ) async {
    final services = (await tester.runAsync(AppServices.platform))!;
    final account = services.cloud;
    if (account == null) {
      markTestSkipped('This build has no cloud.');
      return;
    }
    if (account.isSignedIn && !account.isDeviceAccount) {
      markTestSkipped('Signed in already: sign out in Settings first.');
      return;
    }
    final shell = ShellController(services);
    await tester.pumpWidget(BoardsApp(services: services, shell: shell));
    await _wait(tester, 1500);

    unawaited(shell.prompts!.showSettings());
    await _wait(tester, 800);
    final entry = _key('settings:account:signIn').evaluate().isNotEmpty
        ? _key('settings:account:signIn')
        : _key('settings:account:addEmail');
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await _wait(tester, 800);
    expect(find.byType(SignInSheet), findsOneWidget);
    await _shot(tester, 'sign-in-sheet');

    final expected = defaultTargetPlatform == TargetPlatform.android
        ? ['google', 'apple', 'withEmail']
        : ['apple', 'google', 'withEmail'];
    expect(_order(tester), expected);

    if (_provider == 'apple' || _provider == 'google') {
      await tester.tap(_key('account:$_provider'));
      // ignore: avoid_print
      print('WAITING for Cancel on the $_provider sheet (90 s)');
      final end = DateTime.now().add(const Duration(seconds: 90));
      await _wait(tester, 1500);
      while (DateTime.now().isBefore(end) &&
          find
              .descendant(
                of: find.byType(SignInSheet),
                matching: find.byWidgetPredicate(
                  (w) =>
                      (w is AppleSignInButton && w.busy) ||
                      (w is BoardButton && w.busy),
                ),
              )
              .evaluate()
              .isNotEmpty) {
        await _wait(tester, 500);
      }
      await _wait(tester, 800);
      expect(find.byType(SignInSheet), findsOneWidget);
      expect(account.isSignedIn && !account.isDeviceAccount, isFalse);
      expect(find.textContaining("Couldn't sign in"), findsNothing);
      await _shot(tester, 'after-cancel');
    }

    await tester.tap(
      find
          .byWidgetPredicate(
            (w) => w.runtimeType.toString() == 'SheetCloseButton',
          )
          .last,
    );
    await _wait(tester, 800);
    expect(find.byType(SignInSheet), findsNothing);
    expect(account.isSignedIn && !account.isDeviceAccount, isFalse);
    await _shot(tester, 'sheet-closed');
    shell.dispose();
  });
}
