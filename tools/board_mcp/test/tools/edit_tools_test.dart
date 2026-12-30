import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:test/test.dart';

import '../support/harness.dart';
import '../support/outside.dart';

void main() {
  group('update_nodes', () {
    test('changes text, place, size and colour in one step', () async {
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
      final link =
          ((await h.call('add_connectors', {
                    'path': path,
                    'connectors': [
                      {'from': ids[0], 'to': ids[1]},
                    ],
                  }))['ids']!
                  as List<Object?>)
              .single;

      final out = await h.call('update_nodes', {
        'path': path,
        'updates': [
          {'id': ids[0], 'text': 'Start', 'x': 40, 'y': 500, 'w': 180},
          {'id': ids[1], 'fill': 'none', 'textColor': '#ff0000'},
          {'id': link, 'text': 'then'},
        ],
      });
      expect(out['updated'], 3);
      expect(out['undoSteps'], 4);
      final nodes = await h.nodes(path);
      expect(nodes[0], containsPair('text', 'Start'));
      expect(nodes[0], containsPair('x', 40));
      expect(nodes[0], containsPair('y', 500));
      expect(nodes[0], containsPair('w', 180));
      expect(nodes[2]['from'], {'node': ids[0]});
      expect(nodes[2], containsPair('text', 'then'));

      await h.call('undo', {'path': path});
      final back = await h.nodes(path);
      expect(back[0], containsPair('text', 'A'));
      expect(back[0], containsPair('y', 0));
      expect(back[2].containsKey('text'), isFalse);
    });

    group('a container', () {
      late Harness h;
      late String path;
      late Map<String, Object?> zone;
      late Map<String, Object?> web;

      setUp(() async {
        h = Harness();
        path = await h.create('Board');
        await h.call('add_diagram', {
          'path': path,
          'nodes': [
            {'id': 'web', 'label': 'Web', 'group': 'VPC'},
            {'id': 'db', 'label': 'Data', 'group': 'VPC'},
            {'id': 'user', 'label': 'User'},
          ],
          'edges': [
            {'from': 'web', 'to': 'db'},
          ],
        });
        final nodes = await h.nodes(path);
        zone = nodes.firstWhere((n) => n['shape'] == 'net.zone');
        web = nodes.firstWhere((n) => n['text'] == 'Web');
      });

      Future<Map<String, Object?>> now(Map<String, Object?> node) async =>
          (await h.nodes(path)).firstWhere((n) => n['id'] == node['id']);

      test('names what is in it, and moving it carries that', () async {
        expect(web['in'], zone['id']);
        await h.call('update_nodes', {
          'path': path,
          'updates': [
            {'id': zone['id'], 'x': (zone['x']! as num) + 500},
          ],
        });
        expect((await now(web))['x'], (web['x']! as num) + 500);
        await h.call('undo', {'path': path});
        expect((await now(web))['x'], web['x']);
        expect((await now(zone))['x'], zone['x']);
      });

      test('fitted to a new size it moves nothing else', () async {
        await h.call('update_nodes', {
          'path': path,
          'updates': [
            {
              'id': zone['id'],
              'x': (zone['x']! as num) - 100,
              'w': (zone['w']! as num) + 100,
            },
          ],
        });
        expect((await now(web))['x'], web['x']);
      });

      test(
        'leaves where it was told to go what the same call places',
        () async {
          await h.call('update_nodes', {
            'path': path,
            'updates': [
              {'id': web['id'], 'x': 5, 'y': 7},
              {'id': zone['id'], 'y': 900},
            ],
          });
          final moved = await now(web);
          expect([moved['x'], moved['y']], [5, 7]);
          expect(moved.containsKey('in'), isFalse);
        },
      );
    });

    test('a text box grows with longer text', () async {
      final h = Harness();
      final path = await h.create('Board');
      final made = await h.call('add_text', {
        'path': path,
        'text': 'Short',
        'x': 0,
        'y': 0,
        'w': 200,
      });
      await h.call('update_nodes', {
        'path': path,
        'updates': [
          {'id': made['id'], 'text': 'A much longer paragraph. ' * 12},
        ],
      });
      final box = (await h.nodes(path)).single;
      expect(box['h']! as num, greaterThan(made['h']! as num));
      expect(box['w'], 200);
    });

    test('leaves locked nodes alone and says why', () async {
      final h = Harness();
      final path = await h.create('Board');
      final id =
          ((await h.call('add_shapes', {
                        'path': path,
                        'shapes': [
                          {'text': 'Keep'},
                        ],
                      }))['ids']!
                      as List<Object?>)
                  .single!
              as String;
      editOutside(
        h,
        path,
        (_) => [
          UpdateOp(NodeId(id), {K.locked: true}),
        ],
      );
      expect((await h.nodes(path)).single['locked'], isTrue);
      expect(
        await h.refusal('update_nodes', {
          'path': path,
          'updates': [
            {'id': id, 'text': 'Changed'},
          ],
        }),
        contains('locked'),
      );
      expect(
        await h.refusal('delete_nodes', {
          'path': path,
          'ids': [id],
        }),
        contains('locked'),
      );
      expect((await h.nodes(path)).single['text'], 'Keep');
    });

    test(
      'refuses pages, duplicates, empty updates and moving a connector',
      () async {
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
        final link =
            ((await h.call('add_connectors', {
                      'path': path,
                      'connectors': [
                        {'from': ids[0], 'to': ids[1]},
                      ],
                    }))['ids']!
                    as List<Object?>)
                .single;
        final page =
            ((await h.call('read_document', {'path': path}))['pages']!
                    as List<Object?>)
                .cast<Map<String, Object?>>()
                .single['id'];
        Future<String> update(List<Map<String, Object?>> updates) =>
            h.refusal('update_nodes', {'path': path, 'updates': updates});

        expect(
          await update([
            {'id': page, 'text': 'x'},
          ]),
          contains('page'),
        );
        expect(
          await update([
            {'id': 'root', 'text': 'x'},
          ]),
          isNotEmpty,
        );
        expect(
          await update([
            {'id': ids[0], 'text': 'x'},
            {'id': ids[0], 'text': 'y'},
          ]),
          contains('twice'),
        );
        expect(
          await update([
            {'id': ids[0]},
          ]),
          contains('nothing to change'),
        );
        expect(
          await update([
            {'id': link, 'x': 5, 'y': 5},
          ]),
          contains('connector'),
        );
        expect((await h.nodes(path)).first['text'], 'A');
      },
    );
  });

  group('delete_nodes', () {
    test('removes shapes and frees the ends of their connectors', () async {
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
      await h.call('add_connectors', {
        'path': path,
        'connectors': [
          {'from': ids[0], 'to': ids[1]},
        ],
      });
      final out = await h.call('delete_nodes', {
        'path': path,
        'ids': [ids[1]],
      });
      expect(out['deleted'], 1);
      final left = await h.nodes(path);
      expect(left, hasLength(2));
      final link = left.last;
      expect(link['from'], {'node': ids[0]});
      expect((link['to']! as Map).keys, containsAll(['x', 'y']));

      await h.call('undo', {'path': path});
      expect(await h.nodes(path), hasLength(3));
    });

    test('refuses pages, layers and unknown ids', () async {
      final h = Harness();
      final path = await h.create('Board');
      final doc = BoardCodec.decode(h.file(path).readAsBytesSync()).document;
      final page = doc.pages.single;
      final layer = doc.childrenOf(page.id).single;
      for (final id in [
        page.id.value,
        layer.id.value,
        'root',
        'nope',
        '../x',
      ]) {
        await h.refusal('delete_nodes', {
          'path': path,
          'ids': [id],
        });
      }
      await h.refusal('delete_nodes', {'path': path, 'ids': <Object?>[]});
      expect(
        BoardCodec.decode(h.file(path).readAsBytesSync()).document.pages,
        hasLength(1),
      );
    });
  });
}
