library;

import 'dart:convert';
import 'dart:io';

import 'package:board_mcp/board_mcp.dart';
import 'package:test/test.dart';

final class Harness {
  Harness._(this.dir, this.context, this.tools);

  factory Harness({Limits limits = const Limits()}) {
    final dir = Directory.systemTemp.createTempSync('board_mcp_test_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    var tick = 0;
    final context = ToolContext(
      Workspace.open(dir.path, limits: limits),
      clock: () => DateTime.utc(2026, 1, 1).add(Duration(seconds: tick++)),
    );
    return Harness._(dir, context, allTools(context));
  }

  final Directory dir;

  final ToolContext context;

  final List<ToolSpec> tools;

  final List<String> logged = [];

  String get root => context.workspace.root;

  Future<ToolAnswer> raw(String name, [Map<String, Object?>? args]) =>
      runTool(tools.singleWhere((t) => t.name == name), args, log: logged.add);

  Future<Map<String, Object?>> call(
    String name, [
    Map<String, Object?>? args,
  ]) async {
    final answer = await raw(name, args);
    expect(answer.isError, isFalse, reason: answer.text);
    return jsonDecode(answer.text) as Map<String, Object?>;
  }

  Map<String, Object?> json(ToolAnswer answer) =>
      jsonDecode(answer.text) as Map<String, Object?>;

  Future<String> refusal(String name, [Map<String, Object?>? args]) async {
    final answer = await raw(name, args);
    expect(answer.isError, isTrue, reason: answer.text);
    return answer.text;
  }

  File file(String path) => File('$root/$path');

  Future<String> create(String title, {String kind = 'board'}) async =>
      (await call('create_document', {'title': title, 'kind': kind}))['path']!
          as String;

  Future<List<Map<String, Object?>>> nodes(String path, {int page = 1}) async {
    final out = await call('read_document', {'path': path, 'page': page});
    return (out['nodes']! as List<Object?>).cast<Map<String, Object?>>();
  }
}
