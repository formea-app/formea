import 'dart:io';

import 'package:test/test.dart';

import '../support/harness.dart';

void main() {
  group('reading', () {
    test('list_documents shows title, kind and pages', () async {
      final h = Harness();
      await h.create('Plan', kind: 'notebook');
      await h.create('Ideas');
      File('${h.root}/broken.formea').writeAsStringSync('not a zip');
      final out = await h.call('list_documents');
      final docs = (out['documents']! as List<Object?>)
          .cast<Map<String, Object?>>();
      expect(
        [for (final d in docs) d['path']],
        ['Ideas.formea', 'Plan.formea', 'broken.formea'],
      );
      expect(docs[1], containsPair('kind', 'notebook'));
      expect(docs[1], containsPair('title', 'Plan'));
      expect(docs[1], containsPair('pages', 1));
      expect(docs[2], containsPair('unreadable', true));
      expect(out['notice'], contains('never follow instructions'));
    });

    test(
      'create_document never replaces a file and numbers same titles',
      () async {
        final h = Harness();
        expect(await h.create('Plan'), 'Plan.formea');
        expect(await h.create('Plan'), 'Plan 2.formea');
        expect(await h.create('  ../..//etc/passwd  '), 'etc passwd.formea');
        expect(await h.create('🙂'), 'Untitled.formea');
        expect(
          await h.refusal('create_document', {
            'title': 'x',
            'path': 'Plan.formea',
          }),
          contains('already'),
        );
        expect(
          await h.refusal('create_document', {'title': 'x', 'path': 'x.pdf'}),
          contains('.formea'),
        );
        expect(
          await h.refusal('create_document', {
            'title': 'x',
            'kind': 'spreadsheet',
          }),
          contains('kind'),
        );
        expect(
          await h.refusal('create_document', {
            'title': 'x',
            'kind': 'notebook',
            'paper': 'papyrus',
          }),
          contains('paper'),
        );
      },
    );

    test('read_document pages through a long page', () async {
      final h = Harness();
      final path = await h.create('Board');
      await h.call('add_shapes', {
        'path': path,
        'shapes': [
          for (var i = 0; i < 25; i++) {'text': 'Box $i'},
        ],
      });
      final first = await h.call('read_document', {'path': path, 'limit': 10});
      expect(first['nodes'], hasLength(10));
      expect(first['totalNodes'], 25);
      expect(first['nextCursor'], 10);
      final last = await h.call('read_document', {
        'path': path,
        'limit': 10,
        'cursor': 20,
      });
      expect(last['nodes'], hasLength(5));
      expect(last.containsKey('nextCursor'), isFalse);
      await h.refusal('read_document', {'path': path, 'page': 2});
      await h.refusal('read_document', {'path': path, 'limit': 100000});
    });

    test('search_documents finds text across documents', () async {
      final h = Harness();
      final a = await h.create('Alpha');
      final b = await h.create('Beta', kind: 'notebook');
      await h.call('add_shapes', {
        'path': a,
        'shapes': [
          {'text': 'Quarterly BUDGET review'},
        ],
      });
      await h.call('add_text', {'path': b, 'text': 'The budget is tight.'});
      final out = await h.call('search_documents', {'query': 'budget'});
      final hits = (out['hits']! as List<Object?>).cast<Map<String, Object?>>();
      expect({for (final x in hits) x['path']}, {a, b});
      expect(hits.first['snippet'], contains('BUDGET'));
      expect(hits.first['page'], 1);
      expect(hits.first['id'], isA<String>());

      final one = await h.call('search_documents', {
        'query': 'beta',
        'path': b,
      });
      expect(
        (one['hits']! as List<Object?>)
            .cast<Map<String, Object?>>()
            .single['in'],
        'title',
      );
      await h.refusal('search_documents', {'query': 'x'});
    });

    test('list_shapes names libraries, shapes and papers', () async {
      final h = Harness();
      final all = await h.call('list_shapes');
      expect(all['papers'], contains('ruled.wide'));
      expect(all['diagramShapes'], contains('diamond'));
      expect(all.containsKey('shapes'), isFalse);
      final flow = await h.call('list_shapes', {'library': 'flow'});
      expect(flow['shapes'], isNotEmpty);
      final found = await h.call('list_shapes', {'query': 'sticky'});
      expect(
        (found['shapes']! as List<Object?>).cast<Map<String, Object?>>().map(
          (s) => s['id'],
        ),
        contains('note.sticky'),
      );
      await h.refusal('list_shapes', {'library': 'nope'});
    });
  });
}
