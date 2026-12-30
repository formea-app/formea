library;

import 'package:board_core/board_core.dart';

import '../plan_builder.dart';
import '../text_forms.dart';
import 'outside_rule.dart';

final class LinkRule extends OutsideRule {
  const LinkRule();

  @override
  int get number => 6;

  @override
  bool get isActive => false;

  @override
  bool recognises(ItemView item) {
    final list = item.form(uriListType);
    if (list != null) {
      final lines = decodeUtf8Prefix(list, headLength)
          .split(RegExp(r'\r?\n'))
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty && !l.startsWith('#'));
      if (lines.isNotEmpty) return true;
    }
    final head = item.plainHead?.trim();
    return head != null &&
        !head.contains(RegExp(r'\s')) &&
        sanitizeLink(head) != null;
  }

  @override
  bool apply(ItemView item, PlanBuilder builder) => false;
}
