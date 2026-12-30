import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/plan/dodo_bridge.dart';
import 'package:board_app/plan/my_account.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_owned_sheet.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/overflow.dart';
import '../support/preview.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

final class _Dodo implements DodoStore {
  final Uri page = Uri.parse('https://customer.dodopayments.com/s/1');
  int asked = 0;

  @override
  Future<List<PlanOffer>> offers(String language) async => const [];

  @override
  Future<(Uri?, DodoCheckoutError?)> checkout(String p, String l) async =>
      (null, DodoCheckoutError.failed);

  @override
  Future<DodoPortal> portal() async {
    asked++;
    return DodoPortalLink(page);
  }
}

Future<CloudAccount> _signedIn(
  WidgetTester tester, {
  String name = 'Ana',
}) async {
  final account = FakeCloud().webAccount();
  await tester.runAsync(() async {
    await account.restore();
    await account.signUp(
      name: name,
      email: 'ana@example.com',
      password: 'long enough password',
    );
  });
  expect(account.isSignedIn, isTrue);
  return account;
}

void main() {
  setUpAll(loadAppFonts);

  for (final width in [320.0, ...testWidths]) {
    for (final language in testLanguages) {
      testWidgets('signed in, everything about the account is one tap away '
          '(${width.toInt()} px, $language)', (tester) async {
        final account = await _signedIn(tester);
        final links = FakeUrlOpener();
        final store = _Dodo();
        final plan = PlanStore.memory(
          bridge: DodoBridge(account: account, store: store, links: links),
          owned: {PlanProducts.yearly},
        );
        final boundary = GlobalKey();
        await pumpApp(
          tester,
          await memoryServices(plan: plan, cloud: account, links: links),
          width: width,
          language: language,
          wrap: (app) => RepaintBoundary(key: boundary, child: app),
        );
        await frames(tester);
        expect(_key('home:signIn'), findsNothing);
        expect(overflowingFlexes(tester), isEmpty);
        final button = tester.getRect(_key('home:account'));
        expect(button.right, lessThanOrEqualTo(width));
        expect(button.left, greaterThanOrEqualTo(0));
        if (previewDir != null) {
          await writeShot(
            tester,
            boundary,
            'cuenta_${width.toInt()}_$language',
          );
        }

        await tester.tap(_key('home:account'));
        await frames(tester, 12);
        expect(find.byType(MyAccountSheet), findsOneWidget);
        expect(find.text('Ana'), findsOneWidget);
        expect(find.text('ana@example.com'), findsOneWidget);
        for (final row in [
          'account:plusOwned',
          'account:manage',
          'account:settings',
          'account:signOut',
          'account:delete',
        ]) {
          expect(_key(row), findsOneWidget, reason: row);
        }
        expect(overflowingFlexes(tester), isEmpty);
        if (previewDir != null) {
          await writeShot(tester, boundary, 'hoja_${width.toInt()}_$language');
        }

        await tester.tap(_key('account:manage'));
        await frames(tester, 8);
        expect(links.opened, [store.page]);
        await tester.tap(_key('account:manage'));
        await frames(tester, 8);
        expect(links.opened, [store.page, store.page]);
        expect(store.asked, 1);

        await tester.ensureVisible(_key('account:signOut'));
        await tester.runAsync(() async {
          await tester.tap(_key('account:signOut'));
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await frames(tester, 12);
        expect(account.isSignedIn, isFalse);
        expect(find.byType(MyAccountSheet), findsNothing);
        expect(_key('home:signIn'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('on the free plan it offers Formea+ and nothing to manage', (
    tester,
  ) async {
    final account = await _signedIn(tester, name: '');
    final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
    await pumpApp(
      tester,
      await memoryServices(plan: plan, cloud: account),
      width: 390,
    );
    await frames(tester);
    expect(accountInitial(account), 'A');
    await tester.tap(_key('home:account'));
    await frames(tester, 12);
    expect(_key('account:manage'), findsNothing);
    expect(find.text('ana@example.com'), findsOneWidget);
    await tester.tap(_key('account:plus'));
    await frames(tester, 12);
    expect(find.byType(PlusSheet), findsOneWidget);
    expect(find.byType(PlusOwnedSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without a cloud there is no account button', (tester) async {
    await pumpApp(tester, await memoryServices(), width: 390);
    await frames(tester);
    expect(_key('home:account'), findsNothing);
    expect(_key('home:signIn'), findsNothing);
  });
}
