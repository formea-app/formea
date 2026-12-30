library;

import 'dart:async';

import 'purchase_bridge.dart';

final class RcPackage {
  const RcPackage({
    required this.productId,
    required this.kind,
    required this.price,
    this.trialDays = 0,
    this.amount,
    this.currencyCode,
    this.perMonth,
    this.native,
  });

  final String productId;

  final OfferKind kind;

  final String price;

  final int trialDays;

  final double? amount;

  final String? currencyCode;

  final String? perMonth;

  final Object? native;
}

final class RcCustomer {
  const RcCustomer({required this.plusActive, this.productId});

  final bool plusActive;

  final String? productId;

  Set<String> get owned => {
    if (plusActive) PlanProducts.entitlement,
    if (plusActive && productId != null) normalizeProductId(productId!),
  };
}

final class RcCancelled implements Exception {
  const RcCancelled();
}

abstract interface class RcClient {
  Future<void> configure(
    String apiKey, {
    String? appUserId,
    required void Function(RcCustomer customer) onChange,
  });

  Future<List<RcPackage>> packages();

  Future<RcCustomer> purchase(RcPackage package);

  Future<RcCustomer> customer();

  Future<RcCustomer> restore();

  Future<RcCustomer> sync();

  Future<RcCustomer> logIn(String appUserId);

  Future<RcCustomer> logOut();

  Future<bool> isAnonymous();
}

String normalizeProductId(String id) {
  final i = id.indexOf(':');
  return i < 0 ? id : id.substring(0, i);
}

final class RevenueCatBridge implements PurchaseBridge {
  RevenueCatBridge({required this.client, required this.apiKey});

  final RcClient client;

  final String apiKey;

  final StreamController<Set<String>> _updates =
      StreamController<Set<String>>.broadcast();
  final Map<String, RcPackage> _packages = {};
  Future<void>? _ready;
  Future<void> _identity = Future.value();
  String? _wanted;
  String? _user;

  @override
  bool get canSell => true;

  @override
  Stream<Set<String>> get updates => _updates.stream;

  Future<void> _configured() => _ready ??= () async {
    _user = _wanted;
    await client.configure(
      apiKey,
      appUserId: _user,
      onChange: (c) {
        if (!_updates.isClosed) _updates.add(c.owned);
      },
    );
  }();

  @override
  Future<List<PlanOffer>> offers() async {
    await _configured();
    final packages = await client.packages();
    _packages
      ..clear()
      ..addEntries([for (final p in packages) MapEntry(p.productId, p)]);
    const order = PlanProducts.all;
    int rank(RcPackage p) {
      final i = order.indexOf(p.productId);
      return i < 0 ? order.length + p.kind.index : i;
    }

    final sorted = [...packages]..sort((a, b) => rank(a).compareTo(rank(b)));
    return [
      for (final p in sorted)
        PlanOffer(
          id: p.productId,
          kind: p.kind,
          price: p.price,
          trialDays: p.trialDays,
          amount: p.amount,
          currencyCode: p.currencyCode,
          perMonth: p.perMonth,
        ),
    ];
  }

  @override
  Future<PurchaseOutcome> buy(PlanOffer offer) async {
    await _configured();
    var package = _packages[offer.id];
    if (package == null) {
      await offers();
      package = _packages[offer.id];
    }
    if (package == null) return PurchaseOutcome.failed;
    try {
      final c = await client.purchase(package);
      _updates.add(c.owned);
      return c.plusActive ? PurchaseOutcome.bought : PurchaseOutcome.failed;
    } on RcCancelled {
      return PurchaseOutcome.cancelled;
    }
  }

  @override
  Future<Set<String>> owned() async {
    await _configured();
    return (await client.restore()).owned;
  }

  @override
  Future<Set<String>?> current() async {
    await _configured();
    return (await client.customer()).owned;
  }

  @override
  Future<Set<String>?> claim() async {
    await _configured();
    await _identity;
    return (await client.sync()).owned;
  }

  @override
  Future<void> identify(String? accountId) {
    _wanted = accountId;
    final switching = _identity.then((_) => _switchUser());
    _identity = switching.catchError((Object _) {});
    return switching;
  }

  Future<void> _switchUser() async {
    await _configured();
    final want = _wanted;
    if (want == _user) return;
    if (want != null) {
      await client.logIn(want);
    } else if (!await client.isAnonymous()) {
      await client.logOut();
    }
    _user = want;
  }
}
