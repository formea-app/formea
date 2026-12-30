library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

final class BenchCounts {
  const BenchCounts({
    required this.shapes,
    this.connectors = 0,
    this.ink = 0,
    this.images = 0,
  });

  factory BenchCounts.mixed(int total) {
    final connectors = (total * 0.2).round();
    final ink = (total * 0.08).round();
    final images = (total * 0.02).round();
    return BenchCounts(
      shapes: total - connectors - ink - images,
      connectors: connectors,
      ink: ink,
      images: images,
    );
  }

  final int shapes;

  final int connectors;

  final int ink;

  final int images;

  int get total => shapes + connectors + ink + images;
}

final class BenchBoard {
  BenchBoard._(
    this.document,
    this.page,
    this.layer,
    this.shapes,
    this.connectors,
    this.area,
  );

  final Document document;

  final NodeId page;

  final NodeId layer;

  final List<NodeId> shapes;

  final List<NodeId> connectors;

  final Rect2 area;
}

const List<String> benchShapeIds = [
  'basic.rect',
  'basic.ellipse',
  'basic.diamond',
  'basic.cylinder',
  'basic.hexagon',
  'basic.cloud',
  'flow.decision',
  'flow.database',
  'note.sticky',
  'uml.class',
  'uml.actor',
  'net.router',
  'net.cloud',
];

BenchBoard generateBoard({
  required int seed,
  required BenchCounts counts,
  required ShapeRegistry registry,
  List<String> shapeIds = benchShapeIds,
}) {
  final rnd = math.Random(seed);
  final doc = Document.blank(ids: SequentialIdGenerator(prefix: 'b$seed'));
  final page = doc.pages.first.id;
  final layer = doc.childrenOf(page).first.id;
  final ids = [
    for (final id in shapeIds)
      if (registry.has(id)) id,
  ];
  if (ids.isEmpty) ids.add(ShapeNode.defaultShape);

  const cell = 140.0;
  final boxed = counts.shapes + counts.ink + counts.images;
  final columns = math.max(1, math.sqrt(boxed).ceil());
  final orders = FractionalIndex.nBetween(null, null, counts.total);
  var next = 0;
  final ops = <Op>[];
  final shapes = <NodeId>[];
  final connectors = <NodeId>[];

  NodeId create(String kind, Map<String, Object?> props) {
    final id = NodeId('n$next');
    ops.add(
      CreateOp(
        id,
        kind,
        Props({...props, K.parent: layer.value, K.order: orders[next]}),
      ),
    );
    next++;
    return id;
  }

  ColorValue colour() => ColorValue(0xFF000000 | rnd.nextInt(0xFFFFFF));

  final kinds = [
    for (var i = 0; i < counts.shapes; i++) NodeKind.shape,
    for (var i = 0; i < counts.ink; i++) NodeKind.ink,
    for (var i = 0; i < counts.images; i++) NodeKind.image,
  ]..shuffle(rnd);
  for (var i = 0; i < kinds.length; i++) {
    final x = (i % columns) * cell + rnd.nextDouble() * 20;
    final y = (i ~/ columns) * cell + rnd.nextDouble() * 20;
    switch (kinds[i]) {
      case NodeKind.shape:
        shapes.add(
          create(
            NodeKind.shape,
            ShapeNode.createProps(
              x: x,
              y: y,
              w: 80 + rnd.nextDouble() * 40,
              h: 50 + rnd.nextDouble() * 30,
              rotation: rnd.nextInt(10) == 0 ? rnd.nextDouble() * 90 : 0,
              shape: ids[rnd.nextInt(ids.length)],
              fill: SolidFill(colour()),
              shadow: rnd.nextInt(8) == 0,
              text: rnd.nextInt(3) == 0
                  ? RichText.plain('Node $i')
                  : RichText.empty,
            ),
          ),
        );
      case NodeKind.ink:
        final samples = [
          for (var k = 0; k < 24; k++)
            InkSample(
              k * 4.0,
              30 + 20 * math.sin(k / 3 + rnd.nextDouble()),
              pressure: 0.5 + rnd.nextDouble() / 2,
            ),
        ];
        create(
          NodeKind.ink,
          InkNode.createProps(
            x: x,
            y: y,
            w: 100,
            h: 60,
            size: 3,
            color: colour(),
            samples: samples,
          ),
        );
      default:
        create(
          NodeKind.image,
          ImageNode.createProps(x: x, y: y, w: 100, h: 70),
        );
    }
  }
  for (var i = 0; i < counts.connectors && shapes.length > 1; i++) {
    final a = rnd.nextInt(shapes.length);
    final b =
        (a + 1 + rnd.nextInt(math.min(columns + 1, shapes.length - 1))) %
        shapes.length;
    connectors.add(
      create(
        NodeKind.connector,
        ConnectorNode.createProps(
          from: BoundEndpoint(shapes[a]),
          to: BoundEndpoint(shapes[b == a ? (a + 1) % shapes.length : b]),
          text: rnd.nextInt(5) == 0 ? RichText.plain('label') : RichText.empty,
        ),
      ),
    );
  }
  doc.apply(Transaction(ops, label: 'generate'));
  final rows = (kinds.length / columns).ceil();
  return BenchBoard._(
    doc,
    page,
    layer,
    shapes,
    connectors,
    Rect2.fromLTWH(0, 0, columns * cell, math.max(1, rows) * cell),
  );
}
