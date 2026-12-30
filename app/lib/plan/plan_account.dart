library;

import 'dart:async';

import '../cloud/cloud_account.dart';
import '../cloud/plan_refresh.dart';
import 'plan_store.dart';

final class PlanAccountLink implements PurchaseHooks {
  PlanAccountLink(this.plan, this.account) {
    if (account != null) plan.hooks = this;
  }

  final PlanStore plan;

  final CloudAccount? account;

  bool _started = false;
  bool _told = false;
  String? _last;

  bool _ownDevice = false;
  Future<bool>? _telling;
  Future<String?>? _preparing;

  void start() {
    if (_started) return;
    _started = true;
    account?.addListener(_onAccount);
    unawaited(_check());
  }

  void dispose() {
    account?.removeListener(_onAccount);
    if (identical(plan.hooks, this)) plan.hooks = null;
  }

  void _onAccount() => unawaited(_check());

  Future<String?> prepare() =>
      _preparing ??= _prepare().whenComplete(() => _preparing = null);

  Future<String?> _prepare() async {
    final a = account;
    if (a == null) return null;
    await a.ensureDeviceAccount();
    return _check();
  }

  Future<PlanRefresh> refreshServer() async {
    final a = account;
    if (a == null) return PlanRefresh.failed;
    final id = await prepare();
    if (id == null) return PlanRefresh.failed;
    return refreshServerPlan(a);
  }

  @override
  Future<void> beforePurchase() => prepare();

  @override
  Future<void> afterPurchase() async {
    if (plan.buysElsewhere) return;
    await refreshServer();
  }

  Future<String?> _check() async {
    final a = account;
    String? id;
    if (a != null && a.isSignedIn) {
      try {
        id = a.profile?.id ?? await a.userId();
      } on Object {
        id = null;
      }
      if (id == null) return null;
    }
    if (_told && id == _last) {
      return (await (_telling ?? Future.value(true))) ? id : null;
    }
    final fromDevice = _ownDevice && plan.isPlus;
    final toPerson = id != null && a != null && !a.isDeviceAccount;
    _told = true;
    _last = id;
    final telling = _tell(id, bring: fromDevice && toPerson);
    _telling = telling;
    final ok = await telling;
    if (!ok && _last == id && identical(_telling, telling)) _told = false;
    if (ok && _last == id) _ownDevice = !toPerson;
    return ok ? id : null;
  }

  Future<bool> _tell(String? id, {required bool bring}) async {
    final ok = await plan.identify(id);
    if (ok && bring && !plan.isPlus) unawaited(plan.claim());
    return ok;
  }
}
