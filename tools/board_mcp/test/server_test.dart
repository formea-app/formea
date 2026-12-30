import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:board_mcp/board_mcp.dart';
import 'package:dart_mcp/client.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

Future<List<String>> lines(
  List<List<int>> chunks, {
  required int max,
  void Function()? onOversize,
}) async {
  final out = await capLines(
    Stream.fromIterable(chunks),
    max: max,
    onOversize: onOversize ?? () {},
  ).expand((b) => b).toList();
  return const LineSplitter().convert(utf8.decode(out));
}

void main() {
  group('capLines', () {
    test('passes whole lines however they are chunked', () async {
      expect(await lines(['ab\ncd\n'.codeUnits], max: 10), ['ab', 'cd']);
      expect(
        await lines([
          'a'.codeUnits,
          'b\nc'.codeUnits,
          'd\n'.codeUnits,
          'tail'.codeUnits,
        ], max: 10),
        ['ab', 'cd', 'tail'],
      );
    });

    test(
      'drops a line longer than the limit and keeps the next ones',
      () async {
        var oversize = 0;
        final got = await lines(
          [
            'ok\n'.codeUnits,
            ('x' * 50).codeUnits,
            ('y' * 50).codeUnits,
            '\nafter\n'.codeUnits,
            ('z' * 11).codeUnits,
            '\nlast\n'.codeUnits,
          ],
          max: 10,
          onOversize: () => oversize++,
        );
        expect(got, ['ok', 'after', 'last']);
        expect(oversize, 2);
      },
    );

    test('never emits part of a dropped line', () async {
      final got = await lines([
        ('x' * 8).codeUnits,
        ('x' * 8).codeUnits,
        '\n{"ok":1}\n'.codeUnits,
      ], max: 10);
      expect(got, ['{"ok":1}']);
    });
  });

  test('CallRate admits a fixed number of calls per minute', () {
    var now = DateTime.utc(2026);
    final rate = CallRate(perMinute: 3, clock: () => now);
    expect(
      [for (var i = 0; i < 5; i++) rate.admit()],
      [true, true, true, false, false],
    );
    now = now.add(const Duration(seconds: 59));
    expect(rate.admit(), isFalse);
    now = now.add(const Duration(seconds: 1));
    expect(rate.admit(), isTrue);
  });

  group('runTool', () {
    test('an unknown argument is named, with the ones that exist', () async {
      final h = Harness();
      final message = await h.refusal('list_documents', {'dir': '/etc'});
      expect(message, contains('no argument "dir"'));
    });

    test(
      'a defect answers with a fixed sentence and logs the detail',
      () async {
        final logged = <String>[];
        final answer = await runTool(
          ToolSpec(
            name: 'boom',
            title: 'Boom',
            description: '',
            properties: const {},
            run: (_) => throw StateError('/Users/someone/secret/path'),
          ),
          null,
          log: logged.add,
        );
        expect(answer.isError, isTrue);
        expect(answer.text, isNot(contains('secret')));
        expect(answer.text, isNot(contains('.dart')));
        expect(logged.single, contains('secret'));
      },
    );

    test('a file error does not leak its path', () async {
      final answer = await runTool(
        ToolSpec(
          name: 'io',
          title: 'IO',
          description: '',
          properties: const {},
          run: (_) => throw const FileSystemException('nope', '/private/x'),
        ),
        null,
      );
      expect(answer.isError, isTrue);
      expect(answer.text, isNot(contains('/private')));
    });

    test('wrong argument types are refused in words', () async {
      final h = Harness();
      expect(await h.refusal('read_document', {'path': 7}), contains('string'));
      expect(await h.refusal('read_document'), contains('"path" is required'));
      final path = await h.create('Board');
      expect(
        await h.refusal('add_shapes', {'path': path, 'shapes': 'many'}),
        contains('list'),
      );
      expect(
        await h.refusal('add_shapes', {
          'path': path,
          'shapes': ['x'],
        }),
        contains('object'),
      );
      expect(
        await h.refusal('read_document', {
          'path': path,
          'page': {'n': 1},
        }),
        contains('page'),
      );
    });
  });

  group('the tool catalogue', () {
    final tools = allTools(
      ToolContext(Workspace.open(Directory.systemTemp.path)),
    );

    test('has the expected tools, each described and bounded', () {
      expect(
        [for (final t in tools) t.name],
        [
          'list_documents',
          'read_document',
          'search_documents',
          'list_shapes',
          'view_page',
          'check_layout',
          'create_document',
          'add_page',
          'add_diagram',
          'add_mermaid',
          'add_shapes',
          'add_connectors',
          'add_table',
          'add_sticky_notes',
          'add_text',
          'update_nodes',
          'delete_nodes',
          'undo',
          'list_versions',
          'restore_version',
          'export_document',
        ],
      );
      for (final t in tools) {
        expect(t.description.length, greaterThan(40), reason: t.name);
        expect(t.inputSchema['additionalProperties'], isFalse);
        for (final r in t.required) {
          expect(t.properties.keys, contains(r), reason: t.name);
        }
        for (final p in t.properties.values) {
          if (p case {'type': 'array'}) {
            expect(p, contains('maxItems'), reason: t.name);
          }
        }
      }
      expect(
        [
          for (final t in tools)
            if (t.readOnly) t.name,
        ],
        [
          'list_documents',
          'read_document',
          'search_documents',
          'list_shapes',
          'view_page',
          'check_layout',
          'list_versions',
        ],
      );
    });
  });

  test('speaks MCP to a client over a channel of lines', () async {
    final h = Harness();
    final toServer = StreamController<String>();
    final toClient = StreamController<String>();
    final server = BoardMcpServer(
      StreamChannel.withCloseGuarantee(toServer.stream, toClient.sink),
      tools: h.tools,
    );
    final client = MCPClient(Implementation(name: 'test', version: '1'));
    final connection = client.connectServer(
      StreamChannel.withCloseGuarantee(toClient.stream, toServer.sink),
    );
    final init = await connection.initialize(
      InitializeRequest(
        protocolVersion: ProtocolVersion.latestSupported,
        capabilities: client.capabilities,
        clientInfo: client.implementation,
      ),
    );
    expect(init.protocolVersion, ProtocolVersion.latestSupported);
    expect(init.serverInfo.name, 'formea');
    expect(init.instructions, contains('never'));
    expect(init.capabilities.tools, isNotNull);
    connection.notifyInitialized();

    final listed = await connection.listTools();
    expect(listed.tools, hasLength(21));
    final undo = listed.tools.singleWhere((t) => t.name == 'undo');
    expect(undo.toolAnnotations?.destructiveHint, isTrue);
    expect(undo.toolAnnotations?.openWorldHint, isFalse);

    final created = await connection.callTool(
      CallToolRequest(
        name: 'create_document',
        arguments: {'title': 'Over MCP'},
      ),
    );
    expect(created.isError, isNot(true));
    final text = (created.content.single as TextContent).text;
    expect(jsonDecode(text), containsPair('path', 'Over MCP.formea'));

    final refused = await connection.callTool(
      CallToolRequest(
        name: 'read_document',
        arguments: {'path': '../../etc/passwd'},
      ),
    );
    expect(refused.isError, isTrue);
    expect((refused.content.single as TextContent).text, contains('".."'));

    await client.shutdown();
    await server.shutdown();
  });
}
