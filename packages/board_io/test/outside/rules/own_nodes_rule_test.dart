import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/outside_notice.dart';
import 'package:test/test.dart';

import '../support.dart';

const String _asset =
    '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

String _payload(
  List<Object?> nodes, {
  Object? version = 1,
  List<Object?>? assets,
}) =>
    jsonEncode({'boardClipboard': version, 'nodes': nodes, 'assets': ?assets});

Map<String, Object?> _rect(String id, double x, double y, {String? parent}) => {
  'id': id,
  'kind': 'shape',
  'parent': ?parent,
  'x': x,
  'y': y,
  'w': 50,
  'h': 20,
};

String _htmlWithPayload(String payload) {
  final gz = const GZipEncoder().encodeBytes(utf8.encode(payload));
  return '<meta charset="utf-8"><div data-board="${base64.encode(gz)}">'
      '<img src="data:image/png;base64,AAAA"></div>';
}

void main() {
  test('read from its own form', () {
    final plan = interpretForms({
      OutsideContent.ownType: utf8Bytes(_payload([_rect('a', 10, 20)])),
    });
    final n = nodesOf(plan).single as ShapeNode;
    expect((n.id.value, n.x, n.y), ('a', 0.0, 0.0));
  });

  test('read from plain text, as the baseline bridge carries it', () {
    final plan = interpret(
      OutsideContent.plainText(
        _payload([_rect('a', 10, 20), _rect('b', 70, 20)]),
      ),
    );
    expect([for (final n in nodesOf(plan)) n.id.value], ['a', 'b']);
    expect(plan.decisions.single.rule, 1);
    expect(plan.inlineText, isNull);
  });

  test('read from the data-board attribute of an HTML form', () {
    final plan = interpretForms({
      'text/html': utf8Bytes(_htmlWithPayload(_payload([_rect('a', 5, 5)]))),
      'image/png': png(10, 10),
    });
    expect(nodesOf(plan).single.id.value, 'a');
    expect(plan.decisions.single.rule, 1);
    expect(plan.assets, isEmpty);
  });

  test('a damaged or oversized data-board attribute is no payload', () {
    final damaged = interpretForms({
      'text/html': utf8Bytes('<div data-board="!!not base64!!">x</div>'),
      'text/plain': utf8Bytes('x'),
    });
    expect(damaged.decisions.single.rule, 7);
    final bomb = _payload([
      {..._rect('a', 0, 0), 'name': 'x' * (5 * 1024 * 1024)},
    ]);
    final plan = interpretForms({
      'text/html': utf8Bytes(_htmlWithPayload(bomb)),
      'text/plain': utf8Bytes('fallback'),
    });
    expect(plan.decisions.single.rule, 7);
  });

  test('bindings inside the payload are kept and moved with it', () {
    final plan = interpretForms({
      OutsideContent.ownType: utf8Bytes(
        _payload([
          _rect('a', 100, 100),
          _rect('b', 300, 100),
          {
            'id': 'c',
            'kind': 'connector',
            'from': {
              'node': 'a',
              'anchor': [1, 0.5],
              'x': 150,
              'y': 110,
            },
            'to': {'node': 'b', 'anchor': 'auto', 'x': 300, 'y': 110},
            'points': [
              [200, 50],
              [250, 50],
            ],
          },
        ]),
      ),
    });
    final c = nodesOf(plan)[2] as ConnectorNode;
    expect(
      c.from,
      const BoundEndpoint(
        NodeId('a'),
        anchor: FixedAnchor(1, 0.5),
        fallback: Vec2(50, 60),
      ),
    );
    expect(c.points, const [Vec2(100, 0), Vec2(150, 0)]);
  });

  test('a newer payload falls through with a notice; the text pastes', () {
    final plan = interpretForms({
      OutsideContent.ownType: utf8Bytes(
        _payload([_rect('a', 0, 0)], version: 2),
      ),
      'text/plain': utf8Bytes('Client'),
    });
    expect((nodesOf(plan).single as ShapeNode).text.plainText, 'Client');
    expect(plan.notices, [
      const OutsideNotice(kind: OutsideNoticeKind.newerClipboard),
    ]);
  });

  test('a newer payload carried as plain text never pastes as words', () {
    final plan = interpret(
      OutsideContent.plainText(_payload([_rect('a', 0, 0)], version: 7)),
    );
    expect(plan.nodes, isEmpty);
    expect(plan.notices.map((n) => n.kind), [OutsideNoticeKind.newerClipboard]);
  });

  test('JSON that is not a payload is ordinary text', () {
    final plan = interpret(OutsideContent.plainText('{"name": "boards"}'));
    expect(
      (nodesOf(plan).single as ShapeNode).text.plainText,
      '{"name": "boards"}',
    );
  });

  test('assets are listed as borrowed; malformed ids are dropped', () {
    final plan = interpretForms({
      OutsideContent.ownType: utf8Bytes(
        _payload(
          [
            {'id': 'i', 'kind': 'image', 'asset': _asset, 'w': 40, 'h': 30},
          ],
          assets: [_asset, '../etc/passwd', 42],
        ),
      ),
    });
    expect(plan.borrowedAssets, [_asset]);
    expect(plan.assets, isEmpty);
  });

  test('non-finite numbers, malformed nodes and deep nesting are cleaned', () {
    var deep = <Object?>[1];
    for (var i = 0; i < 2000; i++) {
      deep = [deep];
    }
    final text =
        '{"boardClipboard":1,"nodes":['
        '{"id":"a","kind":"shape","x":1e400,"y":5,"w":10,"h":10,'
        '"fontSize":-1e999,"data":{"k":"v"},"extra":${jsonEncode(deep)}},'
        '{"id":"bad id!","kind":"shape"},{"kind":"shape"},7,null'
        ']}';
    final plan = interpretForms({OutsideContent.ownType: utf8Bytes(text)});
    expect(plan.nodes, hasLength(1));
    expect(allFinite(plan.nodes), isTrue);
    final a = nodesOf(plan).single as ShapeNode;
    expect(a.props.has(K.fontSize), isFalse);
    expect(a.data, {'k': 'v'});
  });

  test('two payloads dropped together keep apart: colliding ids are '
      'renamed with their references', () {
    final one = _payload([
      _rect('L', 0, 0),
      {..._rect('a', 0, 0), 'parent': 'L'},
    ]);
    final plan = interpret(
      OutsideContent(
        items: [
          OutsideItem(forms: {OutsideContent.ownType: utf8Bytes(one)}),
          OutsideItem(forms: {OutsideContent.ownType: utf8Bytes(one)}),
        ],
        origin: OutsideOrigin.drop,
      ),
    );
    final ids = [for (final n in nodesOf(plan)) n.id.value];
    expect(ids, hasLength(4));
    expect(ids.toSet(), hasLength(4));
    final second = nodesOf(plan).sublist(2);
    expect(second[1].parent, second[0].id);
    expect(second[0].id.value, isNot('L'));
  });

  test('an empty payload is decided and gives nothing', () {
    final plan = interpretForms({
      OutsideContent.ownType: utf8Bytes(_payload(const [])),
      'text/plain': utf8Bytes(''),
    });
    expect(plan.isEmpty, isTrue);
    expect(plan.notices, isEmpty);
    expect(plan.decisions.single.rule, 1);
  });

  test(
    'hostile nesting deeper than any stack is no payload and no failure',
    () {
      final deep = '${'[' * 200000}${']' * 200000}';
      final plan = interpret(
        OutsideContent.plainText(
          '{"boardClipboard":1,"nodes":[{"id":"a","kind":"shape","x":$deep}]}',
        ),
      );
      expect(
        plan.notices.where((n) => n.kind == OutsideNoticeKind.failed),
        isEmpty,
      );
    },
  );
}
