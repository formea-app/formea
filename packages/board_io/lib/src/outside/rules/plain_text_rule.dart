library;

import '../outside_notice.dart';
import '../own_payload.dart';
import '../plan_builder.dart';
import '../text_box.dart';
import '../text_forms.dart';
import 'outside_rule.dart';

final class PlainTextRule extends OutsideRule {
  const PlainTextRule();

  @override
  int get number => 7;

  @override
  bool recognises(ItemView item) =>
      item.plainText != null && item.plainPayload is NotPayload;

  @override
  bool apply(ItemView item, PlanBuilder builder) {
    final plain = item.plainText!;
    if (plain.truncated) builder.notices.add(OutsideNoticeKind.textTruncated);
    if (!isBlank(plain.text)) builder.addPiece(textPiece(plain.text, builder));
    return true;
  }
}
