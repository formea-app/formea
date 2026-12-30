import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/storage/library_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter_test/flutter_test.dart';

const _id = 'doc1';

AssetBlob _asset(int fill, [int size = 2000]) => AssetBlob.fromBytes(
  Uint8List.fromList(List.filled(size, fill)),
  mime: 'application/pdf',
  name: '$fill.pdf',
);

void main() {
  late MemoryStorageFs fs;
  late DateTime now;
  late LibraryStore store;

  Future<LibraryStore> open() =>
      LibraryStore.open(fs, '/library', now: () => now);

  setUp(() async {
    fs = MemoryStorageFs();
    now = DateTime(2026, 3, 1, 10);
    store = await open();
  });

  Future<void> save(
    String text, {
    Duration later = Duration.zero,
    AssetBlob? asset,
    String id = _id,
  }) {
    now = now.add(later);
    final doc = Document.blank(ids: SequentialIdGenerator());
    doc.apply(
      Transaction([
        UpdateOp(NodeId.root, {K.title: text}),
        if (asset != null)
          UpdateOp(doc.pages.single.id, {K.paperAsset: asset.id}),
      ]),
    );
    return store.save(
      id,
      BoardCodec.encode(doc, modifiedAt: now, assets: {?asset?.id: ?asset}),
      title: text,
      profile: BoardProfile.board,
    );
  }

  Future<List<String?>> titles([String id = _id]) async => [
    for (final v in await store.versionsOf(id))
      (await store.readVersion(id, v.at))?.document.root.title,
  ];

  test('the file a save replaces is put aside, ten minutes apart', () async {
    await save('one');
    expect(await store.versionsOf(_id), isEmpty);
    await save('two', later: const Duration(seconds: 2));
    expect(await titles(), ['one']);
    await save('three', later: const Duration(minutes: 5));
    expect(await titles(), ['one']);
    await save('four', later: const Duration(minutes: 5));
    expect(await titles(), ['three', 'one']);
    await save('four', later: const Duration(hours: 1));
    await save('four', later: const Duration(hours: 1));
    expect(await titles(), ['four', 'three', 'one']);
    store = await open();
    expect(await titles(), ['four', 'three', 'one']);
  });

  test('a version costs no copy of what the document still has, and keeps '
      'what it no longer has', () async {
    final pdf = _asset(7, 100000);
    await save('with', asset: pdf);
    await save('still with', later: const Duration(hours: 1), asset: pdf);
    expect(fs.paths.where((p) => p.contains('versions/assets/')), isEmpty);
    expect((await store.versionsOf(_id)).single.size, lessThan(3000));

    await save('without', later: const Duration(seconds: 2));
    final v = (await store.versionsOf(_id)).single;
    final file = (await store.readVersion(_id, v.at))!;
    expect(file.assets.values.single, pdf);
  });

  test('restoring first keeps the document as it is, however recent', () async {
    await save('one');
    await save('two', later: const Duration(seconds: 2));
    await save('three', later: const Duration(seconds: 2));
    await store.keepVersion(_id);
    expect(await titles(), ['three', 'one']);
    await store.keepVersion(_id);
    expect(await titles(), ['three', 'one']);
  });

  test('twenty recent ones, then the last of each day for a month', () async {
    for (var day = 0; day < 60; day++) {
      await save('$day.a', later: const Duration(hours: 12));
      await save('$day.b', later: const Duration(hours: 12));
    }
    final kept = await store.versionsOf(_id);
    expect(kept.length, inInclusiveRange(38, 42));
    expect(kept.first.at.difference(kept.last.at).inDays, lessThan(32));
    final files = fs.paths.where((p) => p.endsWith('.formea'));
    expect(files, hasLength(kept.length));
  });

  test(
    'the room is bounded; the last version of each document stays',
    () async {
      for (var i = 0; i < 6; i++) {
        await save(
          '$i',
          later: const Duration(hours: 1),
          asset: _asset(i, 30 << 20),
        );
      }
      await save('small', id: 'doc2');
      await save('small too', id: 'doc2', later: const Duration(hours: 1));
      final kept = [
        for (final p in fs.paths)
          if (p.contains('versions/assets/')) p,
      ];
      expect(kept, hasLength(3));
      expect(await titles(), ['4', '3', '2']);
      expect(await titles('doc2'), ['small']);
    },
  );

  test('a damaged index loses no version', () async {
    final pdf = _asset(3);
    await save('one', asset: pdf);
    await save('two', later: const Duration(hours: 1));
    await fs.writeAtomic('/library/versions/index.json', utf8.encode('{"doc'));
    store = await open();
    final v = (await store.versionsOf(_id)).single;
    final file = (await store.readVersion(_id, v.at))!;
    expect(file.document.root.title, 'one');
    expect(file.assets.keys, [pdf.id]);
  });

  test('a version that cannot be kept does not stop the save', () async {
    await save('one');
    final broken = _FailingVersions(fs);
    store = await LibraryStore.open(broken, '/library', now: () => now);
    await save('two', later: const Duration(hours: 1));
    final file = BoardCodec.decode((await store.read(_id))!);
    expect(file.document.root.title, 'two');
    expect(store.keepVersion(_id), throwsStateError);
  });

  test('they stay in the trash and go with the document', () async {
    await save('one', asset: _asset(1));
    await save('two', later: const Duration(hours: 1));
    await store.moveToTrash(_id);
    await store.restore(_id);
    expect(await titles(), ['one']);
    await store.deleteForever(_id);
    expect(fs.paths.where((p) => p.contains('versions/')), [
      '/library/versions/index.json',
    ]);
  });

  test('they go when the trash empties itself', () async {
    await save('one', asset: _asset(1));
    await save('two', later: const Duration(hours: 1));
    await store.moveToTrash(_id);
    now = now.add(trashRetention + const Duration(days: 1));
    store = await open();
    await store.purgeTrash();
    expect(store.trash, isEmpty);
    expect(fs.paths.where((p) => p.contains('versions/')), [
      '/library/versions/index.json',
    ]);
  });
}

final class _FailingVersions implements StorageFs {
  _FailingVersions(this.inner);

  final MemoryStorageFs inner;

  @override
  Future<void> writeAtomic(String path, Uint8List bytes) =>
      path.contains('versions/')
      ? Future.error(StateError('disk full'))
      : inner.writeAtomic(path, bytes);

  @override
  Future<Uint8List?> read(String path) => inner.read(path);

  @override
  Future<void> move(String from, String to) => inner.move(from, to);

  @override
  Future<void> delete(String path) => inner.delete(path);

  @override
  Future<bool> exists(String path) => inner.exists(path);

  @override
  Future<List<String>> list(String directory) => inner.list(directory);
}
