import 'dart:io';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_mcp/board_mcp.dart';
import 'package:test/test.dart';

import 'support/harness.dart';
import 'support/outside.dart';

Future<void> addBox(Harness h, String path, String text) =>
    h.call('add_shapes', {
      'path': path,
      'shapes': [
        {'text': text},
      ],
    });

Future<List<Object?>> texts(Harness h, String path) async => [
  for (final n in await h.nodes(path)) n['text'],
];

Future<List<Map<String, Object?>>> versions(Harness h, String path) async =>
    ((await h.call('list_versions', {'path': path}))['versions']!
            as List<Object?>)
        .cast<Map<String, Object?>>();

void main() {
  test('every change keeps the document as it was, as a normal file with '
      'a name that sorts and reads', () async {
    final h = Harness();
    final path = await h.create('Plan de viaje');
    await addBox(h, path, 'one');
    final withOne = h.file(path).readAsBytesSync();
    await addBox(h, path, 'two');

    final kept = await versions(h, path);
    expect(kept, hasLength(2));
    expect(kept.first['version'], greaterThan(kept.last['version']! as int));
    final file = kept.first['file']! as String;
    expect(
      file,
      matches(
        RegExp(
          r'^Versions/Plan de viaje/2026-01-01 00\.00\.\d\d v\d+ '
          r'before adding shapes\.formea$',
        ),
      ),
    );
    expect(h.file(file).readAsBytesSync(), withOne);
    expect(
      BoardCodec.decode(h.file(file).readAsBytesSync()).document,
      isNotNull,
    );
    expect(await texts(h, file), ['one']);
    final picture = await h.raw('view_page', {'path': file});
    expect(picture.isError, isFalse, reason: picture.text);
    expect(
      file.substring(0, file.length - '.formea'.length).toLowerCase(),
      isNot(contains(McpBrand.product.toLowerCase())),
    );
  });

  test('kept versions are not documents: not listed, not searched, never '
      'written', () async {
    final h = Harness();
    final path = await h.create('Board');
    await addBox(h, path, 'needle');
    await addBox(h, path, 'two');
    final file = (await versions(h, path)).first['file']! as String;

    final listed = await h.call('list_documents');
    expect((listed['documents']! as List<Object?>), hasLength(1));
    final hits = await h.call('search_documents', {'query': 'needle'});
    expect(
      {for (final hit in hits['hits']! as List<Object?>) (hit! as Map)['path']},
      {path},
    );

    final bytes = h.file(file).readAsBytesSync();
    for (final (tool, args) in [
      ('add_text', {'path': file, 'text': 'x'}),
      ('add_page', {'path': file}),
      ('undo', {'path': file}),
      ('create_document', {'title': 'x', 'path': 'Versions/x.formea'}),
      ('create_document', {'title': 'x', 'path': 'versions/x.formea'}),
      (
        'export_document',
        {'path': path, 'format': 'svg', 'saveAs': 'Versions/x.svg'},
      ),
    ]) {
      await h.refusal(tool, args);
    }
    expect(h.file(file).readAsBytesSync(), bytes);
    expect(File('${h.root}/Versions/x.formea').existsSync(), isFalse);
    expect(File('${h.root}/Versions/x.svg').existsSync(), isFalse);
  });

  test('restoring goes back and keeps the present; restoring again comes '
      'back, byte for byte', () async {
    final h = Harness();
    final path = await h.create('Board');
    await addBox(h, path, 'one');
    final s1 = h.file(path).readAsBytesSync();
    await addBox(h, path, 'two');
    await addBox(h, path, 'three');
    final s3 = h.file(path).readAsBytesSync();

    final first = (await versions(h, path))[1];
    final back = await h.call('restore_version', {
      'path': path,
      'version': first['version'],
    });
    expect(back['changed'], isTrue);
    expect(h.file(path).readAsBytesSync(), s1);
    expect(await texts(h, path), ['one']);

    final present = back['previousKeptAs']! as int;
    expect(h.file(back['previousFile']! as String).readAsBytesSync(), s3);
    expect(
      back['previousFile'],
      endsWith('v$present before restoring a version.formea'),
    );
    final forth = await h.call('restore_version', {
      'path': path,
      'version': present,
    });
    expect(h.file(path).readAsBytesSync(), s3);
    expect(h.file(forth['previousFile']! as String).readAsBytesSync(), s1);

    final same = await h.call('restore_version', {
      'path': path,
      'version': present,
    });
    expect(same['changed'], isFalse);
    expect(h.file(path).readAsBytesSync(), s3);

    await h.call('undo', {'path': path});
    expect(h.file(path).readAsBytesSync(), s1);
    expect(
      (await versions(h, path)).map((v) => v['version']),
      containsAll([first['version'], present]),
    );
  });

  test('a document changed in the app in between loses nothing: both are '
      'kept', () async {
    final h = Harness();
    final path = await h.create('Board');
    await addBox(h, path, 'one');
    await addBox(h, path, 'two');
    final target = (await versions(h, path)).first['version']! as int;
    editOutside(
      h,
      path,
      (_) => [
        UpdateOp(NodeId.root, {K.title: 'Renamed in the app'}),
      ],
    );
    final fromApp = h.file(path).readAsBytesSync();

    final refused = await h.refusal('undo', {'path': path});
    expect(refused, contains('restore_version'));
    expect(h.file(path).readAsBytesSync(), fromApp);

    final back = await h.call('restore_version', {
      'path': path,
      'version': target,
    });
    expect(await texts(h, path), ['one']);
    final keptFile = back['previousFile']! as String;
    expect(h.file(keptFile).readAsBytesSync(), fromApp);
    final listed = await versions(h, path);
    final kept = listed.firstWhere(
      (v) => v['version'] == back['previousKeptAs'],
    );
    expect(kept['includesChangesMadeElsewhere'], isTrue);
    await h.call('restore_version', {
      'path': path,
      'version': back['previousKeptAs'],
    });
    expect(h.file(path).readAsBytesSync(), fromApp);

    editOutside(
      h,
      path,
      (_) => [
        UpdateOp(NodeId.root, {K.title: 'Renamed again'}),
      ],
    );
    final again = h.file(path).readAsBytesSync();
    await addBox(h, path, 'three');
    final newest = (await versions(h, path)).first;
    expect(newest['includesChangesMadeElsewhere'], isTrue);
    expect(h.file(newest['file']! as String).readAsBytesSync(), again);
  });

  test('a person can go back with no assistant: by copying the file, or '
      'with the two commands', () async {
    final h = Harness();
    final path = await h.create('Board');
    await addBox(h, path, 'one');
    final s1 = h.file(path).readAsBytesSync();
    await addBox(h, path, 'two');
    final s2 = h.file(path).readAsBytesSync();

    final all = versionsReport(h.context, null);
    expect(all, contains('   2  $path'));
    final report = versionsReport(h.context, path);
    final lines = report.split('\n').where((l) => l.contains('.formea'));
    expect(lines, hasLength(2));
    expect(
      lines.first,
      matches(
        RegExp(
          r'^ +v3  2026-01-01 .* before adding '
          r'shapes\.formea$',
        ),
      ),
    );
    expect(report, contains('last 50 changes'));
    expect(report, contains('30 days'));

    expect(restoreReport(h.context, path, 3), contains('back to version 3'));
    expect(h.file(path).readAsBytesSync(), s1);
    expect(restoreReport(h.context, path, 3), contains('already was'));
    expect(
      () => restoreReport(h.context, path, 999),
      throwsA(isA<ToolFailure>()),
    );

    final kept = (await versions(h, path)).first['file']! as String;
    expect(h.file(kept).readAsBytesSync(), s2);
    h.file(kept).copySync(h.file(path).path);
    expect(await texts(h, path), ['one', 'two']);
    await addBox(h, path, 'three');
    expect(await texts(h, path), ['one', 'two', 'three']);
  });

  test('a version that is gone or is not a document is not restored', () async {
    final h = Harness();
    final path = await h.create('Board');
    await addBox(h, path, 'one');
    await addBox(h, path, 'two');
    final current = h.file(path).readAsBytesSync();
    final kept = await versions(h, path);

    h.file(kept.first['file']! as String).writeAsStringSync('not a document');
    expect(
      await h.refusal('restore_version', {
        'path': path,
        'version': kept.first['version'],
      }),
      contains('not a readable'),
    );
    h.file(kept.last['file']! as String).deleteSync();
    expect(
      await h.refusal('restore_version', {
        'path': path,
        'version': kept.last['version'],
      }),
      contains('no longer'),
    );
    expect(
      await h.refusal('restore_version', {'path': path, 'version': 12345}),
      contains('no version 12345'),
    );
    final other = await h.create('Other');
    await addBox(h, other, 'x');
    final foreign = (await versions(h, other)).single['version'];
    await h.refusal('restore_version', {'path': path, 'version': foreign});
    expect(h.file(path).readAsBytesSync(), current);
    expect(await versions(h, path), hasLength(1));
  });

  test('a link in the versions folder cannot send a version outside', () async {
    final h = Harness();
    final outside = Directory.systemTemp.createTempSync('board_mcp_out_');
    addTearDown(() => outside.deleteSync(recursive: true));
    Link('${h.root}/Versions').createSync(outside.path);
    final path = await h.create('Board');
    await h.refusal('add_shapes', {
      'path': path,
      'shapes': [
        {'text': 'one'},
      ],
    });
    expect(outside.listSync(), isEmpty);
    expect(await h.nodes(path), isEmpty);
  });

  group('the rule of what stays', () {
    Set<int> kept(
      List<(int, String)> changes, {
      required String today,
      int recent = 3,
      int days = 30,
    }) => ChangeLog.keptVersions(
      [for (final (seq, day) in changes) (seq: seq, day: day, holds: true)],
      today: today,
      recent: recent,
      days: days,
    );

    test('the newest always, and the first of each day for 30 days', () {
      final changes = [
        (1, '2026-01-01'),
        (2, '2026-02-10'),
        (3, '2026-02-10'),
        (4, '2026-02-10'),
        (5, '2026-02-11'),
        (6, '2026-02-11'),
        (7, '2026-03-01'),
        (8, '2026-03-01'),
        (9, '2026-03-02'),
      ];
      expect(kept(changes, today: '2026-03-02'), {2, 5, 7, 8, 9});
      expect(
        kept([
          (1, '2026-01-31'),
          (2, '2026-02-01'),
          ...changes.skip(6),
        ], today: '2026-03-02'),
        {2, 7, 8, 9},
      );
    });

    test('the change that created the document holds no version', () {
      expect(
        ChangeLog.keptVersions(
          [
            (seq: 1, day: '2026-03-01', holds: false),
            (seq: 2, day: '2026-03-01', holds: true),
            (seq: 3, day: '2026-03-01', holds: true),
            (seq: 4, day: '2026-03-01', holds: true),
          ],
          today: '2026-03-01',
          recent: 1,
          days: 30,
        ),
        {2, 4},
      );
    });
  });

  test('days of work: each day\'s first version outlives the newest few, '
      'and a month later it goes', () async {
    final dir = Directory.systemTemp.createTempSync('board_mcp_test_');
    addTearDown(() => dir.deleteSync(recursive: true));
    var now = DateTime(2026, 3, 1, 9);
    final context = ToolContext(
      Workspace.open(dir.path, limits: const Limits(maxHistoryPerDocument: 2)),
      clock: () => now = now.add(const Duration(seconds: 1)),
    );
    final tools = allTools(context);
    Future<ToolAnswer> run(String name, Map<String, Object?> args) =>
        runTool(tools.singleWhere((t) => t.name == name), args);
    Future<void> box(String text) async {
      final answer = await run('add_shapes', {
        'path': 'Diario.formea',
        'shapes': [
          {'text': text},
        ],
      });
      expect(answer.isError, isFalse, reason: answer.text);
    }

    await run('create_document', {'title': 'Diario'});
    for (final day in [1, 2, 3]) {
      now = DateTime(2026, 3, day, 9);
      for (var i = 0; i < 3; i++) {
        await box('day $day change $i');
      }
    }
    List<String> names() => [
      for (final v
          in context.workspace
              .locked(() => context.log.versions('Diario.formea'))
              .versions)
        v.file!.split('/').last.substring(0, 10),
    ];
    expect(names(), [
      '2026-03-03',
      '2026-03-03',
      '2026-03-03',
      '2026-03-02',
      '2026-03-01',
    ]);
    expect(Directory('${dir.path}/Versions/Diario').listSync(), hasLength(5));
    expect((await run('undo', {})).isError, isFalse);
    expect((await run('undo', {})).isError, isFalse);
    expect((await run('undo', {})).text, contains('nothing to undo'));

    now = DateTime(2026, 4, 1, 9);
    await box('a month later');
    expect(names(), ['2026-04-01', '2026-03-03']);
    expect(Directory('${dir.path}/Versions/Diario').listSync(), hasLength(2));
  });

  test('the size bound wins over the rule, oldest first', () async {
    final h = Harness(limits: const Limits(maxHistoryBytes: 1));
    final path = await h.create('Board');
    await addBox(h, path, 'one');
    await addBox(h, path, 'two');
    await addBox(h, path, 'three');
    expect(await versions(h, path), hasLength(1));
  });

  test(
    'a document in folders keeps its versions under the same folders',
    () async {
      final h = Harness();
      await h.call('create_document', {
        'title': 'Deep',
        'path': 'a/b/c/d/e/f/g/Deep.formea',
      });
      await addBox(h, 'a/b/c/d/e/f/g/Deep.formea', 'one');
      final file =
          (await versions(h, 'a/b/c/d/e/f/g/Deep.formea')).single['file']!
              as String;
      expect(file, startsWith('Versions/a/b/c/d/e/f/g/Deep/2026-01-01 '));
      expect(await h.nodes(file), isEmpty);
    },
  );

  test('the folder can be given another name', () async {
    final dir = Directory.systemTemp.createTempSync('board_mcp_test_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final context = ToolContext(
      Workspace.open(dir.path, versionsFolder: 'Versiones'),
      clock: () => DateTime.utc(2026, 5, 4, 3, 2, 1),
    );
    final tools = allTools(context);
    Future<ToolAnswer> run(String name, Map<String, Object?> args) =>
        runTool(tools.singleWhere((t) => t.name == name), args);
    await run('create_document', {'title': 'Nota'});
    await run('add_text', {'path': 'Nota.formea', 'text': 'hello'});
    expect(
      File(
        '${dir.path}/Versiones/Nota/2026-05-04 03.02.01 v2 before adding '
        'text.formea',
      ).existsSync(),
      isTrue,
    );
    expect(
      () => Workspace.open(dir.path, versionsFolder: '../elsewhere'),
      throwsA(isA<ToolFailure>()),
    );
    expect(
      () => Workspace.open(dir.path, versionsFolder: 'a/b'),
      throwsA(isA<ToolFailure>()),
    );
  });
}
