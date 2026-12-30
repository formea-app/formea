import 'dart:async';
import 'dart:convert';

import 'package:board_app/plan/plan.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

final class ScriptedBridge implements PurchaseBridge {
  PurchaseOutcome outcome = PurchaseOutcome.bought;
  Set<String> ownedNow = {};
  bool unreachable = false;

  @override
  bool get canSell => true;

  @override
  Future<List<PlanOffer>> offers() async {
    if (unreachable) throw StateError('offline');
    return const [
      PlanOffer(id: PlanProducts.yearly, kind: OfferKind.yearly, price: 'X'),
    ];
  }

  final List<String> log = [];

  bool identifyFails = false;

  @override
  Future<PurchaseOutcome> buy(PlanOffer offer) async {
    if (unreachable) throw StateError('offline');
    log.add('buy:${offer.id}');
    return outcome;
  }

  @override
  Future<Set<String>> owned() async {
    if (unreachable) throw StateError('offline');
    return ownedNow;
  }

  Set<String>? currentNow;

  final List<String?> identities = [];

  final StreamController<Set<String>> pushes =
      StreamController<Set<String>>.broadcast();

  @override
  Future<Set<String>?> current() async {
    if (unreachable) throw StateError('offline');
    return currentNow;
  }

  Set<String>? claimable;

  @override
  Future<Set<String>?> claim() async {
    if (unreachable) throw StateError('offline');
    log.add('claim');
    return claimable;
  }

  @override
  Future<void> identify(String? accountId) async {
    if (unreachable || identifyFails) throw StateError('offline');
    identities.add(accountId);
    log.add('identify:$accountId');
  }

  @override
  Stream<Set<String>> get updates => pushes.stream;
}

const PlanOffer yearly = PlanOffer(
  id: PlanProducts.yearly,
  kind: OfferKind.yearly,
  price: 'X',
);

void main() {
  test('the basic papers and the plain covers are free, the rest paid', () {
    for (final t in PaperTemplates.all) {
      expect(PlanRules.paperNeedsPlus(t.id), t.group != 'basic', reason: t.id);
    }
    expect(PlanRules.paperNeedsPlus('music.staff'), isTrue);
    expect(PlanRules.paperNeedsPlus('ruled.narrow'), isFalse);
    for (final d in CoverDesigns.all) {
      expect(PlanRules.coverNeedsPlus(d.id), d.group != 'plain', reason: d.id);
    }
  });

  test('plain paper, no cover and unknown ids never lock', () {
    expect(PlanRules.paperNeedsPlus(null), isFalse);
    expect(PlanRules.paperNeedsPlus('from.a.newer.version'), isFalse);
    expect(PlanRules.coverNeedsPlus(null), isFalse);
    expect(PlanRules.coverNeedsPlus('from.a.newer.version'), isFalse);
  });

  test('a build that cannot sell limits nothing', () {
    final plan = PlanStore.memory();
    expect(plan.sells, isFalse);
    expect(plan.isPlus, isFalse);
    expect(plan.paperLocked('music.staff'), isFalse);
    expect(plan.coverLocked(CoverDesigns.all.last.id), isFalse);
    expect(plan.templatesLocked, isFalse);
    for (final f in PlusFeature.values) {
      expect(plan.allows(f), isTrue, reason: f.name);
    }
  });

  test('the free plan keeps the basic papers; templates and imports are '
      'paid', () {
    final plan = PlanStore.memory(bridge: ScriptedBridge());
    expect(plan.paperLocked('music.staff'), isTrue);
    expect(plan.paperLocked('ruled.narrow'), isFalse);
    expect(plan.templatesLocked, isTrue);
    for (final f in PlusFeature.values) {
      expect(plan.allows(f), isFalse, reason: f.name);
    }
  });

  test('buying unlocks everything and tells the listeners once', () async {
    final plan = PlanStore.memory(bridge: ScriptedBridge());
    var told = 0;
    plan.addListener(() => told++);
    final before = plan.revision;
    expect(await plan.buy(yearly), PurchaseOutcome.bought);
    expect(plan.isPlus, isTrue);
    expect(told, 1);
    expect(plan.revision, greaterThan(before));
    expect(plan.paperLocked('music.staff'), isFalse);
    expect(plan.templatesLocked, isFalse);
    expect(plan.allows(PlusFeature.externalLibraries), isTrue);
  });

  test('a cancelled or failed purchase changes nothing', () async {
    final bridge = ScriptedBridge()..outcome = PurchaseOutcome.cancelled;
    final plan = PlanStore.memory(bridge: bridge);
    expect(await plan.buy(yearly), PurchaseOutcome.cancelled);
    expect(plan.isPlus, isFalse);
    bridge.unreachable = true;
    expect(await plan.buy(yearly), PurchaseOutcome.failed);
    expect(plan.isPlus, isFalse);
    expect(await plan.offers(), isEmpty);
  });

  test('restoring adopts what the store says, and an unreachable store '
      'takes nothing away', () async {
    final bridge = ScriptedBridge();
    final plan = PlanStore.memory(bridge: bridge);
    expect(await plan.restore(), isFalse);
    bridge.ownedNow = {PlanProducts.lifetime};
    expect(await plan.restore(), isTrue);
    bridge.unreachable = true;
    expect(await plan.restore(), isTrue);
    bridge
      ..unreachable = false
      ..ownedNow = {};
    expect(await plan.restore(), isFalse);
  });

  test('the plan is remembered between launches', () async {
    final fs = MemoryStorageFs();
    final first = await PlanStore.open(fs, 'plan.json', ScriptedBridge());
    expect(first.isPlus, isFalse);
    await first.buy(yearly);
    final again = await PlanStore.open(fs, 'plan.json', ScriptedBridge());
    expect(again.isPlus, isTrue);
  });

  test('an unreadable plan file opens as the free plan', () async {
    final fs = MemoryStorageFs();
    await fs.writeAtomic('plan.json', utf8.encode('not json'));
    final plan = await PlanStore.open(fs, 'plan.json', ScriptedBridge());
    expect(plan.isPlus, isFalse);
  });

  test(
    'the preview store sells the three offers and charges nothing',
    () async {
      final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
      expect(plan.isPreview, isTrue);
      final offers = await plan.offers();
      expect(offers.map((o) => o.id), PlanProducts.all);
      expect(offers.first.trialDays, 7);
      expect(await plan.buy(offers.first), PurchaseOutcome.bought);
      expect(plan.isPlus, isTrue);
      await plan.debugReset();
      expect(plan.isPlus, isFalse);
    },
  );

  test(
    'the store\'s user follows the account, and what it says is adopted',
    () async {
      final bridge = ScriptedBridge()..currentNow = {PlanProducts.entitlement};
      final plan = PlanStore.memory(bridge: bridge);
      await plan.identify('u1');
      expect(bridge.identities, ['u1']);
      expect(plan.isPlus, isTrue);

      bridge.currentNow = {};
      await plan.identify(null);
      expect(bridge.identities, ['u1', null]);
      expect(plan.isPlus, isFalse);

      await plan.restore();
      bridge
        ..ownedNow = {PlanProducts.monthly}
        ..currentNow = null;
      await plan.restore();
      expect(plan.isPlus, isTrue);
      await plan.refresh();
      expect(plan.isPlus, isTrue);
      bridge.unreachable = true;
      await plan.identify('u2');
      expect(plan.isPlus, isTrue);
    },
  );

  test('a change the store reports on its own is adopted', () async {
    final bridge = ScriptedBridge();
    final plan = PlanStore.memory(bridge: bridge);
    addTearDown(plan.dispose);
    bridge.pushes.add({PlanProducts.entitlement, PlanProducts.yearly});
    await Future<void>.delayed(Duration.zero);
    expect(plan.isPlus, isTrue);
    bridge.pushes.add(const {});
    await Future<void>.delayed(Duration.zero);
    expect(plan.isPlus, isFalse);
  });
}
