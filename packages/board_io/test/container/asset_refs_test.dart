import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

final AssetBlob pdfAsset = AssetBlob.fromBytes(
  Uint8List.fromList(utf8.encode('%PDF-1.7\n${'x' * 500}\n%%EOF\n')),
  mime: 'application/pdf',
  name: 'slides.pdf',
);

final AssetBlob strayAsset = AssetBlob.fromBytes(
  Uint8List.fromList([1, 2, 3, 4]),
  mime: 'image/png',
);

Node _n(String id, String kind, Map<String, Object?> props) =>
    Node.decode(NodeId(id), kind, Props(props));

Document notebookWithBackdrop() => Document.fromNodes([
  _n('root', NodeKind.doc, {K.title: 'Slides', K.profile: 'notebook'}),
  _n('p1', NodeKind.page, {
    ...PageNode.createProps(
      order: 'V',
      paperSize: const Vec2(595.28, 841.89),
      paperAsset: pdfAsset.id,
    ),
  }),
  _n('p2', NodeKind.page, {
    ...PageNode.createProps(
      order: 'W',
      paperSize: const Vec2(842, 595),
      paperAsset: pdfAsset.id,
      paperAssetPage: 1,
    ),
  }),
  _n('l1', NodeKind.layer, {K.parent: 'p1', K.order: 'V'}),
  _n('l2', NodeKind.layer, {K.parent: 'p2', K.order: 'V'}),
  _n('i1', NodeKind.image, {
    K.parent: 'l2',
    K.order: 'V',
    K.asset: pngAsset.id,
    K.w: 64,
    K.h: 64,
  }),
]);

final AssetBlob soundAsset = AssetBlob.fromBytes(
  Uint8List.fromList(List<int>.generate(300, (i) => i % 251)),
  mime: 'audio/mp4',
);

void main() {
  test('the sound of a page recording is the document\'s too', () {
    final doc = notebookWithBackdrop()
      ..apply(
        Transaction([
          UpdateOp(const NodeId('p1'), {
            K.recordings: [
              {'asset': soundAsset.id, 'ms': 900, 'at': 5},
            ],
          }),
        ]),
      );
    expect(referencedAssetIds(doc), contains(soundAsset.id));
    final bytes = BoardCodec.encode(
      doc,
      assets: usedAssetBlobs(doc, {
        for (final a in [pdfAsset, pngAsset, soundAsset, strayAsset]) a.id: a,
      }),
      modifiedAt: DateTime.utc(2026, 5, 1),
    );
    final back = BoardCodec.decode(bytes);
    expect(back.assets[soundAsset.id]?.mime, 'audio/mp4');
    expect(back.assets[soundAsset.id]?.bytes, soundAsset.bytes);
    expect(back.document.pages.first.recordings.single.durationMs, 900);
  });

  test('a page backdrop counts like an image node', () {
    final doc = notebookWithBackdrop();
    expect(referencedAssetIds(doc), [pdfAsset.id, pngAsset.id]..sort());
    final used = usedAssetBlobs(doc, {
      pdfAsset.id: pdfAsset,
      pngAsset.id: pngAsset,
      strayAsset.id: strayAsset,
    });
    expect(used.keys.toSet(), {pdfAsset.id, pngAsset.id});
  });

  test('ids that are not content hashes and missing blobs are skipped', () {
    final doc = Document.fromNodes([
      _n('root', NodeKind.doc, const {}),
      _n('p1', NodeKind.page, {
        ...PageNode.createProps(
          order: 'V',
          paperSize: const Vec2(100, 100),
          paperAsset: 'not-a-hash',
        ),
      }),
      _n('p2', NodeKind.page, {
        ...PageNode.createProps(
          order: 'W',
          paperSize: const Vec2(100, 100),
          paperAsset: pdfAsset.id,
        ),
      }),
    ]);
    expect(referencedAssetIds(doc), [pdfAsset.id]);
    expect(usedAssetBlobs(doc, const {}), isEmpty);
  });

  test('a PDF backdrop survives encode and decode, stored as is', () {
    final doc = notebookWithBackdrop();
    final bytes = BoardCodec.encode(
      doc,
      assets: usedAssetBlobs(doc, {
        pdfAsset.id: pdfAsset,
        pngAsset.id: pngAsset,
        strayAsset.id: strayAsset,
      }),
      modifiedAt: t1,
      createdAt: t0,
      generator: 'boards-test 1.0',
    );
    final file = BoardCodec.decode(bytes);
    expect(file.document.toNodeList(), doc.toNodeList());
    expect(file.assets, {pdfAsset.id: pdfAsset, pngAsset.id: pngAsset});
    expect(file.droppedAssets, isEmpty);
    expect(
      file.manifest.assets.firstWhere((a) => a.id == pdfAsset.id),
      AssetInfo(
        id: pdfAsset.id,
        mime: 'application/pdf',
        size: pdfAsset.bytes.length,
        name: 'slides.pdf',
      ),
    );
    final page = file.document.node(const NodeId('p2'))! as PageNode;
    expect(page.paperAsset, pdfAsset.id);
    expect(page.paperAssetPage, 1);

    final dir = ZipDirectory.parse(
      bytes,
      maxEntries: 100,
      maxTotalSize: 1 << 30,
    );
    final entry = dir.entries['assets/${pdfAsset.id}']!;
    expect(entry.compressedSize, pdfAsset.bytes.length);
    expect(BoardCodec.storedMimeTypes, contains('application/pdf'));
  });
}
