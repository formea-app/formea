import 'dart:async';

import 'package:board_app/cloud/account_sheet.dart';
import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/cloud/delete_account_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  late FakeCloud cloud;
  late CloudAccount account;

  setUp(() {
    cloud = FakeCloud();
    account = cloud.account();
  });

  testWidgets(
    'Settings offer the account; creating one signs in',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final shell = await pumpApp(
        tester,
        await memoryServices(cloud: account),
        width: 390,
      );
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      await tester.tap(_key('settings:account:signIn'));
      await frames(tester, 12);
      expect(_key('account:apple'), findsOneWidget);
      await tester.tap(_key('account:withEmail'));
      await frames(tester, 6);
      expect(find.byType(AccountSheet), findsOneWidget);

      await tester.tap(find.text('Create account').first);
      await frames(tester, 6);
      await tester.enterText(_key('account:name'), 'Ana');
      await tester.enterText(_key('account:email'), 'ana@example.com');
      await tester.enterText(_key('account:password'), 'short');
      await frames(tester, 2);
      await tester.tap(_key('account:submit'));
      await frames(tester, 6);
      expect(cloud.to('/auth/sign-up/email'), isEmpty);

      await tester.enterText(_key('account:password'), 'long enough password');
      await frames(tester, 2);
      await tester.tap(_key('account:submit'));
      await frames(tester, 16);
      expect(account.isSignedIn, isTrue);
      expect(find.byType(AccountSheet), findsNothing);
      expect(find.text('You are signed in.'), findsOneWidget);
      expect(_key('settings:account:who'), findsOneWidget);
      expect(find.text('ana@example.com'), findsOneWidget);

      await tester.tap(_key('settings:account:signOut'));
      await frames(tester, 12);
      expect(account.isSignedIn, isFalse);
      expect(_key('settings:account:signIn'), findsOneWidget);
    },
  );

  testWidgets(
    'deleting the account asks first, names the store subscription, and '
    'sends the confirmation',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await account.signUp(
        name: 'Ana',
        email: 'ana@example.com',
        password: 'long enough password',
      );
      final shell = await pumpApp(
        tester,
        await memoryServices(cloud: account),
        width: 390,
      );
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      await tester.tap(_key('settings:account:delete'));
      await frames(tester, 12);
      expect(find.byType(DeleteAccountSheet), findsOneWidget);
      expect(_key('deleteAccount:storeNote'), findsOneWidget);
      expect(_key('deleteAccount:appStore'), findsOneWidget);
      expect(_key('deleteAccount:play'), findsOneWidget);
      expect(cloud.deleted, isFalse, reason: 'nothing before confirming');

      await tester.ensureVisible(_key('deleteAccount:confirm'));
      await tester.tap(_key('deleteAccount:confirm'));
      await frames(tester, 16);
      expect(cloud.deleted, isTrue);
      expect(account.isSignedIn, isFalse);
      expect(find.text('Your account was deleted.'), findsOneWidget);
    },
  );

  testWidgets(
    'a wrong password is told in the sheet, which stays open',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await account.signUp(
        name: 'Ana',
        email: 'ana@example.com',
        password: 'long enough password',
      );
      await account.signOut();
      final shell = await pumpApp(
        tester,
        await memoryServices(cloud: account),
        width: 390,
      );
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      await tester.tap(_key('settings:account:signIn'));
      await frames(tester, 12);
      await tester.tap(_key('account:withEmail'));
      await frames(tester, 6);
      await tester.enterText(_key('account:email'), 'ana@example.com');
      await tester.enterText(_key('account:password'), 'not the password');
      await frames(tester, 2);
      await tester.tap(_key('account:submit'));
      await frames(tester, 16);
      expect(account.isSignedIn, isFalse);
      expect(find.byType(AccountSheet), findsOneWidget);
    },
  );

  testWidgets(
    'a device account shows as this device\'s, never its address; adding '
    'an e-mail opens the sign-in sheet and switches to the real account',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await tester.runAsync(() => account.ensureDeviceAccount());
      final email = account.profile!.email;
      final shell = await pumpApp(
        tester,
        await memoryServices(cloud: account),
        width: 390,
      );
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      expect(_key('settings:account:device'), findsOneWidget);
      expect(find.text('Account on this device'), findsOneWidget);
      expect(
        find.text('Add your email to use Formea+ on your other devices'),
        findsOneWidget,
      );
      expect(_key('settings:account:signOut'), findsNothing);
      expect(find.textContaining(email), findsNothing);
      expect(find.textContaining('device.formea.io'), findsNothing);
      expect(find.text(deviceAccountName), findsNothing);

      await tester.tap(_key('settings:account:addEmail'));
      await frames(tester, 12);
      expect(_key('account:deviceNote'), findsOneWidget);
      await tester.tap(_key('account:withEmail'));
      await frames(tester, 6);
      expect(find.byType(AccountSheet), findsOneWidget);
      await tester.tap(find.text('Create account').first);
      await frames(tester, 6);
      await tester.enterText(_key('account:name'), 'Ana');
      await tester.enterText(_key('account:email'), 'ana@example.com');
      await tester.enterText(_key('account:password'), 'long enough password');
      await frames(tester, 2);
      await tester.tap(_key('account:submit'));
      await frames(tester, 16);
      expect(account.isDeviceAccount, isFalse);
      expect(_key('settings:account:who'), findsOneWidget);
      expect(find.text('ana@example.com'), findsOneWidget);
    },
  );

  testWidgets(
    'a device account can be deleted, and its sheet never names its address',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await tester.runAsync(() => account.ensureDeviceAccount());
      final shell = await pumpApp(
        tester,
        await memoryServices(cloud: account),
        width: 390,
      );
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      await tester.tap(_key('settings:account:delete'));
      await frames(tester, 12);
      expect(find.byType(DeleteAccountSheet), findsOneWidget);
      expect(find.textContaining('device.formea.io'), findsNothing);
      expect(find.textContaining('The account on this device'), findsOneWidget);
      await tester.ensureVisible(_key('deleteAccount:confirm'));
      await tester.tap(_key('deleteAccount:confirm'));
      await frames(tester, 16);
      expect(cloud.deleted, isTrue);
      expect(account.isSignedIn, isFalse);
    },
  );
}
