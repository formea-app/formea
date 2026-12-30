library;

import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/pdf/pdf_output.dart';
import 'package:board_shapes/board_shapes.dart';

final ShapeDef turnedShape = CustomShapeDef(
  id: 'test.lane',
  name: 'Lane',
  builder: (c) => ShapeGeometry(
    outline: PathData.rect(Rect2.fromLTWH(0, 0, c.w, c.h)),
    textBox: Rect2.fromLTWH(0, 0, c.w < 30 ? c.w : 30, c.h),
    textTurns: 3,
  ),
);

final ShapeDef stencilShape = CustomShapeDef(
  id: 'test.stencil',
  name: 'Stencil',
  builder: (c) {
    final ring = PathBuilder()
      ..addEllipse(Rect2.fromLTWH(0, 0, c.w, c.h))
      ..addEllipse(Rect2.fromLTWH(c.w / 4, c.h / 4, c.w / 2, c.h / 2));
    return ShapeGeometry(
      outline: PathData.rect(Rect2.fromLTWH(0, 0, c.w, c.h)),
      textBox: Rect2.fromLTWH(0, c.h, c.w, 20),
      outlinePaint: OutlinePaint.none,
      details: [
        ShapeDetail.art(
          ring.toPath(),
          evenOdd: true,
          fill: ArtLinearGradient(
            from: Vec2.zero,
            to: Vec2(c.w, c.h),
            stops: const [0, 0.6, 1],
            colors: const [
              ColorValue(0xFF0B57D0),
              ColorValue(0xFF34A853),
              ColorValue(0xCCFBBC04),
            ],
          ),
          stroke: ArtRadialGradient(
            center: Vec2(c.w / 2, c.h / 2),
            radius: c.w / 2,
            stops: const [0, 1],
            colors: const [ColorValue(0xFFEA4335), ColorValue(0xFF202124)],
          ),
          strokeWidth: 2,
        ),
        ShapeDetail.art(
          PathData.rect(Rect2.fromLTWH(c.w * 0.4, 0, c.w * 0.2, c.h)),
          fill: const ArtColor(ColorValue(0xFF9334E6)),
          stroke: const ArtColor(ColorValue(0xFF000000)),
          opacity: 0.5,
        ),
      ],
    );
  },
);

MapShapeRegistry testShapes() => StandardShapes.registry()
  ..addLibrary(
    ShapeLibrary(id: 'test', name: 'Test', shapes: [turnedShape, stencilShape]),
  );

SceneGeometry sceneOf(Document doc) => SceneGeometry(
  doc,
  testShapes(),
  textMeasurer: const FakeTextMeasurer(),
  router: const StandardConnectorRouter(),
);

final Uint8List tinyPng = _png(2, 2, [
  255,
  0,
  0,
  255,
  0,
  255,
  0,
  255,
  0,
  0,
  255,
  255,
  255,
  255,
  255,
  128,
]);

final AssetBlob pngAsset = AssetBlob.fromBytes(
  tinyPng,
  mime: 'image/png',
  name: 'secret-file-name.png',
);

Uint8List _png(int w, int h, List<int> rgba) {
  final raw = <int>[];
  for (var y = 0; y < h; y++) {
    raw
      ..add(0)
      ..addAll(rgba.sublist(y * w * 4, (y + 1) * w * 4));
  }
  final out = BytesBuilder()
    ..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  void chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    out
      ..add(_u32(data.length))
      ..add(body)
      ..add(_u32(getCrc32(body)));
  }

  chunk('IHDR', [..._u32(w), ..._u32(h), 8, 6, 0, 0, 0]);
  chunk('IDAT', zlibDeflate(raw));
  chunk('IEND', const []);
  return out.toBytes();
}

List<int> _u32(int v) => [
  (v >> 24) & 0xFF,
  (v >> 16) & 0xFF,
  (v >> 8) & 0xFF,
  v & 0xFF,
];

Node _n(String id, String kind, Map<String, Object?> props) =>
    Node.decode(NodeId(id), kind, Props(props));

const NodeId _l1 = NodeId('l1');

String _order(int i) => 'a${i.toRadixString(36).padLeft(3, '0')}V';

const NodeId threeShapesPage = NodeId('p1');

Document threeShapes() {
  const labels = ['Browser', 'Web server', 'Database'];
  const words = ['HTTPS', 'SQL'];
  return Document.fromNodes([
    _n('root', NodeKind.doc, const {}),
    _n('p1', NodeKind.page, PageNode.createProps(order: 'V')),
    _n(
      'l1',
      NodeKind.layer,
      LayerNode.createProps(parent: threeShapesPage, order: 'V'),
    ),
    for (final (i, label) in labels.indexed)
      _n(
        'n$i',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: _order(i),
          x: 220.0 * i,
          y: 0,
          w: 120,
          h: 64,
          shape: 'basic.roundRect',
          text: RichText([TextRun(label)]),
        ),
      ),
    for (final (i, word) in words.indexed)
      _n(
        'c$i',
        NodeKind.connector,
        ConnectorNode.createProps(
          parent: _l1,
          order: _order(10 + i),
          from: BoundEndpoint(NodeId('n$i')),
          to: BoundEndpoint(NodeId('n${i + 1}')),
          text: RichText([TextRun(word)]),
        ),
      ),
  ]);
}

Document goldenDocument() {
  var i = 0;
  String o() => _order(i++);
  final nodes = <Node>[
    _n('root', NodeKind.doc, {K.title: 'Confidential plan'}),
    _n(
      'p1',
      NodeKind.page,
      PageNode.createProps(
        order: 'V',
        name: 'Main',
        background: const ColorValue(0xFFFAFAF7),
      ),
    ),
    _n(
      'l1',
      NodeKind.layer,
      LayerNode.createProps(parent: const NodeId('p1'), order: 'V'),
    ),
    _n(
      'l2',
      NodeKind.layer,
      LayerNode.createProps(
        parent: const NodeId('p1'),
        order: 'W',
        hidden: true,
      ),
    ),
  ];

  final libs = StandardShapes.libraries;
  for (var k = 0; k < libs.length; k++) {
    final def = libs[k].shapes.first;
    nodes.add(
      _n(
        'lib${libs[k].id}',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: o(),
          x: 20 + k * 140.0,
          y: 20,
          w: 120,
          h: 80,
          shape: def.id,
          fill: const SolidFill(ColorValue(0xFFE8F0FE)),
          stroke: const StrokeSpec(color: ColorValue(0xFF1A73E8), width: 2),
          shadow: k.isEven,
          text: RichText([TextRun(libs[k].name)]),
          name: 'Secret name ${libs[k].id}',
          data: const {'owner': 'secret-owner'},
          link: k == 0 ? 'https://example.com/secret' : null,
        ),
      ),
    );
  }

  nodes
    ..add(
      _n(
        'sticky',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: o(),
          x: 20,
          y: 140,
          w: 140,
          h: 100,
          shape: 'note.sticky',
          fill: const SolidFill(ColorValue(0xFFFFF59D)),
          text: RichText([
            const TextRun('A sticky note whose text is long enough to wrap '),
            const TextRun('and be clipped', bold: true, underline: true),
            const TextRun(' at the bottom edge of the note, '),
            const TextRun('struck', strike: true, italic: true),
            const TextRun(' and <escaped> & "quoted".'),
          ]),
        ),
      ),
    )
    ..add(
      _n(
        'turned',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: o(),
          x: 180,
          y: 140,
          w: 200,
          h: 100,
          shape: 'test.lane',
          stroke: const StrokeSpec(dash: Dash.dashed),
          text: RichText([const TextRun('Lane title')]),
        ),
      ),
    )
    ..add(
      _n(
        'rotated',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: o(),
          x: 400,
          y: 150,
          w: 120,
          h: 60,
          rotation: 30,
          opacity: 0.6,
          shape: 'flow.decision',
          fill: const SolidFill(ColorValue(0xFFFCE8E6)),
          stroke: const StrokeSpec(dash: Dash.dashDot, width: 2),
          text: RichText([const TextRun('Rotated')]),
          textStyle: const TextStyleSpec(color: ColorValue(0xFFB3261E)),
        ),
      ),
    )
    ..add(
      _n(
        'flipped',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: o(),
          x: 540,
          y: 150,
          w: 120,
          h: 60,
          flipH: true,
          flipV: true,
          shape: 'basic.triangle',
          stroke: const StrokeSpec(dash: Dash.dotted, width: 3),
          text: RichText([const TextRun('Flipped')]),
          textAlign: HAlign.left,
        ),
      ),
    )
    ..add(
      _n(
        'stencil',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: o(),
          x: 680,
          y: 140,
          w: 80,
          h: 80,
          shape: 'test.stencil',
          text: RichText([const TextRun('Stencil')]),
        ),
      ),
    )
    ..add(
      _n(
        'unregistered',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: o(),
          x: 780,
          y: 140,
          w: 100,
          h: 60,
          shape: 'vendor.missing',
          text: RichText([const TextRun('Pack not installed')]),
        ),
      ),
    )
    ..add(
      _n('table', 'table', {
        K.parent: 'l1',
        K.order: o(),
        K.x: 900,
        K.y: 140,
        K.w: 80,
        K.h: 50,
      }),
    );

  for (var k = 0; k < Marker.values.length; k++) {
    final m = Marker.values[k];
    final y = 280 + k * 24.0;
    nodes.add(
      _n(
        'marker${m.id}',
        NodeKind.connector,
        ConnectorNode.createProps(
          parent: _l1,
          order: o(),
          from: FreeEndpoint(Vec2(20, y)),
          to: FreeEndpoint(Vec2(180, y)),
          startMarker: k.isOdd ? m : Marker.none,
          endMarker: m,
          stroke: StrokeSpec(width: k.isEven ? 1.5 : 3),
        ),
      ),
    );
  }

  nodes
    ..add(
      _n(
        'from',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: o(),
          x: 240,
          y: 280,
          w: 60,
          h: 40,
        ),
      ),
    )
    ..add(
      _n(
        'to',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: o(),
          x: 420,
          y: 400,
          w: 60,
          h: 40,
        ),
      ),
    );
  for (var k = 0; k < Dash.values.length; k++) {
    final d = Dash.values[k];
    nodes.add(
      _n(
        'dash${d.id}',
        NodeKind.connector,
        ConnectorNode.createProps(
          parent: _l1,
          order: o(),
          from: const BoundEndpoint(NodeId('from'), fallback: Vec2(270, 300)),
          to: const BoundEndpoint(NodeId('to'), fallback: Vec2(450, 420)),
          route: RouteKind.values[k % RouteKind.values.length],
          points: [Vec2(330 + k * 20.0, 300 + k * 30.0)],
          stroke: StrokeSpec(
            dash: d,
            color: const ColorValue(0xFF5F6368),
            width: 1 + k * 0.5,
          ),
          text: k == 0 ? RichText([const TextRun('yes')]) : RichText.empty,
          textStart: k == 1 ? RichText([const TextRun('1')]) : RichText.empty,
          textEnd: k == 1 ? RichText([const TextRun('*')]) : RichText.empty,
          corner: k == 2 ? 8 : 0,
        ),
      ),
    );
  }

  for (var k = 0; k < InkBrush.values.length; k++) {
    final b = InkBrush.values[k];
    nodes.add(
      _n(
        'ink${b.id}',
        NodeKind.ink,
        InkNode.createProps(
          parent: _l1,
          order: o(),
          x: 520 + k * 70.0,
          y: 280,
          w: 60,
          h: 60,
          bw: 100,
          bh: 100,
          brush: b,
          color: const ColorValue(0xFF188038),
          size: b == InkBrush.highlighter ? 14 : 4,
          samples: [
            for (var s = 0; s <= 10; s++)
              InkSample(
                s * 10.0,
                50 + (s.isEven ? -30 : 30),
                pressure: 0.3 + s / 20,
              ),
          ],
        ),
      ),
    );
  }

  nodes
    ..add(
      _n(
        'image',
        NodeKind.image,
        ImageNode.createProps(
          parent: _l1,
          order: o(),
          x: 520,
          y: 380,
          w: 80,
          h: 60,
          asset: pngAsset.id,
          alt: 'Secret alt text',
          corner: 8,
          rotation: 10,
        ),
      ),
    )
    ..add(
      _n(
        'imageCropped',
        NodeKind.image,
        ImageNode.createProps(
          parent: _l1,
          order: o(),
          x: 620,
          y: 380,
          w: 60,
          h: 60,
          asset: pngAsset.id,
          crop: const Rect2.fromLTWH(0.5, 0, 0.5, 1),
          opacity: 0.5,
        ),
      ),
    )
    ..add(
      _n(
        'imageMissing',
        NodeKind.image,
        ImageNode.createProps(
          parent: _l1,
          order: o(),
          x: 700,
          y: 380,
          w: 60,
          h: 60,
          asset: 'absent',
        ),
      ),
    )
    ..add(
      _n(
        'hiddenShape',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: _l1,
          order: o(),
          x: 20,
          y: 460,
          hidden: true,
          text: RichText([const TextRun('Hidden node')]),
        ),
      ),
    )
    ..add(
      _n(
        'onHiddenLayer',
        NodeKind.shape,
        ShapeNode.createProps(
          parent: const NodeId('l2'),
          order: 'V',
          x: 140,
          y: 460,
          text: RichText([const TextRun('Hidden layer')]),
        ),
      ),
    );
  return Document.fromNodes(nodes);
}

Map<String, AssetBlob> get goldenAssets => {pngAsset.id: pngAsset};

Document everyShapeDocument() {
  final nodes = <Node>[
    _n('root', NodeKind.doc, const {}),
    _n('p1', NodeKind.page, PageNode.createProps(order: 'V')),
    _n(
      'l1',
      NodeKind.layer,
      LayerNode.createProps(parent: const NodeId('p1'), order: 'V'),
    ),
  ];
  var i = 0;
  for (final lib in StandardShapes.libraries) {
    for (final def in lib.shapes) {
      nodes.add(
        _n(
          's$i',
          NodeKind.shape,
          ShapeNode.createProps(
            parent: _l1,
            order: _order(i),
            x: (i % 12) * 130.0,
            y: (i ~/ 12) * 110.0,
            w: def.defaultWidth,
            h: def.defaultHeight,
            shape: def.id,
            fill: const SolidFill(ColorValue(0xFFFFFFFF)),
            text: RichText([TextRun(def.name)]),
          ),
        ),
      );
      i++;
    }
  }
  return Document.fromNodes(nodes);
}

Document threePageDocument() => Document.fromNodes([
  _n('root', NodeKind.doc, const {}),
  for (final (k, id) in ['p1', 'p2', 'p3'].indexed) ...[
    _n(
      id,
      NodeKind.page,
      PageNode.createProps(order: _order(k), hidden: id == 'p2'),
    ),
    _n(
      'l$id',
      NodeKind.layer,
      LayerNode.createProps(parent: NodeId(id), order: 'V'),
    ),
    _n(
      's$id',
      NodeKind.shape,
      ShapeNode.createProps(
        parent: NodeId('l$id'),
        order: 'V',
        w: 100 + k * 50.0,
        h: 60,
        text: RichText([TextRun('Page $id')]),
      ),
    ),
  ],
]);
