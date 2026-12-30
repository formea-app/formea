library;

import '../plan_builder.dart';
import '../text_forms.dart';
import 'outside_rule.dart';

final class HtmlRule extends OutsideRule {
  const HtmlRule();

  @override
  int get number => 5;

  @override
  bool get isActive => false;

  @override
  bool recognises(ItemView item) {
    final bytes = item.form(htmlType);
    return bytes != null && !isBlank(decodeUtf8Prefix(bytes, headLength));
  }

  @override
  bool apply(ItemView item, PlanBuilder builder) => false;
}
