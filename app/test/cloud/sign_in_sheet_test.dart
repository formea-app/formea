import 'dart:async';
import 'dart:convert';

import 'package:board_app/cloud/account_sheet.dart';
import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/cloud/sign_in_sheet.dart';
import 'package:board_app/cloud/social_sign_in.dart';
import 'package:board_app/l10n/app_languages.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/shell/app_shell.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

final class _Platform implements SocialSignInPlatform {
  @override
  bool hasNativeApple = true;

  Future<AppleIdCredential?> Function() apple = () async =>
      (identityToken: 'apple-id-token', givenName: 'Ana', familyName: 'Ruiz');

  Future<Uri?> Function(Uri url) web = (_) async => null;

  int webOpened = 0;

  @override
  Future<AppleIdCredential?> appleCredential({required String hashedNonce}) =>
      apple();

  @override
  Future<Uri?> openWebSignIn(Uri url, {required String callbackScheme}) {
    webOpened++;
    return web(url);
  }
}

List<String> _order(WidgetTester tester) {
  final keys = ['account:apple', 'account:google', 'account:withEmail'];
  final found = [
    for (final k in keys)
      if (_key(k).evaluate().isNotEmpty) (k, tester.getTopLeft(_key(k)).dy),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final (k, _) in found) k.split(':').last];
}

void main() {
  late FakeCloud cloud;
  late CloudAccount account;
  late _Platform platform;

  setUp(() {
    cloud = FakeCloud();
    account = cloud.account();
    platform = _Platform();
    cloud.more = (r, _) async {
      if (r.url.path != '/auth/sign-in/social') return null;
      return http.Response(
        jsonEncode({
          'redirect': false,
          'token': 'ignored',
          'user': {'id': 'a1', 'email': 'ana@privaterelay.test', 'name': 'Ana'},
        }),
        200,
        headers: {
          'content-type': 'application/json',
          'set-cookie':
              '__Secure-amplifygen3.session_token=s1; Path=/; HttpOnly; '
              'Secure; SameSite=Lax; Max-Age=604800',
        },
      );
    };
  });

  Future<void> open(
    WidgetTester tester, {
    double width = 390,
    String language = 'en',
  }) async {
    await pumpApp(
      tester,
      await memoryServices(cloud: account),
      width: width,
      language: language,
    );
    await frames(tester, 4);
    final context = tester.element(find.byType(AppShell));
    unawaited(
      showAccountSheet(
        context,
        account,
        social: SocialSignIn(account: account, platform: platform),
      ),
    );
    await frames(tester, 12);
  }

  testWidgets(
    'Apple first on iPhone, iPad and Mac, then Google, then e-mail',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await open(tester);
      expect(_order(tester), ['apple', 'google', 'withEmail']);
    },
  );

  testWidgets(
    'the Mac has the same order',
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (tester) async {
      await open(tester, width: 1000);
      expect(_order(tester), ['apple', 'google', 'withEmail']);
    },
  );

  testWidgets(
    'Google first on Android, Apple through the browser after it',
    variant: TargetPlatformVariant.only(TargetPlatform.android),
    (tester) async {
      await open(tester);
      expect(_order(tester), ['google', 'apple', 'withEmail']);
    },
  );

  testWidgets(
    'Windows and Linux go straight to the e-mail form',
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
    (tester) async {
      await open(tester, width: 1000);
      expect(_key('account:apple'), findsNothing);
      expect(_key('account:google'), findsNothing);
      expect(find.byType(AccountSheet), findsOneWidget);
    },
  );

  testWidgets(
    'e-mail opens the existing form in the same sheet',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await open(tester);
      expect(find.byType(AccountSheet), findsNothing);
      await tester.tap(_key('account:withEmail'));
      await frames(tester, 6);
      expect(find.byType(AccountSheet), findsOneWidget);
      expect(_key('account:email'), findsOneWidget);
    },
  );

  testWidgets(
    'Apple signs in, closes the sheet and says so',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await open(tester);
      await tester.tap(_key('account:apple'));
      await frames(tester, 16);
      expect(account.isSignedIn, isTrue);
      expect(account.profile?.email, 'ana@privaterelay.test');
      expect(find.byType(SignInSheet), findsNothing);
      expect(find.text('You are signed in.'), findsOneWidget);
    },
  );

  testWidgets(
    'closing Apple\'s sheet leaves the sheet as it was, without a word',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      platform.apple = () async => null;
      await open(tester);
      await tester.tap(_key('account:apple'));
      await frames(tester, 12);
      expect(account.isSignedIn, isFalse);
      expect(find.byType(SignInSheet), findsOneWidget);
      expect(find.textContaining("Couldn't sign in"), findsNothing);
    },
  );

  testWidgets(
    'a failed Apple sign-in says so and keeps the sheet',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      platform.apple = () async => throw StateError('no');
      await open(tester);
      await tester.tap(_key('account:apple'));
      await frames(tester, 12);
      expect(account.isSignedIn, isFalse);
      expect(find.byType(SignInSheet), findsOneWidget);
      expect(
        find.text("Couldn't sign in with Apple. Try again."),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'an address that already has an account points to e-mail',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      cloud.more = (r, _) async => http.Response(
        jsonEncode({
          'code': 'ACCOUNT_NOT_LINKED',
          'message': 'account not linked',
        }),
        401,
        headers: {'content-type': 'application/json'},
      );
      await open(tester);
      await tester.tap(_key('account:apple'));
      await frames(tester, 12);
      expect(
        find.text(
          'This email already has an account. Continue with email and '
          'sign in with its password.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'closing Google\'s browser sheet says nothing',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      cloud.more = (r, _) async => r.url.path == '/auth/sign-in/social'
          ? http.Response(
              jsonEncode({
                'url': 'https://accounts.google.com/o/oauth2/v2/auth?x=1',
                'redirect': true,
              }),
              200,
              headers: {
                'content-type': 'application/json',
                'x-amplifygen3-set-session': jsonEncode([
                  '__Secure-amplifygen3.state=st; Path=/; Max-Age=600',
                ]),
              },
            )
          : null;
      await open(tester);
      await tester.tap(_key('account:google'));
      await frames(tester, 12);
      expect(platform.webOpened, 1);
      expect(account.isSignedIn, isFalse);
      expect(find.byType(SignInSheet), findsOneWidget);
      expect(find.textContaining("Couldn't sign in"), findsNothing);
    },
  );

  testWidgets(
    'Google that cannot start says so with its name',
    variant: TargetPlatformVariant.only(TargetPlatform.android),
    (tester) async {
      cloud.more = (r, _) async => http.Response(
        '{"code":"PROVIDER_NOT_FOUND"}',
        404,
        headers: {'content-type': 'application/json'},
      );
      await open(tester);
      await tester.tap(_key('account:google'));
      await frames(tester, 12);
      expect(platform.webOpened, 0);
      expect(
        find.text("Couldn't sign in with Google. Try again."),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'while one provider runs, the other buttons wait',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final answer = Completer<AppleIdCredential?>();
      platform.apple = () => answer.future;
      await open(tester);
      await tester.tap(_key('account:apple'));
      await frames(tester, 4);
      await tester.tap(_key('account:google'));
      await tester.tap(_key('account:withEmail'));
      await frames(tester, 4);
      expect(platform.webOpened, 0);
      expect(find.byType(AccountSheet), findsNothing);
      answer.complete(null);
      await frames(tester, 8);
      await tester.tap(_key('account:withEmail'));
      await frames(tester, 6);
      expect(find.byType(AccountSheet), findsOneWidget);
    },
  );

  testWidgets(
    'a device account sees the note on bringing Formea+ along',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      expect(await account.ensureDeviceAccount(), isNull);
      expect(account.isDeviceAccount, isTrue);
      await open(tester);
      expect(_key('account:deviceNote'), findsOneWidget);
    },
  );

  testWidgets(
    'no note without a device account',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await open(tester);
      expect(_key('account:deviceNote'), findsNothing);
    },
  );

  testWidgets(
    'the three ways in are equally tall, wide and solid',
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (tester) async {
      await open(tester, width: 1000);
      final sizes = <Size>{}, fills = <Color>{};
      for (final k in ['apple', 'google', 'withEmail']) {
        sizes.add(tester.getSize(_key('account:$k')));
        final face = tester.widget<Container>(
          find.descendant(
            of: _key('account:$k'),
            matching: find.byType(Container),
          ),
        );
        final fill = (face.decoration! as ShapeDecoration).color!;
        expect(fill.a, 1, reason: k);
        fills.add(fill);
      }
      expect(sizes, hasLength(1));
      expect(sizes.single.height, greaterThanOrEqualTo(44));
      expect(fills, hasLength(3));
    },
  );

  for (final language in testLanguages) {
    for (final platformKind in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets(
        'fits a 320-wide phone in $language on ${platformKind.name}',
        variant: TargetPlatformVariant.only(platformKind),
        (tester) async {
          await tester.runAsync(loadAppFonts);
          expect(await account.ensureDeviceAccount(), isNull);
          await open(tester, width: 320, language: language);
          expect(tester.takeException(), isNull);
          final email = tester.getRect(_key('account:withEmail'));
          for (final k in ['account:apple', 'account:google']) {
            final box = tester.getRect(_key(k));
            expect(box.left, greaterThanOrEqualTo(0));
            expect(box.right, lessThanOrEqualTo(320));
            expect(box.height, email.height);
            expect(box.height, greaterThanOrEqualTo(30));
          }
          final l = lookupAppL10n(localeOfLanguage(language));
          final labels = [
            l.accountContinueApple,
            l.accountContinueGoogle,
            l.accountContinueEmail,
          ];
          for (final label in labels) {
            final text = tester.renderObject<RenderParagraph>(find.text(label));
            expect(text.didExceedMaxLines, isFalse, reason: '$label is cut');
          }
          expect(_key('account:deviceNote'), findsOneWidget);
        },
      );
    }
  }
}
