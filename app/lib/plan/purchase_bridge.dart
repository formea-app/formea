library;

enum OfferKind { monthly, yearly, lifetime }

final class PlanOffer {
  const PlanOffer({
    required this.id,
    required this.kind,
    required this.price,
    this.trialDays = 0,
    this.amount,
    this.currencyCode,
    this.perMonth,
  });

  final String id;

  final OfferKind kind;

  final String price;

  final int trialDays;

  final double? amount;

  final String? currencyCode;

  final String? perMonth;
}

const int minYearlySavingPercent = 10;

int? yearlySavingPercent(Iterable<PlanOffer> offers) {
  PlanOffer? yearly;
  PlanOffer? monthly;
  for (final o in offers) {
    if (o.kind == OfferKind.yearly) yearly ??= o;
    if (o.kind == OfferKind.monthly) monthly ??= o;
  }
  final y = yearly?.amount;
  final m = monthly?.amount;
  final currency = yearly?.currencyCode;
  if (y == null || m == null || y <= 0 || m <= 0) return null;
  if (currency == null || currency != monthly?.currencyCode) return null;
  final percent = ((1 - y / (12 * m)) * 100).round();
  return percent >= minYearlySavingPercent ? percent : null;
}

enum PurchaseOutcome { bought, cancelled, failed }

abstract final class PlanProducts {
  static const String monthly = 'plus_monthly';

  static const String yearly = 'plus_yearly';

  static const String lifetime = 'plus_lifetime';

  static const List<String> all = [yearly, monthly, lifetime];

  static const String entitlement = 'plus';

  static bool grantsPlus(String id) => id == entitlement || all.contains(id);
}

abstract interface class PurchaseBridge {
  bool get canSell;

  Future<List<PlanOffer>> offers();

  Future<PurchaseOutcome> buy(PlanOffer offer);

  Future<Set<String>> owned();

  Future<Set<String>?> current();

  Future<Set<String>?> claim();

  Future<void> identify(String? accountId);

  Stream<Set<String>> get updates;
}

final class NoStoreBridge implements PurchaseBridge {
  const NoStoreBridge();

  @override
  bool get canSell => false;

  @override
  Future<List<PlanOffer>> offers() async => const [];

  @override
  Future<PurchaseOutcome> buy(PlanOffer offer) async => PurchaseOutcome.failed;

  @override
  Future<Set<String>> owned() async => const {};

  @override
  Future<Set<String>?> current() async => null;

  @override
  Future<Set<String>?> claim() async => null;

  @override
  Future<void> identify(String? accountId) async {}

  @override
  Stream<Set<String>> get updates => const Stream.empty();
}

final class PreviewPurchaseBridge implements PurchaseBridge {
  PreviewPurchaseBridge();

  final Set<String> _bought = {};

  @override
  bool get canSell => true;

  @override
  Future<List<PlanOffer>> offers() async => const [
    PlanOffer(
      id: PlanProducts.yearly,
      kind: OfferKind.yearly,
      price: r'US$19.99',
      trialDays: 7,
      amount: 19.99,
      currencyCode: 'USD',
      perMonth: r'US$1.67',
    ),
    PlanOffer(
      id: PlanProducts.monthly,
      kind: OfferKind.monthly,
      price: r'US$2.99',
      amount: 2.99,
      currencyCode: 'USD',
    ),
    PlanOffer(
      id: PlanProducts.lifetime,
      kind: OfferKind.lifetime,
      price: r'US$49.99',
      amount: 49.99,
      currencyCode: 'USD',
    ),
  ];

  @override
  Future<PurchaseOutcome> buy(PlanOffer offer) async {
    _bought.add(offer.id);
    return PurchaseOutcome.bought;
  }

  @override
  Future<Set<String>> owned() async => Set.of(_bought);

  @override
  Future<Set<String>?> current() async => null;

  @override
  Future<Set<String>?> claim() async => null;

  @override
  Future<void> identify(String? accountId) async {}

  @override
  Stream<Set<String>> get updates => const Stream.empty();
}
