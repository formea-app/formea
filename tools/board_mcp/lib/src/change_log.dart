library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:board_io/board_io.dart' show assetIdOf;

import 'brand.dart';
import 'failure.dart';
import 'limits.dart';
import 'workspace.dart';

typedef ChangeEntry = ({
  int seq,
  String path,
  String tool,
  String at,
  String? before,
  String after,
  String? file,
  String day,
  bool outside,
});

typedef VersionEntry = ({
  int version,
  String at,
  String day,
  String tool,
  String label,
  String? file,
  int bytes,
  bool outside,
});

typedef _Journal = ({
  int seq,
  List<ChangeEntry> entries,
  List<ChangeEntry> archive,
});

typedef UndoOutcome = ({
  String path,
  String tool,
  String at,
  bool removed,
  int remaining,
});

typedef RestoreOutcome = ({
  String path,
  int version,
  String at,
  bool changed,
  int? keptAs,
  String? keptFile,
  bool edited,
  int remaining,
});

final class ChangeLog {
  ChangeLog(this.workspace);

  final Workspace workspace;

  File get _journal => File(Workspace.join(workspace.hidden(), 'journal.json'));

  static String labelFor(String tool) =>
      'before ${switch (tool) {
        'add_page' => 'adding a page',
        'add_shapes' => 'adding shapes',
        'add_connectors' => 'adding connectors',
        'add_table' => 'adding a table',
        'add_sticky_notes' => 'adding sticky notes',
        'add_diagram' || 'add_mermaid' => 'adding a diagram',
        'add_text' => 'adding text',
        'update_nodes' => 'editing',
        'delete_nodes' => 'deleting',
        'restore_version' => 'restoring a version',
        _ => tool.replaceAll(RegExp('[^A-Za-z0-9]+'), ' ').trim(),
      }}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String dayOf(DateTime at) =>
      '${at.year.toString().padLeft(4, '0')}-${_two(at.month)}-${_two(at.day)}';

  String versionPath(String path, int seq, String tool, DateTime at) {
    final segments = path.split('/');
    final leaf = segments.removeLast();
    final dot = leaf.lastIndexOf('.');
    var folder = (dot > 0 ? leaf.substring(0, dot) : leaf)
        .replaceAll(RegExp(r'[ .]+$'), '')
        .trimLeft();
    if (folder.isEmpty) folder = '_';
    final name =
        '${dayOf(at)} ${_two(at.hour)}.${_two(at.minute)}.${_two(at.second)} '
        'v$seq ${labelFor(tool)}.formea';
    return [workspace.versionsFolder, ...segments, folder, name].join('/');
  }

  File? _versionFile(ChangeEntry e) {
    if (e.before == null) return null;
    final file = e.file;
    if (file == null) {
      return File(
        Workspace.join(workspace.hidden('history'), '${e.seq}.formea'),
      );
    }
    if (!workspace.isVersionPath(file)) return null;
    try {
      return workspace.target(
        file,
        extensions: Workspace.readable,
        versions: true,
      );
    } on ToolFailure {
      return null;
    }
  }

  int _sizeOf(ChangeEntry e) {
    try {
      final f = _versionFile(e);
      return f != null && f.existsSync() ? f.lengthSync() : 0;
    } on FileSystemException {
      return 0;
    }
  }

  static const int _maxJournalBytes = 32 << 20;

  static const _Journal _empty = (seq: 0, entries: [], archive: []);

  _Journal _read() {
    final file = _journal;
    if (!file.existsSync() || file.lengthSync() > _maxJournalBytes) {
      return _empty;
    }
    final Object? data;
    try {
      data = jsonDecode(file.readAsStringSync());
    } on FormatException {
      return _empty;
    } on FileSystemException {
      return _empty;
    }
    if (data is! Map<String, Object?>) return _empty;
    var seq = switch (data['seq']) {
      final int s when s >= 0 => s,
      _ => 0,
    };
    List<ChangeEntry> listOf(Object? raw) {
      final out = <ChangeEntry>[];
      if (raw is! List<Object?>) return out;
      for (final e in raw) {
        if (e case {
          'seq': final int s,
          'path': final String path,
          'tool': final String tool,
          'at': final String at,
          'after': final String after,
        }) {
          final before = e['before'], file = e['file'], day = e['day'];
          out.add((
            seq: s,
            path: path,
            tool: tool,
            at: at,
            before: before is String ? before : null,
            after: after,
            file: file is String ? file : null,
            day: day is String && day.length == 10
                ? day
                : (at.length >= 10 ? at.substring(0, 10) : '0000-00-00'),
            outside: e['outside'] == true,
          ));
          if (s > seq) seq = s;
        }
      }
      return out;
    }

    return (
      seq: seq,
      entries: listOf(data['entries']),
      archive: listOf(data['archive']),
    );
  }

  void _write(int seq, List<ChangeEntry> entries, List<ChangeEntry> archive) {
    Map<String, Object?> json(ChangeEntry e) => {
      'seq': e.seq,
      'path': e.path,
      'tool': e.tool,
      'at': e.at,
      if (e.before != null) 'before': e.before,
      'after': e.after,
      if (e.file != null) 'file': e.file,
      'day': e.day,
      if (e.outside) 'outside': true,
    };
    final text = jsonEncode({
      'version': 2,
      'seq': seq,
      'entries': [for (final e in entries) json(e)],
      if (archive.isNotEmpty) 'archive': [for (final e in archive) json(e)],
    });
    workspace.writeAtomic(_journal, utf8.encode(text));
  }

  int commit(
    String path,
    File file, {
    required String tool,
    required Uint8List? before,
    required Uint8List after,
    required DateTime at,
  }) => _commit(_read(), path, file, tool, before, after, at).remaining;

  ({int seq, String? file, int remaining}) _commit(
    _Journal journal,
    String path,
    File file,
    String tool,
    Uint8List? before,
    Uint8List after,
    DateTime at,
  ) {
    final seq = journal.seq + 1;
    final beforeId = before == null ? null : assetIdOf(before);
    String? kept;
    if (before != null) {
      kept = versionPath(path, seq, tool, at);
      workspace.writeAtomic(
        workspace.target(kept, extensions: Workspace.readable, versions: true),
        before,
      );
    }
    workspace.writeAtomic(file, after);
    final last = journal.entries.where((e) => e.path == path).lastOrNull;
    final entries = [
      ...journal.entries,
      (
        seq: seq,
        path: path,
        tool: tool,
        at: at.toUtc().toIso8601String(),
        before: beforeId,
        after: assetIdOf(after),
        file: kept,
        day: dayOf(at),
        outside: last != null && beforeId != null && last.after != beforeId,
      ),
    ];
    final archive = [...journal.archive];
    _prune(entries, archive, path);
    _write(seq, entries, archive);
    return (
      seq: seq,
      file: kept,
      remaining: entries.where((e) => e.path == path).length,
    );
  }

  static Set<int> keptVersions(
    List<({int seq, String day, bool holds})> changes, {
    required String today,
    required int recent,
    required int days,
  }) {
    final keep = <int>{
      for (final v in changes.skip(
        changes.length > recent ? changes.length - recent : 0,
      ))
        v.seq,
    };
    final now = DateTime.tryParse('${today}T00:00:00Z');
    final seen = <String>{};
    for (final v in changes) {
      if (!v.holds || !seen.add(v.day) || keep.contains(v.seq)) continue;
      final day = DateTime.tryParse('${v.day}T00:00:00Z');
      if (now == null || day == null) continue;
      if (now.difference(day).inDays < days) keep.add(v.seq);
    }
    return keep;
  }

  void _prune(
    List<ChangeEntry> entries,
    List<ChangeEntry> archive,
    String path,
  ) {
    void forget(ChangeEntry e) {
      try {
        final f = _versionFile(e);
        if (f != null && f.existsSync()) f.deleteSync();
      } on FileSystemException {}
    }

    final limits = workspace.limits;
    final chain = entries.where((e) => e.path == path).toList();
    final old = archive.where((e) => e.path == path).toList();
    final keep = keptVersions(
      [
        for (final e in [...old, ...chain])
          (seq: e.seq, day: e.day, holds: e.before != null),
      ],
      today: chain.last.day,
      recent: limits.maxHistoryPerDocument,
      days: limits.historyDays,
    );
    for (final e in old) {
      if (!keep.contains(e.seq)) {
        archive.remove(e);
        forget(e);
      }
    }
    final leaving = chain.length - limits.maxHistoryPerDocument;
    for (final e in chain.take(leaving > 0 ? leaving : 0)) {
      entries.remove(e);
      if (keep.contains(e.seq)) {
        archive.add(e);
      } else {
        forget(e);
      }
    }
    archive.sort((a, b) => a.seq.compareTo(b.seq));

    var total = [
      ...archive,
      ...entries,
    ].fold<int>(0, (sum, e) => sum + _sizeOf(e));
    while (total > limits.maxHistoryBytes &&
        archive.length + entries.length > 1) {
      final oldest =
          archive.isNotEmpty &&
              (entries.isEmpty || archive.first.seq < entries.first.seq)
          ? archive.removeAt(0)
          : entries.removeAt(0);
      total -= _sizeOf(oldest);
      forget(oldest);
    }
  }

  ({List<VersionEntry> versions, int total}) versions(String path) {
    Workspace.segmentsOf(path);
    final found = <VersionEntry>[];
    final journal = _read();
    for (final e in [...journal.archive, ...journal.entries].reversed) {
      if (e.path != path || e.before == null) continue;
      final bytes = _sizeOf(e);
      if (bytes == 0) continue;
      found.add((
        version: e.seq,
        at: e.at,
        day: e.day,
        tool: e.tool,
        label: labelFor(e.tool),
        file: e.file,
        bytes: bytes,
        outside: e.outside,
      ));
    }
    return (
      versions: found.take(Limits.maxListedVersions).toList(),
      total: found.length,
    );
  }

  Map<String, int> documentsWithVersions() {
    final out = <String, int>{};
    final journal = _read();
    for (final e in [...journal.archive, ...journal.entries]) {
      if (e.before != null && _sizeOf(e) > 0) {
        out[e.path] = (out[e.path] ?? 0) + 1;
      }
    }
    return Map.fromEntries(
      out.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  RestoreOutcome restore(
    String path,
    int version, {
    required DateTime at,
    void Function(Uint8List bytes)? check,
  }) {
    Workspace.segmentsOf(path);
    final journal = _read();
    final entry = [...journal.archive, ...journal.entries]
        .where((e) => e.path == path && e.seq == version && e.before != null)
        .firstOrNull;
    if (entry == null) {
      throw ToolFailure(
        'There is no version $version of "$path". list_versions shows the '
        'ones that are kept.',
      );
    }
    final Uint8List kept;
    try {
      final source = _versionFile(entry);
      if (source == null || !source.existsSync()) throw const _Gone();
      if (source.lengthSync() > workspace.limits.maxFileBytes) {
        throw const _Gone();
      }
      kept = source.readAsBytesSync();
    } on Exception {
      throw ToolFailure(
        'Version $version of "$path" is no longer in the '
        '"${workspace.versionsFolder}" folder.',
      );
    }
    check?.call(kept);
    final file = workspace.target(path, extensions: Workspace.readable);
    Uint8List? current;
    if (file.existsSync()) {
      if (file.lengthSync() > workspace.limits.maxFileBytes) {
        throw ToolFailure('"$path" is larger than this server writes.');
      }
      current = file.readAsBytesSync();
    }
    final edited = assetIdOf(kept) != entry.before;
    if (current != null && assetIdOf(current) == assetIdOf(kept)) {
      return (
        path: path,
        version: version,
        at: entry.at,
        changed: false,
        keptAs: null,
        keptFile: null,
        edited: edited,
        remaining: journal.entries.where((e) => e.path == path).length,
      );
    }
    final done = _commit(
      journal,
      path,
      file,
      'restore_version',
      current,
      kept,
      at,
    );
    return (
      path: path,
      version: version,
      at: entry.at,
      changed: true,
      keptAs: current == null ? null : done.seq,
      keptFile: done.file,
      edited: edited,
      remaining: done.remaining,
    );
  }

  UndoOutcome undo({String? path}) {
    if (path != null) Workspace.segmentsOf(path);
    final journal = _read();
    final entries = journal.entries;
    final index = entries.lastIndexWhere((e) => path == null || e.path == path);
    if (index < 0) {
      throw ToolFailure(
        path == null
            ? 'There is nothing to undo: this server has made no change '
                  'that is still on record.'
            : 'There is nothing to undo for "$path".',
      );
    }
    final entry = entries[index];
    final File file;
    final Uint8List current;
    try {
      file = workspace.target(entry.path, extensions: Workspace.readable);
      current = file.readAsBytesSync();
    } on FileSystemException {
      throw ToolFailure(
        '"${entry.path}" was moved or deleted since the server changed it; '
        'there is nothing to restore it over.',
      );
    }
    if (assetIdOf(current) != entry.after) {
      throw ToolFailure(
        '"${entry.path}" was changed outside this server since its last '
        'change here (it may be open in ${McpBrand.product}). Undoing would discard '
        'that work, so nothing was done. To go back anyway, use '
        'list_versions and restore_version: restoring keeps the document '
        'as it is now as one more version.',
      );
    }
    final removed = entry.before == null;
    if (removed) {
      final name = entry.path.split('/').last;
      file.renameSync(
        Workspace.join(workspace.hidden('trash'), '${entry.seq}-$name'),
      );
      _pruneTrash();
    } else {
      final snapshot = _versionFile(entry);
      if (snapshot == null || !snapshot.existsSync()) {
        throw ToolFailure(
          'The previous version of "${entry.path}" is no longer kept.',
        );
      }
      final previous = snapshot.readAsBytesSync();
      if (assetIdOf(previous) != entry.before) {
        throw ToolFailure(
          'The kept previous version of "${entry.path}" was changed since '
          'it was kept, so undo cannot vouch for it; nothing was changed. '
          'restore_version can still bring it back.',
        );
      }
      workspace.writeAtomic(file, previous);
      snapshot.deleteSync();
    }
    entries.removeAt(index);
    _write(journal.seq, entries, journal.archive);
    return (
      path: entry.path,
      tool: entry.tool,
      at: entry.at,
      removed: removed,
      remaining: entries.where((e) => e.path == entry.path).length,
    );
  }

  void _pruneTrash() {
    final files = Directory(
      workspace.hidden('trash'),
    ).listSync(followLinks: false).whereType<File>().toList();
    if (files.length <= Limits.maxTrashFiles) return;
    files.sort(
      (a, b) => a.statSync().modified.compareTo(b.statSync().modified),
    );
    for (final f in files.take(files.length - Limits.maxTrashFiles)) {
      f.deleteSync();
    }
  }

  void sweep() {
    final tmp = Directory(workspace.hidden('tmp'));
    for (final f in tmp.listSync(followLinks: false).whereType<File>()) {
      final age = DateTime.now().difference(f.statSync().modified);
      if (age > const Duration(minutes: 10)) f.deleteSync();
    }
    final journal = _read();
    final kept = {
      for (final e in [...journal.archive, ...journal.entries])
        if (e.file == null) '${e.seq}.formea',
    };
    final history = Directory(workspace.hidden('history'));
    for (final f in history.listSync(followLinks: false).whereType<File>()) {
      final name = f.path.split(Platform.pathSeparator).last;
      if (!kept.contains(name)) f.deleteSync();
    }
  }
}

final class _Gone implements Exception {
  const _Gone();
}
