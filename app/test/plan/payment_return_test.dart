import 'package:board_app/plan/payment_return.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/memory_page.dart';
import 'plan_store_test.dart' show ScriptedBridge;

void main() {
  test('a paid checkout is noted once and leaves the address clean', () {
    final page = MemoryPage(
      'https://www.formea.io/?subscription_id=sub_1&status=active'
      '&email=a%40b.co',
    );
    expect(noteCheckoutReturn(page), isTrue);
    expect(page.location.toString(), 'https://www.formea.io/');
    expect(noteCheckoutReturn(page), isFalse, reason: 'a reload is no return');
    expect(takeCheckoutPaid(page), isTrue);
    expect(takeCheckoutPaid(page), isFalse);
  });

  test('signing in to buy is remembered once', () {
    final page = MemoryPage('https://www.formea.io/');
    noteBuying(page, buying: true);
    expect(takeBuying(page), isTrue);
    expect(takeBuying(page), isFalse);
    noteBuying(page, buying: true);
    noteBuying(page, buying: false);
    expect(takeBuying(page), isFalse);
  });

  test('a failed payment comes back too, but waits for no plan', () {
    final page = MemoryPage(
      'https://www.formea.io/?payment_id=pay_1&status=failed&ref=x',
    );
    expect(noteCheckoutReturn(page), isTrue);
    expect(page.location.toString(), 'https://www.formea.io/?ref=x');
    expect(takeCheckoutPaid(page), isFalse);
  });

  test('other addresses are left alone', () {
    for (final a in [
      'https://www.formea.io/',
      'https://www.formea.io/?status=active',
      'https://www.formea.io/?email=a%40b.co',
      'https://www.formea.io/join#token',
    ]) {
      final page = MemoryPage(a);
      expect(noteCheckoutReturn(page), isFalse, reason: a);
      expect(page.location.toString(), a);
      expect(takeCheckoutPaid(page), isFalse);
    }
  });

  test('waits until the server has the plan, and owes no welcome', () async {
    final bridge = ScriptedBridge();
    final plan = PlanStore.memory(bridge: bridge);
    addTearDown(plan.dispose);
    var waits = 0;
    final on = await awaitPaidPlan(
      plan,
      wait: (_) async {
        if (++waits == 4) bridge.currentNow = {PlanProducts.yearly};
      },
    );
    expect(on, isTrue);
    expect(waits, 4);
    expect(plan.takeActivation(), isFalse);
  });

  test('gives up when the plan never comes', () async {
    final plan = PlanStore.memory(bridge: ScriptedBridge());
    addTearDown(plan.dispose);
    var waits = 0;
    expect(await awaitPaidPlan(plan, wait: (_) async => waits++), isFalse);
    expect(waits, 23);
  });
}
