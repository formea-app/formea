library;

import '../../drawio/drawio_importer.dart';
import '../plan_builder.dart';
import 'outside_rule.dart';

const Set<String> _drawioExtensions = {'drawio', 'dio'};

final class DrawioRule extends OutsideRule {
  const DrawioRule();

  @override
  int get number => 2;

  @override
  bool get isActive => false;

  @override
  bool recognises(ItemView item) {
    final head = item.plainHead;
    if (head != null && DrawioImporter.looksLikeDrawio(head)) return true;
    return item.item.fileName != null &&
        _drawioExtensions.contains(item.item.extension) &&
        item.item.forms.isNotEmpty;
  }

  @override
  bool apply(ItemView item, PlanBuilder builder) => false;
}
