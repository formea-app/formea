import 'dart:io';

import 'package:board_app/packs/pack_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/repo_assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Platform.environment['BOARD_VENDOR_DIR'];

  for (final id in const ['aws', 'gcp']) {
    test(
      'the official $id download builds and reloads',
      () async {
        final zips =
            Directory(p.join(dir!, id))
                .listSync()
                .whereType<File>()
                .where((f) => f.path.toLowerCase().endsWith('.zip'))
                .toList()
              ..sort((a, b) => a.path.compareTo(b.path));
        expect(zips, isNotEmpty);
        final fs = MemoryStorageFs();
        final store = PackStore(
          fs: fs,
          directory: '/packs',
          bundle: RepoAssetBundle(),
        );
        addTearDown(store.dispose);
        final watch = Stopwatch()..start();
        final outcome = await store.import(id, [
          for (final f in zips)
            PackSourceZip(p.basename(f.path), f.readAsBytesSync()),
        ]);
        debugPrint(
          '[vendor] $id: ${outcome.icons} icons from ${zips.length} zip(s) '
          'in ${watch.elapsedMilliseconds} ms, '
          '${(await fs.read(store.packPath(id)))?.length} bytes saved',
        );
        expect(outcome.ok, isTrue, reason: '${outcome.problem}');
        expect(outcome.icons, greaterThan(100));
        final fresh = PackStore(
          fs: fs,
          directory: '/packs',
          bundle: RepoAssetBundle(),
        );
        addTearDown(fresh.dispose);
        await fresh.load();
        expect(fresh.pack(id)!.library.shapes, hasLength(outcome.icons));
      },
      skip: dir == null ? 'BOARD_VENDOR_DIR is not set' : false,
      timeout: const Timeout(Duration(minutes: 5)),
    );
  }
}
