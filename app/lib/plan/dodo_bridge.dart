library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../cloud/cloud_account.dart';
import '../cloud/plan_refresh.dart';
import '../platform/url_opener.dart';
import 'account_plan_bridge.dart';
import 'purchase_bridge.dart';

sealed class DodoPortal {
  const DodoPortal();
}

final class DodoPortalLink extends DodoPortal {
  const DodoPortalLink(this.url);

  final Uri url;
}

final class DodoPortalEmailed extends DodoPortal {
  const DodoPortalEmailed();
}

final class DodoPortalNone extends DodoPortal {
  const DodoPortalNone();
}

enum DodoCheckoutError { alreadyPlus, failed }

abstract interface class DodoStore {
  Future<List<PlanOffer>> offers(String language);

  Future<(Uri?, DodoCheckoutError?)> checkout(String plan, String language);

  Future<DodoPortal> portal();
}

final class CloudDodoStore implements DodoStore {
  const CloudDodoStore(this.account);

  final CloudAccount account;

  Future<(int, Object?)> _ask(
    Map<String, Object?> body, {
    bool open = false,
  }) async {
    http.Request request(Map<String, String> headers) =>
        http.Request('POST', account.config.site.resolve('/api/plan/dodo'))
          ..headers.addAll(headers)
          ..body = jsonEncode(body);
    final r = open
        ? await account.sendWithoutSession(
            () => request(const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            }),
          )
        : await account.authorizedSend(
            (bearer) => request(account.siteHeaders(bearer)),
          );
    Object? answer;
    try {
      answer = jsonDecode(r.body);
    } on FormatException {
      answer = null;
    }
    return (r.statusCode, answer);
  }

  @override
  Future<List<PlanOffer>> offers(String language) async {
    final (status, answer) = await _ask({
      'action': 'offers',
      'locale': language,
    }, open: true);
    if (status != 200) throw http.ClientException('offers $status');
    return dodoOffersFrom(answer);
  }

  @override
  Future<(Uri?, DodoCheckoutError?)> checkout(
    String plan,
    String language,
  ) async {
    try {
      final (status, answer) = await _ask({
        'action': 'checkout',
        'plan': plan,
        'locale': language,
      });
      if (status == 409) return (null, DodoCheckoutError.alreadyPlus);
      if (status == 200) {
        if (answer case {'url': final String url}) {
          final uri = dodoLink(url);
          if (uri != null) return (uri, null);
        }
      }
    } on CloudException {}
    return (null, DodoCheckoutError.failed);
  }

  @override
  Future<DodoPortal> portal() async {
    try {
      final (status, answer) = await _ask({'action': 'portal'});
      if (status == 200) {
        if (answer case {'url': final String url}) {
          final uri = dodoLink(url);
          if (uri != null) return DodoPortalLink(uri);
        }
        if (answer case {'emailed': true}) return const DodoPortalEmailed();
      }
    } on CloudException {}
    return const DodoPortalNone();
  }
}

Uri? dodoLink(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
    return null;
  }
  if (uri.hasPort && uri.port != 443) return null;
  final host = uri.host.toLowerCase();
  final ours = host == 'dodopayments.com' || host.endsWith('.dodopayments.com');
  return ours ? uri : null;
}

List<PlanOffer> dodoOffersFrom(Object? answer) {
  if (answer case {'offers': final List<Object?> items}) {
    return [for (final item in items) ?_offerFrom(item)];
  }
  return const [];
}

PlanOffer? _offerFrom(Object? item) {
  if (item case {
    'id': final String id,
    'kind': final String kind,
    'price': final String price,
  } when price.isNotEmpty) {
    final offerKind = switch (kind) {
      'yearly' => OfferKind.yearly,
      'monthly' => OfferKind.monthly,
      _ => null,
    };
    if (offerKind == null || (id != 'yearly' && id != 'monthly')) return null;
    final map = item as Map;
    return PlanOffer(
      id: id == 'yearly' ? PlanProducts.yearly : PlanProducts.monthly,
      kind: offerKind,
      price: price,
      trialDays: switch (map['trial_days']) {
        final int d when d >= 0 => d,
        _ => 0,
      },
      amount: switch (map['amount']) {
        final num n => n.toDouble(),
        _ => null,
      },
      currencyCode: switch (map['currency']) {
        final String c => c,
        _ => null,
      },
      perMonth: switch (map['per_month']) {
        final String s when s.isNotEmpty => s,
        _ => null,
      },
    );
  }
  return null;
}

final class DodoBridge implements PurchaseBridge {
  DodoBridge({
    required this.account,
    required this.store,
    required this.links,
    Future<void> Function(Duration)? wait,
    String Function()? language,
  }) : _wait = wait ?? Future<void>.delayed,
       _language = language ?? _deviceLanguage,
       _server = AccountPlanBridge(account);

  final CloudAccount account;

  final DodoStore store;

  final UrlOpener links;

  ValueListenable<Uri?> get checkoutPage => _checkoutPage;
  final ValueNotifier<Uri?> _checkoutPage = ValueNotifier(null);

  final Future<void> Function(Duration) _wait;
  final String Function() _language;

  final AccountPlanBridge _server;

  static const Duration handOffFor = Duration(minutes: 15);

  static const Duration handOffEvery = Duration(seconds: 5);

  static String _deviceLanguage() =>
      PlatformDispatcher.instance.locale.languageCode == 'es' ? 'es' : 'en';

  bool get needsSignIn => !account.isSignedIn && !account.makesDeviceAccounts;

  Future<DodoPortal> manage() => store.portal();

  @override
  bool get canSell => true;

  static const Duration offersFresh = Duration(minutes: 10);

  Future<List<PlanOffer>>? _offers;
  String? _offersLanguage;
  final Stopwatch _offersAge = Stopwatch();

  @override
  Future<List<PlanOffer>> offers() {
    final language = _language();
    final kept = _offers;
    if (kept != null &&
        _offersLanguage == language &&
        _offersAge.elapsed < offersFresh) {
      return kept;
    }
    late final Future<List<PlanOffer>> asked;
    asked = store
        .offers(language)
        .then(
          (offers) {
            if (offers.isEmpty && identical(_offers, asked)) _offers = null;
            return offers;
          },
          onError: (Object e, StackTrace s) {
            if (identical(_offers, asked)) _offers = null;
            Error.throwWithStackTrace(e, s);
          },
        );
    _offersLanguage = language;
    _offersAge
      ..reset()
      ..start();
    return _offers = asked;
  }

  Future<void> warmOffers() async {
    try {
      await offers();
    } on Object {}
  }

  @override
  Future<PurchaseOutcome> buy(PlanOffer offer) async {
    final plan = switch (offer.id) {
      PlanProducts.yearly => 'yearly',
      PlanProducts.monthly => 'monthly',
      _ => null,
    };
    if (plan == null || !account.isSignedIn || !links.canOpen) {
      return PurchaseOutcome.failed;
    }
    final (url, error) = await store.checkout(plan, _language());
    if (error == DodoCheckoutError.alreadyPlus) {
      return await _isPlus(refresh: true)
          ? PurchaseOutcome.bought
          : PurchaseOutcome.failed;
    }
    if (url == null || !await links.open(url)) return PurchaseOutcome.failed;
    _checkoutPage.value = url;
    try {
      return await _awaitHandOff()
          ? PurchaseOutcome.bought
          : PurchaseOutcome.cancelled;
    } finally {
      _checkoutPage.value = null;
    }
  }

  Future<bool> _awaitHandOff() async {
    final looks = handOffFor.inMilliseconds ~/ handOffEvery.inMilliseconds;
    for (var i = 1; i <= looks; i++) {
      await _wait(handOffEvery);
      if (await _isPlus(refresh: i % 5 == 0)) return true;
    }
    return false;
  }

  Future<bool> _isPlus({required bool refresh}) async {
    if (refresh) {
      return await refreshServerPlan(account) == PlanRefresh.plus;
    }
    try {
      final owned = await _server.current();
      return owned != null && owned.any(PlanProducts.grantsPlus);
    } on Object {
      return false;
    }
  }

  @override
  Future<Set<String>> owned() => _server.owned();

  @override
  Future<Set<String>?> current() => _server.current();

  @override
  Future<Set<String>?> claim() async => null;

  @override
  Future<void> identify(String? accountId) async {}

  @override
  Stream<Set<String>> get updates => const Stream.empty();
}
