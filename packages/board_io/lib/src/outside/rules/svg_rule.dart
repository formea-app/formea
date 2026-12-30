library;

import '../plan_builder.dart';
import 'outside_rule.dart';

final class SvgRule extends OutsideRule {
  const SvgRule();

  @override
  int get number => 4;

  @override
  bool get isActive => false;

  @override
  bool recognises(ItemView item) {
    if (item.form(svgType) != null) return true;
    if (item.item.extension == 'svg' && item.item.forms.isNotEmpty) {
      return true;
    }
    final head = item.plainHead?.trimLeft();
    return head != null && head.startsWith('<') && head.contains('<svg');
  }

  @override
  bool apply(ItemView item, PlanBuilder builder) => false;
}
