import 'dart:io';
import 'dart:typed_data';

import 'package:board_mcp/board_mcp.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  group('a path as text', () {
    test('plain relative paths pass', () {
      expect(Workspace.segmentsOf('plan.formea'), ['plan.formea']);
      expect(Workspace.segmentsOf('notes/2026/Plan de viaje.formea'), [
        'notes',
        '2026',
        'Plan de viaje.formea',
      ]);
      expect(Workspace.segmentsOf('old.BOARD'), ['old.BOARD']);
    });

    for (final bad in [
      '',
      '/etc/passwd',
      '/tmp/x.formea',
      '../x.formea',
      'a/../../x.formea',
      'a/./x.formea',
      'a//x.formea',
      'a/x.formea/',
      r'a\x.formea',
      r'..\x.formea',
      'C:/x.formea',
      'c:x.formea',
      '~/x.formea',
      '.hidden.formea',
      '.formea-mcp/history/1.formea',
      'a/.git/x.formea',
      'x.formea\u0000.txt',
      'x\n.formea',
      'x.txt',
      'x',
      'x.formea ',
      ' x.formea',
      'CON.formea',
      'nul/x.formea',
      'file:///x.formea',
      'a/b/c/d/e/f/g/h/i.formea',
      '${'a' * 300}.formea',
    ]) {
      test('refuses ${bad.length > 40 ? 'a very long path' : '"$bad"'}', () {
        expect(() => Workspace.segmentsOf(bad), throwsA(isA<ToolFailure>()));
      });
    }

    test('refuses values that are not strings', () {
      for (final bad in <Object?>[
        null,
        3,
        <String>['x.formea'],
        true,
      ]) {
        expect(() => Workspace.segmentsOf(bad), throwsA(isA<ToolFailure>()));
      }
    });

    test('an export path needs an export extension', () {
      expect(Workspace.segmentsOf('a.svg', extensions: Workspace.exports), [
        'a.svg',
      ]);
      expect(
        () => Workspace.segmentsOf('a.formea', extensions: Workspace.exports),
        throwsA(isA<ToolFailure>()),
      );
      expect(
        () => Workspace.segmentsOf('a.sh', extensions: Workspace.exports),
        throwsA(isA<ToolFailure>()),
      );
    });
  });

  group('a path on disk', () {
    test('a link to a file outside the folder is not read', () async {
      final h = Harness();
      final outside = Directory.systemTemp.createTempSync('board_mcp_out_');
      addTearDown(() => outside.deleteSync(recursive: true));
      final secret = File('${outside.path}/secret.formea')
        ..writeAsStringSync('secret');
      Link('${h.root}/leak.formea').createSync(secret.path);

      expect(
        await h.refusal('read_document', {'path': 'leak.formea'}),
        contains('outside the documents folder'),
      );
      final listed = await h.call('list_documents');
      expect(listed['documents'], isEmpty);
    });

    test('a linked folder that leaves the workspace is not written into', () {
      final h = Harness();
      final outside = Directory.systemTemp.createTempSync('board_mcp_out_');
      addTearDown(() => outside.deleteSync(recursive: true));
      Link('${h.root}/escape').createSync(outside.path);

      expect(
        () => h.context.workspace.target('escape/new.formea'),
        throwsA(isA<ToolFailure>()),
      );
      expect(outside.listSync(), isEmpty);
    });

    test(
      'create_document through a linked folder writes nothing outside',
      () async {
        final h = Harness();
        final outside = Directory.systemTemp.createTempSync('board_mcp_out_');
        addTearDown(() => outside.deleteSync(recursive: true));
        Link('${h.root}/escape').createSync(outside.path);

        await h.refusal('create_document', {
          'title': 'x',
          'path': 'escape/x.formea',
        });
        expect(outside.listSync(), isEmpty);
      },
    );

    test('a link is never replaced by a write', () {
      final h = Harness();
      final real = File('${h.root}/real.formea')..writeAsStringSync('x');
      Link('${h.root}/alias.formea').createSync(real.path);
      expect(
        () => h.context.workspace.target('alias.formea'),
        throwsA(isA<ToolFailure>()),
      );
    });

    test('a link inside the folder that stays inside can be read', () {
      final h = Harness();
      final real = File('${h.root}/real.formea')..writeAsStringSync('x');
      Link('${h.root}/alias.formea').createSync(real.path);
      expect(h.context.workspace.read('alias.formea'), 'x'.codeUnits);
    });

    test('a file over the size limit is not opened', () {
      final h = Harness(limits: const Limits(maxFileBytes: 1024));
      File('${h.root}/big.formea').writeAsBytesSync(Uint8List(2048));
      expect(
        () => h.context.workspace.read('big.formea'),
        throwsA(
          isA<ToolFailure>().having(
            (e) => e.message,
            'message',
            contains('larger'),
          ),
        ),
      );
    });

    test('messages never carry the absolute folder', () async {
      final h = Harness();
      final message = await h.refusal('read_document', {'path': 'no.formea'});
      expect(message, isNot(contains(h.root)));
      expect(message, isNot(contains(Directory.systemTemp.path)));
    });

    test('the hidden folder must be a real folder', () {
      final h = Harness();
      final outside = Directory.systemTemp.createTempSync('board_mcp_out_');
      addTearDown(() => outside.deleteSync(recursive: true));
      Link('${h.root}/${Workspace.hiddenName}').createSync(outside.path);
      expect(
        () => h.context.workspace.hidden('tmp'),
        throwsA(isA<ToolFailure>()),
      );
      expect(outside.listSync(), isEmpty);
    });
  });

  group('listing', () {
    test('finds documents in folders, skips hidden and foreign files', () {
      final h = Harness();
      Directory('${h.root}/notes').createSync();
      Directory('${h.root}/.secret').createSync();
      File('${h.root}/b.formea').writeAsStringSync('');
      File('${h.root}/notes/a.formea').writeAsStringSync('');
      File('${h.root}/notes/readme.txt').writeAsStringSync('');
      File('${h.root}/.secret/x.formea').writeAsStringSync('');
      File('${h.root}/.dot.formea').writeAsStringSync('');
      final listing = h.context.workspace.list();
      expect(
        [for (final d in listing.documents) d.path],
        ['b.formea', 'notes/a.formea'],
      );
      expect(listing.truncated, isFalse);
    });
  });

  test('an atomic write replaces the file and leaves no temporary file', () {
    final h = Harness();
    final ws = h.context.workspace;
    final file = ws.target('a.formea');
    ws
      ..writeAtomic(file, Uint8List.fromList([1, 2, 3]))
      ..writeAtomic(file, Uint8List.fromList([4]));
    expect(file.readAsBytesSync(), [4]);
    expect(Directory(ws.hidden('tmp')).listSync(), isEmpty);
  });

  test('the lock is re-entrant in one process', () {
    final ws = Harness().context.workspace;
    expect(ws.locked(() => ws.locked(() => 7)), 7);
  });
}
