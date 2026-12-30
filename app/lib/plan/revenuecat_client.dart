library;

import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'purchase_bridge.dart';
import 'revenuecat_bridge.dart';

final class PurchasesRcClient implements RcClient {
  const PurchasesRcClient();

  static const String offeringId = 'default';

  @override
  Future<void> configure(
    String apiKey, {
    String? appUserId,
    required void Function(RcCustomer customer) onChange,
  }) async {
    await Purchases.configure(
      PurchasesConfiguration(apiKey)..appUserID = appUserId,
    );
    Purchases.addCustomerInfoUpdateListener(
      (info) => onChange(_customer(info)),
    );
  }

  @override
  Future<List<RcPackage>> packages() async {
    final offerings = await Purchases.getOfferings();
    final offering = offerings.getOffering(offeringId) ?? offerings.current;
    if (offering == null) return const [];
    return [
      for (final p in offering.availablePackages)
        if (_kindOf(p.packageType) case final kind?)
          RcPackage(
            productId: normalizeProductId(p.storeProduct.identifier),
            kind: kind,
            price: p.storeProduct.priceString,
            trialDays: _trialDays(p.storeProduct),
            amount: p.storeProduct.price,
            currencyCode: p.storeProduct.currencyCode,
            perMonth: kind == OfferKind.lifetime
                ? null
                : p.storeProduct.pricePerMonthString,
            native: p,
          ),
    ];
  }

  @override
  Future<RcCustomer> purchase(RcPackage package) async {
    try {
      final result = await Purchases.purchase(
        PurchaseParams.package(package.native! as Package),
      );
      return _customer(result.customerInfo);
    } on PlatformException catch (e) {
      if (PurchasesErrorHelper.getErrorCode(e) ==
          PurchasesErrorCode.purchaseCancelledError) {
        throw const RcCancelled();
      }
      rethrow;
    }
  }

  @override
  Future<RcCustomer> customer() async =>
      _customer(await Purchases.getCustomerInfo());

  @override
  Future<RcCustomer> restore() async =>
      _customer(await Purchases.restorePurchases());

  @override
  Future<RcCustomer> sync() async =>
      _customer((await Purchases.syncPurchasesForResult()).customerInfo);

  @override
  Future<RcCustomer> logIn(String appUserId) async =>
      _customer((await Purchases.logIn(appUserId)).customerInfo);

  @override
  Future<RcCustomer> logOut() async => _customer(await Purchases.logOut());

  @override
  Future<bool> isAnonymous() => Purchases.isAnonymous;

  static RcCustomer _customer(CustomerInfo info) {
    final plus = info.entitlements.active[PlanProducts.entitlement];
    return RcCustomer(
      plusActive: plus != null,
      productId: plus?.productIdentifier,
    );
  }

  static OfferKind? _kindOf(PackageType t) => switch (t) {
    PackageType.annual => OfferKind.yearly,
    PackageType.monthly => OfferKind.monthly,
    PackageType.lifetime => OfferKind.lifetime,
    _ => null,
  };

  static int _trialDays(StoreProduct product) {
    final intro = product.introductoryPrice;
    if (intro != null && intro.price == 0) {
      return _days(intro.periodUnit, intro.periodNumberOfUnits * intro.cycles);
    }
    final free = product.defaultOption?.freePhase?.billingPeriod;
    if (free != null) return _days(free.unit, free.value);
    return 0;
  }

  static int _days(PeriodUnit unit, int n) => switch (unit) {
    PeriodUnit.day => n,
    PeriodUnit.week => 7 * n,
    PeriodUnit.month => 30 * n,
    PeriodUnit.year => 365 * n,
    PeriodUnit.unknown => 0,
  };
}
