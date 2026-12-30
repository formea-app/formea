import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_app/session/renderer.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';

final class TestPage {
  const TestPage({
    required this.size,
    required this.box,
    required this.fill,
    required this.text,
    required this.textBox,
  });

  final Vec2 size;

  final Rect2 box;

  final ColorValue fill;

  final String text;

  final Rect2 textBox;
}

const List<TestPage> testPages = [
  TestPage(
    size: Vec2(595.28, 841.89),
    box: Rect2.fromLTWH(60, 80, 220, 160),
    fill: ColorValue(0xFFE53935),
    text: 'Lecture 3: forces and motion',
    textBox: Rect2.fromLTWH(60, 270, 420, 32),
  ),
  TestPage(
    size: Vec2(792, 612),
    box: Rect2.fromLTWH(420, 300, 300, 200),
    fill: ColorValue(0xFF1E88E5),
    text: 'Worked example',
    textBox: Rect2.fromLTWH(60, 60, 360, 32),
  ),
  TestPage(
    size: Vec2(288, 216),
    box: Rect2.fromLTWH(24, 24, 120, 90),
    fill: ColorValue(0xFF43A047),
    text: 'Summary',
    textBox: Rect2.fromLTWH(24, 150, 200, 28),
  ),
];

const ColorValue inkColour = ColorValue(0xFF14287A);

const ColorValue stickyColour = ColorValue(0xFFFFE066);

const List<Vec2> zigzag = [
  Vec2(70, 190),
  Vec2(110, 228),
  Vec2(150, 190),
  Vec2(190, 228),
  Vec2(230, 190),
  Vec2(270, 228),
];

const Rect2 stickyBox = Rect2.fromLTWH(330, 470, 200, 150);

Future<Uint8List> buildTestPdf() async {
  final ids = SequentialIdGenerator(prefix: 'f');
  Node node(NodeId id, String kind, Map<String, Object?> props) =>
      Node.decode(id, kind, Props(props));
  final nodes = <Node>[
    node(NodeId.root, NodeKind.doc, DocNode.createProps(title: 'Test PDF')),
  ];
  String? order;
  for (final p in testPages) {
    order = FractionalIndex.between(order, null);
    final page = ids.next();
    final layer = ids.next();
    nodes
      ..add(
        node(
          page,
          NodeKind.page,
          PageNode.createProps(order: order, paperSize: p.size),
        ),
      )
      ..add(
        node(
          layer,
          NodeKind.layer,
          LayerNode.createProps(parent: page, order: 'V', name: 'Layer 1'),
        ),
      )
      ..add(
        node(
          ids.next(),
          NodeKind.shape,
          ShapeNode.createProps(
            parent: layer,
            order: 'V',
            x: p.box.left,
            y: p.box.top,
            w: p.box.width,
            h: p.box.height,
            shape: 'basic.rect',
            fill: SolidFill(p.fill),
            stroke: StrokeSpec.none,
          ),
        ),
      )
      ..add(
        node(
          ids.next(),
          NodeKind.shape,
          ShapeNode.createProps(
            parent: layer,
            order: 'W',
            x: p.textBox.left,
            y: p.textBox.top,
            w: p.textBox.width,
            h: p.textBox.height,
            shape: 'basic.text',
            stroke: StrokeSpec.none,
            text: RichText.plain(p.text),
            textStyle: const TextStyleSpec(fontSize: 20),
            textAlign: HAlign.left,
          ),
        ),
      );
  }
  final scene = SceneGeometry(
    Document.fromNodes(nodes),
    StandardShapes.registry(),
    textMeasurer: FlutterTextMeasurer(),
    router: const StandardConnectorRouter(),
  );
  try {
    return await PdfExporter.export(
      scene,
      fonts: await FlutterDocumentRenderer().fonts(),
    );
  } finally {
    scene.dispose();
  }
}

List<Op> annotations(Document document, NodeId layer) {
  final underline = [
    for (var x = 60.0; x <= 400; x += 4) Vec2(x, 314 + 4 * math.sin(x / 9)),
  ];
  final first = document.orderAtEnd(layer);
  final second = FractionalIndex.between(first, null);
  final third = FractionalIndex.between(second, null);
  return [
    _stroke(const NodeId('ink1'), layer, first, _dense(zigzag), 10),
    _stroke(const NodeId('ink2'), layer, second, underline, 4),
    CreateOp(
      const NodeId('sticky1'),
      NodeKind.shape,
      Props(
        ShapeNode.createProps(
          parent: layer,
          order: third,
          x: stickyBox.left,
          y: stickyBox.top,
          w: stickyBox.width,
          h: stickyBox.height,
          shape: 'note.sticky',
          fill: const SolidFill(stickyColour),
          text: RichText.plain('Ask about eq. 3'),
          textStyle: const TextStyleSpec(fontSize: 16),
        ),
      ),
    ),
  ];
}

List<Vec2> _dense(List<Vec2> vertices) => [
  for (var i = 0; i + 1 < vertices.length; i++)
    for (var t = 0.0; t < 1; t += 2 / (vertices[i + 1] - vertices[i]).length)
      vertices[i] + (vertices[i + 1] - vertices[i]) * t,
  vertices.last,
];

CreateOp _stroke(
  NodeId id,
  NodeId layer,
  String order,
  List<Vec2> points,
  double size,
) {
  final r = Rect2.fromPoints(points);
  return CreateOp(
    id,
    NodeKind.ink,
    Props(
      InkNode.createProps(
        parent: layer,
        order: order,
        x: r.left,
        y: r.top,
        w: math.max(r.width, 1),
        h: math.max(r.height, 1),
        color: inkColour,
        size: size,
        samples: [for (final p in points) InkSample(p.x - r.left, p.y - r.top)],
      ),
    ),
  );
}

final class Pixels {
  Pixels._(this.width, this.height, this._rgba);

  static Future<Pixels> of(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    return Pixels._(image.width, image.height, data!.buffer.asUint8List());
  }

  final int width, height;

  final Uint8List _rgba;

  ColorValue at(num x, num y) {
    final px = x.floor().clamp(0, width - 1);
    final py = y.floor().clamp(0, height - 1);
    final i = (py * width + px) * 4;
    return ColorValue.rgb(_rgba[i], _rgba[i + 1], _rgba[i + 2]);
  }

  int darkIn(Rect2 r) {
    var n = 0;
    for (var y = r.top.floor(); y < r.bottom.ceil(); y++) {
      for (var x = r.left.floor(); x < r.right.ceil(); x++) {
        final c = at(x, y);
        if (c.red + c.green + c.blue < 3 * 110) n++;
      }
    }
    return n;
  }
}

bool near(ColorValue a, ColorValue b, [int tolerance = 10]) =>
    (a.red - b.red).abs() <= tolerance &&
    (a.green - b.green).abs() <= tolerance &&
    (a.blue - b.blue).abs() <= tolerance;
