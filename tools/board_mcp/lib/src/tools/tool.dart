library;

import 'dart:async';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../args.dart';
import '../change_log.dart';
import '../failure.dart';
import '../limits.dart';
import '../session.dart';
import '../workspace.dart';

typedef ToolBody = FutureOr<Map<String, Object?>> Function(Args args);

typedef ToolPicture = ({Uint8List bytes, String mime});

typedef PictureBody =
    FutureOr<(Map<String, Object?>, ToolPicture)> Function(Args args);

final class ToolSpec {
  const ToolSpec({
    required this.name,
    required this.title,
    required this.description,
    required this.properties,
    required this.run,
    this.required = const [],
    this.readOnly = false,
    this.destructive = false,
  }) : draw = null;

  ToolSpec.picture({
    required this.name,
    required this.title,
    required this.description,
    required this.properties,
    required PictureBody this.draw,
    this.required = const [],
  }) : readOnly = true,
       destructive = false,
       run = ((args) async => (await draw(args)).$1);

  final String name;

  final String title;

  final String description;

  final Map<String, Object?> properties;

  final List<String> required;

  final bool readOnly;

  final bool destructive;

  final ToolBody run;

  final PictureBody? draw;

  Map<String, Object?> get inputSchema => {
    'type': 'object',
    'properties': properties,
    if (required.isNotEmpty) 'required': required,
    'additionalProperties': false,
  };
}

final class ToolContext {
  ToolContext(this.workspace, {DateTime Function()? clock})
    : log = ChangeLog(workspace),
      clock = clock ?? DateTime.now;

  final Workspace workspace;

  final ChangeLog log;

  final DateTime Function() clock;

  Limits get limits => workspace.limits;

  DocSession open(String path) => DocSession.decode(path, workspace.read(path));

  Map<String, Object?> mutate(
    String path,
    String tool,
    Map<String, Object?> Function(DocSession session) body,
  ) => workspace.locked(() {
    final bytes = workspace.read(path);
    final file = workspace.target(path, extensions: Workspace.readable);
    final session = DocSession.decode(path, bytes);
    var steps = 0;
    String? key;
    final unlisten = session.document.changes.listen((change) {
      final k = change.transaction.mergeKey;
      if (k == null || k != key) steps++;
      key = k;
    });
    try {
      session.requireWritable();
      final out = body(session);
      if (steps == 0) return {...out, 'changed': false};
      if (steps != 1) {
        throw StateError('$tool made $steps undo steps, expected 1');
      }
      final saved = session.encode(clock());
      if (saved.length > limits.maxFileBytes) {
        throw ToolFailure(
          'The change would make "$path" larger than this server writes.',
        );
      }
      final undoable = log.commit(
        path,
        file,
        tool: tool,
        before: session.bytes,
        after: saved,
        at: clock(),
      );
      return {...out, 'changed': true, 'undoSteps': undoable};
    } finally {
      unlisten();
      session.dispose();
    }
  });
}

num tidy(double v) {
  final r = (v * 10).roundToDouble() / 10;
  return r == r.truncateToDouble() ? r.toInt() : r;
}

Map<String, Object?> rectJson(Rect2 r) => {
  'x': tidy(r.left),
  'y': tidy(r.top),
  'w': tidy(r.width),
  'h': tidy(r.height),
};
