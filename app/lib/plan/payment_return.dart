library;

import '../platform/page_session.dart';
import 'plan_store.dart';

const String _paidKey = 'formea.checkout.paid';
const String _buyingKey = 'formea.buying';
const Set<String> _added = {
  'subscription_id',
  'payment_id',
  'status',
  'email',
  'license_key',
};

bool noteCheckoutReturn(PageSession page) {
  final Uri at = page.location;
  final Map<String, List<String>> query;
  try {
    query = at.queryParametersAll;
  } on FormatException {
    return false;
  }
  final status = query['status']?.firstOrNull;
  if (status == null ||
      !(query.containsKey('subscription_id') ||
          query.containsKey('payment_id'))) {
    return false;
  }
  final kept = {
    for (final MapEntry(:key, :value) in query.entries)
      if (!_added.contains(key)) key: value,
  };
  page.replaceAddress(
    Uri(
      path: at.path.isEmpty ? '/' : at.path,
      queryParameters: kept.isEmpty ? null : kept,
      fragment: at.hasFragment ? at.fragment : null,
    ),
  );
  if (const {
    'active',
    'succeeded',
    'trialing',
    'processing',
    'pending',
  }.contains(status)) {
    page.write(_paidKey, '1');
  }
  return true;
}

void noteBuying(PageSession? page, {required bool buying}) =>
    page?.write(_buyingKey, buying ? '1' : null);

bool takeBuying(PageSession page) {
  final buying = page.read(_buyingKey) != null;
  if (buying) page.write(_buyingKey, null);
  return buying;
}

bool takeCheckoutPaid(PageSession page) {
  final paid = page.read(_paidKey) != null;
  if (paid) page.write(_paidKey, null);
  return paid;
}

Future<bool> awaitPaidPlan(
  PlanStore plan, {
  Future<void> Function(Duration)? wait,
}) async {
  for (var look = 0; look < 24; look++) {
    if (look > 0) {
      await (wait ?? Future<void>.delayed)(const Duration(seconds: 5));
    }
    if (look % 3 == 0) {
      await plan.restore();
    } else {
      await plan.refresh();
    }
    if (plan.isPlus) {
      plan.takeActivation();
      return true;
    }
  }
  return false;
}
