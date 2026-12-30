import 'package:board_app/plan/account_plan_bridge.dart';
import 'package:board_app/plan/dodo_bridge.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/plan/store_choice.dart';
import 'package:board_app/platform/url_opener.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';

final class _RevenueCat implements PurchaseBridge {
  _RevenueCat(this.key);
  final String key;
  final PurchaseBridge _none = const NoStoreBridge();

  @override
  bool get canSell => true;

  @override
  Future<List<PlanOffer>> offers() => _none.offers();

  @override
  Future<PurchaseOutcome> buy(PlanOffer offer) => _none.buy(offer);

  @override
  Future<Set<String>> owned() => _none.owned();

  @override
  Future<Set<String>?> current() => _none.current();

  @override
  Future<Set<String>?> claim() => _none.claim();

  @override
  Future<void> identify(String? accountId) => _none.identify(accountId);

  @override
  Stream<Set<String>> get updates => _none.updates;
}

void main() {
  final server = FakeCloud();

  PurchaseBridge choose({
    required bool web,
    TargetPlatform platform = TargetPlatform.windows,
    bool cloud = true,
    bool dodo = false,
    String apple = '',
    String google = '',
    bool preview = false,
  }) => choosePurchaseBridge(
    web: web,
    platform: platform,
    cloud: cloud ? (web ? server.webAccount() : server.account()) : null,
    dodo: dodo,
    dodoBridge: (account) => DodoBridge(
      account: account,
      store: CloudDodoStore(account),
      links: const NoUrlOpener(),
    ),
    revenueCat: _RevenueCat.new,
    appleKey: apple,
    googleKey: google,
    preview: preview,
  );

  group('the web', () {
    test('made to sell through Dodo: Dodo', () {
      final b = choose(web: true, dodo: true);
      expect(b, isA<DodoBridge>());
      expect(b.canSell, isTrue);
    });

    test('otherwise: the account\'s plan, as before', () {
      expect(choose(web: true), isA<AccountPlanBridge>());
    });

    test('without a cloud: nothing sold, nothing limited, even made to '
        'sell through Dodo or in a debug build', () {
      for (final b in [
        choose(web: true, cloud: false),
        choose(web: true, cloud: false, dodo: true, preview: true),
      ]) {
        expect(b, isA<NoStoreBridge>());
        expect(b.canSell, isFalse);
      }
    });
  });

  group('the app stores', () {
    test('RevenueCat with the platform\'s key; Dodo is never chosen', () {
      for (final (platform, key) in [
        (TargetPlatform.iOS, 'apple'),
        (TargetPlatform.macOS, 'apple'),
        (TargetPlatform.android, 'google'),
      ]) {
        final b = choose(
          web: false,
          platform: platform,
          dodo: true,
          apple: 'apple',
          google: 'google',
        );
        expect(b, isA<_RevenueCat>(), reason: platform.name);
        expect((b as _RevenueCat).key, key);
      }
    });

    test('without a key: the stand-in store in previews, else none, '
        'even made to sell through Dodo', () {
      expect(
        choose(web: false, platform: TargetPlatform.iOS, dodo: true),
        isA<NoStoreBridge>(),
      );
      expect(
        choose(
          web: false,
          platform: TargetPlatform.android,
          dodo: true,
          preview: true,
        ),
        isA<PreviewPurchaseBridge>(),
      );
    });
  });

  group('Windows and Linux', () {
    test('made to sell through Dodo: Dodo in the browser', () {
      for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
        final b = choose(web: false, platform: platform, dodo: true);
        expect(b, isA<DodoBridge>(), reason: platform.name);
      }
    });

    test('without Dodo or without a cloud: as before', () {
      expect(choose(web: false), isA<NoStoreBridge>());
      expect(
        choose(web: false, dodo: true, cloud: false),
        isA<NoStoreBridge>(),
      );
      expect(choose(web: false, preview: true), isA<PreviewPurchaseBridge>());
    });
  });
}
