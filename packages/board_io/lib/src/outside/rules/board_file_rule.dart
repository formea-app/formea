library;

import '../plan_builder.dart';
import 'outside_rule.dart';

const String boardExtension = 'board';

final class BoardFileRule extends OutsideRule {
  const BoardFileRule();

  @override
  int get number => 8;

  @override
  bool recognises(ItemView item) => item.item.extension == boardExtension;

  @override
  bool apply(ItemView item, PlanBuilder builder) {
    builder.openAsDocument(item.item);
    return true;
  }
}
