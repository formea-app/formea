library;

import 'dart:typed_data';

import '../args.dart';
import '../brand.dart';
import '../change_log.dart';
import '../failure.dart';
import '../limits.dart';
import '../session.dart';
import 'read_tools.dart';
import 'tool.dart';

List<ToolSpec> versionTools(ToolContext ctx) => [
  ToolSpec(
    name: 'list_versions',
    title: 'List kept versions',
    description:
        'Lists the kept versions of a document, newest first. Before '
        'every change this server makes, the document as it was is kept '
        'as a normal file in the "${ctx.workspace.versionsFolder}" folder; '
        'each version has a number, when it was kept and what was about to '
        'happen ("before editing"). Its "file" can be read with '
        'read_document or view_page to see what it held. '
        '${keepRule(ctx.limits)}',
    properties: {'path': pathProperty},
    required: const ['path'],
    readOnly: true,
    run: (a) => _list(ctx, a),
  ),
  ToolSpec(
    name: 'restore_version',
    title: 'Go back to a version',
    description:
        'Puts a document back to one of its kept versions, by the number '
        'list_versions gives. What the document holds now is kept first, '
        'as a new version, so nothing is lost and the restore can itself '
        'be reverted (with undo, or by restoring that new version). Use it '
        'when the person asks to go back, or when undo refuses because the '
        'document changed elsewhere.',
    properties: {
      'path': pathProperty,
      'version': const {
        'type': 'integer',
        'minimum': 1,
        'description': 'The number of the version, from list_versions.',
      },
    },
    required: const ['path', 'version'],
    destructive: true,
    run: (a) => _restore(ctx, a),
  ),
];

String keepRule(Limits limits) =>
    'Kept: the last ${limits.maxHistoryPerDocument} changes of each '
    'document, plus the version each day started with for '
    '${limits.historyDays} days, within ${limits.maxHistoryBytes >> 20} MB '
    'in all (beyond that the oldest go first).';

Map<String, Object?> _list(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final found = ctx.workspace.locked(() => ctx.log.versions(path));
  return {
    'path': path,
    'versions': [
      for (final v in found.versions)
        {
          'version': v.version,
          'keptAt': v.at,
          'kept': v.label,
          'file': ?v.file,
          'bytes': v.bytes,
          if (v.outside) 'includesChangesMadeElsewhere': true,
        },
    ],
    if (found.total > found.versions.length) 'total': found.total,
    'folder': ctx.workspace.versionsFolder,
    'rule': keepRule(ctx.limits),
  };
}

RestoreOutcome restoreVersion(ToolContext ctx, String path, int version) =>
    ctx.workspace.locked(
      () => ctx.log.restore(
        path,
        version,
        at: ctx.clock(),
        check: (Uint8List bytes) => DocSession.decode(path, bytes).dispose(),
      ),
    );

Map<String, Object?> _restore(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final version = a.integer('version', min: 1, max: 1 << 52);
  if (version == null) throw const ToolFailure('"version" is required.');
  final done = restoreVersion(ctx, path, version);
  return {
    'path': path,
    'restored': version,
    'changed': done.changed,
    'result': done.changed
        ? 'The document is back to version $version. What it held just '
              'before is kept as version ${done.keptAs}.'
        : 'The document already was version $version; nothing changed.',
    'previousKeptAs': ?done.keptAs,
    'previousFile': ?done.keptFile,
    if (done.edited) 'versionWasEditedSinceKept': true,
    'undoSteps': done.remaining,
  };
}

String versionsReport(ToolContext ctx, String? path) {
  final out = StringBuffer();
  final folder = ctx.workspace.versionsFolder;
  if (path == null) {
    final docs = ctx.workspace.locked(ctx.log.documentsWithVersions);
    if (docs.isEmpty) {
      out.writeln('No versions are kept yet.');
    } else {
      for (final MapEntry(key: doc, value: count) in docs.entries) {
        out.writeln('${count.toString().padLeft(4)}  $doc');
      }
      out
        ..writeln()
        ..writeln('${McpBrand.executable} versions <document>   lists them.');
    }
  } else {
    final found = ctx.workspace.locked(() => ctx.log.versions(path));
    if (found.versions.isEmpty) {
      out.writeln('No versions of "$path" are kept.');
    } else {
      for (final v in found.versions) {
        final name = v.file?.split('/').last ?? '(kept by an older version)';
        out.writeln('${'v${v.version}'.padLeft(6)}  $name');
      }
      out
        ..writeln()
        ..writeln('They are normal documents in the "$folder" folder.')
        ..writeln(
          '${McpBrand.executable} restore <document> <number>   goes back '
          'to one.',
        );
    }
  }
  out.writeln(keepRule(ctx.limits));
  return out.toString();
}

String restoreReport(ToolContext ctx, String path, int version) {
  final done = restoreVersion(ctx, path, version);
  if (!done.changed) return '"$path" already was version $version.\n';
  return '"$path" is back to version $version.\n'
      '${done.keptAs == null ? '' : 'What it held is kept as version ${done.keptAs}: ${done.keptFile}\n'}';
}
