library;

import 'dart:io';
import 'dart:typed_data';

import 'failure.dart';
import 'limits.dart';

typedef DocumentEntry = ({String path, int bytes, DateTime modified});

final class Workspace {
  Workspace._(this.root, this.limits, this.versionsFolder);

  factory Workspace.open(
    String dir, {
    Limits limits = const Limits(),
    String versionsFolder = defaultVersionsFolder,
  }) {
    if (segmentsOf('$versionsFolder/x.formea').length != 2) {
      throw const ToolFailure('The versions folder must be one folder name.');
    }
    final d = Directory(dir);
    if (!d.existsSync()) d.createSync(recursive: true);
    return Workspace._(d.resolveSymbolicLinksSync(), limits, versionsFolder);
  }

  final String root;

  final Limits limits;

  final String versionsFolder;

  static const String defaultVersionsFolder = 'Versions';

  static const int _versionDepth = 2, _versionLength = 160;

  static const String hiddenName = '.formea-mcp';

  static const Set<String> readable = {'formea', 'board'};

  static const Set<String> writable = {'formea'};

  static const Set<String> exports = {'svg', 'pdf'};

  static final String _sep = Platform.pathSeparator;

  static const Set<String> _reserved = {
    'CON',
    'PRN',
    'AUX',
    'NUL',
    'COM1',
    'COM2',
    'COM3',
    'COM4',
    'COM5',
    'COM6',
    'COM7',
    'COM8',
    'COM9',
    'LPT1',
    'LPT2',
    'LPT3',
    'LPT4',
    'LPT5',
    'LPT6',
    'LPT7',
    'LPT8',
    'LPT9',
  };

  int _lockDepth = 0;
  int _tmpCounter = 0;

  static List<String> segmentsOf(
    Object? input, {
    Set<String> extensions = readable,
    int maxLength = Limits.maxPathLength,
    int maxDepth = Limits.maxPathDepth,
  }) {
    if (input is! String || input.isEmpty) {
      throw const ToolFailure('The path must be a non-empty string.');
    }
    if (input.length > maxLength) {
      throw const ToolFailure('The path is too long.');
    }
    const hint =
        'Use a path relative to the documents folder, with "/" between '
        'folders, such as "notes/plan.formea".';
    for (final unit in input.codeUnits) {
      if (unit < 0x20 || unit == 0x7f) {
        throw const ToolFailure('The path has a control character. $hint');
      }
    }
    if (input.contains(r'\') || input.contains(':')) {
      throw const ToolFailure(
        'The path must not contain a backslash or a colon. $hint',
      );
    }
    if (input.startsWith('/') || input.startsWith('~')) {
      throw const ToolFailure('The path must be relative. $hint');
    }
    final segments = input.split('/');
    if (segments.length > maxDepth) {
      throw const ToolFailure('The path has too many folders.');
    }
    for (final s in segments) {
      if (s.isEmpty || s == '.' || s == '..') {
        throw const ToolFailure(
          'The path must not contain empty, "." or ".." segments. $hint',
        );
      }
      if (s.startsWith('.')) {
        throw const ToolFailure('Hidden files and folders are off limits.');
      }
      if (s.endsWith('.') || s.endsWith(' ') || s.startsWith(' ')) {
        throw const ToolFailure(
          'A name must not start or end with a space or end with a dot.',
        );
      }
      if (s.length > Limits.maxSegmentLength) {
        throw const ToolFailure('A name in the path is too long.');
      }
      if (_reserved.contains(s.split('.').first.toUpperCase())) {
        throw const ToolFailure('The path uses a reserved name.');
      }
    }
    if (!extensions.contains(extensionOf(segments.last))) {
      throw ToolFailure(
        'The file name must end in ${extensions.map((e) => '.$e').join(' or ')}.',
      );
    }
    return segments;
  }

  static String extensionOf(String name) {
    final dot = name.lastIndexOf('.');
    return dot <= 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  bool _inside(String resolved) =>
      resolved == root || resolved.startsWith('$root$_sep');

  bool isVersionPath(Object? path) =>
      path is String &&
      '${path.toLowerCase()}/'.startsWith('${versionsFolder.toLowerCase()}/');

  List<String> _segments(String path, Set<String> extensions) =>
      isVersionPath(path)
      ? segmentsOf(
          path,
          extensions: extensions,
          maxLength: Limits.maxPathLength + _versionLength,
          maxDepth: Limits.maxPathDepth + _versionDepth,
        )
      : segmentsOf(path, extensions: extensions);

  File existing(String path, {Set<String> extensions = readable}) {
    final segments = _segments(path, extensions);
    final joined = [root, ...segments].join(_sep);
    if (FileSystemEntity.typeSync(joined) != FileSystemEntityType.file) {
      throw ToolFailure('There is no document at "$path".');
    }
    final String resolved;
    try {
      resolved = File(joined).resolveSymbolicLinksSync();
    } on FileSystemException {
      throw ToolFailure('The document at "$path" cannot be read.');
    }
    if (!_inside(resolved) ||
        !extensions.contains(extensionOf(resolved.split(_sep).last))) {
      throw ToolFailure(
        '"$path" is a link to a file outside the documents folder.',
      );
    }
    final file = File(resolved);
    if (file.lengthSync() > limits.maxFileBytes) {
      throw ToolFailure(
        '"$path" is larger than the ${limits.maxFileBytes >> 20} MB this '
        'server opens.',
      );
    }
    return file;
  }

  Uint8List read(String path, {Set<String> extensions = readable}) {
    try {
      return existing(path, extensions: extensions).readAsBytesSync();
    } on FileSystemException {
      throw ToolFailure('The document at "$path" cannot be read.');
    }
  }

  File target(
    String path, {
    Set<String> extensions = writable,
    bool versions = false,
  }) {
    if (!versions && isVersionPath(path)) {
      throw ToolFailure(
        '"$versionsFolder" holds the kept versions of the documents; '
        'nothing is written or changed there. To go back to one, use '
        'restore_version on the document itself.',
      );
    }
    final segments = _segments(path, extensions);
    var dir = root;
    for (final s in segments.take(segments.length - 1)) {
      dir = '$dir$_sep$s';
      switch (FileSystemEntity.typeSync(dir, followLinks: false)) {
        case FileSystemEntityType.notFound:
          Directory(dir).createSync();
        case FileSystemEntityType.directory:
          break;
        case FileSystemEntityType.link:
          final String resolved;
          try {
            resolved = Directory(dir).resolveSymbolicLinksSync();
          } on FileSystemException {
            throw ToolFailure('A folder in "$path" cannot be opened.');
          }
          if (!_inside(resolved) || !FileSystemEntity.isDirectorySync(dir)) {
            throw ToolFailure(
              'A folder in "$path" is a link out of the documents folder.',
            );
          }
          dir = resolved;
        default:
          throw ToolFailure('A folder in "$path" is a file.');
      }
    }
    if (!_inside(Directory(dir).resolveSymbolicLinksSync())) {
      throw ToolFailure('"$path" is outside the documents folder.');
    }
    final leaf = '$dir$_sep${segments.last}';
    switch (FileSystemEntity.typeSync(leaf, followLinks: false)) {
      case FileSystemEntityType.notFound || FileSystemEntityType.file:
        return File(leaf);
      case FileSystemEntityType.link:
        throw ToolFailure(
          '"$path" is a link. Use the path of the file it points to.',
        );
      default:
        throw ToolFailure('"$path" is a folder.');
    }
  }

  static bool taken(File file) =>
      FileSystemEntity.typeSync(file.path, followLinks: false) !=
      FileSystemEntityType.notFound;

  String hidden([String? child]) {
    final base = '$root$_sep$hiddenName';
    final type = FileSystemEntity.typeSync(base, followLinks: false);
    if (type == FileSystemEntityType.notFound) {
      Directory(base).createSync();
    } else if (type != FileSystemEntityType.directory) {
      throw const ToolFailure(
        'The folder "$hiddenName" in the documents folder is not a plain '
        'folder; the server will not write its history there.',
      );
    }
    if (child == null) return base;
    final sub = '$base$_sep$child';
    final subType = FileSystemEntity.typeSync(sub, followLinks: false);
    if (subType == FileSystemEntityType.notFound) {
      Directory(sub).createSync();
    } else if (subType != FileSystemEntityType.directory) {
      throw const ToolFailure(
        'The server\'s history folder was tampered with; it will not be used.',
      );
    }
    return sub;
  }

  static String join(String base, String part) => '$base$_sep$part';

  void writeAtomic(File file, Uint8List bytes) {
    final tmp = File(join(hidden('tmp'), '$pid-${_tmpCounter++}'));
    final out = tmp.openSync(mode: FileMode.writeOnly);
    try {
      out
        ..writeFromSync(bytes)
        ..flushSync();
    } finally {
      out.closeSync();
    }
    try {
      tmp.renameSync(file.path);
    } on FileSystemException {
      if (tmp.existsSync()) tmp.deleteSync();
      rethrow;
    }
  }

  T locked<T>(T Function() body) {
    if (_lockDepth > 0) return body();
    final handle = File(join(hidden(), 'lock')).openSync(mode: FileMode.append);
    try {
      _acquire(handle);
      _lockDepth++;
      try {
        return body();
      } finally {
        _lockDepth--;
        handle.unlockSync();
      }
    } finally {
      handle.closeSync();
    }
  }

  static void _acquire(RandomAccessFile handle) {
    for (var attempt = 0; ; attempt++) {
      try {
        handle.lockSync();
        return;
      } on FileSystemException {
        if (attempt >= 100) {
          throw const ToolFailure(
            'Another assistant is writing to this folder. Try again.',
          );
        }
        sleep(const Duration(milliseconds: 50));
      }
    }
  }

  ({List<DocumentEntry> documents, bool truncated}) list() {
    final found = <DocumentEntry>[];
    var truncated = false;
    void walk(String dir, String prefix, int depth) {
      final List<FileSystemEntity> children;
      try {
        children = Directory(dir).listSync(followLinks: false);
      } on FileSystemException {
        return;
      }
      children.sort((a, b) => a.path.compareTo(b.path));
      for (final e in children) {
        final name = e.path.substring(dir.length + 1);
        if (name.startsWith('.')) continue;
        if (depth == 0 && isVersionPath(name)) continue;
        if (e is Directory) {
          if (depth + 1 < Limits.maxPathDepth) {
            walk(e.path, '$prefix$name/', depth + 1);
          }
        } else if (e is File && readable.contains(extensionOf(name))) {
          if (found.length >= Limits.maxListedDocuments) {
            truncated = true;
            return;
          }
          try {
            segmentsOf('$prefix$name');
            final stat = e.statSync();
            found.add((
              path: '$prefix$name',
              bytes: stat.size,
              modified: stat.modified.toUtc(),
            ));
          } on ToolFailure {
            continue;
          } on FileSystemException {
            continue;
          }
        }
        if (truncated) return;
      }
    }

    walk(root, '', 0);
    return (documents: found, truncated: truncated);
  }
}
