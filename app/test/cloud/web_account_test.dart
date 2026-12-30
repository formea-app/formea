import 'dart:async';
import 'dart:convert';

import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/cloud/cloud_config.dart';
import 'package:board_app/cloud/credential_store.dart';
import 'package:board_app/plan/account_plan_bridge.dart';
import 'package:board_app/plan/plan_account.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';

final class _SharedStore implements CredentialStore, CredentialChanges {
  final StreamController<void> _c = StreamController.broadcast(sync: true);
  String? value;

  @override
  Stream<void> get changes => _c.stream;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async => this.value = value;

  @override
  Future<void> delete() async => value = null;

  void changedElsewhere() => _c.add(null);
}

void main() {
  late FakeCloud server;
  late MemoryCredentialStore store;
  late CloudAccount account;

  setUp(() {
    server = FakeCloud();
    store = MemoryCredentialStore();
    account = server.webAccount(store);
  });

  Future<void> signUp([CloudAccount? a]) async {
    expect(
      await (a ?? account).signUp(
        name: 'Ana',
        email: 'ana@example.com',
        password: 'long enough',
      ),
      isNull,
    );
  }

  test('the session travels in the token-mode headers only', () async {
    await signUp();
    expect(account.isSignedIn, isTrue);
    final start = server.to('/auth/sign-up/email').single;
    expect(start.headers['X-AmplifyGen3-Session'], '');
    expect(start.headers['apikey'], 'publishable-key');
    expect(await account.token(), startsWith('token-'));
    final token = server.to('/auth/token').single;
    expect(token.headers['X-AmplifyGen3-Session'], startsWith('session='));
    for (final r in server.requests) {
      expect(
        r.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('cookie')),
      );
      expect(
        r.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('origin')),
      );
    }
    final kept = jsonDecode(store.value!) as Map<String, Object?>;
    expect((kept['cookies']! as Map).keys, {'session'});
    expect(kept.containsKey('device'), isFalse);
  });

  test('a reload restores the session; signing out clears the store', () async {
    await signUp();
    final again = server.webAccount(store);
    await again.restore();
    expect(again.isSignedIn, isTrue);
    expect(await again.token(), startsWith('token-'));
    await again.signOut();
    expect(store.value, isNull);
    expect(
      server.to('/auth/sign-out').single.headers['X-AmplifyGen3-Session'],
      startsWith('session='),
    );
  });

  test('no device account is made, and nothing is sent for one', () async {
    await account.restore();
    expect(await account.ensureDeviceAccount(), AccountProblem.signedOut);
    expect(account.isSignedIn, isFalse);
    expect(server.requests, isEmpty);
    expect(store.value, isNull);
  });

  test('a tab follows another tab signing in and out', () async {
    final shared = _SharedStore();
    final one = server.webAccount(shared);
    final two = server.webAccount(shared);
    await one.restore();
    await two.restore();
    await signUp(one);
    shared.changedElsewhere();
    await pumpEventQueue();
    expect(two.isSignedIn, isTrue);
    expect(two.profile!.email, 'ana@example.com');
    await one.signOut();
    shared.changedElsewhere();
    await pumpEventQueue();
    expect(two.isSignedIn, isFalse);
    expect(two.needsSignInAgain, isFalse);
  });

  group('the plan follows the account', () {
    late PlanStore plan;
    late PlanAccountLink link;

    setUp(() {
      plan = PlanStore.memory(bridge: AccountPlanBridge(account));
      link = PlanAccountLink(plan, account);
    });

    tearDown(() => link.dispose());

    test('nothing is sold, and the limits are on', () async {
      expect(plan.sells, isTrue);
      expect(plan.buysElsewhere, isTrue);
      expect(await plan.offers(), isEmpty);
      expect(
        await plan.buy(
          const PlanOffer(id: 'plus_yearly', kind: OfferKind.yearly, price: ''),
        ),
        PurchaseOutcome.failed,
      );
      expect(plan.isPlus, isFalse);
    });

    test('signing in with an account that has the plan turns it on', () async {
      server.serverPlan = 'plus';
      await account.restore();
      link.start();
      await pumpEventQueue();
      expect(plan.isPlus, isFalse);
      await signUp();
      await pumpEventQueue();
      expect(plan.isPlus, isTrue);
      await account.signOut();
      await pumpEventQueue();
      expect(plan.isPlus, isFalse);
    });

    test('a free account stays free; checking again asks the store', () async {
      await account.restore();
      link.start();
      await signUp();
      await pumpEventQueue();
      expect(plan.isPlus, isFalse);
      expect(await plan.restore(), isTrue);
      expect(server.to('/api/plan/refresh'), hasLength(1));
    });

    test('an unreachable server changes nothing', () async {
      server.serverPlan = 'plus';
      await account.restore();
      link.start();
      await signUp();
      await pumpEventQueue();
      expect(plan.isPlus, isTrue);
      server.offline = true;
      await plan.refresh();
      expect(await plan.restore(), isTrue);
      expect(plan.isPlus, isTrue);
    });
  });

  group('the site of a page', () {
    final config = CloudConfig(
      backend: Uri.parse('https://api.example.com'),
      publishableKey: 'k',
      site: Uri.parse('https://example.com'),
    );

    test('is the page\'s own origin over https', () {
      final c = config.servedFrom(Uri.parse('https://www.example.org/join/#t'));
      expect(c.site, Uri.parse('https://www.example.org'));
      expect(c.backend, config.backend);
      expect(c.publishableKey, 'k');
      expect(
        config.servedFrom(Uri.parse('https://example.com/')),
        same(config),
      );
    });

    test('stays the configured one on a developer\'s localhost', () {
      expect(
        config.servedFrom(Uri.parse('http://localhost:8787/')),
        same(config),
      );
    });
  });
}
