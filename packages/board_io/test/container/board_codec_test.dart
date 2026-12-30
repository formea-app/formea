import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

Uint8List encodeSample({Uint8List? preview}) => BoardCodec.encode(
  sampleDocument(),
  assets: {pngAsset.id: pngAsset, svgAsset.id: svgAsset},
  preview: preview,
  modifiedAt: t1,
  createdAt: t0,
  generator: 'boards-test 1.0',
);

ZipDirectory dirOf(Uint8List bytes) =>
    ZipDirectory.parse(bytes, maxEntries: 100, maxTotalSize: 1 << 30);

String documentText(Uint8List file) {
  final dir = dirOf(file);
  return utf8.decode(dir.read(dir.entries['document.json']!));
}

void main() {
  group('round trip', () {
    test('nodes, assets, preview and manifest survive', () {
      final doc = sampleDocument();
      final preview = Uint8List.fromList([137, 80, 78, 71, 1, 2, 3]);
      final file = BoardCodec.decode(encodeSample(preview: preview));

      expect(file.document.toNodeList(), doc.toNodeList());
      expect(file.assets, {pngAsset.id: pngAsset, svgAsset.id: svgAsset});
      expect(file.preview, preview);
      expect(file.skippedNodes, 0);
      expect(file.droppedAssets, isEmpty);

      final m = file.manifest;
      expect(m.formatVersion, BoardCodec.formatVersion);
      expect(m.minReaderVersion, BoardCodec.minReaderVersion);
      expect(m.generator, 'boards-test 1.0');
      expect(m.createdAt, t0);
      expect(m.modifiedAt, t1);
      expect(m.title, 'Payment service');
      expect(m.profile, BoardProfile.diagram);
      expect(m.pageCount, 2);
      expect(m.nodeCount, doc.toNodeList().length);
      expect(m.assets.map((a) => a.id), [pngAsset.id, svgAsset.id]..sort());
      expect(
        m.assets.firstWhere((a) => a.id == pngAsset.id),
        AssetInfo(
          id: pngAsset.id,
          mime: 'image/png',
          size: 300,
          name: 'logo.png',
        ),
      );
      expect(BoardCodec.peekManifest(encodeSample(preview: preview)), m);
    });

    test('unknown kinds and keys survive', () {
      final file = BoardCodec.decode(encodeSample());
      final unknown = file.document.node(const NodeId('u1'))!;
      expect(unknown, isA<UnknownNode>());
      expect(unknown.kind, 'table');
      expect(unknown.props['rows'], [
        ['a', 'b'],
        ['c', 'd'],
      ]);
      final s2 = file.document.node(const NodeId('s2'))!;
      expect(s2.props['futureKey'], {
        'a': 'x',
        'b': [1, 2.5, true, null],
      });
      final again = BoardCodec.encode(
        file.document,
        assets: file.assets,
        modifiedAt: t1,
        createdAt: t0,
        generator: 'boards-test 1.0',
      );
      expect(again, encodeSample());
    });

    test('an empty-looking document still round-trips', () {
      final doc = Document.blank(ids: SequentialIdGenerator());
      final file = BoardCodec.decode(BoardCodec.encode(doc, modifiedAt: t0));
      expect(file.document.toNodeList(), doc.toNodeList());
      expect(file.manifest.createdAt, t0);
      expect(file.manifest.title, isNull);
      expect(file.preview, isNull);
    });
  });

  group('determinism', () {
    test('the same input gives the same bytes', () {
      expect(encodeSample(), encodeSample());
    });

    test('prop insertion order does not change the bytes', () {
      Document build(Map<String, Object?> props) => Document.fromNodes([
        Node.decode(NodeId.root, NodeKind.doc, Props.empty),
        Node.decode(
          const NodeId('p'),
          NodeKind.page,
          Props({K.parent: 'root', K.order: 'V'}),
        ),
        Node.decode(const NodeId('s'), NodeKind.shape, Props(props)),
      ]);
      final a = build({
        K.parent: 'p',
        K.order: 'V',
        K.x: 1,
        K.data: {'b': '2', 'a': '1'},
      });
      final b = build({
        K.data: {'a': '1', 'b': '2'},
        K.x: 1.0,
        K.order: 'V',
        K.parent: 'p',
      });
      expect(
        BoardCodec.encode(a, modifiedAt: t0),
        BoardCodec.encode(b, modifiedAt: t0),
      );
    });

    test('manifest.json is the first entry and is stored', () {
      final bytes = encodeSample();
      final nameLength = bytes[26] | bytes[27] << 8;
      expect(utf8.decode(bytes.sublist(30, 30 + nameLength)), 'manifest.json');
      expect(bytes[8] | bytes[9] << 8, 0, reason: 'method: stored');
      final dir = dirOf(bytes);
      expect(dir.entries.keys, [
        'manifest.json',
        'document.json',
        ...[pngAsset.id, svgAsset.id].map((id) => 'assets/$id').toList()
          ..sort(),
      ]);
      expect(dir.entries['assets/${pngAsset.id}']!.method, 0);
      expect(dir.entries['assets/${svgAsset.id}']!.method, 8);
    });

    test('document.json has one node per line with stable keys', () {
      final text = documentText(encodeSample());
      final lines = text.split('\n');
      expect(lines.first, '{"nodes":[');
      expect(lines[lines.length - 2], ']}');
      expect(lines.last, '');
      final nodeLines = lines.sublist(1, lines.length - 2);
      expect(nodeLines, hasLength(sampleDocument().toNodeList().length));
      expect(
        nodeLines.first,
        '{"id":"root","kind":"doc","profile":"diagram",'
        '"title":"Payment service"},',
      );
      final s1 = nodeLines.firstWhere((l) => l.contains('"id":"s1"'));
      expect(
        s1,
        startsWith(
          '{"id":"s1","kind":"shape","parent":"g1","order":"V",'
          '"data":{"owner":"team-a"},"fill":"#FFFFFF","h":60,',
        ),
      );
      expect(s1, contains('"x":10.5'));
      expect(s1, isNot(contains('.0,')));
    });
  });

  group('versioning', () {
    test('a newer but compatible file opens and keeps its version on save', () {
      final bytes = handMadeFile(
        manifest: {
          'format': 'board',
          'formatVersion': 2,
          'minReaderVersion': 1,
          'createdAt': '2030-01-01T00:00:00Z',
          'futureManifestKey': {'z': 1},
        },
        nodes: [
          ...minimalNodes(),
          {
            'id': 'w1',
            'kind': 'widget3d',
            'parent': 'l1',
            'order': 'V',
            'mesh': 'abc',
          },
        ],
      );
      final file = BoardCodec.decode(bytes);
      expect(file.manifest.formatVersion, 2);
      expect(file.manifest.extra, {
        'futureManifestKey': {'z': 1},
      });
      expect(file.document.node(const NodeId('w1'))!.props['mesh'], 'abc');

      final saved = BoardCodec.encode(
        file.document,
        modifiedAt: t1,
        basedOn: file.manifest,
      );
      final reread = BoardCodec.decode(saved);
      expect(reread.manifest.formatVersion, 2);
      expect(reread.manifest.minReaderVersion, 1);
      expect(reread.manifest.createdAt, DateTime.utc(2030));
      expect(reread.manifest.extra, file.manifest.extra);
      expect(reread.document.node(const NodeId('w1'))!.kind, 'widget3d');
    });

    test('a file that needs a newer reader is refused', () {
      final bytes = handMadeFile(
        manifest: {
          'format': 'board',
          'formatVersion': 3,
          'minReaderVersion': 2,
        },
        nodes: minimalNodes(),
      );
      expect(
        () => BoardCodec.decode(bytes),
        throwsA(
          isA<BoardFormatException>()
              .having((e) => e.error, 'error', BoardFormatError.needsNewerApp)
              .having((e) => e.requiredVersion, 'requiredVersion', 2),
        ),
      );
      expect(BoardCodec.peekManifest(bytes).formatVersion, 3);
    });

    test('an old file is migrated before decoding', () {
      final migrations = FormatMigrations({
        0: (nodes) => mapNodeObjects(nodes, (n) {
          if (n['kind'] == 'obsolete') return null;
          final out = Map<String, Object?>.of(n);
          final left = out.remove('left');
          if (left != null) out['x'] = left;
          return out;
        }),
      });
      final bytes = handMadeFile(
        manifest: {
          'format': 'board',
          'formatVersion': 0,
          'minReaderVersion': 0,
        },
        nodes: [
          ...minimalNodes(),
          {
            'id': 's1',
            'kind': 'shape',
            'parent': 'l1',
            'order': 'V',
            'left': 42,
          },
          {'id': 'o1', 'kind': 'obsolete', 'parent': 'l1', 'order': 'W'},
        ],
      );
      final file = BoardCodec.decode(bytes, migrations: migrations);
      expect(file.manifest.formatVersion, BoardCodec.formatVersion);
      final s1 = file.document.nodeAs<ShapeNode>(const NodeId('s1'))!;
      expect(s1.x, 42);
      expect(s1.props.has('left'), isFalse);
      expect(file.document.contains(const NodeId('o1')), isFalse);

      expect(
        () => BoardCodec.decode(bytes),
        throwsA(
          isA<BoardFormatException>().having(
            (e) => e.error,
            'error',
            BoardFormatError.corrupt,
          ),
        ),
      );
    });

    test('the migration runner chains steps in order', () {
      final log = <int>[];
      final m = FormatMigrations({
        0: (n) => [
          ...n,
          {'step': (log..add(0)).length},
        ],
        1: (n) => [
          ...n,
          {'step': (log..add(1)).length},
        ],
      });
      expect(m.canMigrate(0, 2), isTrue);
      expect(m.canMigrate(0, 3), isFalse);
      expect(m.run(const [], from: 0, to: 2), [
        {'step': 1},
        {'step': 2},
      ]);
      expect(log, [0, 1]);
      expect(() => m.run(const [], from: 1, to: 3), throwsStateError);
      expect(FormatMigrations.standard.steps, isEmpty);
    });
  });

  group('peekManifest', () {
    test('does not read document.json', () {
      final bytes = handMadeFile(
        manifest: {'format': 'board', 'formatVersion': 1, 'title': 'T'},
        includeDocument: false,
        extra: [
          ZipWriteEntry(
            'document.json',
            Uint8List.fromList(utf8.encode('{"nodes": [ this is not json')),
          ),
        ],
      );
      expect(BoardCodec.peekManifest(bytes).title, 'T');
      expect(
        () => BoardCodec.decode(bytes),
        throwsA(
          isA<BoardFormatException>().having(
            (e) => e.error,
            'error',
            BoardFormatError.corrupt,
          ),
        ),
      );
    });
  });

  group('assets', () {
    test('missing, damaged and unlisted asset entries', () {
      final good = pngAsset;
      final missingId = BoardCodec.assetId(Uint8List.fromList([1, 2, 3]));
      final wrong = Uint8List.fromList([9, 9, 9]);
      final wrongId = BoardCodec.assetId(Uint8List.fromList([8, 8, 8]));
      final bytes = handMadeFile(
        manifest: {
          'format': 'board',
          'formatVersion': 1,
          'assets': [
            {'id': good.id, 'mime': 'image/png', 'size': 300},
            {'id': missingId, 'mime': 'image/png', 'size': 3},
            {'id': wrongId, 'mime': 'image/png', 'size': 3},
            {'id': '../../etc/passwd', 'mime': 'image/png'},
          ],
        },
        nodes: minimalNodes(),
        extra: [
          ZipWriteEntry('assets/${good.id}', good.bytes, compress: false),
          ZipWriteEntry('assets/$wrongId', wrong),
          ZipWriteEntry('notes/readme.txt', Uint8List.fromList([65])),
        ],
      );
      final file = BoardCodec.decode(bytes);
      expect(file.assets.keys, [good.id]);
      expect(file.assets[good.id]!.bytes, good.bytes);
      expect(file.droppedAssets, [missingId, wrongId]);
    });

    test('encode refuses an asset whose id is not its hash', () {
      final bad = AssetBlob(
        id: 'a' * 64,
        mime: 'image/png',
        bytes: Uint8List.fromList([1]),
      );
      expect(
        () => BoardCodec.encode(
          sampleDocument(),
          assets: {bad.id: bad},
          modifiedAt: t0,
        ),
        throwsArgumentError,
      );
      expect(
        () => BoardCodec.encode(
          sampleDocument(),
          assets: {'b' * 64: pngAsset},
          modifiedAt: t0,
        ),
        throwsArgumentError,
      );
    });
  });

  test('skipped node entries are counted', () {
    final file = BoardCodec.decode(
      handMadeFile(
        nodes: [
          ...minimalNodes(),
          42,
          'text',
          {'id': 'bad id!', 'kind': 'shape'},
          {'id': 'ok', 'kind': ''},
        ],
      ),
    );
    expect(file.skippedNodes, 4);
    expect(file.document.pages, hasLength(1));
  });
}
