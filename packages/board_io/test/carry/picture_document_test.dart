import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/carry/picture_document.dart' show documentChunk;
import 'package:board_io/src/png_chunks.dart';
import 'package:test/test.dart';

import '../svg/support.dart';

const NodeId _p1 = NodeId('p1');
const NodeId _l1 = NodeId('l1');

Node _n(String id, String kind, Map<String, Object?> props) =>
    Node.decode(NodeId(id), kind, Props(props));

Document _withSecrets() => Document.fromNodes([
  _n('root', NodeKind.doc, {
    ...DocNode.createProps(title: 'Exam', profile: BoardProfile.diagram),
    K.data: {'teacher': 'root-secret'},
  }),
  _n('p1', NodeKind.page, {
    ...PageNode.createProps(order: 'V', name: 'Question 1'),
    K.recordings: [
      {'asset': 'a' * 64, 'ms': 1000},
    ],
  }),
  _n('p2', NodeKind.page, PageNode.createProps(order: 'W', name: 'Answers')),
  _n('l1', NodeKind.layer, LayerNode.createProps(parent: _p1, order: 'V')),
  _n(
    'l2',
    NodeKind.layer,
    LayerNode.createProps(parent: _p1, order: 'W', hidden: true),
  ),
  _n(
    'l3',
    NodeKind.layer,
    LayerNode.createProps(parent: const NodeId('p2'), order: 'V'),
  ),
  for (final (id, parent, hidden, text) in [
    ('box', 'l1', false, 'What is 6 × 7?'),
    ('answer', 'l1', true, 'hidden-answer'),
    ('note', 'l2', false, 'hidden-layer-note'),
    ('other', 'l3', false, 'other-page'),
  ])
    _n(
      id,
      NodeKind.shape,
      ShapeNode.createProps(
        parent: NodeId(parent),
        order: id == 'box' ? 'V' : 'X',
        x: id == 'answer' ? 300 : 0,
        w: 120,
        h: 60,
        hidden: hidden,
        text: RichText([TextRun(text)]),
      ),
    ),
  _n(
    'arrow',
    NodeKind.connector,
    ConnectorNode.createProps(
      parent: _l1,
      order: 'Y',
      from: const BoundEndpoint(NodeId('box')),
      to: const BoundEndpoint(NodeId('answer')),
    ),
  ),
]);

String _nodesOf(Uint8List board) => utf8.decode(
  BoardCodec.encodeNodeList(BoardCodec.decode(board).document.toNodeList()),
);

Map<NodeId, Node> _byId(Document d) => {for (final n in d.allNodes) n.id: n};

void main() {
  group('what a picture carries', () {
    test('the page as it is: every drawn node, equal to the original', () {
      final doc = goldenDocument();
      final scene = sceneOf(doc);
      final svg = SvgExporter.export(
        scene,
        _p1,
        assets: {pngAsset.id: pngAsset},
        carry: true,
      );
      final file = documentInPicture(utf8.encode(svg))!;
      final before = _byId(doc), after = _byId(file.document);
      final drawn = {
        for (final m in RegExp('data-id="([^"]+)"').allMatches(svg)) m[1]!,
      };
      expect(drawn, isNotEmpty);
      for (final id in drawn) {
        expect(after[NodeId(id)], before[NodeId(id)], reason: id);
      }
      expect(
        SvgExporter.export(sceneOf(file.document), _p1, assets: file.assets),
        SvgExporter.export(scene, _p1, assets: {pngAsset.id: pngAsset}),
      );
    });

    test('and nothing that is not in sight', () {
      final board = carriedPage(sceneOf(_withSecrets()), _p1)!;
      final nodes = _nodesOf(board);
      for (final s in [
        'Exam',
        'root-secret',
        'hidden-answer',
        'hidden-layer-note',
        'other-page',
        'Answers',
        K.recordings,
      ]) {
        expect(nodes, isNot(contains(s)), reason: s);
      }
      final manifest = BoardCodec.peekManifest(board);
      expect(manifest.title, isNull);
      expect(manifest.modifiedAt, DateTime.utc(2000));
      final doc = BoardCodec.decode(board).document;
      expect(doc.root.profile, BoardProfile.diagram);
      expect(doc.pages.single.name, 'Question 1');
    });

    test('an arrow to something hidden stays where it was drawn', () {
      final from = _withSecrets();
      final scene = sceneOf(from);
      final board = carriedPage(scene, _p1)!;
      final arrow =
          BoardCodec.decode(board).document.node(const NodeId('arrow'))!
              as ConnectorNode;
      expect(arrow.from, const BoundEndpoint(NodeId('box')));
      final to = arrow.to as FreeEndpoint;
      final was = scene.endpointPosition(const NodeId('arrow'), start: false);
      expect(to.point.x, closeTo(was.x, .01));
      expect(to.point.y, closeTo(was.y, .01));
    });

    test('of a sheet, what is on the paper', () {
      final doc = Document.fromNodes([
        _n('root', NodeKind.doc, DocNode.createProps()),
        _n(
          'p1',
          NodeKind.page,
          PageNode.createProps(order: 'V', paperSize: const Vec2(400, 500)),
        ),
        _n(
          'l1',
          NodeKind.layer,
          LayerNode.createProps(parent: _p1, order: 'V'),
        ),
        for (final (id, x) in [('on', 50.0), ('off', 900.0)])
          _n(
            id,
            NodeKind.shape,
            ShapeNode.createProps(
              parent: _l1,
              order: 'V$id',
              x: x,
              w: 80,
              h: 40,
            ),
          ),
      ]);
      final out = BoardCodec.decode(carriedPage(sceneOf(doc), _p1)!).document;
      expect(out.contains(const NodeId('on')), isTrue);
      expect(out.contains(const NodeId('off')), isFalse);
      expect(out.pages.single.paperSize, const Vec2(400, 500));
    });

    test('of a sheet over a PDF, the picture of its page and not the PDF', () {
      final pdf = AssetBlob.fromBytes(
        utf8.encode('%PDF-1.7 forty pages'),
        mime: 'application/pdf',
      );
      final doc = Document.fromNodes([
        _n('root', NodeKind.doc, DocNode.createProps()),
        _n(
          'p1',
          NodeKind.page,
          PageNode.createProps(
            order: 'V',
            paperSize: const Vec2(100, 100),
            paperAsset: pdf.id,
            paperAssetPage: 7,
          ),
        ),
        _n(
          'l1',
          NodeKind.layer,
          LayerNode.createProps(parent: _p1, order: 'V'),
        ),
        _n(
          'box',
          NodeKind.shape,
          ShapeNode.createProps(parent: _l1, order: 'V', w: 40, h: 40),
        ),
      ]);
      final scene = sceneOf(doc);
      final backdrops = {BackdropRef(pdf.id, 7): tinyPng};
      final board = carriedPage(
        scene,
        _p1,
        assets: {pdf.id: pdf},
        backdrops: backdrops,
      )!;
      final file = BoardCodec.decode(board);
      expect(file.assets.keys, [pngAsset.id]);
      expect(file.document.pages.single.paperAsset, pngAsset.id);
      expect(file.document.pages.single.paperAssetPage, 0);

      final svg = SvgExporter.export(
        scene,
        _p1,
        assets: {pdf.id: pdf},
        backdrops: backdrops,
        carry: true,
      );
      expect(base64.encode(tinyPng).allMatches(svg), hasLength(1));
      final again = documentInPicture(utf8.encode(svg))!;
      expect(again.assets[pngAsset.id]!.bytes, tinyPng);
      expect(again.document.pages.single.paperAsset, pngAsset.id);
    });

    test('of a sheet nobody wrote on, its paper', () {
      final doc = Document.fromNodes([
        _n('root', NodeKind.doc, DocNode.createProps()),
        _n(
          'p1',
          NodeKind.page,
          PageNode.createProps(
            order: 'V',
            paperSize: const Vec2(100, 100),
            paper: 'ruled',
          ),
        ),
        _n(
          'l1',
          NodeKind.layer,
          LayerNode.createProps(parent: _p1, order: 'V'),
        ),
      ]);
      final out = BoardCodec.decode(carriedPage(sceneOf(doc), _p1)!).document;
      expect(out.pages.single.paper, 'ruled');
      expect(out.contains(_l1), isTrue);
    });

    test('nothing for a canvas that shows nothing', () {
      final doc = Document.blank(ids: SequentialIdGenerator());
      final page = doc.pages.single.id;
      expect(carriedPage(sceneOf(doc), page), isNull);
      final svg = SvgExporter.export(sceneOf(doc), page, carry: true);
      expect(svg, isNot(contains('<metadata>')));
    });

    test('the same page gives the same bytes', () {
      expect(
        carriedPage(sceneOf(_withSecrets()), _p1),
        carriedPage(sceneOf(_withSecrets()), _p1),
      );
    });

    test('never part of a page', () {
      final scene = sceneOf(goldenDocument());
      expect(
        () => SvgExporter.export(
          scene,
          _p1,
          only: [const NodeId('sticky')],
          carry: true,
        ),
        throwsArgumentError,
      );
    });
  });

  group('a PNG', () {
    final board = carriedPage(sceneOf(_withSecrets()), _p1)!;

    test('keeps its own bytes and carries the document before its end', () {
      final png = pngWithDocument(tinyPng, board);
      final chunks = pngChunks(png).toList();
      expect(chunks.last.type, 'IEND');
      expect(chunks[chunks.length - 2].type, documentChunk);
      expect(
        [
          for (final c in chunks)
            if (c.type != documentChunk) (c.type, base64.encode(c.data)),
        ],
        [for (final c in pngChunks(tinyPng)) (c.type, base64.encode(c.data))],
      );
      expect(png.length, tinyPng.length + board.length + 12);
      expect(
        documentInPicture(png)!.document.contains(const NodeId('box')),
        isTrue,
      );
    });

    test('its chunk is one an editor that changes the picture must drop', () {
      bool upper(int i) => documentChunk[i] == documentChunk[i].toUpperCase();
      expect(
        [upper(0), upper(1), upper(2), upper(3)],
        [false, false, true, true],
      );
    });

    test('of another program carries none', () {
      expect(documentInPicture(tinyPng), isNull);
      expect(
        documentInPicture(
          File('test/fixtures/wrapped.drawio.png').readAsBytesSync(),
        ),
        isNull,
      );
    });

    test('damaged inside says so, cut short carries none', () {
      final bad = pngWithDocument(tinyPng, Uint8List.sublistView(board, 0, 90));
      expect(
        () => documentInPicture(bad),
        throwsA(isA<BoardFormatException>()),
      );
      final whole = pngWithDocument(tinyPng, board);
      for (var n = 0; n < whole.length; n += 7) {
        expect(
          () => documentInPicture(Uint8List.sublistView(whole, 0, n)),
          returnsNormally,
        );
      }
    });
  });

  group('an SVG', () {
    String svg() => SvgExporter.export(
      sceneOf(goldenDocument()),
      _p1,
      assets: {pngAsset.id: pngAsset},
      carry: true,
    );

    test('carries nothing unless asked', () {
      final plain = SvgExporter.export(sceneOf(goldenDocument()), _p1);
      expect(plain, isNot(contains('<metadata>')));
      expect(documentInPicture(utf8.encode(plain)), isNull);
    });

    test('does not hold a picture twice, and finds it again', () {
      final text = svg();
      final plain = SvgExporter.export(
        sceneOf(goldenDocument()),
        _p1,
        assets: {pngAsset.id: pngAsset},
      );
      final picture = base64.encode(tinyPng);
      expect(picture.allMatches(text).length, picture.allMatches(plain).length);
      final file = documentInPicture(utf8.encode(text))!;
      expect(file.assets[pngAsset.id]!.bytes, tinyPng);
      expect(file.assets[pngAsset.id]!.mime, 'image/png');
      expect(file.assets[pngAsset.id]!.name, isNull);
    });

    test('rewritten by another program still opens', () {
      final text = svg()
          .replaceAll('formea:document', 'ns0:document')
          .replaceAll('xmlns:formea', 'xmlns:ns0')
          .replaceFirst('<metadata>', '<metadata>\n  <title>x</title>\n  ')
          .replaceFirst('UEsDB', 'UEs\n   DB');
      expect(
        documentInPicture(
          utf8.encode(text),
        )!.document.contains(const NodeId('sticky')),
        isTrue,
      );
    });

    test('hostile or broken ones carry none or say so', () {
      for (final text in [
        '',
        '<svg',
        '<svg><document>nothing</document></svg>',
        '<html><svg/></html>',
        '<svg><metadata><document>UEsDB',
      ]) {
        expect(documentInPicture(utf8.encode(text)), isNull, reason: text);
      }
      expect(
        () => documentInPicture(
          utf8.encode('<svg><document>UEsDB*!</document></svg>'),
        ),
        throwsA(isA<BoardFormatException>()),
      );
    });
  });
}
