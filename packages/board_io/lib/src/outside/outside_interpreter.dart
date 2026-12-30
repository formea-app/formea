library;

import 'package:board_core/board_core.dart';

import 'outside_content.dart';
import 'outside_notice.dart';
import 'outside_plan.dart';
import 'plan_builder.dart';
import 'rules/bitmap_rule.dart';
import 'rules/board_file_rule.dart';
import 'rules/drawio_rule.dart';
import 'rules/fallback_rule.dart';
import 'rules/html_rule.dart';
import 'rules/link_rule.dart';
import 'rules/outside_rule.dart';
import 'rules/own_nodes_rule.dart';
import 'rules/plain_text_rule.dart';
import 'rules/svg_rule.dart';

final class OutsideInterpreter {
  const OutsideInterpreter({required this.shapes});

  final ShapeRegistry shapes;

  static const List<OutsideRule> rules = [
    OwnNodesRule(),
    DrawioRule(),
    BitmapRule(),
    SvgRule(),
    HtmlRule(),
    LinkRule(),
    PlainTextRule(),
    BoardFileRule(),
    FallbackRule(),
  ];

  OutsidePlan interpret(OutsideContent content, OutsideOptions options) {
    final builder = PlanBuilder(options: options, shapes: shapes);
    final decisions = <OutsideDecision>[
      for (var i = 0; i < content.items.length; i++)
        _decide(
          ItemView(content.items[i], i, noticesBefore: builder.notices.total),
          builder,
        ),
    ];
    return builder.build(decisions);
  }

  OutsideDecision _decide(ItemView item, PlanBuilder builder) {
    const plainText = PlainTextRule();
    if (builder.options.plainTextOnly && _tryRule(plainText, item, builder)) {
      return OutsideDecision(item: item.index, rule: plainText.number);
    }
    final passedOver = <int>[];
    for (final rule in rules) {
      if (!rule.isActive) {
        if (_recognises(rule, item)) passedOver.add(rule.number);
        continue;
      }
      if (_tryRule(rule, item, builder)) {
        return OutsideDecision(
          item: item.index,
          rule: rule.number,
          passedOver: passedOver,
        );
      }
    }
    return OutsideDecision(
      item: item.index,
      rule: rules.last.number,
      passedOver: passedOver,
    );
  }

  bool _tryRule(OutsideRule rule, ItemView item, PlanBuilder builder) {
    try {
      return rule.recognises(item) && rule.apply(item, builder);
    } on Object {
      builder.notices.add(OutsideNoticeKind.failed, detail: item.label);
      return true;
    }
  }

  bool _recognises(OutsideRule rule, ItemView item) {
    try {
      return rule.recognises(item);
    } on Object {
      return false;
    }
  }
}
