library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/container/canonical_json.dart';
import 'package:board_io/src/container/zip_writer.dart';

final DateTime t0 = DateTime.utc(2026, 12, 5, 17);

final DateTime t1 = DateTime.utc(2026, 12, 5, 17, 30);

final AssetBlob pngAsset = AssetBlob.fromBytes(
  Uint8List.fromList(List<int>.generate(300, (i) => (i * 7) & 0xFF)),
  mime: 'image/png',
  name: 'logo.png',
);

final AssetBlob svgAsset = AssetBlob.fromBytes(
  Uint8List.fromList(utf8.encode('<svg>${'<g/>' * 200}</svg>')),
  mime: 'image/svg+xml',
);

Node _n(String id, String kind, Map<String, Object?> props) =>
    Node.decode(NodeId(id), kind, Props(props));

Document sampleDocument() => Document.fromNodes([
  _n('root', NodeKind.doc, {K.title: 'Payment service', K.profile: 'diagram'}),
  _n('p1', NodeKind.page, {K.parent: 'root', K.order: 'V', K.name: 'One'}),
  _n('p2', NodeKind.page, {
    K.parent: 'root',
    K.order: 'W',
    K.name: 'Two',
    K.bg: '#FAFAFA',
  }),
  _n('l1', NodeKind.layer, {K.parent: 'p1', K.order: 'V'}),
  _n('l2', NodeKind.layer, {K.parent: 'p2', K.order: 'V'}),
  _n('g1', NodeKind.group, {K.parent: 'l1', K.order: 'V'}),
  _n(
    's1',
    NodeKind.shape,
    ShapeNode.createProps(
      parent: const NodeId('g1'),
      order: 'V',
      x: 10.5,
      y: 20,
      w: 120,
      h: 60,
      shape: 'flow.decision',
      fill: const SolidFill(ColorValue(0xFFFFFFFF)),
      text: RichText([
        const TextRun('Is it '),
        const TextRun('paid', bold: true),
        const TextRun('?\nyes \u{1F600} "quoted" \\ back'),
      ]),
      data: const {'owner': 'team-a'},
    ),
  ),
  _n('s2', NodeKind.shape, {
    ...ShapeNode.createProps(parent: const NodeId('l1'), order: 'W', x: 300),
    'futureKey': {
      'b': [1, 2.5, true, null],
      'a': 'x',
    },
  }),
  _n(
    'c1',
    NodeKind.connector,
    ConnectorNode.createProps(
      parent: const NodeId('l1'),
      order: 'X',
      from: const BoundEndpoint(NodeId('s1'), fallback: Vec2(70, 50)),
      to: const BoundEndpoint(
        NodeId('s2'),
        anchor: FixedAnchor(0, 0.5),
        fallback: Vec2(300, 50),
      ),
      route: RouteKind.elbow,
      points: const [Vec2(200, 50)],
    ),
  ),
  _n('i1', NodeKind.image, {
    K.parent: 'l2',
    K.order: 'V',
    K.asset: pngAsset.id,
    K.w: 64,
    K.h: 64,
  }),
  _n('k1', NodeKind.ink, {
    K.parent: 'l2',
    K.order: 'W',
    K.pts: [0, 0, 10, 10, 5, -3],
  }),
  _n('sc1', NodeKind.scene, {K.parent: 'p2', K.order: 'W'}),
  _n('u1', 'table', {
    K.parent: 'l2',
    K.order: 'X',
    'rows': [
      ['a', 'b'],
      ['c', 'd'],
    ],
  }),
]);

String canonical(Object? value, {List<String> leadingKeys = const []}) {
  final out = StringBuffer();
  writeCanonicalJson(out, value, leadingKeys: leadingKeys);
  return out.toString();
}

Uint8List handMadeFile({
  Object? manifest = const {'format': 'board', 'formatVersion': 1},
  Object? nodes = const <Object?>[],
  List<ZipWriteEntry> extra = const [],
  bool includeManifest = true,
  bool includeDocument = true,
}) => writeZip([
  if (includeManifest)
    ZipWriteEntry(
      'manifest.json',
      Uint8List.fromList(utf8.encode(jsonEncode(manifest))),
      compress: false,
    ),
  if (includeDocument)
    ZipWriteEntry(
      'document.json',
      Uint8List.fromList(utf8.encode(jsonEncode({'nodes': nodes}))),
    ),
  ...extra,
]);

List<Map<String, Object?>> minimalNodes() => [
  {'id': 'root', 'kind': 'doc'},
  {'id': 'p1', 'kind': 'page', 'parent': 'root', 'order': 'V'},
  {'id': 'l1', 'kind': 'layer', 'parent': 'p1', 'order': 'V'},
];
