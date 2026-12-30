import 'dart:io';
import 'dart:typed_data';

import 'package:board_app/storage/io_storage_fs.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Uint8List boardBytes(String title) {
  final doc = Document.blank(profile: BoardProfile.diagram)
    ..apply(
      Transaction([
        UpdateOp(NodeId.root, {K.title: title}),
      ]),
    );
  return BoardCodec.encode(doc, modifiedAt: DateTime.utc(2026));
}

void main() {
  late Directory dir;
  late DateTime now;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('library_store_test');
    now = DateTime.utc(2026, 3, 1, 10);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<LibraryStore> openStore([IoStorageFs? fs]) =>
      LibraryStore.open(fs ?? IoStorageFs(), dir.path, now: () => now);

  test('adds, renames, duplicates and marks favourites', () async {
    final store = await openStore();
    final id = store.newId();
    await store.save(
      id,
      boardBytes('Plan'),
      title: 'Plan',
      profile: BoardProfile.diagram,
    );
    expect(store.documents.single.title, 'Plan');
    expect(File(p.join(dir.path, '$id.board')).existsSync(), isTrue);

    now = now.add(const Duration(minutes: 5));
    await store.rename(id, 'Roadmap');
    expect(store.entry(id)!.title, 'Roadmap');
    final renamed = BoardCodec.decode((await store.read(id))!).document;
    expect(renamed.root.title, 'Roadmap');

    final copy = await store.duplicate(id, 'Roadmap copy');
    expect(copy, isNot(id));
    expect(
      store.documents.map((e) => e.title),
      containsAll(['Roadmap', 'Roadmap copy']),
    );
    final copied = BoardCodec.decode((await store.read(copy))!).document;
    expect(copied.root.title, 'Roadmap copy');

    await store.setFavorite(id, true);
    expect(store.favorites.single.id, id);

    final again = await openStore();
    expect(again.documents, hasLength(2));
    expect(again.entry(id)!.favorite, isTrue);
    expect(again.entry(id)!.title, 'Roadmap');
  });

  test('trash, restore and delete forever', () async {
    final store = await openStore();
    final id = store.newId();
    await store.save(
      id,
      boardBytes('Old'),
      title: 'Old',
      profile: BoardProfile.board,
    );

    await store.moveToTrash(id);
    expect(store.documents, isEmpty);
    expect(store.trash.single.id, id);
    expect(File(p.join(dir.path, '$id.board')).existsSync(), isFalse);

    await store.restore(id);
    expect(store.trash, isEmpty);
    expect(store.documents.single.id, id);
    expect(await store.read(id), isNotNull);

    await store.moveToTrash(id);
    await store.deleteForever(id);
    expect(store.trash, isEmpty);
    expect(store.entry(id), isNull);
  });

  test('the trash is emptied after its retention', () async {
    final store = await openStore();
    final id = store.newId();
    await store.save(
      id,
      boardBytes('Gone'),
      title: 'Gone',
      profile: BoardProfile.board,
    );
    await store.moveToTrash(id);
    now = now.add(trashRetention + const Duration(days: 1));
    final later = await openStore();
    expect(later.trash, isEmpty);
    expect(later.entry(id), isNull);
  });

  test('a failed write keeps the previous file whole', () async {
    var fail = false;
    final fs = IoStorageFs(
      beforeCommit: (path) {
        if (fail) throw const FileSystemException('disk full');
      },
    );
    final store = await openStore(fs);
    final id = store.newId();
    final first = boardBytes('First');
    await store.save(id, first, title: 'First', profile: BoardProfile.board);

    fail = true;
    await expectLater(
      store.save(
        id,
        boardBytes('Second'),
        title: 'Second',
        profile: BoardProfile.board,
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(await store.read(id), first);
    expect(store.entry(id)!.title, 'First');
    expect(
      dir.listSync().whereType<File>().where((f) => f.path.endsWith('.tmp')),
      isEmpty,
    );
  });
}
