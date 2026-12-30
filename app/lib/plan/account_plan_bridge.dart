library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../cloud/cloud_account.dart';
import '../cloud/plan_refresh.dart';
import 'purchase_bridge.dart';

final class AccountPlanBridge implements PurchaseBridge {
  AccountPlanBridge(this.account);

  final CloudAccount account;

  static const Set<String> _plus = {PlanProducts.entitlement};

  @override
  bool get canSell => true;

  @override
  Future<List<PlanOffer>> offers() async => const [];

  @override
  Future<PurchaseOutcome> buy(PlanOffer offer) async => PurchaseOutcome.failed;

  @override
  Future<Set<String>> owned() async {
    if (!account.isSignedIn) return const {};
    switch (await refreshServerPlan(account)) {
      case PlanRefresh.plus:
        return _plus;
      case PlanRefresh.free:
        return const {};
      case PlanRefresh.failed:
        final known = await current();
        if (known == null) throw const CloudException(AccountProblem.network);
        return known;
    }
  }

  @override
  Future<Set<String>?> current() async {
    if (!account.isSignedIn) {
      return account.isRestored ? const {} : null;
    }
    final http.Response r;
    try {
      r = await account.authorizedSend(
        (bearer) =>
            http.Request(
                'POST',
                account.config.backend.resolve('/rest/rpc/ai_allowance'),
              )
              ..headers.addAll(account.backendHeaders(bearer))
              ..body = '{}',
      );
    } on CloudException catch (e) {
      return e.problem == AccountProblem.signedOut ? const {} : null;
    }
    if (r.statusCode != 200) return null;
    try {
      if (jsonDecode(r.body) case {'plan': final String plan}) {
        return plan == 'plus' ? _plus : const {};
      }
    } on FormatException {}
    return null;
  }

  @override
  Future<Set<String>?> claim() async => null;

  @override
  Future<void> identify(String? accountId) async {}

  @override
  Stream<Set<String>> get updates => const Stream.empty();
}
