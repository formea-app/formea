import 'dart:async';

import 'package:board_app/plan/dodo_bridge.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_owned_sheet.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart' show GroupedRow;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/overflow.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);

PlanStore _owned([String product = PlanProducts.yearly]) =>
    PlanStore.memory(bridge: PreviewPurchaseBridge(), owned: {product});

final class _DodoStore implements DodoStore {
  _DodoStore(this.portalAnswer);
  final DodoPortal portalAnswer;

  @override
  Future<List<PlanOffer>> offers(String language) async => const [];

  @override
  Future<(Uri?, DodoCheckoutError?)> checkout(String p, String l) async =>
      (null, DodoCheckoutError.failed);

  @override
  Future<DodoPortal> portal() async => portalAnswer;
}

Future<void> _closeOwned(WidgetTester tester) async {
  Navigator.of(tester.element(find.byType(PlusOwnedSheet))).pop();
  await frames(tester, 12);
}

void main() {
  for (final width in [390.0, 1024.0]) {
    testWidgets(
      '$width: the badge shows on the home and in documents and opens '
      '"Your Formea+"',
      variant: _ios,
      (tester) async {
        final shell = await pumpApp(
          tester,
          await memoryServices(plan: _owned(), cloud: FakeCloud().account()),
          width: width,
        );
        expect(_key('home:plus'), findsNothing);
        expect(_key('home:plusOwned'), findsOneWidget);
        await tester.tap(_key('home:plusOwned'));
        await frames(tester, 12);
        expect(find.text('Your Formea+'), findsWidgets);
        expect(find.byType(PlusOwnedSheet), findsOneWidget);
        expect(find.byType(PlusSheet), findsNothing);
        await _closeOwned(tester);

        for (final profile in [BoardProfile.notebook, BoardProfile.diagram]) {
          shell.newDocument(profile: profile);
          await frames(tester, 12);
          expect(_key('workspace:plus'), findsNothing);
          expect(_key('workspace:plusOwned'), findsOneWidget);
          await tester.tap(_key('workspace:plusOwned'));
          await frames(tester, 12);
          expect(find.byType(PlusOwnedSheet), findsOneWidget);
          await _closeOwned(tester);
        }
      },
    );
  }

  testWidgets(
    'settings lead with "Your Formea+", which opens the sheet',
    variant: _ios,
    (tester) async {
      final shell = await pumpApp(
        tester,
        await memoryServices(plan: _owned()),
        width: 390,
      );
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      expect(_key('settings:plus'), findsNothing);
      expect(find.text('Everything is unlocked'), findsOneWidget);
      final top = tester.getTopLeft(_key('settings:plusOwned')).dy;
      for (final row in find.byType(GroupedRow).evaluate()) {
        if (row.widget.key == const ValueKey('settings:plusOwned')) continue;
        expect(
          tester.getTopLeft(find.byWidget(row.widget)).dy,
          greaterThan(top),
        );
      }
      await tester.tap(_key('settings:plusOwned'));
      await frames(tester, 12);
      expect(find.byType(PlusOwnedSheet), findsOneWidget);
    },
  );

  testWidgets('a build that cannot sell shows no badge', variant: _ios, (
    tester,
  ) async {
    final shell = await pumpApp(tester, await memoryServices(), width: 390);
    expect(_key('home:plusOwned'), findsNothing);
    expect(_key('home:plus'), findsNothing);
    shell.newDocument(profile: BoardProfile.diagram);
    await frames(tester, 12);
    expect(_key('workspace:plusOwned'), findsNothing);
  });

  for (final (platform, page) in [
    (TargetPlatform.iOS, 'https://apps.apple.com/account/subscriptions'),
    (TargetPlatform.macOS, 'https://apps.apple.com/account/subscriptions'),
    (
      TargetPlatform.android,
      'https://play.google.com/store/account/subscriptions',
    ),
    (TargetPlatform.linux, null),
  ]) {
    testWidgets(
      '${platform.name}: "Manage subscription" opens '
      '${page ?? 'nothing (no store)'}',
      variant: TargetPlatformVariant.only(platform),
      (tester) async {
        final links = FakeUrlOpener();
        final plan = _owned();
        await pumpApp(
          tester,
          await memoryServices(plan: plan, links: links),
          width: 390,
        );
        unawaited(
          showPlusOwnedSheet(
            tester.element(find.byType(Navigator).first),
            plan,
          ),
        );
        await frames(tester, 12);
        expect(
          find.text(
            'Your subscription renews on its own. Change or cancel it '
            'anytime.',
          ),
          findsOneWidget,
        );
        if (page == null) {
          expect(_key('plusOwned:manage'), findsNothing);
          return;
        }
        await tester.tap(_key('plusOwned:manage'));
        await frames(tester, 6);
        expect(links.opened, [Uri.parse(page)]);
      },
    );
  }

  for (final (portal, outcome) in [
    (
      DodoPortalLink(Uri.parse('https://customer.dodopayments.com/s/1')),
      'opens the portal',
    ),
    (const DodoPortalEmailed(), 'says the link was emailed'),
    (const DodoPortalNone(), 'points to the receipt'),
  ]) {
    testWidgets(
      'bought through Dodo: "Manage subscription" $outcome',
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
      (tester) async {
        final links = FakeUrlOpener();
        final bridge = DodoBridge(
          account: FakeCloud().account(),
          store: _DodoStore(portal),
          links: links,
        );
        final plan = PlanStore.memory(
          bridge: bridge,
          owned: {PlanProducts.yearly},
        );
        await pumpApp(
          tester,
          await memoryServices(plan: plan, links: links),
          width: 390,
        );
        unawaited(
          showPlusOwnedSheet(
            tester.element(find.byType(Navigator).first),
            plan,
          ),
        );
        await frames(tester, 12);
        await tester.tap(_key('plusOwned:manage'));
        await frames(tester, 12);
        switch (portal) {
          case DodoPortalLink(:final url):
            expect(links.opened, [url]);
          case DodoPortalEmailed():
            expect(links.opened, isEmpty);
            expect(
              find.text(
                'We sent you an email with the link to manage your '
                'subscription.',
              ),
              findsOneWidget,
            );
          case DodoPortalNone():
            expect(links.opened, isEmpty);
            expect(
              find.textContaining('Dodo Payments receipt'),
              findsOneWidget,
            );
        }
      },
    );
  }

  testWidgets(
    'a plan bought for life has nothing to manage, and restoring keeps it',
    variant: _ios,
    (tester) async {
      final plan = _owned(PlanProducts.lifetime);
      await pumpApp(tester, await memoryServices(plan: plan), width: 390);
      unawaited(
        showPlusOwnedSheet(tester.element(find.byType(Navigator).first), plan),
      );
      await frames(tester, 12);
      expect(find.text('Yours for life, with no renewals.'), findsOneWidget);
      expect(_key('plusOwned:manage'), findsNothing);
      await tester.tap(_key('plusOwned:restore'));
      await frames(tester, 12);
      expect(plan.isPlus, isTrue);
      expect(find.byType(PlusOwnedSheet), findsOneWidget);
    },
  );

  for (final owned in [false, true]) {
    testWidgets(
      owned
          ? 'once owned, the papers and the templates wear no lock'
          : 'on the free plan, the papers and the templates wear a lock',
      variant: _ios,
      (tester) async {
        final shell = await pumpApp(
          tester,
          await memoryServices(
            plan: owned
                ? _owned()
                : PlanStore.memory(bridge: PreviewPurchaseBridge()),
          ),
          width: 390,
        );
        final locks = owned ? findsNothing : findsOneWidget;
        await tester.ensureVisible(_key('template:classDiagram'));
        await frames(tester);
        expect(
          find.descendant(
            of: _key('template:classDiagram'),
            matching: find.byIcon(LucideIcons.lock),
          ),
          locks,
        );
        unawaited(shell.newNotebook());
        await frames(tester, 12);
        await tester.scrollUntilVisible(
          _key('notebook:paper:music.staff'),
          120,
          scrollable: find
              .descendant(
                of: _key('notebook:scroll'),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await frames(tester);
        expect(
          find.descendant(
            of: _key('notebook:paper:music.staff'),
            matching: find.byIcon(LucideIcons.lock),
          ),
          locks,
        );
      },
    );
  }

  for (final language in ['en', 'es']) {
    for (final scale in [1.0, 1.6]) {
      testWidgets(
        '320 x 568 at ${scale}x text ($language): "Your Formea+" and the '
        'badge fit',
        variant: _ios,
        (tester) async {
          await tester.runAsync(loadAppFonts);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final plan = _owned();
          final ShellController shell = await pumpApp(
            tester,
            await memoryServices(plan: plan, cloud: FakeCloud().account()),
            width: 320,
            language: language,
          );
          setWindow(tester, const Size(320, 568));
          await frames(tester, 12);
          expect(_key('home:plusOwned'), findsOneWidget);
          shell.newDocument(profile: BoardProfile.diagram);
          await frames(tester, 12);
          expect(_key('workspace:plusOwned'), findsOneWidget);
          expect(
            tester.getTopRight(_key('workspace:plusOwned')).dx,
            lessThanOrEqualTo(320),
          );
          await tester.tap(_key('workspace:plusOwned'));
          await frames(tester, 12);
          expect(find.byType(PlusOwnedSheet), findsOneWidget);
          expect(tester.takeException(), isNull);
          expect(overflowingFlexes(tester), isEmpty);
          expect(
            tester.getBottomLeft(_key('plusOwned:restore')).dy,
            lessThanOrEqualTo(568),
          );
        },
      );
    }
  }
}
