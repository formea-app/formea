import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/packs/my_shapes_store.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart' show assetIdOf;
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

CustomShapeSpec spec(String name, {double x = 90}) => CustomShapeSpec(
  name: name,
  width: 100,
  height: 100,
  parts: [CustomShapePart('M 10 10 L $x 90 Z', CustomPartPaint.body)],
).validate();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MemoryStorageFs fs;
  MyShapesStore store() {
    final s = MyShapesStore(fs: fs, directory: 'lib/custom');
    addTearDown(s.dispose);
    return s;
  }

  setUp(() => fs = MemoryStorageFs());

  test('added shapes come back after a restart, newest first, with their '
      'names and as a library', () async {
    final a = store();
    final pump = await a.add(spec('Pump'));
    final valve = await a.add(spec('Valve', x: 80), name: '  Ball valve ');
    expect(pump.id, customShapeIdOf(assetIdOf(spec('Pump').encode())));
    expect(valve.name, 'Ball valve');

    final b = store();
    await b.load();
    expect(b.shapes.map((s) => s.name), ['Ball valve', 'Pump']);
    expect(b.library.id, customShapeLibraryId);
    expect(b.library.shapes.map((d) => d.id), [valve.id, pump.id]);
    expect(b.resolve(pump.id), isA<SymbolShapeDef>());
    expect(b.assetFor(pump.id)!.mime, customShapeMime);
  });

  test('the same drawing twice is one shape, which keeps its name', () async {
    final s = store();
    final first = await s.add(spec('Pump'), name: 'Mine');
    final again = await s.add(spec('Pump'), name: 'Other');
    expect(again.id, first.id);
    expect(s.shapes, hasLength(1));
    expect(s.shapes.single.name, 'Mine');
  });

  test('renaming changes the label, never the bytes; an empty name is '
      'refused', () async {
    final s = store();
    final pump = await s.add(spec('Pump'));
    expect(await s.rename(pump.id, '  '), isFalse);
    expect(await s.rename(pump.id, 'Feed pump'), isTrue);
    expect(s.shape(pump.id)!.name, 'Feed pump');
    expect(s.shape(pump.id)!.bytes, pump.bytes);
    final again = store();
    await again.load();
    expect(again.shapes.single.name, 'Feed pump');
  });

  test('a removed shape leaves the library and the disk, yet still '
      'resolves for the documents open now', () async {
    final s = store();
    final pump = await s.add(spec('Pump'));
    expect(await s.remove(pump.id), isTrue);
    expect(s.shapes, isEmpty);
    expect(s.library.shapes, isEmpty);
    expect(s.resolve(pump.id), isNotNull);
    expect(fs.paths.where((p) => p.contains(pump.assetId)), isEmpty);
    final again = store();
    await again.load();
    expect(again.shapes, isEmpty);
  });

  test('a save that fails leaves the library as it was', () async {
    final s = store();
    await s.load();
    fs.failure = StateError('disk full');
    await expectLater(s.add(spec('Pump')), throwsA(isA<StateError>()));
    expect(s.shapes, isEmpty);
  });

  test('a damaged file is left out; the rest loads', () async {
    final s = store();
    final pump = await s.add(spec('Pump'));
    final valve = await s.add(spec('Valve', x: 80));
    await fs.writeAtomic(
      'lib/custom/${valve.assetId}.json',
      Uint8List.fromList(utf8.encode('{"format":"formea-shape"}')),
    );
    final again = store();
    await again.load();
    expect(again.shapes.map((e) => e.id), [pump.id]);
  });

  test('a document shape is learnt only when its bytes are what its id '
      'says', () {
    final s = store();
    final bytes = spec('Pump').encode();
    final asset = assetIdOf(bytes);
    expect(s.learn('f' * 64, bytes), isFalse);
    expect(s.learn(asset, Uint8List.fromList([1, 2, 3])), isFalse);
    expect(s.learn(asset, bytes), isTrue);
    expect(s.resolve(customShapeIdOf(asset)), isNotNull);
    expect(s.learn(asset, bytes), isFalse);
  });

  test('a shape put on a page from My shapes travels inside the '
      'document', () async {
    final services = await memoryServices(fs: fs);
    await services.packs.load();
    final mine = await services.packs.myShapes.add(spec('Pump'));
    final s = DocumentSession(
      document: Document.blank(profile: BoardProfile.diagram),
      source: FlakySource(),
      env: services.env,
    );
    addTearDown(s.dispose);
    expect(
      s.controller.shapes.libraries.map((l) => l.id),
      contains(customShapeLibraryId),
    );
    s.controller.run('insert.shape', mine.id);
    await Future<void>.delayed(Duration.zero);
    final node = s.document.toNodeList().whereType<ShapeNode>().single;
    expect(node.shape, mine.id);
    expect(s.assets.contains(mine.assetId), isTrue);
  });
}
