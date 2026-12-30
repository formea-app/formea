library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../storage/storage_fs.dart';
import 'account_plan_bridge.dart';
import 'plan.dart';
import 'purchase_bridge.dart';

abstract interface class PurchaseHooks {
  Future<void> beforePurchase();

  Future<void> afterPurchase();
}

final class PlanStore extends ChangeNotifier {
  PlanStore._(this._fs, this._path, this.bridge, this._owned) {
    _updates = bridge.updates.listen(_setOwned);
  }

  PlanStore.memory({
    PurchaseBridge bridge = const NoStoreBridge(),
    Set<String> owned = const {},
  }) : this._(null, '', bridge, Set.of(owned));

  static Future<PlanStore> open(
    StorageFs fs,
    String path,
    PurchaseBridge bridge,
  ) async {
    final owned = <String>{};
    try {
      final bytes = await fs.read(path);
      if (bytes != null) {
        final json = jsonDecode(utf8.decode(bytes));
        if (json case {'owned': final List<Object?> ids}) {
          owned.addAll(ids.whereType<String>());
        }
      }
    } on Object {}
    return PlanStore._(fs, path, bridge, owned);
  }

  final StorageFs? _fs;
  final String _path;

  final PurchaseBridge bridge;

  Set<String> _owned;
  late final StreamSubscription<Set<String>> _updates;

  bool get sells => bridge.canSell;

  bool get buysElsewhere => bridge is AccountPlanBridge;

  bool get isPreview => bridge is PreviewPurchaseBridge;

  int get revision => _revision;
  int _revision = 0;

  bool get isPlus => _owned.any(PlanProducts.grantsPlus);

  bool get isLifetime => _owned.contains(PlanProducts.lifetime);

  bool includesAi = false;

  bool includesCloud = false;

  bool includesVideo = false;

  PurchaseHooks? hooks;

  static const Duration afterPurchaseWait = Duration(seconds: 8);

  PlusTries? tries;

  Future<int?> Function()? aiActionsLeft;

  bool _activated = false;

  bool takeActivation() {
    final was = _activated;
    _activated = false;
    return was;
  }

  bool allows(PlusFeature feature) => !sells || isPlus;

  bool paperLocked(String? id) =>
      !allows(PlusFeature.allPapers) && PlanRules.paperNeedsPlus(id);

  bool coverLocked(String? id) =>
      !allows(PlusFeature.allCovers) && PlanRules.coverNeedsPlus(id);

  bool get templatesLocked => !allows(PlusFeature.documentTemplates);

  bool get librariesLocked => !allows(PlusFeature.externalLibraries);

  Future<List<PlanOffer>> offers() async {
    try {
      return await bridge.offers();
    } on Object {
      return const [];
    }
  }

  Future<PurchaseOutcome> buy(PlanOffer offer) async {
    try {
      await hooks?.beforePurchase();
    } on Object {}
    final wasPlus = isPlus;
    final PurchaseOutcome outcome;
    try {
      outcome = await bridge.buy(offer);
    } on Object {
      return PurchaseOutcome.failed;
    }
    if (outcome == PurchaseOutcome.bought) {
      await _setOwned({..._owned, offer.id});
      if (!wasPlus && isPlus) _activated = true;
      await _afterPurchase();
    }
    return outcome;
  }

  Future<void> _afterPurchase() async {
    try {
      await hooks?.afterPurchase().timeout(afterPurchaseWait);
    } on Object {}
  }

  Future<bool> restore() async {
    final wasPlus = isPlus;
    try {
      final owned = await bridge.owned();
      await _setOwned(isPreview ? {..._owned, ...owned} : owned);
    } on Object {}
    if (isPlus) {
      if (!wasPlus) _activated = true;
      await _afterPurchase();
    }
    return isPlus;
  }

  Future<bool>? _claiming;

  Future<bool> claim() {
    if (isPlus) return Future.value(true);
    return _claiming ??= _claim().whenComplete(() => _claiming = null);
  }

  Future<bool> _claim() async {
    try {
      final owned = await bridge.claim();
      if (owned != null) await _setOwned(owned);
    } on Object {}
    if (isPlus) await _afterPurchase();
    return isPlus;
  }

  Future<void> tellServer() => _afterPurchase();

  Future<bool> identify(String? accountId) async {
    try {
      await bridge.identify(accountId);
    } on Object {
      return false;
    }
    await refresh();
    return true;
  }

  Future<void> refresh() async {
    try {
      final owned = await bridge.current();
      if (owned != null) await _setOwned(owned);
    } on Object {}
  }

  Future<void> debugReset() => _setOwned(const {});

  @override
  void dispose() {
    unawaited(_updates.cancel());
    super.dispose();
  }

  Future<void> _setOwned(Set<String> owned) async {
    if (setEquals(owned, _owned)) return;
    _owned = Set.of(owned);
    _revision++;
    notifyListeners();
    final fs = _fs;
    if (fs == null) return;
    try {
      await fs.writeAtomic(
        _path,
        utf8.encode(jsonEncode({'owned': _owned.toList()..sort()})),
      );
    } on Object {}
  }
}
