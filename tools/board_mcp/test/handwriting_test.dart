import 'package:board_mcp/board_mcp.dart';
import 'package:test/test.dart';

import 'support/handwritten.dart';
import 'support/harness.dart';

void main() {
  const path = 'notes.formea';

  ({Harness h, HandwrittenPage page}) notebook() {
    final h = Harness();
    final page = handwrittenNotebook();
    h.file(path).writeAsBytesSync(page.bytes);
    return (h: h, page: page);
  }

  Future<List<Map<String, Object?>>> handmade(Harness h) async => [
    for (final n in await h.nodes(path))
      if (n['kind'] == 'ink' || n['kind'] == 'image') n,
  ];

  test(
    'handwriting and pictures are not moved or deleted by default',
    () async {
      final (:h, :page) = notebook();
      final bytes = h.file(path).readAsBytesSync();
      final ink = page.ink.first.value, image = page.image.value;

      for (final id in [ink, image]) {
        final moved = await h.refusal('update_nodes', {
          'path': path,
          'updates': [
            {'id': id, 'x': 5, 'y': 5},
          ],
        });
        expect(moved, contains('protected'));
        expect(moved, contains(protectedFlag));
        expect(
          await h.refusal('delete_nodes', {
            'path': path,
            'ids': [id],
          }),
          contains('protected'),
        );
      }
      final typed = (await h.call('add_text', {'path': path, 'text': 'mine'}));
      final after = h.file(path).readAsBytesSync();
      expect(
        await h.refusal('delete_nodes', {
          'path': path,
          'ids': [typed['id'], ink],
        }),
        contains('handwriting'),
      );
      expect(h.file(path).readAsBytesSync(), after);
      expect(after, isNot(bytes));
      await h.refusal('delete_nodes', {
        'path': path,
        'ids': [image],
        protectedFlag: false,
      });
      expect(
        await h.refusal('delete_nodes', {
          'path': path,
          'ids': [image],
          protectedFlag: 'yes',
        }),
        contains('true or false'),
      );
    },
  );

  test('with the flag a stroke moves and a picture is deleted, and undo '
      'brings both back', () async {
    final (:h, :page) = notebook();
    final original = h.file(path).readAsBytesSync();
    final before = await handmade(h);
    final stroke = before.firstWhere((n) => n['id'] == page.ink.first.value);

    await h.call('update_nodes', {
      'path': path,
      protectedFlag: true,
      'updates': [
        {'id': stroke['id'], 'x': (stroke['x']! as num) + 30},
      ],
    });
    final moved = (await handmade(
      h,
    )).firstWhere((n) => n['id'] == stroke['id']);
    expect(moved['x'], closeTo((stroke['x']! as num) + 30, 0.11));
    expect(moved['y'], stroke['y']);
    expect(moved['w'], stroke['w']);
    expect(
      await h.refusal('update_nodes', {
        'path': path,
        protectedFlag: true,
        'updates': [
          {'id': stroke['id'], 'text': 'typed over'},
        ],
      }),
      contains('only be moved'),
    );

    final deleted = await h.call('delete_nodes', {
      'path': path,
      protectedFlag: true,
      'ids': [page.image.value],
    });
    expect(deleted['deleted'], 1);
    expect(await handmade(h), hasLength(before.length - 1));

    await h.call('undo', {'path': path});
    await h.call('undo', {'path': path});
    expect(h.file(path).readAsBytesSync(), original);
  });

  test('typed blocks go under the handwriting in one step and leave it '
      'untouched', () async {
    final (:h, :page) = notebook();
    final before = await handmade(h);
    final lowest = before
        .map((n) => (n['y']! as num) + (n['h']! as num))
        .reduce((a, b) => a > b ? a : b);

    final out = await h.call('add_text', {
      'path': path,
      'blocks': [
        {'text': 'To do', 'style': 'title'},
        {'text': 'Shopping', 'style': 'subheading'},
        {'text': 'Buy milk. Book the doctor.'},
      ],
    });
    final blocks = (out['blocks']! as List<Object?>)
        .cast<Map<String, Object?>>();
    expect(blocks, hasLength(3));
    expect(blocks.first['y']! as num, greaterThan(lowest));
    for (var i = 1; i < blocks.length; i++) {
      final above = blocks[i - 1];
      expect(
        blocks[i]['y']! as num,
        greaterThan((above['y']! as num) + (above['h']! as num)),
      );
    }
    expect(out['undoSteps'], 1);
    expect(await handmade(h), before);

    final nodes = await h.nodes(path);
    expect(
      [
        for (final b in blocks)
          nodes.firstWhere((n) => n['id'] == b['id'])['text'],
      ],
      ['To do', 'Shopping', 'Buy milk. Book the doctor.'],
    );
    await h.call('undo', {'path': path});
    expect(h.file(path).readAsBytesSync(), page.bytes);

    expect(
      await h.refusal('add_text', {
        'path': path,
        'text': 'one',
        'blocks': [
          {'text': 'two'},
        ],
      }),
      contains('not both'),
    );
    expect(
      await h.refusal('add_text', {
        'path': path,
        'blocks': [
          {'text': 'ok'},
          {'text': '  '},
        ],
      }),
      contains('Block 2'),
    );
    expect(await h.refusal('add_text', {'path': path}), contains('"text"'));
  });

  test('a typed block can be placed beside the handwriting', () async {
    final (:h, :page) = notebook();
    final out = await h.call('add_text', {
      'path': path,
      'text': 'Resumen',
      'style': 'heading',
      'x': 420,
      'y': 60,
      'w': 140,
    });
    expect(out['x'], 420);
    expect(out['y'], 60);
    expect(out['w'], 140);
    expect(out['fitsPage'], isTrue);
    expect(page.ink, isNotEmpty);
  });

  test('a page is added right after the handwritten one', () async {
    final (:h, :page) = notebook();
    await h.call('add_page', {'path': path});
    await h.call('add_text', {'path': path, 'page': 2, 'text': 'old second'});

    final added = await h.call('add_page', {
      'path': path,
      'after': 1,
      'paper': 'blank',
    });
    expect(added['page'], 2);
    expect(added['pages'], hasLength(3));
    await h.call('add_text', {'path': path, 'page': 2, 'text': 'clean copy'});
    expect(
      [for (final n in await h.nodes(path, page: 2)) n['text']],
      ['clean copy'],
    );
    expect(
      [for (final n in await h.nodes(path, page: 3)) n['text']],
      ['old second'],
    );
    expect(
      (await handmade(h)).where((n) => n['kind'] == 'ink'),
      hasLength(page.ink.length),
    );
    expect(
      await h.refusal('add_page', {'path': path, 'after': 9}),
      contains('no page 9'),
    );
  });

  test('the tools say what to do with handwriting', () {
    final h = Harness();
    String described(String name) =>
        h.tools.singleWhere((t) => t.name == name).description;
    expect(described('update_nodes'), contains(protectedFlag));
    expect(described('delete_nodes'), contains(protectedFlag));
    expect(described('add_text'), contains('handwritten'));
    expect(described('read_document'), contains('view_page'));
    expect(serverInstructions, contains('view_page'));
    expect(serverInstructions, contains('do not move or delete'));
  });
}
