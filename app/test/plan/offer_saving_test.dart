import 'package:board_app/plan/purchase_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

PlanOffer _yearly(double? amount, [String? currency = 'USD']) => PlanOffer(
  id: PlanProducts.yearly,
  kind: OfferKind.yearly,
  price: 'Y',
  amount: amount,
  currencyCode: currency,
);

PlanOffer _monthly(double? amount, [String? currency = 'USD']) => PlanOffer(
  id: PlanProducts.monthly,
  kind: OfferKind.monthly,
  price: 'M',
  amount: amount,
  currencyCode: currency,
);

void main() {
  test('the saving is the year against twelve months, rounded', () {
    expect(yearlySavingPercent([_yearly(19.99), _monthly(2.99)]), 44);
    expect(yearlySavingPercent([_monthly(10), _yearly(60)]), 50);
    expect(yearlySavingPercent([_yearly(100), _monthly(10)]), 17);
  });

  test('a lifetime offer beside them changes nothing', () {
    const lifetime = PlanOffer(
      id: PlanProducts.lifetime,
      kind: OfferKind.lifetime,
      price: 'L',
      amount: 1,
      currencyCode: 'USD',
    );
    expect(yearlySavingPercent([_yearly(60), _monthly(10), lifetime]), 50);
  });

  test('nothing is claimed without both offers', () {
    expect(yearlySavingPercent([_yearly(19.99)]), isNull);
    expect(yearlySavingPercent([_monthly(2.99)]), isNull);
    expect(yearlySavingPercent(const []), isNull);
  });

  test('nothing is claimed without the store\'s numbers', () {
    expect(yearlySavingPercent([_yearly(null), _monthly(2.99)]), isNull);
    expect(yearlySavingPercent([_yearly(19.99), _monthly(null)]), isNull);
    expect(yearlySavingPercent([_yearly(0), _monthly(2.99)]), isNull);
    expect(yearlySavingPercent([_yearly(19.99, null), _monthly(2.99)]), isNull);
  });

  test('nothing is claimed across two currencies', () {
    expect(
      yearlySavingPercent([_yearly(19.99, 'EUR'), _monthly(2.99, 'USD')]),
      isNull,
    );
  });

  test('a saving under the minimum, or none, is not a badge', () {
    expect(yearlySavingPercent([_yearly(110), _monthly(10)]), isNull);
    expect(yearlySavingPercent([_yearly(130), _monthly(10)]), isNull);
    expect(
      yearlySavingPercent([_yearly(108), _monthly(10)]),
      minYearlySavingPercent,
    );
  });
}
