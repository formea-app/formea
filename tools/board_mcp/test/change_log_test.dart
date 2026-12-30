import 'dart:convert';
import 'dart:io';

import 'package:board_core/board_core.dart';
import 'package:board_mcp/board_mcp.dart';
import 'package:test/test.dart';

import 'support/harness.dart';
import 'support/outside.dart';

List<File> versionFiles(Harness h) {
  final dir = Directory('${h.root}/${h.context.workspace.versionsFolder}');
  return dir.existsSync()
      ? dir.listSync(recursive: true).whereType<File>().toList()
      : [];
}

Future<void> addBox(Harness h, String path, String text) =>
    h.call('add_shapes', {
      'path': path,
      'shapes': [
        {'text': text},
      ],
    });

void main() {
  test('undo walks back change by change', () async {
    final h = Harness();
    final path = await h.create('Board');
    for (final t in ['one', 'two', 'three']) {
      await addBox(h, path, t);
    }
    expect(await h.nodes(path), hasLength(3));
    await h.call('undo', {'path': path});
    expect([for (final n in await h.nodes(path)) n['text']], ['one', 'two']);
    await h.call('undo', {'path': path});
    await h.call('undo', {'path': path});
    expect(await h.nodes(path), isEmpty);
  });

  test('undo restores the exact previous bytes', () async {
    final h = Harness();
    final path = await h.create('Board');
    await addBox(h, path, 'one');
    final before = h.file(path).readAsBytesSync();
    await addBox(h, path, 'two');
    await h.call('undo');
    expect(h.file(path).readAsBytesSync(), before);
  });

  test('undo refuses when the document changed outside the server', () async {
    final h = Harness();
    final path = await h.create('Board');
    await addBox(h, path, 'mine');
    editOutside(
      h,
      path,
      (_) => [
        UpdateOp(NodeId.root, {K.title: 'Renamed in the app'}),
      ],
    );
    final bytes = h.file(path).readAsBytesSync();
    expect(
      await h.refusal('undo', {'path': path}),
      contains('changed outside this server'),
    );
    expect(h.file(path).readAsBytesSync(), bytes);
  });

  test(
    'undo of a creation moves the file to the trash, never deletes',
    () async {
      final h = Harness();
      final path = await h.create('Board');
      final bytes = h.file(path).readAsBytesSync();
      final out = await h.call('undo');
      expect(out['result'], contains('removed'));
      expect(h.file(path).existsSync(), isFalse);
      final trash = Directory(
        h.context.workspace.hidden('trash'),
      ).listSync().whereType<File>().single;
      expect(trash.readAsBytesSync(), bytes);
    },
  );

  test('undo without a path picks the document changed last', () async {
    final h = Harness();
    final a = await h.create('A');
    final b = await h.create('B');
    await addBox(h, a, 'in a');
    await addBox(h, b, 'in b');
    expect((await h.call('undo'))['path'], b);
    expect((await h.call('undo'))['path'], a);
    expect(await h.nodes(a), isEmpty);
  });

  test('undo walks the newest changes; the day\'s first version stays '
      'kept', () async {
    final h = Harness(limits: const Limits(maxHistoryPerDocument: 3));
    final path = await h.create('Board');
    for (var i = 0; i < 6; i++) {
      await addBox(h, path, 'box $i');
    }
    expect(versionFiles(h), hasLength(4));
    for (var i = 0; i < 3; i++) {
      await h.call('undo', {'path': path});
    }
    expect(await h.nodes(path), hasLength(3));
    expect(
      await h.refusal('undo', {'path': path}),
      contains('nothing to undo'),
    );
    expect(versionFiles(h), hasLength(1));
  });

  test('a small history budget still keeps the newest version', () async {
    final h = Harness(limits: const Limits(maxHistoryBytes: 1));
    final path = await h.create('Board');
    await addBox(h, path, 'one');
    await addBox(h, path, 'two');
    await h.call('undo', {'path': path});
    expect([for (final n in await h.nodes(path)) n['text']], ['one']);
    expect(
      await h.refusal('undo', {'path': path}),
      contains('nothing to undo'),
    );
  });

  test('undo does not vouch for a version that was changed since', () async {
    final h = Harness();
    final path = await h.create('Board');
    await addBox(h, path, 'one');
    final current = h.file(path).readAsBytesSync();
    versionFiles(h).single.writeAsStringSync('something else entirely');
    expect(await h.refusal('undo'), contains('changed since'));
    expect(h.file(path).readAsBytesSync(), current);
  });

  test('a broken journal means nothing to undo, not a crash', () async {
    final h = Harness();
    final path = await h.create('Board');
    await addBox(h, path, 'one');
    File(
      '${h.context.workspace.hidden()}/journal.json',
    ).writeAsStringSync('{{');
    expect(await h.refusal('undo'), contains('nothing to undo'));
    await addBox(h, path, 'two');
    await h.call('undo');
    expect(await h.nodes(path), hasLength(1));
  });

  test('a journal entry cannot aim undo outside the folder', () async {
    final h = Harness();
    final outside = Directory.systemTemp.createTempSync('board_mcp_out_');
    addTearDown(() => outside.deleteSync(recursive: true));
    final victim = File('${outside.path}/victim.formea')
      ..writeAsStringSync('v');
    h.context.workspace.hidden();
    File('${h.context.workspace.hidden()}/journal.json').writeAsStringSync(
      jsonEncode({
        'version': 1,
        'seq': 1,
        'entries': [
          {
            'seq': 1,
            'path': '../${outside.path.split('/').last}/victim.formea',
            'tool': 'x',
            'at': '2026-01-01T00:00:00Z',
            'after': 'ignored',
          },
        ],
      }),
    );
    await h.refusal('undo');
    expect(victim.readAsStringSync(), 'v');
  });

  test('a journal of the first format still undoes, lists and restores; '
      'sweep keeps what it refers to', () async {
    final h = Harness();
    final path = await h.create('Board');
    await addBox(h, path, 'one');
    final history = h.context.workspace.hidden('history');
    final journal = File('${h.context.workspace.hidden()}/journal.json');
    final data = jsonDecode(journal.readAsStringSync()) as Map<String, Object?>;
    final entries = (data['entries']! as List<Object?>)
        .cast<Map<String, Object?>>();
    versionFiles(h).single.renameSync('$history/${entries.last['seq']}.formea');
    for (final e in entries) {
      e
        ..remove('file')
        ..remove('day');
    }
    journal.writeAsStringSync(jsonEncode({...data, 'version': 1}));
    File('$history/999.formea').writeAsStringSync('orphan');

    h.context.workspace.locked(h.context.log.sweep);
    expect(Directory(history).listSync(), hasLength(1));
    final listed = await h.call('list_versions', {'path': path});
    final version = (listed['versions']! as List<Object?>).single as Map;
    expect(version.containsKey('file'), isFalse);
    await h.call('restore_version', {
      'path': path,
      'version': version['version'],
    });
    expect(await h.nodes(path), isEmpty);
    await h.call('undo');
    expect(await h.nodes(path), hasLength(1));
    await h.call('undo');
    expect(await h.nodes(path), isEmpty);
  });

  test('a change that changes nothing writes nothing', () async {
    final h = Harness();
    final path = await h.create('Board');
    final id =
        ((await h.call('add_shapes', {
                  'path': path,
                  'shapes': [
                    {'text': 'same', 'x': 0, 'y': 0},
                  ],
                }))['ids']!
                as List<Object?>)
            .single;
    final bytes = h.file(path).readAsBytesSync();
    final out = await h.call('update_nodes', {
      'path': path,
      'updates': [
        {'id': id, 'x': 0, 'y': 0},
      ],
    });
    expect(out['changed'], isFalse);
    expect(h.file(path).readAsBytesSync(), bytes);
  });
}
