import 'package:board_core/board_core.dart';
import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/outside_interpreter.dart';
import 'package:board_io/src/outside/outside_plan.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('the rules are tried in their fixed order', () {
    expect(
      [for (final r in OutsideInterpreter.rules) r.number],
      [1, 2, 3, 4, 5, 6, 7, 8, 9],
    );
    expect(
      [
        for (final r in OutsideInterpreter.rules)
          if (r.isActive) r.number,
      ],
      [1, 3, 7, 8, 9],
    );
  });

  test('a browser "Copy image" gives one image and no download', () {
    final plan = interpret(fixture('browser_copy_image').content);
    final nodes = nodesOf(plan);
    expect(nodes, hasLength(1));
    final image = nodes.single as ImageNode;
    expect((image.w, image.h), (3.0, 2.0));
    expect(plan.assets.keys, [image.asset]);
    expect(plan.assets.values.single.mime, 'image/png');
    expect(plan.remote, isEmpty);
    expect(plan.notices, isEmpty);
    expect(plan.decisions, [const OutsideDecision(item: 0, rule: 3)]);
  });

  test('a copied paragraph gives its plain text', () {
    final plan = interpret(fixture('web_paragraph').content);
    final shape = nodesOf(plan).single as ShapeNode;
    expect(shape.shape, 'basic.text');
    expect(shape.text.plainText, 'Boards are fast and free.');
    expect(plan.decisions, [
      const OutsideDecision(item: 0, rule: 7, passedOver: [5]),
    ]);
    expect(plan.inlineText, RichText.plain('Boards are fast and free.'));
  });

  test(
    'a paragraph with two pictures gives its text and no remote picture',
    () {
      final plan = interpret(fixture('web_paragraph_pictures').content);
      expect(
        (nodesOf(plan).single as ShapeNode).text.plainText,
        'Two diagrams:',
      );
      expect(plan.remote, isEmpty);
      expect(plan.decisions.single.passedOver, [5]);
    },
  );

  test('a spreadsheet range gives tab-separated lines', () {
    final plan = interpret(fixture('spreadsheet_range').content);
    final shape = nodesOf(plan).single as ShapeNode;
    expect(shape.text.plainText, 'Item\tCost\nServer\t40\nStorage\t12');
    expect(plan.decisions.single.rule, 7);
  });

  test('our own payload wins over the bitmap, the HTML and the text', () {
    final plan = interpret(fixture('own_payload').content);
    expect(plan.decisions, [const OutsideDecision(item: 0, rule: 1)]);
    expect(plan.assets, isEmpty);
    final nodes = nodesOf(plan);
    expect([for (final n in nodes) n.id.value], ['a1', 'b2', 'c3']);
    final client = nodes[0] as ShapeNode;
    final server = nodes[1] as ShapeNode;
    final link = nodes[2] as ConnectorNode;
    expect((client.x, client.y), (0.0, 0.0));
    expect((server.x, server.y), (200.0, 60.0));
    expect(
      link.from,
      const BoundEndpoint(NodeId('a1'), fallback: Vec2(120, 30)),
    );
    expect(link.to, const BoundEndpoint(NodeId('b2'), fallback: Vec2(200, 90)));
    expect(client.text.plainText, 'Client');
    expect(client.parent, const NodeId('L1'));
    expect(plan.inlineText, isNull);
  });

  test('a bitmap with a plain-text twin pastes the bitmap', () {
    final plan = interpretForms({
      'text/plain': utf8Bytes('https://example.org/cat.png'),
      'image/png': png(10, 10),
    });
    expect(nodesOf(plan).single, isA<ImageNode>());
    expect(plan.decisions.single, const OutsideDecision(item: 0, rule: 3));
  });

  test('a plain URL is text (nothing fetched)', () {
    final plan = interpret(
      OutsideContent.plainText('https://example.org/cat.png'),
    );
    expect(
      (nodesOf(plan).single as ShapeNode).text.plainText,
      'https://example.org/cat.png',
    );
    expect(plan.remote, isEmpty);
    expect(plan.decisions.single.passedOver, [6]);
  });

  test('"Paste without formatting" takes the plain text over a bitmap', () {
    final plan = interpretForms(
      {'image/png': png(10, 10), 'text/plain': utf8Bytes('caption')},
      options: const OutsideOptions(
        viewportWidth: 1000,
        viewportHeight: 1000,
        plainTextOnly: true,
      ),
    );
    expect((nodesOf(plan).single as ShapeNode).text.plainText, 'caption');
    expect(plan.decisions.single.rule, 7);
  });

  test('"Paste without formatting" of a bitmap alone still pastes it', () {
    final plan = interpretForms(
      {'image/png': png(10, 10)},
      options: const OutsideOptions(
        viewportWidth: 1000,
        viewportHeight: 1000,
        plainTextOnly: true,
      ),
    );
    expect(nodesOf(plan).single, isA<ImageNode>());
  });

  test('the same content gives the same plan', () {
    for (final name in [
      'browser_copy_image',
      'web_paragraph',
      'spreadsheet_range',
      'own_payload',
      'macos_screenshot',
      'file_drop',
    ]) {
      final a = interpret(fixture(name).content);
      final b = interpret(fixture(name).content);
      expect(a.nodes, b.nodes, reason: name);
      expect(a.assets.keys, b.assets.keys, reason: name);
      expect(a.notices, b.notices, reason: name);
      expect(a.decisions, b.decisions, reason: name);
    }
  });
}
