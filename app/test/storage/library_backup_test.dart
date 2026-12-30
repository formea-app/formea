import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:board_app/platform/file_dialogs.dart' show joinPieces;
import 'package:board_app/storage/document_source.dart' show SaveInfo;
import 'package:board_app/storage/io_storage_fs.dart';
import 'package:board_app/storage/library_backup.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart' show notebookDocument;
import 'package:board_io/board_io.dart';
import 'package:flutter_test/flutter_test.dart';

final _day = DateTime(2026, 12, 1, 9);

Uint8List _file(String? title, {int seed = 1, int picture = 0}) {
  final d = notebookDocument(title: title, ids: SequentialIdGenerator());
  final noise = Random(seed);
  return BoardCodec.encode(
    d,
    modifiedAt: _day,
    preview: Uint8List.fromList([
      ...const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
      for (var i = 0; i < 16 + picture; i++) noise.nextInt(256),
    ]),
  );
}

Future<LibraryStore> _library({StorageFs? fs, DateTime? now}) =>
    LibraryStore.open(
      fs ?? MemoryStorageFs(),
      '/library',
      now: () => now ?? _day,
    );

Future<void> _add(
  LibraryStore s,
  String id,
  Uint8List bytes, {
  String? subject,
}) {
  final file = BoardCodec.decode(bytes);
  final info = SaveInfo.of(file.document);
  return s.save(
    id,
    bytes,
    title: info.title,
    profile: info.profile,
    preview: file.preview,
    fileUnder: subject,
  );
}

Future<Uint8List> _backup(LibraryStore s) =>
    joinPieces(LibraryBackupWriter(s).bytes());

Future<Set<String>> _contents(LibraryStore s) async => {
  for (final e in s.documents)
    jsonEncode([
      e.title,
      e.profile.id,
      e.createdAt.toIso8601String(),
      e.modifiedAt.toIso8601String(),
      e.favorite,
      s.subjectOf(e)?.name,
      base64.encode((await s.read(e.id))!),
      base64.encode(await s.preview(e.id) ?? const []),
    ]),
};

void main() {
  test('a round trip brings back everything there was', () async {
    final from = await _library();
    final physics = await from.createSubject(
      'Physics',
      icon: SubjectIcons.atom,
    );
    await _add(from, 'a', _file('Ohm/Kirchhoff: 1'), subject: physics.id);
    await _add(from, 'b', _file(null));
    await _add(from, 'c', _file('物理 🧲'));
    await _add(from, 'gone', _file('Thrown away'));
    await from.setFavorite('c', true);
    await from.moveToTrash('gone');

    final writer = LibraryBackupWriter(from);
    final file = await joinPieces(writer.bytes());
    expect((writer.written, writer.unreadable), (3, 0));

    final to = await _library(now: DateTime(2027, 3, 3));
    final backup = LibraryBackup.read(file);
    expect(backup.length, 3);
    expect(await backup.restoreInto(to), (added: 3, already: 0, failed: 0));
    expect(await _contents(to), await _contents(from));
    expect(to.subjects.single.icon, SubjectIcons.atom);

    final again = await LibraryStore.open(to.fs, '/library');
    expect(await _contents(again), await _contents(from));

    expect(await LibraryBackup.read(file).restoreInto(to), (
      added: 0,
      already: 3,
      failed: 0,
    ));
    expect(to.documents, hasLength(3));
  });

  test('what is there stays as it is', () async {
    final s = await _library();
    await s.createSubject('Physics');
    await _add(s, 'a', _file('Notes'), subject: s.subjects.single.id);
    final file = await _backup(s);
    final newer = _file('Notes', seed: 2);
    await _add(s, 'a', newer);
    await _add(s, 'mine', _file('Only here'));
    final r = await LibraryBackup.read(file).restoreInto(s);
    expect(r, (added: 1, already: 0, failed: 0));
    expect(await s.read('a'), newer);
    expect(s.entry('mine'), isNotNull);
    expect([for (final e in s.documents) e.title], hasLength(3));
    expect(s.subjects, hasLength(1));
    for (final e in s.documents.where((e) => e.title == 'Notes')) {
      expect(e.subject, s.subjects.single.id);
    }

    await s.moveToTrash('a');
    expect((await LibraryBackup.read(file).restoreInto(s)).already, 1);
    expect(s.entry('a')!.isTrashed, isTrue);
  });

  test('a damaged document is left out and the others come in', () async {
    final from = await _library();
    for (var i = 0; i < 5; i++) {
      await _add(from, 'd$i', _file('Doc $i', seed: i, picture: 4000));
    }
    final file = await _backup(from);
    final broken = Uint8List.fromList(file);
    final at = file.length ~/ 2;
    for (var i = 0; i < 40; i++) {
      broken[at + i] ^= 0xFF;
    }
    final to = await _library();
    final r = await LibraryBackup.read(broken).restoreInto(to);
    expect((r.added, r.failed), (4, 1));

    final list = latin1.decode(file).indexOf('"version"');
    final noList = Uint8List.fromList(file);
    for (var i = 30 + 'backup.json'.length; i < 60; i++) {
      noList[i] ^= 0xFF;
    }
    expect(list, -1, reason: 'the list is compressed');
    final plain = await _library();
    final all = await LibraryBackup.read(noList).restoreInto(plain);
    expect((all.added, all.failed), (5, 0));
  });

  test('a file that is not a backup changes nothing', () async {
    final from = await _library();
    await _add(from, 'a', _file('A', picture: 4000));
    final file = await _backup(from);
    final fails = throwsA(isA<BoardFormatException>());
    expect(
      () => LibraryBackup.read(Uint8List.sublistView(file, 0, 2000)),
      fails,
    );
    expect(() => LibraryBackup.read(Uint8List(0)), fails);
    expect(() => LibraryBackup.read(utf8.encode('%PDF-1.7')), fails);
    expect(() => LibraryBackup.read(_file('A')), fails);
  });

  test('a ZIP of documents without our list restores too', () async {
    final zip = await joinPieces(
      writeZipStream(
        Stream.fromIterable([
          ZipWriteEntry('Mine/Physics.formea', _file('Physics')),
          ZipWriteEntry('Mine/Old.board', _file('Old')),
          ZipWriteEntry('__MACOSX/Mine/._Physics.formea', Uint8List(8)),
          ZipWriteEntry('Mine/photo.png', Uint8List(8)),
        ]),
      ),
    );
    final to = await _library();
    final r = await LibraryBackup.read(zip).restoreInto(to);
    expect(r, (added: 2, already: 0, failed: 0));
    expect({for (final e in to.documents) e.title}, {'Physics', 'Old'});
  });

  test('a full disk keeps what came in and says how many did not', () async {
    final from = await _library();
    for (var i = 0; i < 4; i++) {
      await _add(from, 'd$i', _file('Doc $i'));
    }
    final file = await _backup(from);
    final fs = MemoryStorageFs();
    final to = await _library(fs: fs);
    await _add(to, 'mine', _file('Mine'));
    fs.failure = 'disk full';
    final r = await LibraryBackup.read(file).restoreInto(to);
    expect(r, (added: 0, already: 0, failed: 4));
    expect(to.documents.single.title, 'Mine');
  });

  test('a large library goes through the disk piece by piece', () async {
    final dir = await Directory.systemTemp.createTemp('formea_backup');
    addTearDown(() => dir.delete(recursive: true));
    final fs = IoStorageFs();
    final from = await LibraryStore.open(
      fs,
      '${dir.path}/from',
      now: () => _day,
    );
    const count = 400, size = 300000;
    for (var i = 0; i < count; i++) {
      await _add(from, 'd$i', _file('Doc $i', seed: i, picture: size));
    }
    var biggest = 0, total = 0;
    final writer = LibraryBackupWriter(from);
    final path = '${dir.path}/out/backup.zip';
    await fs.writeStream(
      path,
      writer.bytes().map((b) {
        biggest = max(biggest, b.length);
        total += b.length;
        return b;
      }),
    );
    expect(writer.written, count);
    expect(total, greaterThan(count * size));
    expect(biggest, lessThan(2 * size), reason: 'one document at a time');

    final to = await LibraryStore.open(fs, '${dir.path}/to', now: () => _day);
    final r = await LibraryBackup.read(
      await File(path).readAsBytes(),
    ).restoreInto(to);
    expect(r, (added: count, already: 0, failed: 0));
    expect(
      {for (final e in to.documents) e.title},
      {for (var i = 0; i < count; i++) 'Doc $i'},
    );
    expect(await to.read(to.documents.first.id), isNotNull);
  });
}
