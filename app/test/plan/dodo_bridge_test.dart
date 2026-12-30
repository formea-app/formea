import 'dart:convert';

import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/plan/dodo_bridge.dart';
import 'package:board_app/plan/plan_account.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/platform/url_opener.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../support/fake_cloud.dart';

const Map<String, Object?> _offersAnswer = {
  'ok': true,
  'offers': [
    {
      'id': 'yearly',
      'kind': 'yearly',
      'price': r'$39.99',
      'amount': 39.99,
      'currency': 'USD',
      'trial_days': 7,
      'per_month': r'$3.33',
    },
    {
      'id': 'monthly',
      'kind': 'monthly',
      'price': r'$6.99',
      'amount': 6.99,
      'currency': 'USD',
      'trial_days': 0,
      'per_month': null,
    },
    {'id': 'lifetime', 'kind': 'lifetime', 'price': r'$99'},
    {'id': 'yearly'},
  ],
};

final class _Store implements DodoStore {
  Uri? url = Uri.parse('https://test.checkout.dodopayments.com/cks_1');
  DodoCheckoutError? error;
  DodoPortal portalAnswer = const DodoPortalNone();
  final List<(String, String)> checkouts = [];

  @override
  Future<List<PlanOffer>> offers(String language) async =>
      dodoOffersFrom(jsonDecode(jsonEncode(_offersAnswer)));

  @override
  Future<(Uri?, DodoCheckoutError?)> checkout(
    String plan,
    String language,
  ) async {
    checkouts.add((plan, language));
    return (url, error);
  }

  @override
  Future<DodoPortal> portal() async => portalAnswer;
}

final class _Links implements UrlOpener {
  _Links({this.canOpen = true});
  @override
  final bool canOpen;
  final List<Uri> opened = [];
  void Function()? onOpen;
  bool answer = true;

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    onOpen?.call();
    return answer;
  }
}

void main() {
  group('reading the server', () {
    test('offers: the plan\'s products, the server\'s words, nothing else', () {
      final offers = dodoOffersFrom(_offersAnswer);
      expect(offers.map((o) => o.id), [
        PlanProducts.yearly,
        PlanProducts.monthly,
      ]);
      final y = offers.first;
      expect(y.kind, OfferKind.yearly);
      expect(y.price, r'$39.99');
      expect(y.trialDays, 7);
      expect(y.perMonth, r'$3.33');
      expect(y.amount, 39.99);
      expect(y.currencyCode, 'USD');
      expect(offers.last.trialDays, 0);
      expect(offers.last.perMonth, isNull);
      expect(yearlySavingPercent(offers), 52);
      expect(dodoOffersFrom(null), isEmpty);
      expect(dodoOffersFrom({'offers': 'x'}), isEmpty);
    });

    test('only https links on Dodo\'s own domain are ever opened', () {
      expect(dodoLink('https://checkout.dodopayments.com/x'), isNotNull);
      expect(dodoLink('https://dodopayments.com/x'), isNotNull);
      for (final bad in [
        'http://checkout.dodopayments.com/x',
        'https://evil.example/x',
        'https://dodopayments.com.evil.io/',
        'https://notdodopayments.com/',
        'https://u:p@checkout.dodopayments.com/',
        'https://checkout.dodopayments.com:8443/',
        'javascript:alert(1)',
      ]) {
        expect(dodoLink(bad), isNull, reason: bad);
      }
    });
  });

  group('DodoBridge', () {
    late FakeCloud server;
    late _Store store;
    late _Links links;
    late List<Duration> waited;
    void Function()? onWait;

    DodoBridge bridgeOver(CloudAccount account) => DodoBridge(
      account: account,
      store: store,
      links: links,
      wait: (d) async {
        waited.add(d);
        onWait?.call();
      },
      language: () => 'es',
    );

    setUp(() {
      server = FakeCloud();
      store = _Store();
      links = _Links();
      waited = [];
      onWait = null;
    });

    Future<void> signUp(CloudAccount account) => account.signUp(
      name: 'Ana',
      email: 'ana@example.com',
      password: 'long enough password',
    );

    test('on the web, nobody signed in: no checkout opens', () async {
      final account = server.webAccount();
      await account.restore();
      final bridge = bridgeOver(account);
      expect(bridge.needsSignIn, isTrue);
      final [offer, _] = await bridge.offers();
      expect(await bridge.buy(offer), PurchaseOutcome.failed);
      expect(store.checkouts, isEmpty);
      expect(links.opened, isEmpty);
    });

    test('the prices never wait for the session: no token, signed in or '
        'not', () async {
      server.more = (r, _) async => r.url.path == '/api/plan/dodo'
          ? http.Response(jsonEncode(_offersAnswer), 200)
          : null;
      final account = server.webAccount();
      await account.restore();
      final cloud = CloudDodoStore(account);
      expect(await cloud.offers('es'), hasLength(2));
      await signUp(account);
      expect(await cloud.offers('es'), hasLength(2));
      expect(server.to('/api/plan/dodo'), hasLength(2));
      for (final r in server.to('/api/plan/dodo')) {
        expect(
          r.headers.keys.map((h) => h.toLowerCase()),
          isNot(contains('authorization')),
        );
      }
    });

    test('the prices are asked for once and reused; a failure is not kept, '
        'and another language asks again', () async {
      var asked = 0;
      var fail = true;
      server.more = (r, _) async {
        if (r.url.path != '/api/plan/dodo') return null;
        asked++;
        return fail
            ? http.Response('{}', 503)
            : http.Response(jsonEncode(_offersAnswer), 200);
      };
      final account = server.webAccount();
      await account.restore();
      var language = 'en';
      final bridge = DodoBridge(
        account: account,
        store: CloudDodoStore(account),
        links: links,
        language: () => language,
      );
      await bridge.warmOffers();
      expect(asked, 1);
      fail = false;
      final both = await Future.wait([bridge.offers(), bridge.offers()]);
      expect(both.first, hasLength(2));
      expect(await bridge.offers(), hasLength(2));
      expect(asked, 2);
      language = 'es';
      expect(await bridge.offers(), hasLength(2));
      expect(asked, 3);
    });

    test(
      'the checkout waited for can be opened again until it is paid',
      () async {
        final account = server.webAccount();
        await account.restore();
        await signUp(account);
        final bridge = bridgeOver(account);
        expect(bridge.checkoutPage.value, isNull);
        final seen = <Uri?>[];
        onWait = () {
          seen.add(bridge.checkoutPage.value);
          if (waited.length == 2) server.serverPlan = 'plus';
        };
        final [offer, _] = await bridge.offers();
        expect(await bridge.buy(offer), PurchaseOutcome.bought);
        expect(seen, [store.url, store.url]);
        expect(bridge.checkoutPage.value, isNull);
      },
    );

    test('names only the plan; paid in the browser, it is bought once the '
        'server says so, refreshing within its limit', () async {
      final account = server.webAccount();
      await account.restore();
      await signUp(account);
      final bridge = bridgeOver(account);
      expect(bridge.needsSignIn, isFalse);
      final [offer, _] = await bridge.offers();
      server.planRefreshAnswer = (
        200,
        {'ok': true, 'plus': false, 'until': null},
      );
      onWait = () {
        if (waited.length == 7) server.serverPlan = 'plus';
      };
      expect(await bridge.buy(offer), PurchaseOutcome.bought);
      expect(waited, hasLength(7), reason: 'stops looking once it is on');
      expect(store.checkouts, [('yearly', 'es')]);
      expect(links.opened.single.host, 'test.checkout.dodopayments.com');
      expect(
        server.to('/api/plan/refresh').length,
        lessThanOrEqualTo(2),
        reason: 'every fifth look',
      );
    });

    test('never paid: cancelled after the whole wait, every fifth look a '
        'refresh', () async {
      final account = server.webAccount();
      await account.restore();
      await signUp(account);
      server.planRefreshAnswer = (
        200,
        {'ok': true, 'plus': false, 'until': null},
      );
      final bridge = bridgeOver(account);
      final [_, monthly] = await bridge.offers();
      expect(await bridge.buy(monthly), PurchaseOutcome.cancelled);
      final looks =
          DodoBridge.handOffFor.inSeconds ~/ DodoBridge.handOffEvery.inSeconds;
      expect(waited, hasLength(looks));
      expect(server.to('/api/plan/refresh'), hasLength(looks ~/ 5));
      expect(store.checkouts.single.$1, 'monthly');
    });

    test('no link, a browser that cannot open, or one that refuses: failed, '
        'and the server is not asked', () async {
      final account = server.webAccount();
      await account.restore();
      await signUp(account);
      final [offer, _] = await bridgeOver(account).offers();

      store.url = null;
      expect(await bridgeOver(account).buy(offer), PurchaseOutcome.failed);
      store.url = Uri.parse('https://test.checkout.dodopayments.com/cks_1');
      links.answer = false;
      expect(await bridgeOver(account).buy(offer), PurchaseOutcome.failed);
      links = _Links(canOpen: false);
      expect(await bridgeOver(account).buy(offer), PurchaseOutcome.failed);
      expect(waited, isEmpty);
      expect(server.to('/api/plan/refresh'), isEmpty);
    });

    test('already Formea+: nothing opens, and the server\'s plan is read '
        'again', () async {
      final account = server.webAccount();
      await account.restore();
      await signUp(account);
      store
        ..url = null
        ..error = DodoCheckoutError.alreadyPlus;
      server.planRefreshAnswer = (
        200,
        {'ok': true, 'plus': true, 'until': null},
      );
      final bridge = bridgeOver(account);
      final [offer, _] = await bridge.offers();
      expect(await bridge.buy(offer), PurchaseOutcome.bought);
      expect(links.opened, isEmpty);
    });

    test(
      'a device account (the desktops) is made before the checkout',
      () async {
        final account = server.account();
        final bridge = bridgeOver(account);
        expect(bridge.needsSignIn, isFalse);
        final plan = PlanStore.memory(bridge: bridge);
        final link = PlanAccountLink(plan, account);
        addTearDown(link.dispose);
        links.onOpen = () => server.serverPlan = 'plus';
        final [offer, _] = await plan.offers();
        expect(await plan.buy(offer), PurchaseOutcome.bought);
        expect(account.isDeviceAccount, isTrue);
        expect(plan.isPlus, isTrue);
        expect(plan.buysElsewhere, isFalse);
      },
    );

    test('manage asks the server for the portal', () async {
      final account = server.webAccount();
      final bridge = bridgeOver(account);
      expect(await bridge.manage(), isA<DodoPortalNone>());
      store.portalAnswer = DodoPortalLink(
        Uri.parse('https://customer.dodopayments.com/s'),
      );
      expect(await bridge.manage(), isA<DodoPortalLink>());
    });
  });
}
