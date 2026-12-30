import 'package:board_app/ai/ai_client.dart';
import 'package:board_app/ai/ai_shape.dart';
import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> pump() => {
  'name': 'Centrifugal pump',
  'keywords': ['pump', 'centrifugal', 'P&ID'],
  'parts': [
    {'d': 'M 50 10 A 40 40 0 1 1 49.9 10 Z', 'paint': 'body'},
    {'d': 'M 50 50 L 70 40 L 70 60 Z', 'paint': 'solid'},
    {'d': 'M 50 10 L 95 10', 'paint': 'line'},
  ],
  'ports': [
    {'x': 10, 'y': 50, 'side': 'w'},
    {'x': 95, 'y': 10, 'side': 'e'},
  ],
  'label': 'below',
  'text': null,
};

void main() {
  test('a good answer is a shape that follows the node style, with its '
      'ports, keywords and label band', () {
    final spec = parseAiShape(pump(), fallbackName: 'x')!;
    expect(spec.name, 'Centrifugal pump');
    expect(spec.keywords, ['pump', 'centrifugal', 'P&ID']);
    expect(spec.parts.map((p) => p.paint).toList(), [
      CustomPartPaint.body,
      CustomPartPaint.solid,
      CustomPartPaint.line,
    ]);
    expect(spec.ports, hasLength(2));
    expect(spec.text, CustomTextPlace.below);
    final def = spec.toShapeDef(customShapeIdOf('a' * 64));
    expect(def, isA<SymbolShapeDef>());
    final g = def.build(ShapeBuildContext(def.defaultWidth, def.defaultHeight));
    expect(g.ports.map((p) => p.id), containsAll(['p1', 'p2']));
  });

  test('no name: the description names it', () {
    final answer = pump()..remove('name');
    final spec = parseAiShape(
      answer,
      fallbackName: shapeNameFromPrompt('  ball   valve, top view '),
    )!;
    expect(spec.name, 'Ball valve, top view');
  });

  test('a text area inside is kept inside the box', () {
    final answer = pump()
      ..['label'] = 'inside'
      ..['text'] = {'x': 20, 'y': 35, 'width': 60, 'height': 30};
    final spec = parseAiShape(answer, fallbackName: 'x')!;
    expect(spec.text, CustomTextPlace.inside);
    expect(spec.textBox, isNotNull);
  });

  test('inside without a rectangle falls back to a label below', () {
    final answer = pump()..['label'] = 'inside';
    expect(
      parseAiShape(answer, fallbackName: 'x')!.text,
      CustomTextPlace.below,
    );
  });

  test('stray ports are dropped, the shape is kept', () {
    final answer = pump()
      ..['ports'] = [
        {'x': 50, 'y': 50, 'side': 'up'},
        {'x': 500, 'y': 50, 'side': 'e'},
        {'x': 100, 'y': 50, 'side': 'e'},
      ];
    final spec = parseAiShape(answer, fallbackName: 'x')!;
    expect(spec.ports, hasLength(1));
  });

  group('refused whole', () {
    void refused(String why, Map<String, Object?> answer) => test(
      why,
      () => expect(parseAiShape(answer, fallbackName: 'x'), isNull),
    );

    refused('not a map', {});
    refused('no parts', pump()..['parts'] = <Object?>[]);
    refused(
      'a part that is not path data',
      pump()
        ..['parts'] = [
          {'d': '<script>alert(1)</script>', 'paint': 'body'},
        ],
    );
    refused(
      'a paint it does not know',
      pump()
        ..['parts'] = [
          {'d': 'M 0 0 L 10 10', 'paint': 'gradient'},
        ],
    );
    refused(
      'a drawing far outside the box',
      pump()
        ..['parts'] = [
          {'d': 'M 0 0 L 900 900', 'paint': 'line'},
        ],
    );
    refused(
      'a path longer than a shape may have',
      pump()
        ..['parts'] = [
          {
            'd': 'M 0 0 ${List.filled(5000, 'L 10 10').join(' ')}',
            'paint': 'line',
          },
        ],
    );
    refused(
      'more parts than a shape may have',
      pump()
        ..['parts'] = [
          for (var i = 0; i <= CustomShapeLimits.maxParts; i++)
            {'d': 'M 0 0 L 10 10', 'paint': 'line'},
        ],
    );
    refused(
      'a number that is not finite',
      pump()
        ..['parts'] = [
          {'d': 'M 0 0 L 1e999 10', 'paint': 'line'},
        ],
    );
  });

  test('the client reads the server answer of the shape kind as data', () {
    final outcome = AiClient.outcomeOf(
      AiKind.shape,
      200,
      '{"data":{"name":"Rack server","parts":[]},"remaining":12}',
    );
    expect(outcome, isA<AiAnswer>());
    final answer = outcome as AiAnswer;
    expect(answer.remaining, 12);
    expect((answer.data! as Map)['name'], 'Rack server');
  });

  test('the box the model draws in is the one the parser checks', () {
    expect(aiShapeBox, 100);
    final spec = parseAiShape(pump(), fallbackName: 'x')!;
    expect(spec.width, aiShapeBox);
    expect(spec.height, aiShapeBox);
  });
}
