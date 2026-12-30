library;

import '../node_json.dart';
import '../outside_content.dart';
import '../outside_notice.dart';
import '../own_payload.dart';
import '../plan_builder.dart';
import '../plan_layout.dart';
import 'outside_rule.dart';

final class OwnNodesRule extends OutsideRule {
  const OwnNodesRule();

  @override
  int get number => 1;

  @override
  bool recognises(ItemView item) =>
      item.form(OutsideContent.ownType) != null ||
      item.form(htmlType) != null ||
      (item.plainHead?.trimLeft().startsWith('{') ?? false);

  @override
  bool apply(ItemView item, PlanBuilder builder) {
    var newer = false;
    for (final read in _reads(item)) {
      switch (read()) {
        case ReadPayload(:final payload):
          _add(payload, builder);
          return true;
        case NewerPayload():
          newer = true;
        case NotPayload():
          break;
      }
    }
    if (newer) builder.notices.add(OutsideNoticeKind.newerClipboard);
    return false;
  }

  Iterable<PayloadRead Function()> _reads(ItemView item) sync* {
    final own = item.form(OutsideContent.ownType);
    if (own != null) yield () => readPayloadBytes(own);
    final html = item.form(htmlType);
    if (html != null) yield () => readPayloadFromHtml(html);
    if (item.form(plainTextType) != null) yield () => item.plainPayload;
  }

  void _add(OwnPayload payload, PlanBuilder builder) {
    builder.borrowAssets(payload.assets);
    final bounds = nodeJsonBounds(payload.nodes);
    final dx = bounds == null ? 0.0 : -bounds.left;
    final dy = bounds == null ? 0.0 : -bounds.top;
    builder.addPiece(
      PlanPiece(
        nodes: [for (final n in payload.nodes) translateNodeJson(n, dx, dy)],
        size: bounds == null
            ? const PieceSize(0, 0)
            : PieceSize(bounds.width, bounds.height),
      ),
    );
  }
}
