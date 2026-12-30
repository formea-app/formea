import 'package:board_app/cloud/plan_refresh.dart';
import 'package:board_app/plan/plan_account.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';
import 'plan_store_test.dart' show ScriptedBridge, yearly;

Future<void> settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('purchases belong to the signed-in account', () async {
    final cloud = FakeCloud();
    final account = cloud.account();
    final bridge = ScriptedBridge();
    final link = PlanAccountLink(PlanStore.memory(bridge: bridge), account)
      ..start();
    addTearDown(link.dispose);
    await settle();
    expect(bridge.identities, [null]);

    await account.signUp(
      name: 'Ana',
      email: 'ana@x.io',
      password: 'long enough password',
    );
    await settle();
    expect(bridge.identities, [null, cloud.ids['ana@x.io']]);

    await account.signOut();
    await settle();
    expect(bridge.identities, [null, cloud.ids['ana@x.io'], null]);
  });

  test('a build without a cloud is always anonymous', () async {
    final bridge = ScriptedBridge();
    PlanAccountLink(PlanStore.memory(bridge: bridge), null).start();
    await settle();
    expect(bridge.identities, [null]);
  });

  test('every purchase lands on an account: one is made silently and '
      'told to the store first, the server is refreshed after', () async {
    final cloud = FakeCloud();
    final account = cloud.account();
    final bridge = ScriptedBridge();
    final plan = PlanStore.memory(bridge: bridge);
    final link = PlanAccountLink(plan, account);
    addTearDown(link.dispose);
    expect(plan.hooks, same(link));
    expect(await plan.buy(yearly), PurchaseOutcome.bought);
    final id = account.profile!.id;
    expect(account.isDeviceAccount, isTrue);
    expect(bridge.log, ['identify:$id', 'buy:${PlanProducts.yearly}']);
    expect(cloud.to('/api/plan/refresh'), hasLength(1));
    expect(plan.takeActivation(), isTrue);
    expect(plan.takeActivation(), isFalse, reason: 'once per purchase');
  });

  test('a store that cannot be told does not stop the purchase, and is '
      'told on the next try', () async {
    final cloud = FakeCloud();
    final account = cloud.account();
    final bridge = ScriptedBridge()..identifyFails = true;
    final plan = PlanStore.memory(bridge: bridge);
    final link = PlanAccountLink(plan, account);
    addTearDown(link.dispose);
    expect(await plan.buy(yearly), PurchaseOutcome.bought);
    expect(bridge.log, ['buy:${PlanProducts.yearly}']);
    expect(cloud.to('/api/plan/refresh'), isEmpty);
    bridge.identifyFails = false;
    expect(await link.refreshServer(), PlanRefresh.plus);
    expect(bridge.log.last, 'identify:${account.profile!.id}');
    expect(cloud.to('/api/plan/refresh'), hasLength(1));
  });

  test('no connection: the purchase still goes ahead on the store', () async {
    final cloud = FakeCloud()..offline = true;
    final bridge = ScriptedBridge();
    final plan = PlanStore.memory(bridge: bridge);
    final link = PlanAccountLink(plan, cloud.account());
    addTearDown(link.dispose);
    expect(await plan.buy(yearly), PurchaseOutcome.bought);
    expect(plan.isPlus, isTrue);
    expect(bridge.log, ['identify:null', 'buy:${PlanProducts.yearly}']);
  });

  test('a restore that turns the plan on refreshes the server; one that '
      'finds nothing does not', () async {
    final cloud = FakeCloud();
    final account = cloud.account();
    final bridge = ScriptedBridge();
    final plan = PlanStore.memory(bridge: bridge);
    final link = PlanAccountLink(plan, account);
    addTearDown(link.dispose);
    expect(await plan.restore(), isFalse);
    expect(cloud.requests, isEmpty);
    expect(plan.takeActivation(), isFalse);
    bridge.ownedNow = {PlanProducts.entitlement};
    expect(await plan.restore(), isTrue);
    expect(cloud.to('/api/plan/refresh'), hasLength(1));
    expect(plan.takeActivation(), isTrue);
  });

  test('asked twice at the same time, the store is told once', () async {
    final cloud = FakeCloud();
    final bridge = ScriptedBridge();
    final link = PlanAccountLink(
      PlanStore.memory(bridge: bridge),
      cloud.account(),
    )..start();
    addTearDown(link.dispose);
    final ids = await Future.wait([link.prepare(), link.prepare()]);
    await settle();
    expect(ids[0], isNotNull);
    expect(ids[1], ids[0]);
    expect(cloud.to('/auth/sign-up/email'), hasLength(1));
    expect(bridge.identities.where((i) => i != null), [ids[0]]);
  });
}
