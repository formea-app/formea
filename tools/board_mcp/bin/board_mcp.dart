library;

import 'dart:async';
import 'dart:io';

import 'package:board_mcp/board_mcp.dart';
import 'package:dart_mcp/stdio.dart';

const String _usage =
    'Usage: ${McpBrand.executable} [options]\n'
    '       ${McpBrand.executable} versions [options] [<document>]\n'
    '       ${McpBrand.executable} restore [options] <document> <number>\n'
    '\n'
    'Without a command: a local MCP server for ${McpBrand.product} '
    'documents, over standard input and output.\n'
    '  versions            Lists the kept versions of a document (or, '
    'without one, the documents that have any).\n'
    '  restore             Puts a document back to a kept version; what '
    'it held is kept as a new version.\n'
    '\n'
    'Options:\n'
    '  --dir <folder>      The only folder it reads and writes.\n'
    '                      Default: ~/Documents/${McpBrand.product}\n'
    '  --versions-folder <name>\n'
    '                      The folder, inside --dir, where the versions '
    'are kept. Default: ${Workspace.defaultVersionsFolder}\n'
    '  --max-file-mb <n>   Largest document it opens, in MB (1-512). '
    'Default: 64\n'
    '  --max-history-mb <n>\n'
    '                      Most space the kept versions take, in MB '
    '(16-8192). Default: 512\n'
    '  --version           Prints the version.\n'
    '  --help              Prints this text.\n';

String _defaultDir() {
  final env = Platform.environment;
  final home = env['HOME'] ?? env['USERPROFILE'] ?? '.';
  final s = Platform.pathSeparator;
  return '$home${s}Documents$s${McpBrand.product}';
}

Future<void> main(List<String> arguments) => runZoned(
  () => _run(arguments),
  zoneSpecification: ZoneSpecification(
    print: (self, parent, zone, line) => stderr.writeln(line),
  ),
);

Future<void> _run(List<String> arguments) async {
  String? dir, versionsFolder;
  var maxFileMb = 64, maxHistoryMb = 512;
  final words = <String>[];
  for (var i = 0; i < arguments.length; i++) {
    var flag = arguments[i];
    String? value;
    if (flag.startsWith('--') && flag.contains('=')) {
      value = flag.substring(flag.indexOf('=') + 1);
      flag = flag.substring(0, flag.indexOf('='));
    }
    String next() {
      if (value != null) return value;
      if (i + 1 >= arguments.length) _fail('$flag needs a value.');
      return arguments[++i];
    }

    switch (flag) {
      case '--dir':
        dir = next();
      case '--max-file-mb':
        final n = int.tryParse(next());
        if (n == null || n < 1 || n > 512) {
          _fail('--max-file-mb must be a number from 1 to 512.');
        }
        maxFileMb = n;
      case '--max-history-mb':
        final n = int.tryParse(next());
        if (n == null || n < 16 || n > 8192) {
          _fail('--max-history-mb must be a number from 16 to 8192.');
        }
        maxHistoryMb = n;
      case '--versions-folder':
        versionsFolder = next();
      case '--version':
        stdout.writeln('${McpBrand.executable} ${McpBrand.version}');
        return;
      case '--help' || '-h':
        stdout.write(_usage);
        return;
      default:
        if (flag.startsWith('-')) _fail('Unknown argument: $flag');
        words.add(flag);
    }
  }

  final Workspace workspace;
  try {
    workspace = Workspace.open(
      dir ?? _defaultDir(),
      limits: Limits(
        maxFileBytes: maxFileMb << 20,
        maxHistoryBytes: maxHistoryMb << 20,
      ),
      versionsFolder: versionsFolder ?? Workspace.defaultVersionsFolder,
    );
  } on FileSystemException catch (e) {
    _fail('The folder cannot be opened: ${e.message}');
  } on ToolFailure catch (e) {
    _fail(e.message);
  }
  final context = ToolContext(workspace);
  if (words.isNotEmpty) {
    exitCode = _command(context, words);
    return;
  }
  try {
    workspace.locked(context.log.sweep);
  } on Object catch (e) {
    stderr.writeln('${McpBrand.executable}: could not tidy the history: $e');
  }
  stderr.writeln(
    '${McpBrand.executable} ${McpBrand.version} serving ${workspace.root}',
  );

  final server = BoardMcpServer(
    stdioChannel(
      input: capLines(stdin, onOversize: () => stdout.writeln(oversizeReply)),
      output: stdout,
    ),
    tools: allTools(context),
    log: stderr.writeln,
  );
  await server.done;
  await stdout.flush();
}

int _command(ToolContext context, List<String> words) {
  try {
    switch (words) {
      case ['versions']:
        stdout.write(versionsReport(context, null));
      case ['versions', final document]:
        stdout.write(versionsReport(context, document));
      case ['restore', final document, final number]:
        final version = int.tryParse(
          number.startsWith('v') ? number.substring(1) : number,
        );
        if (version == null || version < 1) {
          _fail('"$number" is not a version number.');
        }
        stdout.write(restoreReport(context, document, version));
      default:
        _fail('Unknown command: ${words.join(' ')}');
    }
    return 0;
  } on ToolFailure catch (e) {
    stderr.writeln('${McpBrand.executable}: ${e.message}');
    return 1;
  } on FileSystemException catch (e) {
    stderr.writeln(
      '${McpBrand.executable}: a file could not be read or '
      'written (${e.message}).',
    );
    return 1;
  }
}

Never _fail(String message) {
  stderr
    ..writeln('${McpBrand.executable}: $message')
    ..write(_usage);
  exit(64);
}
