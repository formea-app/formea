import 'dart:async';

import 'package:board_app/plan/plan_account.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/plan/revenuecat_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';

final class FakeRc implements RcClient {
  final List<String> calls = [];
  String? key;
  String? user;
  bool get anonymous => user == null;
  RcCustomer customerNow = const RcCustomer(plusActive: false);
  RcCustomer? afterPurchase;
  RcCustomer? afterRestore;
  bool cancel = false;
  void Function(RcCustomer)? listener;
  List<RcPackage> offering = const [
    RcPackage(
      productId: PlanProducts.monthly,
      kind: OfferKind.monthly,
      price: '2,99 €',
      amount: 2.99,
      currencyCode: 'EUR',
    ),
    RcPackage(
      productId: PlanProducts.yearly,
      kind: OfferKind.yearly,
      price: '19,99 €',
      trialDays: 7,
      amount: 19.99,
      currencyCode: 'EUR',
      perMonth: '1,67 €',
    ),
  ];

  @override
  Future<void> configure(
    String apiKey, {
    String? appUserId,
    required void Function(RcCustomer customer) onChange,
  }) async {
    calls.add('configure:${appUserId ?? '-'}');
    key = apiKey;
    user = appUserId;
    listener = onChange;
  }

  @override
  Future<List<RcPackage>> packages() async {
    calls.add('packages');
    return offering;
  }

  @override
  Future<RcCustomer> purchase(RcPackage package) async {
    calls.add('purchase:${package.productId}');
    if (cancel) throw const RcCancelled();
    return customerNow = afterPurchase ?? customerNow;
  }

  @override
  Future<RcCustomer> customer() async => customerNow;

  @override
  Future<RcCustomer> restore() async {
    calls.add('restore');
    return customerNow = afterRestore ?? customerNow;
  }

  String? buyer;

  bool byUser = false;

  bool logInFails = false;

  @override
  Future<RcCustomer> sync() async {
    calls.add('sync');
    if (byUser && buyer != null) {
      buyer = user;
      customerNow = _plus;
    }
    return customerNow;
  }

  @override
  Future<RcCustomer> logIn(String appUserId) async {
    if (logInFails) throw StateError('offline');
    calls.add('logIn:$appUserId');
    user = appUserId;
    if (byUser) {
      customerNow = buyer == appUserId
          ? _plus
          : const RcCustomer(plusActive: false);
    }
    return customerNow;
  }

  @override
  Future<RcCustomer> logOut() async {
    calls.add('logOut');
    user = null;
    return customerNow;
  }

  @override
  Future<bool> isAnonymous() async => anonymous;
}

const _plus = RcCustomer(plusActive: true, productId: 'plus_yearly:yearly');

void main() {
  late FakeRc rc;
  late RevenueCatBridge bridge;

  setUp(() {
    rc = FakeRc();
    bridge = RevenueCatBridge(client: rc, apiKey: 'appl_public');
  });

  test('nothing is set up until the store is used', () async {
    expect(rc.calls, isEmpty);
    final offers = await bridge.offers();
    expect(rc.key, 'appl_public');
    expect(rc.calls.first, 'configure:-');
    expect(
      [for (final o in offers) o.id],
      [PlanProducts.yearly, PlanProducts.monthly],
    );
    expect(offers.first.price, '19,99 €');
    expect(offers.first.trialDays, 7);
    expect(offers.last.price, '2,99 €');
    expect(offers.first.amount, 19.99);
    expect(offers.first.currencyCode, 'EUR');
    expect(offers.first.perMonth, '1,67 €');
    expect(offers.last.perMonth, isNull);
    expect(yearlySavingPercent(offers), 44);
  });

  test('a purchase gives the plan; cancelling gives nothing', () async {
    final plan = PlanStore.memory(bridge: bridge);
    final offers = await plan.offers();
    rc.cancel = true;
    expect(await plan.buy(offers.first), PurchaseOutcome.cancelled);
    expect(plan.isPlus, isFalse);

    rc
      ..cancel = false
      ..afterPurchase = _plus;
    expect(await plan.buy(offers.first), PurchaseOutcome.bought);
    expect(plan.isPlus, isTrue);
    expect(rc.calls, contains('purchase:plus_yearly'));
  });

  test('a purchase the store did not turn into the plan failed', () async {
    final plan = PlanStore.memory(bridge: bridge);
    final offers = await plan.offers();
    expect(await plan.buy(offers.first), PurchaseOutcome.failed);
    expect(plan.isPlus, isFalse);
  });

  test('restoring asks the store; the entitlement is what counts', () async {
    final plan = PlanStore.memory(bridge: bridge);
    rc.afterRestore = const RcCustomer(
      plusActive: true,
      productId: 'plus_new_price',
    );
    expect(await plan.restore(), isTrue);
    expect(rc.calls, contains('restore'));

    rc.afterRestore = const RcCustomer(plusActive: false);
    expect(await plan.restore(), isFalse);
  });

  test('the store\'s user follows the account', () async {
    final plan = PlanStore.memory(bridge: bridge);
    await plan.identify('u1');
    expect(rc.calls.first, 'configure:u1');
    expect(rc.user, 'u1');

    await plan.identify('u1');
    expect(rc.calls.where((c) => c.startsWith('logIn')), isEmpty);

    rc.customerNow = _plus;
    await plan.identify('u2');
    expect(rc.calls.last, 'logIn:u2');
    expect(plan.isPlus, isTrue);

    rc.customerNow = const RcCustomer(plusActive: false);
    await plan.identify(null);
    expect(rc.calls.last, 'logOut');
    expect(plan.isPlus, isFalse);

    await plan.identify(null);
    expect(rc.calls.where((c) => c == 'logOut'), hasLength(1));
  });

  test('paid without an account, then signed in: the purchase follows the '
      'person to their account and nobody is asked to pay again', () async {
    rc
      ..byUser = true
      ..afterPurchase = _plus;
    final cloud = FakeCloud();
    final account = cloud.account();
    final plan = PlanStore.memory(bridge: bridge);
    final link = PlanAccountLink(plan, account)..start();
    addTearDown(link.dispose);
    expect(await plan.buy((await plan.offers()).first), PurchaseOutcome.bought);
    expect(account.isDeviceAccount, isTrue);
    rc.buyer = account.profile!.id;

    await account.signUp(
      name: 'Ana',
      email: 'ana@x.io',
      password: 'long enough password',
    );
    for (var i = 0; i < 50; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(account.isDeviceAccount, isFalse);
    expect(rc.user, cloud.ids['ana@x.io']);
    expect(plan.isPlus, isTrue);
    expect(rc.buyer, cloud.ids['ana@x.io']);
    expect(cloud.to('/api/plan/refresh'), hasLength(2));
  });

  test('between two accounts people signed in to, nothing is moved until '
      'the person is about to be asked to pay', () async {
    rc
      ..byUser = true
      ..buyer = 'u1'
      ..customerNow = _plus;
    final plan = PlanStore.memory(bridge: bridge);
    await plan.identify('u1');
    expect(plan.isPlus, isTrue);
    await plan.identify('u2');
    expect(plan.isPlus, isFalse);
    expect(rc.calls, isNot(contains('sync')));
    expect(await plan.claim(), isTrue);
    expect(rc.buyer, 'u2');
  });

  test('a store that could not be told the account says so, and is told '
      'the next time', () async {
    final plan = PlanStore.memory(bridge: bridge);
    await plan.offers();
    rc.logInFails = true;
    expect(await plan.identify('u1'), isFalse);
    rc.logInFails = false;
    expect(await plan.identify('u1'), isTrue);
    expect(rc.user, 'u1');
  });

  test('a change the store reports on its own reaches the plan', () async {
    final plan = PlanStore.memory(bridge: bridge);
    addTearDown(plan.dispose);
    await plan.offers();
    rc.listener!(_plus);
    await Future<void>.delayed(Duration.zero);
    expect(plan.isPlus, isTrue);
    rc.listener!(const RcCustomer(plusActive: false));
    await Future<void>.delayed(Duration.zero);
    expect(plan.isPlus, isFalse);
  });

  test('Google Play\'s base plan suffix is dropped', () {
    expect(normalizeProductId('plus_yearly:yearly'), 'plus_yearly');
    expect(normalizeProductId('plus_monthly'), 'plus_monthly');
    expect(_plus.owned, {PlanProducts.entitlement, PlanProducts.yearly});
  });

  test('an unreachable store leaves the plan as it was', () async {
    final plan = PlanStore.memory(bridge: _Broken());
    await plan.identify('u1');
    await plan.refresh();
    expect(plan.isPlus, isFalse);
    expect(await plan.offers(), isEmpty);
  });
}

final class _Broken implements PurchaseBridge {
  @override
  bool get canSell => true;
  @override
  Future<PurchaseOutcome> buy(PlanOffer offer) => throw StateError('x');
  @override
  Future<List<PlanOffer>> offers() => throw StateError('x');
  @override
  Future<Set<String>> owned() => throw StateError('x');
  @override
  Future<Set<String>?> current() => throw StateError('x');
  @override
  Future<Set<String>?> claim() => throw StateError('x');
  @override
  Future<void> identify(String? accountId) => throw StateError('x');
  @override
  Stream<Set<String>> get updates => const Stream.empty();
}
