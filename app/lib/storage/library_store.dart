library;

import 'dart:async';
import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart' show CoverDesigns;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'document_source.dart' show SaveInfo;
import 'document_versions.dart';
import 'library_entry.dart';
import 'library_subject.dart';
import 'storage_fs.dart';

export 'document_versions.dart' show DocumentVersion;
export 'library_entry.dart';
export 'library_subject.dart';

part 'library_store_subjects.dart';

const Duration trashRetention = Duration(days: 30);

typedef NewLibraryDocument = ({
  Uint8List bytes,
  SaveInfo info,
  DateTime? createdAt,
  DateTime? modifiedAt,
  bool favorite,
  String? subject,
});

final class LibraryStore extends ChangeNotifier {
  LibraryStore._(this.fs, this.root, this._now);

  static Future<LibraryStore> open(
    StorageFs fs,
    String root, {
    DateTime Function()? now,
  }) async {
    final store = LibraryStore._(fs, root, now ?? DateTime.now);
    await store._load();
    await store.purgeTrash();
    return store;
  }

  final StorageFs fs;

  final String root;

  final DateTime Function() _now;
  late final DocumentVersions _versions = DocumentVersions(
    fs,
    p.join(root, 'versions'),
    _now,
  );
  final Map<String, LibraryEntry> _entries = {};
  final List<LibrarySubject> _subjects = [];
  final Map<String, Uint8List?> _previews = {};
  Future<void> _queue = Future<void>.value();
  final RandomIdGenerator _ids = RandomIdGenerator();

  static bool isValidId(String id) => isValidLibraryId(id);

  String get indexPath => p.join(root, 'index.json');

  String documentPath(String id) =>
      p.join(root, '$id.${BoardCodec.legacyExtension}');

  String trashPath(String id) =>
      p.join(root, 'trash', '$id.${BoardCodec.legacyExtension}');

  String previewPath(String id) => p.join(root, 'previews', '$id.png');

  String wordsPath(String id) => p.join(root, 'search', '$id.json');

  String inkPath(String id) => p.join(root, 'search', '$id.ink.json');

  String newId() {
    var id = _ids.next().value;
    while (_entries.containsKey(id)) {
      id = _ids.next().value;
    }
    return id;
  }

  LibraryEntry? entry(String id) => _entries[id];

  List<LibraryEntry> get documents => _sorted((e) => !e.isTrashed);

  List<LibraryEntry> get favorites =>
      _sorted((e) => !e.isTrashed && e.favorite);

  List<LibraryEntry> get trash {
    final out = _entries.values.where((e) => e.isTrashed).toList()
      ..sort((a, b) => b.trashedAt!.compareTo(a.trashedAt!));
    return out;
  }

  List<LibraryEntry> _sorted(bool Function(LibraryEntry e) keep) {
    final out = _entries.values.where(keep).toList()
      ..sort((a, b) {
        final c = b.modifiedAt.compareTo(a.modifiedAt);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    return out;
  }

  Future<Uint8List?> read(String id) {
    final e = _entries[id];
    return fs.read(e != null && e.isTrashed ? trashPath(id) : documentPath(id));
  }

  Future<Uint8List?> preview(String id) async {
    if (_previews.containsKey(id)) return _previews[id];
    final b = await fs.read(previewPath(id));
    _previews[id] = b;
    return b;
  }

  Uint8List? cachedPreview(String id) => _previews[id];

  Future<void> save(
    String id,
    Uint8List bytes, {
    String? title,
    required BoardProfile profile,
    Uint8List? preview,
    String? cover,
    ColorValue? coverColor,
    String? fileUnder,
  }) => _serial(() async {
    _checkId(id);
    final now = _now();
    final old = _entries[id];
    try {
      await _versions.beforeSave(id, bytes, () => fs.read(documentPath(id)));
    } on Object {}
    await fs.writeAtomic(documentPath(id), bytes);
    if (preview != null) {
      await fs.writeAtomic(previewPath(id), preview);
      _previews[id] = preview;
    }
    _entries[id] = LibraryEntry(
      id: id,
      title: title,
      profile: profile,
      createdAt: old?.createdAt ?? now,
      modifiedAt: now,
      favorite: old?.favorite ?? false,
      cover: cover,
      coverColor: coverColor,
      subject: old != null ? old.subject : _knownSubject(fileUnder),
    );
    await _writeIndex();
  });

  Future<int> addDocuments(List<NewLibraryDocument> documents) =>
      _serial(() async {
        var n = 0;
        try {
          for (final d in documents) {
            final id = newId();
            final now = _now();
            await fs.writeAtomic(documentPath(id), d.bytes);
            if (d.info.preview case final preview?) {
              await fs.writeAtomic(previewPath(id), preview);
            }
            _entries[id] = LibraryEntry(
              id: id,
              title: d.info.title,
              profile: d.info.profile,
              createdAt: d.createdAt ?? now,
              modifiedAt: d.modifiedAt ?? now,
              favorite: d.favorite,
              cover: d.info.cover,
              coverColor: d.info.coverColor,
              subject: _knownSubject(d.subject),
            );
            n++;
          }
        } on Object {}
        if (n > 0) await _writeIndex();
        return n;
      });

  Future<void> rename(String id, String title) => _serial(() async {
    final e = _require(id);
    final path = e.isTrashed ? trashPath(id) : documentPath(id);
    final bytes = await fs.read(path);
    if (bytes == null) throw StateError('document $id has no file');
    final file = BoardCodec.decode(bytes);
    final trimmed = title.trim();
    file.document.apply(
      Transaction([
        UpdateOp(NodeId.root, {K.title: trimmed.isEmpty ? null : trimmed}),
      ], label: 'Rename'),
    );
    final out = BoardCodec.encode(
      file.document,
      assets: file.assets,
      preview: file.preview,
      modifiedAt: _now(),
      basedOn: file.manifest,
      generator: generatorName,
    );
    await fs.writeAtomic(path, out);
    _entries[id] = e.copyWith(title: trimmed, modifiedAt: _now());
    await _writeIndex();
  });

  Future<String> duplicate(String id, String title) => _serial(() async {
    final e = _require(id);
    final bytes = await fs.read(e.isTrashed ? trashPath(id) : documentPath(id));
    if (bytes == null) throw StateError('document $id has no file');
    final file = BoardCodec.decode(bytes);
    file.document.apply(
      Transaction([
        UpdateOp(NodeId.root, {K.title: title}),
      ], label: 'Rename'),
    );
    final now = _now();
    final out = BoardCodec.encode(
      file.document,
      assets: file.assets,
      preview: file.preview,
      modifiedAt: now,
      createdAt: now,
      generator: generatorName,
    );
    final copy = newId();
    await fs.writeAtomic(documentPath(copy), out);
    final thumb = await preview(id);
    if (thumb != null) {
      await fs.writeAtomic(previewPath(copy), thumb);
      _previews[copy] = thumb;
    }
    _entries[copy] = LibraryEntry(
      id: copy,
      title: title,
      profile: e.profile,
      createdAt: now,
      modifiedAt: now,
      cover: e.cover,
      coverColor: e.coverColor,
      subject: e.subject,
    );
    await _writeIndex();
    return copy;
  });

  Future<void> setFavorite(String id, bool favorite) => _serial(() async {
    _entries[id] = _require(id).copyWith(favorite: favorite);
    await _writeIndex();
  });

  Future<void> moveToTrash(String id) => _serial(() async {
    final e = _require(id);
    if (e.isTrashed) return;
    await fs.move(documentPath(id), trashPath(id));
    _entries[id] = e.copyWith(trashedAt: (value: _now()));
    await _writeIndex();
  });

  Future<void> restore(String id) => _serial(() async {
    final e = _require(id);
    if (!e.isTrashed) return;
    await fs.move(trashPath(id), documentPath(id));
    _entries[id] = e.copyWith(trashedAt: (value: null));
    await _writeIndex();
  });

  Future<void> deleteForever(String id) => _serial(() async {
    final e = _require(id);
    await fs.delete(e.isTrashed ? trashPath(id) : documentPath(id));
    await fs.delete(previewPath(id));
    await fs.delete(wordsPath(id));
    await fs.delete(inkPath(id));
    try {
      await _versions.forget(id);
    } on Object {}
    _entries.remove(id);
    _previews.remove(id);
    await _writeIndex();
  });

  Future<void> purgeTrash() async {
    final limit = _now().subtract(trashRetention);
    for (final e in trash) {
      if (e.trashedAt!.isBefore(limit)) await deleteForever(e.id);
    }
  }

  static const String generatorName = 'board_app';

  LibraryEntry _require(String id) {
    final e = _entries[id];
    if (e == null) throw StateError('no library document $id');
    return e;
  }

  void _checkId(String id) {
    if (!isValidId(id)) throw ArgumentError.value(id, 'id');
  }

  Future<T> _serial<T>(Future<T> Function() body) =>
      _inTurn(body).whenComplete(notifyListeners);

  Future<T> _inTurn<T>(Future<T> Function() body) {
    final run = _queue.then((_) => body());
    _queue = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  Future<List<DocumentVersion>> versionsOf(String id) =>
      _inTurn(() => _versions.of(id));

  Future<void> keepVersion(String id) => _inTurn(() async {
    final bytes = await read(id);
    if (bytes != null) await _versions.keep(id, bytes);
  });

  Future<BoardFile?> readVersion(String id, DateTime at) =>
      _inTurn(() => _versions.read(id, at));

  Future<Uint8List?> versionPreview(String id, DateTime at) =>
      _versions.preview(id, at);

  Future<void> _writeIndex() => fs.writeAtomic(
    indexPath,
    Uint8List.fromList(
      utf8.encode(
        const JsonEncoder.withIndent('  ').convert({
          'version': 1,
          'entries': [for (final e in _sortedById()) e.toJson()],
          if (_subjects.isNotEmpty)
            'subjects': [for (final s in _subjects) s.toJson()],
        }),
      ),
    ),
  );

  List<LibraryEntry> _sortedById() =>
      _entries.values.toList()..sort((a, b) => a.id.compareTo(b.id));

  Future<void> _load() async {
    final bytes = await fs.read(indexPath);
    var ok = false;
    if (bytes != null) {
      try {
        final json = jsonDecode(utf8.decode(bytes));
        if (json is Map<String, Object?> && json['entries'] is List<Object?>) {
          for (final raw in json['entries']! as List<Object?>) {
            final e = LibraryEntry.fromJson(raw);
            if (e != null) _entries[e.id] = e;
          }
          _readSubjects(json['subjects']);
          ok = true;
        }
      } on FormatException {
        ok = false;
      }
    }
    if (!ok) await _rebuild();
  }

  Future<void> _rebuild() async {
    _entries.clear();
    Future<void> scan(String dir, {required bool trashed}) async {
      for (final name in await fs.list(dir)) {
        const ext = '.${BoardCodec.legacyExtension}';
        if (!name.endsWith(ext)) continue;
        final id = name.substring(0, name.length - ext.length);
        if (!isValidId(id)) continue;
        final bytes = await fs.read(p.join(dir, name));
        if (bytes == null) continue;
        try {
          final m = BoardCodec.peekManifest(bytes);
          final now = _now();
          _entries[id] = LibraryEntry(
            id: id,
            title: m.title,
            profile: m.profile,
            createdAt: m.createdAt ?? m.modifiedAt ?? now,
            modifiedAt: m.modifiedAt ?? now,
            trashedAt: trashed ? now : null,
          );
        } on BoardFormatException {}
      }
    }

    await scan(root, trashed: false);
    await scan(p.join(root, 'trash'), trashed: true);
    if (_entries.isNotEmpty) await _writeIndex();
  }
}
