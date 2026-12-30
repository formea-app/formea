import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:test/test.dart';

import '../support/harness.dart';

void main() {
  group('add_shapes', () {
    test('places shapes where asked, with text and colours', () async {
      final h = Harness();
      final path = await h.create('Board');
      final out = await h.call('add_shapes', {
        'path': path,
        'shapes': [
          {
            'shape': 'basic.ellipse',
            'text': 'Idea',
            'x': 100,
            'y': 50,
            'w': 200,
            'h': 90,
            'fill': '#FFEE00',
            'stroke': '#112233',
          },
          {'shape': 'note.sticky', 'text': 'Remember', 'x': 400, 'y': 50},
        ],
      });
      expect(out['ids'], hasLength(2));
      final nodes = await h.nodes(path);
      expect(nodes[0], containsPair('shape', 'basic.ellipse'));
      expect(nodes[0], containsPair('x', 100));
      expect(nodes[0], containsPair('w', 200));
      expect(nodes[1], containsPair('shape', 'note.sticky'));
      expect(nodes[1], containsPair('text', 'Remember'));

      final doc = BoardCodec.decode(h.file(path).readAsBytesSync()).document;
      final ellipse = doc.allNodes.whereType<ShapeNode>().first;
      expect(ellipse.fill, isA<SolidFill>());
      expect(ellipse.props[K.fill], '#ffee00');
      expect(ellipse.stroke.color?.toHex(), '#112233');
    });

    test(
      'lays out shapes without a position side by side, not stacked',
      () async {
        final h = Harness();
        final path = await h.create('Board');
        await h.call('add_shapes', {
          'path': path,
          'shapes': [
            for (var i = 0; i < 5; i++) {'text': 'Box $i'},
          ],
        });
        final boxes = await h.nodes(path);
        final corners = {for (final n in boxes) '${n['x']},${n['y']}'};
        expect(corners, hasLength(5));
        await h.call('add_shapes', {
          'path': path,
          'shapes': [
            {'text': 'Later'},
          ],
        });
        final all = await h.nodes(path);
        final later = all.last;
        for (final n in all.take(5)) {
          final apart =
              (later['x']! as num) >= (n['x']! as num) + (n['w']! as num) ||
              (later['x']! as num) + (later['w']! as num) <= (n['x']! as num) ||
              (later['y']! as num) >= (n['y']! as num) + (n['h']! as num) ||
              (later['y']! as num) + (later['h']! as num) <= (n['y']! as num);
          expect(apart, isTrue, reason: 'overlaps ${n['text']}');
        }
      },
    );

    test('an unknown shape becomes a box, and the answer says so', () async {
      final h = Harness();
      final path = await h.create('Board');
      final out = await h.call('add_shapes', {
        'path': path,
        'shapes': [
          {'shape': 'made.up', 'text': 'x'},
        ],
      });
      expect(out['substituted'], {'made.up': 'basic.rect'});
      expect((await h.nodes(path)).single['shape'], 'basic.rect');
    });

    test('refuses half a position and bad colours, writing nothing', () async {
      final h = Harness();
      final path = await h.create('Board');
      final bytes = h.file(path).readAsBytesSync();
      await h.refusal('add_shapes', {
        'path': path,
        'shapes': [
          {'x': 10},
        ],
      });
      await h.refusal('add_shapes', {
        'path': path,
        'shapes': [
          {'fill': 'red; drop table'},
        ],
      });
      await h.refusal('add_shapes', {'path': path, 'shapes': <Object?>[]});
      expect(h.file(path).readAsBytesSync(), bytes);
    });
  });

  group('add_connectors', () {
    test('joins shapes and free points, with labels', () async {
      final h = Harness();
      final path = await h.create('Board');
      final ids =
          (await h.call('add_shapes', {
                'path': path,
                'shapes': [
                  {'text': 'A', 'x': 0, 'y': 0},
                  {'text': 'B', 'x': 300, 'y': 0},
                ],
              }))['ids']!
              as List<Object?>;
      final out = await h.call('add_connectors', {
        'path': path,
        'connectors': [
          {'from': ids[0], 'to': ids[1], 'text': 'calls'},
          {
            'from': ids[1],
            'to': {'x': 600, 'y': 200},
          },
        ],
      });
      expect(out['ids'], hasLength(2));
      final connectors = (await h.nodes(
        path,
      )).where((n) => n['kind'] == 'connector');
      expect(connectors.first['from'], {'node': ids[0]});
      expect(connectors.first['text'], 'calls');
      expect(connectors.last['to'], {'x': 600, 'y': 200});
    });

    test(
      'refuses ends that are missing, on another page or not shapes',
      () async {
        final h = Harness();
        final path = await h.create('Book', kind: 'notebook');
        final a = (await h.call('add_text', {'path': path, 'text': 'A'}))['id'];
        await h.call('add_page', {'path': path});
        final b = (await h.call('add_text', {
          'path': path,
          'page': 2,
          'text': 'B',
        }))['id'];
        expect(
          await h.refusal('add_connectors', {
            'path': path,
            'connectors': [
              {'from': a, 'to': b},
            ],
          }),
          contains('on this page'),
        );
        expect(
          await h.refusal('add_connectors', {
            'path': path,
            'connectors': [
              {'from': a, 'to': 'doesNotExist00000'},
            ],
          }),
          contains('no node'),
        );
        expect(
          await h.refusal('add_connectors', {
            'path': path,
            'connectors': [
              {'from': a, 'to': 'root'},
            ],
          }),
          isNotEmpty,
        );
      },
    );
  });
}
