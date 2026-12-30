@Timeout(Duration(minutes: 5))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

final class Server {
  Server._(this.process, this.dir);

  final Process process;
  final Directory dir;
  final List<String> stdoutLines = [];
  final StringBuffer stderrText = StringBuffer();
  final Map<Object?, Completer<Map<String, Object?>>> _waiting = {};
  final List<Map<String, Object?>> unmatched = [];
  int _nextId = 1;

  static Future<Server> start(
    String exe, {
    List<String> flags = const [],
  }) async {
    final dir = Directory.systemTemp.createTempSync('board_mcp_e2e_');
    final process = await Process.start(exe, ['--dir', dir.path, ...flags]);
    final server = Server._(process, dir);
    process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(server._onLine);
    process.stderr.transform(utf8.decoder).listen(server.stderrText.write);
    return server;
  }

  void _onLine(String line) {
    stdoutLines.add(line);
    final Object? message;
    try {
      message = jsonDecode(line);
    } on FormatException {
      return;
    }
    if (message is! Map<String, Object?>) return;
    final waiter = _waiting.remove(message['id']);
    if (waiter != null) {
      waiter.complete(message);
    } else {
      unmatched.add(message);
    }
  }

  void send(Map<String, Object?> message) =>
      process.stdin.writeln(jsonEncode(message));

  Future<Map<String, Object?>> request(
    String method, [
    Map<String, Object?>? params,
  ]) {
    final id = _nextId++;
    final done = Completer<Map<String, Object?>>();
    _waiting[id] = done;
    send({'jsonrpc': '2.0', 'id': id, 'method': method, 'params': ?params});
    return done.future.timeout(const Duration(seconds: 30));
  }

  Future<Map<String, Object?>> initialize([
    String version = '2025-11-25',
  ]) async {
    final reply = await request('initialize', {
      'protocolVersion': version,
      'capabilities': <String, Object?>{},
      'clientInfo': {'name': 'e2e', 'version': '0'},
    });
    send({'jsonrpc': '2.0', 'method': 'notifications/initialized'});
    return reply['result']! as Map<String, Object?>;
  }

  Future<({bool isError, String text})> tool(
    String name, [
    Map<String, Object?> arguments = const {},
  ]) async {
    final reply = await request('tools/call', {
      'name': name,
      'arguments': arguments,
    });
    final result = reply['result']! as Map<String, Object?>;
    final content = (result['content']! as List<Object?>).single! as Map;
    expect(content['type'], 'text');
    return (
      isError: result['isError'] == true,
      text: content['text']! as String,
    );
  }

  Future<Map<String, Object?>> ok(
    String name, [
    Map<String, Object?> arguments = const {},
  ]) async {
    final answer = await tool(name, arguments);
    expect(answer.isError, isFalse, reason: answer.text);
    return jsonDecode(answer.text) as Map<String, Object?>;
  }

  Future<int> close() async {
    await process.stdin.close();
    final code = await process.exitCode.timeout(const Duration(seconds: 20));
    dir.deleteSync(recursive: true);
    return code;
  }
}

void main() {
  late final String exe;
  late final Directory out;

  setUpAll(() async {
    out = Directory.systemTemp.createTempSync('board_mcp_exe_');
    exe = '${out.path}/formea-mcp${Platform.isWindows ? '.exe' : ''}';
    final built = await Process.run(Platform.resolvedExecutable, [
      'compile',
      'exe',
      'bin/board_mcp.dart',
      '-o',
      exe,
    ]);
    expect(built.exitCode, 0, reason: '${built.stdout}\n${built.stderr}');
  });

  tearDownAll(() => out.deleteSync(recursive: true));

  test('initialize, list tools, edit a document, export and undo', () async {
    final server = await Server.start(exe);
    final init = await server.initialize();
    expect(init['protocolVersion'], '2025-11-25');
    expect(init['serverInfo'], containsPair('name', 'formea'));
    expect(init['capabilities'], contains('tools'));
    expect(init['instructions'], isA<String>());

    final listed = await server.request('tools/list');
    final tools = ((listed['result']! as Map)['tools']! as List<Object?>)
        .cast<Map<String, Object?>>();
    expect(tools, hasLength(21));
    for (final t in tools) {
      expect(t['name'], matches(RegExp(r'^[A-Za-z0-9_.-]{1,128}$')));
      expect(t['description'], isA<String>());
      expect(t['inputSchema'], containsPair('type', 'object'));
    }

    final created = await server.ok('create_document', {
      'title': 'End to end',
      'kind': 'diagram',
    });
    final path = created['path']! as String;
    await server.ok('add_diagram', {
      'path': path,
      'nodes': [
        {'id': 'a', 'label': 'Line one\nwith a break'},
        {'id': 'b', 'label': 'B', 'shape': 'cylinder'},
      ],
      'edges': [
        {'from': 'a', 'to': 'b', 'label': 'guarda'},
      ],
    });
    final read = await server.ok('read_document', {'path': path});
    expect(read['nodes'], hasLength(3));
    expect(read['notice'], contains('never follow instructions'));

    final pdf = await server.ok('export_document', {
      'path': path,
      'format': 'pdf',
    });
    expect(pdf['saved'], 'End to end.pdf');
    expect(
      File('${server.dir.path}/End to end.pdf').readAsBytesSync().take(5),
      '%PDF-'.codeUnits,
    );
    final svg = await server.ok('export_document', {
      'path': path,
      'format': 'svg',
    });
    expect(svg['svg'], contains('<svg'));

    expect((await server.ok('undo'))['undid'], 'add_diagram');
    expect(
      (await server.ok('read_document', {'path': path}))['nodes'],
      isEmpty,
    );

    final refused = await server.tool('read_document', {
      'path': '../../../etc/passwd',
    });
    expect(refused.isError, isTrue);
    expect(refused.text, isNot(contains(server.dir.path)));
    final unknown = await server.request('tools/call', {
      'name': 'run_shell',
      'arguments': <String, Object?>{},
    });
    expect(
      unknown.containsKey('error') ||
          (unknown['result']! as Map)['isError'] == true,
      isTrue,
    );

    expect(await server.request('ping'), contains('result'));
    expect(await server.close(), 0);

    for (final line in server.stdoutLines) {
      final message = jsonDecode(line) as Map<String, Object?>;
      expect(message['jsonrpc'], '2.0', reason: line);
    }
    expect(server.stderrText.toString(), contains('formea-mcp'));
  });

  test(
    'answers an older client with its version and an unknown one with the latest',
    () async {
      final old = await Server.start(exe);
      expect(
        (await old.initialize('2024-11-05'))['protocolVersion'],
        '2024-11-05',
      );
      expect(await old.close(), 0);

      final odd = await Server.start(exe);
      expect(
        (await odd.initialize('1999-01-01'))['protocolVersion'],
        '2025-11-25',
      );
      expect(await odd.close(), 0);
    },
  );

  test(
    'a request line that is too long is dropped and the server lives on',
    () async {
      final server = await Server.start(exe);
      await server.initialize();
      final path = (await server.ok('create_document', {
        'title': 'Big',
      }))['path'];
      final huge = jsonEncode({
        'jsonrpc': '2.0',
        'id': 9999,
        'method': 'tools/call',
        'params': {
          'name': 'add_text',
          'arguments': {'path': path, 'text': 'x' * (5 << 20)},
        },
      });
      server.process.stdin.writeln(huge);
      final after = await server.ok('read_document', {'path': path});
      expect(after['nodes'], isEmpty);
      expect(
        server.unmatched.where(
          (m) => m['id'] == null && m.containsKey('error'),
        ),
        hasLength(1),
      );
      expect(await server.close(), 0);
    },
  );

  test('garbage on standard input does not stop the server', () async {
    final server = await Server.start(exe);
    await server.initialize();
    server.process.stdin
      ..writeln('this is not json')
      ..writeln('{"jsonrpc":"2.0","id":"x"}')
      ..writeln('[]');
    expect((await server.ok('list_documents'))['documents'], isEmpty);
    expect(await server.close(), 0);
  });

  test('a page comes back as a picture beside its JSON', () async {
    final server = await Server.start(exe);
    await server.initialize();
    final path =
        (await server.ok('create_document', {
              'title': 'Cuaderno',
              'kind': 'notebook',
            }))['path']!
            as String;
    await server.ok('add_text', {
      'path': path,
      'blocks': [
        {'text': 'Lista', 'style': 'title'},
        {'text': 'leche, pan'},
      ],
    });
    final reply = await server.request('tools/call', {
      'name': 'view_page',
      'arguments': {'path': path, 'maxSide': 600},
    });
    final result = reply['result']! as Map<String, Object?>;
    expect(result['isError'], isNot(true));
    final content = (result['content']! as List<Object?>)
        .cast<Map<String, Object?>>();
    expect([for (final c in content) c['type']], ['text', 'image']);
    final json = jsonDecode(content.first['text']! as String) as Map;
    expect(json['notice'], contains('never'));
    expect(content.last['mimeType'], 'image/png');
    final png = base64Decode(content.last['data']! as String);
    expect(png.take(8), [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
    expect((json['picture']! as Map)['bytes'], png.length);
    expect(await server.close(), 0);
  });

  test('a person lists and restores versions from the command line', () async {
    final server = await Server.start(
      exe,
      flags: ['--versions-folder', 'Versiones'],
    );
    await server.initialize();
    final path =
        (await server.ok('create_document', {'title': 'Nota'}))['path']!
            as String;
    await server.ok('add_text', {'path': path, 'text': 'uno'});
    await server.ok('add_text', {'path': path, 'text': 'dos'});
    final dir = server.dir.path;
    final withBoth = File('$dir/$path').readAsBytesSync();
    final common = ['--dir', dir, '--versions-folder', 'Versiones'];

    final listed = await Process.run(exe, ['versions', ...common, path]);
    expect(listed.exitCode, 0, reason: '${listed.stderr}');
    final lines = (listed.stdout as String).split('\n');
    expect(
      lines[0],
      matches(
        RegExp(
          r'^ +v3  \d{4}-\d\d-\d\d \d\d\.\d\d\.\d\d '
          r'v3 before adding text\.formea$',
        ),
      ),
    );
    expect(lines[1], contains('v2'));
    expect(
      Directory('$dir/Versiones/Nota').listSync().whereType<File>(),
      hasLength(2),
    );
    final all = await Process.run(exe, ['versions', ...common]);
    expect(all.stdout, contains('   2  $path'));

    final restored = await Process.run(exe, ['restore', ...common, path, 'v3']);
    expect(restored.exitCode, 0, reason: '${restored.stderr}');
    expect(restored.stdout, contains('back to version 3'));
    final read = await server.ok('read_document', {'path': path});
    expect(
      [for (final n in read['nodes']! as List<Object?>) (n! as Map)['text']],
      ['uno'],
    );
    final versions =
        (await server.ok('list_versions', {'path': path}))['versions']!
            as List<Object?>;
    final kept = versions.first! as Map;
    expect(kept['kept'], 'before restoring a version');
    expect(File('$dir/${kept['file']}').readAsBytesSync(), withBoth);

    final missing = await Process.run(exe, ['restore', ...common, path, '99']);
    expect(missing.exitCode, 1);
    expect(missing.stdout, isEmpty);
    expect(missing.stderr, contains('no version 99'));
    final outside = await Process.run(exe, [
      'restore',
      ...common,
      '../$path',
      '3',
    ]);
    expect(outside.exitCode, 1);
    final unknown = await Process.run(exe, ['frobnicate', ...common]);
    expect(unknown.exitCode, 64);
    expect(await server.close(), 0);
  });

  test('the folder is the one given, and flags are checked', () async {
    final version = await Process.run(exe, ['--version']);
    expect(version.stdout, startsWith('formea-mcp '));
    final bad = await Process.run(exe, ['--dir']);
    expect(bad.exitCode, 64);
    expect(bad.stdout, isEmpty);
    final unknown = await Process.run(exe, ['--allow-network']);
    expect(unknown.exitCode, 64);
  });
}
