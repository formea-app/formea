import 'package:test/test.dart';

import '../support/harness.dart';

void main() {
  Future<List<String>> shapes(
    Harness h,
    String path,
    List<Map<String, Object?>> list,
  ) async =>
      ((await h.call('add_shapes', {'path': path, 'shapes': list}))['ids']!
              as List)
          .cast<String>();

  Map<String, Object?> rect(
    String text,
    num x,
    num y, {
    num w = 140,
    num h = 60,
  }) => {'shape': 'basic.rect', 'text': text, 'x': x, 'y': y, 'w': w, 'h': h};

  test('an empty page and a tidy page are ok', () async {
    final h = Harness();
    final path = await h.create('Board');
    expect((await h.call('check_layout', {'path': path}))['ok'], isTrue);

    final ids = await shapes(h, path, [rect('One', 0, 0), rect('Two', 300, 0)]);
    await h.call('add_connectors', {
      'path': path,
      'connectors': [
        {'from': ids[0], 'to': ids[1], 'text': 'then'},
      ],
    });
    final out = await h.call('check_layout', {'path': path});
    expect(out['ok'], isTrue, reason: '$out');
    expect(out['checked'], {'shapes': 2, 'connectors': 1});
    expect(out.containsKey('notice'), isFalse);
  });

  test('two shapes over each other are reported once, with where', () async {
    final h = Harness();
    final path = await h.create('Board');
    final ids = await shapes(h, path, [
      rect('Under', 0, 0),
      rect('Over', 100, 30),
      rect('Apart', 600, 0),
    ]);
    final out = await h.call('check_layout', {'path': path});
    expect(out['ok'], isFalse);
    expect((out['counts']! as Map)['overlappingShapes'], 1);
    final found = (out['overlappingShapes']! as List).single as Map;
    expect((found['a'] as Map)['id'], ids[0]);
    expect((found['b'] as Map)['id'], ids[1]);
    expect((found['a'] as Map)['text'], 'Under');
    expect(found['overlap'], {'x': 100, 'y': 30, 'w': 40, 'h': 30});
    expect(out['notice'], isA<String>());
  });

  test('a shape inside another, and shapes that only touch, are not an '
      'overlap', () async {
    final h = Harness();
    final path = await h.create('Board');
    await shapes(h, path, [
      rect('', 0, 0, w: 400, h: 300),
      rect('Inside', 40, 40),
      rect('Left', 600, 0),
      rect('Right', 740, 0),
    ]);
    final out = await h.call('check_layout', {'path': path});
    expect((out['counts']! as Map)['overlappingShapes'], 0, reason: '$out');
  });

  test('text that needs more room than its shape is reported with both '
      'sizes', () async {
    final h = Harness();
    final path = await h.create('Board');
    final ids = await shapes(h, path, [
      rect(List.filled(40, 'word').join(' '), 0, 0, w: 90, h: 40),
      rect('Fits', 300, 0),
    ]);
    final out = await h.call('check_layout', {'path': path});
    expect(out['ok'], isFalse);
    expect((out['counts']! as Map)['textThatDoesNotFit'], 1);
    final found = (out['textThatDoesNotFit']! as List).single as Map;
    expect(found['id'], ids[0]);
    expect(
      (found['textNeeds'] as Map)['h'] as num,
      greaterThan((found['textRoom'] as Map)['h'] as num),
    );
    expect((found['text'] as String).length, lessThanOrEqualTo(61));
  });

  test('a connector through a shape that is not one of its ends is '
      'reported, and fixed by moving the shape away', () async {
    final h = Harness();
    final path = await h.create('Board');
    final ids = await shapes(h, path, [rect('In the way', 300, 0)]);
    final made = await h.call('add_connectors', {
      'path': path,
      'connectors': [
        {
          'from': {'x': 0, 'y': 30},
          'to': {'x': 800, 'y': 30},
        },
      ],
    });
    final arrow = (made['ids']! as List).single;
    var out = await h.call('check_layout', {'path': path});
    expect(out['ok'], isFalse, reason: '$out');
    final found = (out['connectorsThroughShapes']! as List).single as Map;
    expect((found['connector'] as Map)['id'], arrow);
    expect((found['through'] as Map)['id'], ids[0]);
    expect((found['through'] as Map)['text'], 'In the way');

    await h.call('update_nodes', {
      'path': path,
      'updates': [
        {'id': ids[0], 'y': 400},
      ],
    });
    out = await h.call('check_layout', {'path': path});
    expect(out['ok'], isTrue, reason: '$out');
  });

  test('a connector that starts inside a frame does not cross it', () async {
    final h = Harness();
    final path = await h.create('Board');
    final ids = await shapes(h, path, [
      rect('', 0, 0, w: 300, h: 300),
      rect('Inside', 80, 120),
      rect('Outside', 600, 120),
    ]);
    await h.call('add_connectors', {
      'path': path,
      'connectors': [
        {'from': ids[1], 'to': ids[2]},
      ],
    });
    final out = await h.call('check_layout', {'path': path});
    expect(
      (out['counts']! as Map)['connectorsThroughShapes'],
      0,
      reason: '$out',
    );
  });

  test('what add_mermaid draws passes the check', () async {
    final h = Harness();
    final path = await h.create('Flow', kind: 'diagram');
    await h.call('add_mermaid', {
      'path': path,
      'mermaid': '''
flowchart TD
  a[Start] --> b{Paid?}
  b -->|yes| c[Open the plan]
  b -->|no| d[Show the offer]
  d --> b
  c --> e((End))
''',
    });
    final out = await h.call('check_layout', {'path': path});
    expect(out['ok'], isTrue, reason: '$out');
  });

  test('the lists are bounded and the counts say how many there are', () async {
    final h = Harness();
    final path = await h.create('Board');
    await shapes(h, path, [for (var i = 0; i < 50; i++) rect('s$i', 0, 0)]);
    final out = await h.call('check_layout', {'path': path});
    expect((out['counts']! as Map)['overlappingShapes'], 1225);
    expect(out['overlappingShapes'], hasLength(40));
  });

  test('it changes nothing', () async {
    final h = Harness();
    final path = await h.create('Board');
    await shapes(h, path, [rect('A', 0, 0), rect('B', 10, 10)]);
    final before = h.file(path).readAsBytesSync();
    await h.call('check_layout', {'path': path});
    expect(h.file(path).readAsBytesSync(), before);
    expect((await h.call('undo'))['undid'], 'add_shapes');
  });
}
