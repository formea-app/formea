import 'dart:convert';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/packs/pack_compile.dart';
import 'package:board_app/packs/pack_licenses.dart';
import 'package:board_app/packs/pack_store.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/repo_assets.dart';
import '../support/test_zip.dart';

final Uint8List awsZip = testZip({
  'Icon-package_07312026/Architecture-Service-Icons_07312026/Arch_Compute/64/'
      'Arch_Amazon-EC2_64.svg': testSvg(
    '#ED7100',
  ),
  'Icon-package_07312026/Architecture-Service-Icons_07312026/Arch_Storage/64/'
      'Arch_Amazon-Simple-Storage-Service_64.svg': testSvg(
    '#7AA116',
  ),
});

final Uint8List strangerZip = testZip({
  'icons/readme.svg': testSvg('#000000'),
  'icons/logo.svg': testSvg('#ffffff'),
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MemoryStorageFs fs;
  late AppServices services;
  late PackStore packs;

  setUp(() async {
    fs = MemoryStorageFs();
    services = await memoryServices(fs: fs);
    packs = services.packs;
  });

  DocumentSession open() {
    final s = DocumentSession(
      document: Document.blank(profile: BoardProfile.diagram),
      source: FlakySource(),
      env: services.env,
    );
    addTearDown(s.dispose);
    return s;
  }

  List<String> librariesOf(DocumentSession s) => [
    for (final lib in s.controller.shapes.libraries) lib.id,
  ];

  group('bundled packs', () {
    test('a new document finds the Kubernetes icons in its registry', () async {
      await packs.load();
      final s = open();
      expect(librariesOf(s), contains('k8s'));
      final first = packs.pack('k8s')!.library.shapes.first;
      expect(s.controller.shapes.resolve(first.id).id, first.id);
      expect(packs.isImported('k8s'), isFalse);
    });

    test('a document opened before the packs loaded gets them when they '
        'arrive', () async {
      final s = open();
      expect(librariesOf(s), isNot(contains('k8s')));
      await packs.load();
      expect(librariesOf(s), contains('k8s'));
    });

    test('the licence page lists the NOTICE and the licence', () async {
      registerPackLicenses(bundle: RepoAssetBundle());
      final entries = await LicenseRegistry.licenses.toList();
      await packs.load();
      final pack = packs.pack('k8s')!;
      final name = pack.source.name ?? pack.name;
      final ours = [
        for (final e in entries)
          if (e.packages.contains(name)) e,
      ];
      expect(ours, hasLength(2));
      final texts = [
        for (final e in ours) e.paragraphs.map((p) => p.text).join('\n'),
      ];
      expect(texts.any((t) => t.contains('Apache License')), isTrue);
    });
  });

  group('import', () {
    test(
      'saves the pack and its lock and hands it to open documents',
      () async {
        await packs.load();
        final s = open();
        final outcome = await packs.import('aws', [
          PackSourceZip('Icon-package.zip', awsZip),
        ]);
        expect(outcome.ok, isTrue);
        expect(outcome.icons, 2);
        expect(packs.isImported('aws'), isTrue);
        expect(await fs.read(packs.packPath('aws')), isNotNull);
        expect(await fs.read(packs.lockPath('aws')), isNotNull);
        expect(librariesOf(s), contains('aws'));
        final pack = packs.pack('aws')!;
        expect(pack.source.release, '2026-07-31');
        expect(pack.library.shapes, hasLength(2));
        for (final def in pack.library.shapes) {
          expect(s.controller.shapes.has(def.id), isTrue, reason: def.id);
        }
        expect(librariesOf(open()), contains('aws'));
      },
    );

    test('builds in a background isolate, as the app does', () async {
      final store = PackStore(
        fs: fs,
        directory: '/support/packs',
        bundle: RepoAssetBundle(),
      );
      addTearDown(store.dispose);
      final outcome = await store.import('aws', [
        PackSourceZip('a.zip', awsZip),
      ]);
      expect(outcome.icons, 2);
    });

    test('a document that uses the pack starts its canvas over when the '
        'pack arrives', () async {
      final first = await packs.import('aws', [PackSourceZip('a.zip', awsZip)]);
      final id = first.pack!.library.shapes.first.id;
      expect(await packs.remove('aws'), isTrue);
      final s = open();
      s.controller.insertShape(id);
      final before = s.shapesRevision.value;
      final again = await packs.import('aws', [PackSourceZip('a.zip', awsZip)]);
      expect(again.pack!.library.shapes.first.id, id);
      expect(s.shapesRevision.value, greaterThan(before));
      final other = open();
      final quiet = other.shapesRevision.value;
      await packs.remove('aws');
      expect(other.shapesRevision.value, quiet);
    });

    test('files that are not the download save and register nothing', () async {
      await packs.load();
      final s = open();
      final outcome = await packs.import('aws', [
        PackSourceZip('stranger.zip', strangerZip),
      ]);
      expect(outcome.ok, isFalse);
      expect(outcome.problem, PackImportProblem.notThisDownload);
      expect(await fs.read(packs.packPath('aws')), isNull);
      expect(await fs.read(packs.lockPath('aws')), isNull);
      expect(packs.pack('aws'), isNull);
      expect(librariesOf(s), isNot(contains('aws')));
    });

    test('a file that is not a zip is named in the outcome', () async {
      final outcome = await packs.import('aws', [
        PackSourceZip('a.zip', awsZip),
        PackSourceZip('notes.zip', Uint8List.fromList(utf8.encode('hello'))),
      ]);
      expect(outcome.problem, PackImportProblem.unreadableZip);
      expect(outcome.file, 'notes.zip');
      expect(await fs.read(packs.packPath('aws')), isNull);
    });

    test('a pack the app has no recipe for is refused', () async {
      final outcome = await packs.import('k8s', [
        PackSourceZip('a.zip', awsZip),
      ]);
      expect(outcome.problem, PackImportProblem.failed);
    });

    test(
      'an import again passes the saved pack and lock to the build',
      () async {
        final requests = <PackCompileRequest>[];
        final spy = PackStore(
          fs: fs,
          directory: '/support/packs',
          bundle: RepoAssetBundle(),
          compile: (r) async {
            requests.add(r);
            return compilePack(r);
          },
        );
        addTearDown(spy.dispose);
        await spy.import('aws', [PackSourceZip('a.zip', awsZip)]);
        await spy.import('aws', [PackSourceZip('a.zip', awsZip)]);
        expect(requests, hasLength(2));
        expect(requests[0].previous, isNull);
        expect(requests[0].lock, isNull);
        final lock = utf8.decode((await fs.read(spy.lockPath('aws')))!);
        expect(requests[1].previous, isNotNull);
        expect(requests[1].lock, isNotNull);
        expect(jsonDecode(requests[1].lock!), isA<Map<String, Object?>>());
        expect(lock, isNotEmpty);
      },
    );
  });

  group('restart and removal', () {
    test('a fresh store finds the packs imported before', () async {
      await packs.import('aws', [PackSourceZip('a.zip', awsZip)]);
      final fresh = PackStore(
        fs: fs,
        directory: '/support/packs',
        bundle: RepoAssetBundle(),
      );
      addTearDown(fresh.dispose);
      await fresh.load();
      expect(fresh.isImported('aws'), isTrue);
      expect(fresh.pack('aws')!.library.shapes, hasLength(2));
      expect(fresh.pack('k8s'), isNotNull);
      final ids = [for (final l in fresh.newRegistry().libraries) l.id];
      expect(ids, containsAll(['k8s', 'aws']));
      expect(ids.indexOf('k8s'), lessThan(ids.indexOf('aws')));
    });

    test('removal deletes the pack, keeps the lock and leaves every open '
        'document', () async {
      await packs.import('aws', [PackSourceZip('a.zip', awsZip)]);
      final s = open();
      expect(librariesOf(s), contains('aws'));
      var notified = 0;
      packs.addListener(() => notified++);
      expect(await packs.remove('aws'), isTrue);
      expect(notified, 1);
      expect(librariesOf(s), isNot(contains('aws')));
      expect(packs.pack('aws'), isNull);
      expect(packs.isImported('aws'), isFalse);
      expect(await fs.read(packs.packPath('aws')), isNull);
      expect(await fs.read(packs.lockPath('aws')), isNotNull);
      expect(await packs.remove('aws'), isFalse);
      expect(await packs.remove('k8s'), isFalse);
      expect(librariesOf(s), contains('k8s'));
    });

    test('a damaged saved pack is left out without failing the load', () async {
      await fs.writeAtomic(
        packs.packPath('gcp'),
        Uint8List.fromList(utf8.encode('not a pack')),
      );
      await packs.load();
      expect(packs.pack('gcp'), isNull);
      expect(packs.pack('k8s'), isNotNull);
    });
  });
}
