import 'dart:io';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_mcp/board_mcp.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  test(
    'too many shapes, connectors, edits or ids in one call are refused',
    () async {
      final h = Harness();
      final path = await h.create('Board');
      final bytes = h.file(path).readAsBytesSync();
      final many = [
        for (var i = 0; i <= Limits.maxItemsPerCall; i++) <String, Object?>{},
      ];
      expect(
        await h.refusal('add_shapes', {'path': path, 'shapes': many}),
        contains('at most ${Limits.maxItemsPerCall}'),
      );
      await h.refusal('add_connectors', {'path': path, 'connectors': many});
      await h.refusal('update_nodes', {'path': path, 'updates': many});
      await h.refusal('delete_nodes', {
        'path': path,
        'ids': [for (var i = 0; i <= Limits.maxItemsPerCall; i++) 'id$i'],
      });
      await h.refusal('add_diagram', {
        'path': path,
        'nodes': [
          for (var i = 0; i <= 80; i++) {'id': 'n$i'},
        ],
      });
      expect(h.file(path).readAsBytesSync(), bytes);
    },
  );

  test('text, titles and queries have a ceiling', () async {
    final h = Harness();
    final path = await h.create('Board');
    final long = 'x' * (Limits.maxTextLength + 1);
    await h.refusal('add_text', {'path': path, 'text': long});
    await h.refusal('add_shapes', {
      'path': path,
      'shapes': [
        {'text': long},
      ],
    });
    await h.refusal('create_document', {'title': 'x' * 201});
    await h.refusal('search_documents', {'query': 'x' * 201});
    await h.refusal('add_text', {'path': path, 'text': '   '});
  });

  test('numbers must be finite and within bounds', () async {
    final h = Harness();
    final path = await h.create('Board');
    for (final bad in <Object?>[
      double.nan,
      double.infinity,
      1e12,
      -1e12,
      '10',
      true,
    ]) {
      await h.refusal('add_shapes', {
        'path': path,
        'shapes': [
          {'x': bad, 'y': 0},
        ],
      });
    }
    for (final bad in <Object?>[0, -5, 1e9]) {
      await h.refusal('add_shapes', {
        'path': path,
        'shapes': [
          {'w': bad},
        ],
      });
    }
    expect(await h.nodes(path), isEmpty);
  });

  test(
    'an outline stays under the answer limit whatever the page holds',
    () async {
      final h = Harness();
      final path = await h.create('Board');
      final text = 'word ' * 700;
      for (var batch = 0; batch < 2; batch++) {
        await h.call('add_shapes', {
          'path': path,
          'shapes': [
            for (var i = 0; i < 200; i++) {'text': text},
          ],
        });
      }
      var cursor = 0;
      var seen = 0;
      while (true) {
        final answer = await h.raw('read_document', {
          'path': path,
          'cursor': cursor,
          'limit': 200,
        });
        expect(answer.isError, isFalse);
        expect(answer.text.length, lessThanOrEqualTo(Limits.maxAnswerBytes));
        final out = await h.call('read_document', {
          'path': path,
          'cursor': cursor,
          'limit': 200,
        });
        final nodes = out['nodes']! as List<Object?>;
        seen += nodes.length;
        expect((nodes.first! as Map)['textCut'], isTrue);
        final next = out['nextCursor'];
        if (next == null) break;
        cursor = next as int;
      }
      expect(seen, 400);
    },
  );

  test('a document that would outgrow the file limit is not written', () async {
    final h = Harness(limits: const Limits(maxFileBytes: 4000));
    final path = await h.create('Board');
    final bytes = h.file(path).readAsBytesSync();
    final message = await h.refusal('add_shapes', {
      'path': path,
      'shapes': [
        for (var i = 0; i < 200; i++) {'text': 'distinct text number $i ' * 20},
      ],
    });
    expect(message, contains('larger'));
    expect(h.file(path).readAsBytesSync(), bytes);
    expect((await h.call('undo', {'path': path}))['undid'], 'create_document');
  });

  test('a file of a newer format is read but never written', () async {
    final h = Harness();
    final doc = Document.blank(profile: BoardProfile.diagram);
    File('${h.root}/future.formea').writeAsBytesSync(
      BoardCodec.encode(
        doc,
        modifiedAt: DateTime.utc(2030),
        basedOn: const FileManifest(
          formatVersion: BoardCodec.formatVersion + 1,
          minReaderVersion: BoardCodec.minReaderVersion,
        ),
      ),
    );
    final bytes = h.file('future.formea').readAsBytesSync();
    expect(
      (await h.call('read_document', {'path': 'future.formea'}))['kind'],
      'diagram',
    );
    expect(
      await h.refusal('add_shapes', {
        'path': 'future.formea',
        'shapes': [
          {'text': 'x'},
        ],
      }),
      contains('newer file format'),
    );
    await h.refusal('add_page', {'path': 'future.formea'});
    expect(h.file('future.formea').readAsBytesSync(), bytes);
  });

  test('a file that needs a newer reader is refused outright', () async {
    final h = Harness();
    File('${h.root}/future.formea').writeAsBytesSync(
      BoardCodec.encode(
        Document.blank(),
        modifiedAt: DateTime.utc(2030),
        basedOn: const FileManifest(
          formatVersion: BoardCodec.formatVersion + 1,
          minReaderVersion: BoardCodec.formatVersion + 1,
        ),
      ),
    );
    expect(
      await h.refusal('read_document', {'path': 'future.formea'}),
      contains('newer'),
    );
  });

  test('garbage in a .formea file is a refusal, not a crash', () async {
    final h = Harness();
    File(
      '${h.root}/junk.formea',
    ).writeAsBytesSync(List<int>.generate(5000, (i) => (i * 31) % 256));
    File('${h.root}/empty.formea').writeAsBytesSync(const []);
    for (final path in ['junk.formea', 'empty.formea']) {
      expect(
        await h.refusal('read_document', {'path': path}),
        contains('not a readable'),
      );
      await h.refusal('add_text', {'path': path, 'text': 'x'});
      await h.refusal('export_document', {'path': path, 'format': 'svg'});
    }
    expect(h.logged, isEmpty);
  });
}
