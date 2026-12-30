library;

import '../outside_notice.dart';
import '../plan_builder.dart';
import 'outside_rule.dart';

final class FallbackRule extends OutsideRule {
  const FallbackRule();

  @override
  int get number => 9;

  @override
  bool recognises(ItemView item) => true;

  @override
  bool apply(ItemView item, PlanBuilder builder) {
    final label = item.label;
    if (label.isNotEmpty && builder.notices.total == item.noticesBefore) {
      builder.notices.add(OutsideNoticeKind.unsupported, detail: label);
    }
    return true;
  }
}
