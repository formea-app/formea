import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/outside_notice.dart';
import 'package:board_io/src/outside/outside_plan.dart';
import 'package:board_io/src/outside/plan_builder.dart';
import 'package:board_io/src/outside/rules/drawio_rule.dart';
import 'package:board_io/src/outside/rules/html_rule.dart';
import 'package:board_io/src/outside/rules/link_rule.dart';
import 'package:board_io/src/outside/rules/outside_rule.dart';
import 'package:board_io/src/outside/rules/svg_rule.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

import '../support.dart';

ItemView _view(Map<String, String> forms, {String? fileName}) => ItemView(
  OutsideItem(
    forms: {for (final e in forms.entries) e.key: utf8Bytes(e.value)},
    fileName: fileName,
  ),
  0,
);

const String _drawio =
    '<mxGraphModel><root><mxCell id="0"/><mxCell id="1" parent="0"/>'
    '<mxCell id="2" value="A" vertex="1" parent="1">'
    '<mxGeometry x="10" y="10" width="80" height="40" as="geometry"/>'
    '</mxCell></root></mxGraphModel>';

void main() {
  test('a draw.io graph is recognised, then taken as plain text', () {
    const rule = DrawioRule();
    expect(rule.isActive, isFalse);
    expect(rule.recognises(_view({'text/plain': _drawio})), isTrue);
    expect(
      rule.recognises(_view({'text/plain': Uri.encodeComponent(_drawio)})),
      isTrue,
    );
    expect(rule.recognises(_view({'text/plain': 'hello'})), isFalse);
    final plan = interpret(OutsideContent.plainText(_drawio));
    expect(
      plan.decisions.single,
      const OutsideDecision(item: 0, rule: 7, passedOver: [2]),
    );
    expect((nodesOf(plan).single as ShapeNode).text.plainText, _drawio);
  });

  test('an SVG-only item is refused, SVG '
      'source in plain text is text', () {
    const svg =
        '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"/>';
    const rule = SvgRule();
    expect(rule.isActive, isFalse);
    expect(rule.recognises(_view({'image/svg+xml': svg})), isTrue);
    expect(
      rule.recognises(_view({'text/plain': '<?xml version="1.0"?>\n$svg'})),
      isTrue,
    );
    expect(rule.recognises(_view({'x/y': svg}, fileName: 'logo.svg')), isTrue);
    final only = interpretForms({'image/svg+xml': utf8Bytes(svg)});
    expect(only.isEmpty, isTrue);
    expect(only.notices, [
      const OutsideNotice(
        kind: OutsideNoticeKind.unsupported,
        detail: 'image/svg+xml',
      ),
    ]);
    expect(only.decisions.single.passedOver, [4]);
    final text = interpret(OutsideContent.plainText(svg));
    expect(
      text.decisions.single,
      const OutsideDecision(item: 0, rule: 7, passedOver: [4]),
    );
  });

  test('an HTML clipboard with a plain-text twin gives the plain text', () {
    const rule = HtmlRule();
    expect(rule.isActive, isFalse);
    final view = _view({
      'text/html': '<p>Hi <b>there</b></p>',
      'text/plain': 'Hi there',
    });
    expect(rule.recognises(view), isTrue);
    expect(rule.recognises(_view({'text/html': '  \n '})), isFalse);
    final plan = interpretForms({
      'text/html': utf8Bytes('<p>Hi <b>there</b></p>'),
      'text/plain': utf8Bytes('Hi there'),
    });
    expect(
      plan.decisions.single,
      const OutsideDecision(item: 0, rule: 7, passedOver: [5]),
    );
    expect(
      (nodesOf(plan).single as ShapeNode).text,
      RichText.plain('Hi there'),
    );
  });

  test('a URL is text, a URI list alone is '
      'refused, nothing is fetched', () {
    const rule = LinkRule();
    expect(rule.isActive, isFalse);
    expect(
      rule.recognises(_view({'text/plain': ' https://example.org/a.png\n'})),
      isTrue,
    );
    expect(
      rule.recognises(_view({'text/plain': 'see https://example.org'})),
      isFalse,
    );
    expect(
      rule.recognises(_view({'text/plain': 'javascript:alert(1)'})),
      isFalse,
    );
    expect(
      rule.recognises(
        _view({'text/uri-list': '# comment\r\nhttps://example.org/\r\n'}),
      ),
      isTrue,
    );
    final list = interpretForms({
      'text/uri-list': utf8Bytes('https://example.org/a.png'),
    });
    expect(list.isEmpty, isTrue);
    expect(list.remote, isEmpty);
    expect(list.notices.single.detail, 'text/uri-list');
    expect(list.decisions.single.passedOver, [6]);
  });

  test('an inactive rule never decides an item', () {
    final rules = <OutsideRule>[
      const DrawioRule(),
      const SvgRule(),
      const HtmlRule(),
      const LinkRule(),
    ];
    for (final rule in rules) {
      expect(rule.apply(_view({'text/plain': 'x'}), _unusedBuilder), isFalse);
    }
  });

  test('a draw.io file by name is recognised', () {
    expect(
      const DrawioRule().recognises(
        _view({
          'application/octet-stream': base64.encode([1, 2]),
        }, fileName: 'net.drawio'),
      ),
      isTrue,
    );
  });
}

final PlanBuilder _unusedBuilder = PlanBuilder(
  options: roomy,
  shapes: StandardShapes.registry(),
);
