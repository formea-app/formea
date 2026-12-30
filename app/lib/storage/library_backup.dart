library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_io/board_io.dart';
import 'package:path/path.dart' as p;

import '../platform/touch_dialogs.dart' show safeFileName;
import 'document_source.dart' show SaveInfo;
import 'library_store.dart';

const String _manifestName = 'backup.json';
const String _folder = 'documents';

const int _maxEntries = 0xFFFF, _maxBytes = 0xFFFFFFFF;

final class LibraryBackupWriter {
  LibraryBackupWriter(this.library) : _entries = library.documents;

  final LibraryStore library;

  final List<LibraryEntry> _entries;

  int written = 0;

  int unreadable = 0;

  bool get isEmpty => _entries.isEmpty;

  Stream<Uint8List> bytes() => writeZipStream(_parts());

  Stream<ZipWriteEntry> _parts() async* {
    final digits = '${_entries.length}'.length.clamp(3, 6);
    final names = [
      for (final (i, e) in _entries.indexed)
        '$_folder/${'${i + 1}'.padLeft(digits, '0')}'
            '${_named(e.title)}.${BoardCodec.fileExtension}',
    ];
    final manifest = {
      'version': 1,
      'subjects': [for (final s in library.subjects) s.toJson()],
      'documents': [
        for (final (i, e) in _entries.indexed)
          {...e.toJson(), 'file': names[i]},
      ],
    };
    yield ZipWriteEntry(_manifestName, utf8.encode(jsonEncode(manifest)));
    for (final (i, e) in _entries.indexed) {
      Uint8List? bytes;
      try {
        bytes = await library.read(e.id);
      } on Object {
        bytes = null;
      }
      if (bytes == null) {
        unreadable++;
        continue;
      }
      yield ZipWriteEntry(names[i], bytes, compress: false);
      written++;
    }
  }

  static String _named(String? title) {
    final t = (title ?? '').trim();
    if (t.isEmpty) return '';
    final short = String.fromCharCodes(safeFileName(t).runes.take(60)).trim();
    return short.isEmpty ? '' : ' $short';
  }
}

typedef RestoreResult = ({int added, int already, int failed});

final class LibraryBackup {
  LibraryBackup._(this._zip, this._documents, this._subjects, this._about);

  factory LibraryBackup.read(Uint8List bytes) {
    final zip = ZipDirectory.parse(
      bytes,
      maxEntries: _maxEntries,
      maxTotalSize: _maxBytes,
    );
    final documents = [
      for (final e in zip.entries.values)
        if (_isDocument(e.name)) e,
    ];
    if (documents.isEmpty) {
      throw const BoardFormatException(
        BoardFormatError.notABoardFile,
        'no documents in the archive',
      );
    }
    final subjects = <String, LibrarySubject>{};
    final about = <String, LibraryEntry>{};
    final manifest = zip.entries[_manifestName];
    if (manifest != null) {
      try {
        final json = jsonDecode(utf8.decode(zip.read(manifest)));
        if (json case {'subjects': final List<Object?> raw}) {
          for (final s in raw.map(LibrarySubject.fromJson).nonNulls) {
            subjects.putIfAbsent(s.id, () => s);
          }
        }
        if (json case {'documents': final List<Object?> raw}) {
          for (final d in raw) {
            final entry = LibraryEntry.fromJson(d);
            if (entry == null) continue;
            if (d case {'file': final String name}) about[name] = entry;
          }
        }
      } on FormatException {
      } on BoardFormatException {}
    }
    return LibraryBackup._(zip, documents, subjects, about);
  }

  final ZipDirectory _zip;
  final List<ZipEntryInfo> _documents;
  final Map<String, LibrarySubject> _subjects;
  final Map<String, LibraryEntry> _about;

  int get length => _documents.length;

  static bool _isDocument(String name) {
    if (name.startsWith('__MACOSX/') || p.url.basename(name).startsWith('.')) {
      return false;
    }
    final ext = p.url.extension(name).toLowerCase();
    return ext == '.${BoardCodec.fileExtension}' ||
        ext == '.${BoardCodec.legacyExtension}';
  }

  Future<RestoreResult> restoreInto(LibraryStore library) async {
    var added = 0, already = 0, failed = 0;
    final filed = <String, String>{};
    Future<String?> subjectFor(LibraryEntry? about) async {
      final from = _subjects[about?.subject];
      if (from == null) return null;
      final known = filed[from.id];
      if (known != null && library.subject(known) != null) return known;
      for (final s in library.subjects) {
        if (s.name == from.name) return filed[from.id] = s.id;
      }
      final made = await library.createSubject(
        from.name,
        color: from.color,
        icon: from.icon,
      );
      return filed[from.id] = made.id;
    }

    var batch = <NewLibraryDocument>[];
    Future<void> write() async {
      final now = batch;
      batch = [];
      if (now.isEmpty) return;
      final n = await library.addDocuments(now);
      added += n;
      failed += now.length - n;
    }

    for (final e in _documents) {
      try {
        final bytes = _zip.read(e);
        final file = BoardCodec.decode(bytes);
        final about = _about[e.name];
        final info = SaveInfo.of(file.document, preview: file.preview);
        final modified = about?.modifiedAt ?? file.manifest.modifiedAt;
        if (await _has(library, info.title, about?.modifiedAt, bytes)) {
          already++;
          continue;
        }
        batch.add((
          bytes: bytes,
          info: info,
          createdAt: about?.createdAt ?? file.manifest.createdAt ?? modified,
          modifiedAt: modified,
          favorite: about?.favorite ?? false,
          subject: await subjectFor(about),
        ));
      } on Object {
        failed++;
      }
      if (batch.length >= _batch) await write();
    }
    await write();
    return (added: added, already: already, failed: failed);
  }

  static const int _batch = 16;

  static Future<bool> _has(
    LibraryStore library,
    String? title,
    DateTime? modified,
    Uint8List bytes,
  ) async {
    for (final e in library.documents) {
      if ((e.title ?? '') != (title ?? '')) continue;
      if (modified != null && !e.modifiedAt.isAtSameMomentAs(modified)) {
        continue;
      }
      final there = await library.read(e.id);
      if (there != null && _same(there, bytes)) return true;
    }
    return false;
  }

  static bool _same(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
