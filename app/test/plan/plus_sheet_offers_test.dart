import 'dart:async';

import 'package:board_app/plan/dodo_bridge.dart';
import 'package:board_app/plan/plan.dart';
import 'package:board_app/plan/plan_account.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/platform/url_opener.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

final class _Store implements PurchaseBridge {
  _Store(this.list);

  final List<PlanOffer> list;

  @override
  bool get canSell => true;

  @override
  Future<List<PlanOffer>> offers() async => list;

  @override
  Future<PurchaseOutcome> buy(PlanOffer offer) async => PurchaseOutcome.bought;

  @override
  Future<Set<String>> owned() async => const {};

  @override
  Future<Set<String>?> current() async => null;

  @override
  Future<Set<String>?> claim() async => null;

  @override
  Future<void> identify(String? accountId) async {}

  @override
  Stream<Set<String>> get updates => const Stream.empty();
}

final class _Dodo implements DodoStore {
  static final page = Uri.parse('https://test.checkout.dodopayments.com/s/1');

  @override
  Future<List<PlanOffer>> offers(String language) async => const [_yearly];

  @override
  Future<(Uri?, DodoCheckoutError?)> checkout(String p, String l) async =>
      (page, null);

  @override
  Future<DodoPortal> portal() async => const DodoPortalNone();
}

const _yearly = PlanOffer(
  id: PlanProducts.yearly,
  kind: OfferKind.yearly,
  price: '19,99 €',
  trialDays: 7,
  amount: 19.99,
  currencyCode: 'EUR',
  perMonth: '1,67 €',
);

const _monthly = PlanOffer(
  id: PlanProducts.monthly,
  kind: OfferKind.monthly,
  price: '2,99 €',
  amount: 2.99,
  currencyCode: 'EUR',
);

Future<(ShellController, PlanStore)> _pump(
  WidgetTester tester, {
  PurchaseBridge? bridge,
  Size size = const Size(390, 760),
  String language = 'en',
  bool everything = false,
  UrlOpener links = const NoUrlOpener(),
}) async {
  final plan = PlanStore.memory(bridge: bridge ?? PreviewPurchaseBridge());
  final services = await memoryServices(plan: plan, links: links);
  if (everything) {
    plan
      ..includesAi = true
      ..includesCloud = true
      ..includesVideo = true;
  }
  final shell = await pumpApp(
    tester,
    services,
    width: size.width,
    language: language,
  );
  setWindow(tester, size);
  await frames(tester, 2);
  return (shell, plan);
}

Future<void> _open(
  WidgetTester tester,
  ShellController shell, [
  PlusFeature? reason,
]) async {
  if (reason == null) {
    unawaited(
      showPlusSheet(tester.element(_key('home:scroll')), shell.services.plan),
    );
  } else {
    unawaited(shell.offerPlus!(reason));
  }
  await frames(tester, 12);
}

List<String> _benefits(WidgetTester tester) {
  final rows = <(double, String)>[];
  for (final e in find.byWidgetPredicate((w) {
    final k = w.key;
    return k is ValueKey<String> && k.value.startsWith('plus:benefit:');
  }, skipOffstage: false).evaluate()) {
    final key = (e.widget.key! as ValueKey<String>).value;
    final box = e.renderObject! as RenderBox;
    rows.add((box.localToGlobal(Offset.zero).dy, key.split(':').last));
  }
  rows.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final r in rows) r.$2];
}

void main() {
  testWidgets(
    'while a checkout in the browser is waited for, the button opens it '
    'again; once it is no longer waited for, it buys',
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
    (tester) async {
      final cloud = FakeCloud();
      final account = cloud.account();
      final links = FakeUrlOpener();
      final looks = <Completer<void>>[];
      final plan = PlanStore.memory(
        bridge: DodoBridge(
          account: account,
          store: _Dodo(),
          links: links,
          wait: (_) => (looks..add(Completer())).last.future,
        ),
      );
      final link = PlanAccountLink(plan, account);
      addTearDown(link.dispose);
      await pumpApp(tester, await memoryServices(plan: plan, links: links));
      unawaited(
        showPlusSheet(tester.element(find.byType(Navigator).first), plan),
      );
      await frames(tester, 12);
      expect(_key('plus:checkoutPage'), findsNothing);
      await tester.tap(_key('plus:buy'));
      await frames(tester, 12);
      expect(links.opened, [_Dodo.page], reason: 'opened on its own');
      expect(_key('plus:buy'), findsNothing);
      expect(find.text('Open the payment page'), findsOneWidget);
      await tester.tap(_key('plus:checkoutPage'));
      await frames(tester, 2);
      expect(links.opened, [_Dodo.page, _Dodo.page]);
      cloud.serverPlan = 'plus';
      looks.last.complete();
      await frames(tester, 12);
      expect(plan.isPlus, isTrue);
      expect(find.byType(PlusSheet), findsNothing);
    },
  );

  final phone = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets(
    'the yearly offer says what it saves and what it comes to per month, '
    'from the store\'s numbers',
    variant: phone,
    (tester) async {
      final (shell, _) = await _pump(tester);
      await _open(tester, shell);
      expect(find.text('Save 44%'), findsOneWidget);
      expect(find.text(r'Equals US$1.67 a month'), findsOneWidget);
      expect(
        find.descendant(
          of: _key('plus:offer:plus_yearly'),
          matching: _key('plus:saving'),
        ),
        findsOneWidget,
      );
      expect(_key('plus:perMonth'), findsOneWidget);
      expect(overflowingFlexes(tester), isEmpty);
    },
  );

  testWidgets('in Spanish, with the store\'s own prices', variant: phone, (
    tester,
  ) async {
    final (shell, _) = await _pump(
      tester,
      bridge: _Store(const [_yearly, _monthly]),
      language: 'es',
    );
    await _open(tester, shell);
    expect(find.text('Ahorra 44 %'), findsOneWidget);
    expect(find.text('Equivale a 1,67 € al mes'), findsOneWidget);
    expect(find.text('Empezar 7 días gratis'), findsOneWidget);
    expect(
      find.text('Gratis 7 días, luego 19,99 € al año. Cancela cuando quieras.'),
      findsOneWidget,
    );
    expect(find.text('Términos de uso'), findsOneWidget);
    expect(find.text('Política de privacidad'), findsOneWidget);
    expect(_key('plus:preview'), findsNothing);
  });

  testWidgets(
    'no saving is claimed without a monthly offer, across two '
    'currencies or when it is small; no per-month line the store did not '
    'give',
    variant: phone,
    (tester) async {
      const bare = PlanOffer(
        id: PlanProducts.yearly,
        kind: OfferKind.yearly,
        price: '19,99 €',
        amount: 19.99,
        currencyCode: 'EUR',
      );
      for (final offers in [
        [bare],
        [
          bare,
          const PlanOffer(
            id: PlanProducts.monthly,
            kind: OfferKind.monthly,
            price: r'US$2.99',
            amount: 2.99,
            currencyCode: 'USD',
          ),
        ],
        [
          bare,
          const PlanOffer(
            id: PlanProducts.monthly,
            kind: OfferKind.monthly,
            price: '1,75 €',
            amount: 1.75,
            currencyCode: 'EUR',
          ),
        ],
      ]) {
        final (shell, _) = await _pump(tester, bridge: _Store(offers));
        await _open(tester, shell);
        expect(_key('plus:offer:plus_yearly'), findsOneWidget);
        expect(_key('plus:saving'), findsNothing);
        expect(_key('plus:perMonth'), findsNothing);
        expect(find.text('Continue'), findsOneWidget);
        expect(
          find.text('Subscriptions renew until you cancel.'),
          findsOneWidget,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets(
    'the line under the button follows the chosen offer: a monthly trial, '
    'a single payment',
    variant: phone,
    (tester) async {
      final (shell, _) = await _pump(
        tester,
        bridge: _Store(const [
          _yearly,
          PlanOffer(
            id: PlanProducts.monthly,
            kind: OfferKind.monthly,
            price: '2,99 €',
            trialDays: 3,
          ),
          PlanOffer(
            id: PlanProducts.lifetime,
            kind: OfferKind.lifetime,
            price: '49,99 €',
          ),
        ]),
      );
      await _open(tester, shell);
      await tester.ensureVisible(_key('plus:offer:plus_monthly'));
      await tester.tap(_key('plus:offer:plus_monthly'));
      await frames(tester);
      expect(find.text('Start 3-day free trial'), findsOneWidget);
      expect(
        find.text('Free for 3 days, then 2,99 € per month. Cancel anytime.'),
        findsOneWidget,
      );
      await tester.ensureVisible(_key('plus:offer:plus_lifetime'));
      await tester.tap(_key('plus:offer:plus_lifetime'));
      await frames(tester);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('One payment. Yours forever.'), findsOneWidget);
    },
  );

  testWidgets(
    'the benefit the person asked for is listed first',
    variant: phone,
    (tester) async {
      final (shell, _) = await _pump(tester, everything: true);
      const usual = [
        'ai',
        'cloud',
        'share',
        'video',
        'papers',
        'templates',
        'libraries',
      ];
      final first = {
        PlusFeature.allPapers: 'papers',
        PlusFeature.allCovers: 'papers',
        PlusFeature.documentTemplates: 'templates',
        PlusFeature.externalLibraries: 'libraries',
        PlusFeature.customShapes: 'libraries',
        PlusFeature.ai: 'ai',
        PlusFeature.cloud: 'cloud',
        PlusFeature.videoExport: 'video',
      };
      expect(first.keys, containsAll(PlusFeature.values));
      await _open(tester, shell);
      expect(_benefits(tester), usual);
      Navigator.of(tester.element(find.byType(PlusSheet))).pop();
      await frames(tester, 12);
      for (final MapEntry(key: reason, value: lead) in first.entries) {
        await _open(tester, shell, reason);
        expect(_benefits(tester), [
          lead,
          ...usual.where((k) => k != lead),
        ], reason: reason.name);
        Navigator.of(tester.element(find.byType(PlusSheet))).pop();
        await frames(tester, 12);
      }
    },
  );

  testWidgets(
    'a reason this build has no row for leaves the list alone',
    variant: phone,
    (tester) async {
      final (shell, _) = await _pump(tester);
      await _open(tester, shell, PlusFeature.cloud);
      expect(find.text('Cloud backup is part of Formea+'), findsOneWidget);
      expect(_benefits(tester), ['papers', 'templates', 'libraries']);
    },
  );

  testWidgets(
    'the terms and the privacy policy open in the browser',
    variant: phone,
    (tester) async {
      final browser = FakeUrlOpener();
      final (shell, _) = await _pump(tester, links: browser);
      await _open(tester, shell);
      await tester.ensureVisible(_key('plus:termsOfUse'));
      await tester.tap(_key('plus:termsOfUse'));
      await tester.ensureVisible(_key('plus:privacy'));
      await tester.tap(_key('plus:privacy'));
      await frames(tester);
      expect(
        [for (final u in browser.opened) u.toString()],
        [
          'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
          'https://www.formea.io/privacy/',
        ],
      );
      expect(find.byType(PlusSheet), findsOneWidget);
    },
  );

  testWidgets(
    'where the browser cannot be reached the address is shown',
    variant: phone,
    (tester) async {
      final (shell, _) = await _pump(tester);
      await _open(tester, shell);
      await tester.ensureVisible(_key('plus:privacy'));
      await tester.tap(_key('plus:privacy'));
      await frames(tester, 12);
      expect(find.text('https://www.formea.io/privacy/'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await frames(tester);
    },
  );

  testWidgets(
    'settings link the terms and the privacy policy, in a build '
    'that sells or not',
    variant: phone,
    (tester) async {
      final browser = FakeUrlOpener();
      final shell = await pumpApp(
        tester,
        await memoryServices(links: browser),
        width: 390,
      );
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      final list = find
          .ancestor(
            of: _key('settings:theme:system'),
            matching: find.byType(Scrollable),
          )
          .first
          .evaluate()
          .single;
      await tester.scrollUntilVisible(
        _key('settings:privacy'),
        200,
        scrollable: find.byElementPredicate((e) => identical(e, list)),
      );
      await frames(tester, 4);
      await tester.tap(_key('settings:terms'));
      await tester.tap(_key('settings:privacy'));
      await frames(tester);
      expect(
        [for (final u in browser.opened) u.path],
        ['/legal/internet-services/itunes/dev/stdeula/', '/privacy/'],
      );
    },
  );

  for (final language in testLanguages) {
    for (final size in const [Size(320, 568), Size(320, 480), Size(360, 640)]) {
      testWidgets(
        'fits a short phone, ${size.width.round()}x${size.height.round()}: '
        '$language',
        variant: phone,
        (tester) async {
          final (shell, _) = await _pump(
            tester,
            size: size,
            language: language,
            everything: true,
          );
          for (final feature in <PlusFeature?>[null, ...PlusFeature.values]) {
            await _open(tester, shell, feature);
            expect(tester.takeException(), isNull, reason: '$feature');
            expect(overflowingFlexes(tester), isEmpty, reason: '$feature');
            final sheet = tester.getRect(find.byType(PlusSheet));
            if (size.height >= 568) {
              expect(
                sheet.contains(tester.getCenter(_key('plus:buy'))),
                isTrue,
              );
              expect(
                tester.getRect(_key('plus:offer:plus_yearly')).top,
                greaterThanOrEqualTo(sheet.top),
              );
            }
            await tester.ensureVisible(_key('plus:restore'));
            await tester.ensureVisible(_key('plus:privacy'));
            await frames(tester, 2);
            expect(tester.takeException(), isNull, reason: '$feature');
            Navigator.of(tester.element(find.byType(PlusSheet))).pop();
            await frames(tester, 12);
          }
        },
      );
    }
  }

  testWidgets(
    'the restore button and the legal pages are always on screen under '
    'the offers: full size on a tall phone, small on an ordinary one',
    variant: phone,
    (tester) async {
      for (final size in const [Size(430, 932), Size(390, 844)]) {
        setWindow(tester, size);
        final (shell, _) = await _pump(tester, size: size);
        await _open(tester, shell);
        final buy = tester.getRect(_key('plus:buy'));
        final restore = tester.getRect(_key('plus:restore'));
        final terms = tester.getRect(_key('plus:termsOfUse'));
        final privacy = tester.getRect(_key('plus:privacy'));
        for (final r in [restore, terms, privacy]) {
          expect(r.top, greaterThanOrEqualTo(buy.bottom), reason: '$size');
          expect(r.bottom, lessThanOrEqualTo(size.height), reason: '$size');
        }
        expect(overflowingFlexes(tester), isEmpty, reason: '$size');
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets('a dialog card pins them too, however short the window', (
    tester,
  ) async {
    for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
      debugDefaultTargetPlatformOverride = platform;
      final (shell, _) = await _pump(tester, size: const Size(1024, 768));
      await _open(tester, shell);
      final buy = tester.getRect(_key('plus:buy'));
      final restore = tester.getRect(_key('plus:restore'));
      expect(
        restore.top,
        greaterThanOrEqualTo(buy.bottom),
        reason: '$platform',
      );
      expect(overflowingFlexes(tester), isEmpty, reason: '$platform');
      await tester.pumpWidget(const SizedBox.shrink());
    }
    debugDefaultTargetPlatformOverride = null;
  });
}
