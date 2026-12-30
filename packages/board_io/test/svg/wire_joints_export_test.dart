library;

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/svg/draw_ops.dart';
import 'package:board_io/src/svg/draw_page.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const _wires = [NodeId('w1'), NodeId('w2')];

SceneGeometry _circuit() {
  final doc = Document.blank(ids: SequentialIdGenerator());
  final layer = doc.childrenOf(doc.pages.single.id).first.id;
  Map<String, Object?> symbol(String id, double x, double y) => {
    K.parent: layer.value,
    K.order: 'V',
    K.shape: id,
    K.x: x,
    K.y: y,
    K.w: 60,
    K.h: 32,
  };
  Map<String, Object?> wire(String to) => {
    K.parent: layer.value,
    K.order: 'W',
    K.route: 'elbow',
    K.endMarker: 'none',
    K.from: const BoundEndpoint(
      NodeId('v'),
      anchor: FixedAnchor(1, 0.5),
      fallback: Vec2.zero,
    ).toJson(),
    K.to: BoundEndpoint(
      NodeId(to),
      anchor: const FixedAnchor(0, 0.5),
      fallback: Vec2.zero,
    ).toJson(),
  };
  doc.apply(
    Transaction([
      for (final (id, x, y) in [
        ('v', 0.0, 100.0),
        ('r1', 200.0, 0.0),
        ('r2', 200.0, 200.0),
      ])
        CreateOp(
          NodeId(id),
          NodeKind.shape,
          Props(symbol('elec.resistor', x, y)),
        ),
      CreateOp(_wires[0], NodeKind.connector, Props(wire('r1'))),
      CreateOp(_wires[1], NodeKind.connector, Props(wire('r2'))),
    ]),
  );
  return SceneGeometry(
    doc,
    StandardShapes.registry(),
    textMeasurer: const FakeTextMeasurer(),
    router: const StandardConnectorRouter(),
  );
}

Iterable<FillOp> _dots(DrawPage page) => [
  for (final n in page.nodes)
    if (n.node is ConnectorNode) ...n.ops.whereType<FillOp>(),
];

void main() {
  test('a page draws a dot where the circuit branches', () {
    final scene = _circuit();
    final page = scene.document.pages.single.id;
    final joint = scene.wireJoints(page).single;
    final dot = _dots(buildDrawPage(scene, ExportRegion(page))).single;
    expect(dot.bounds.center.distanceTo(joint.position), lessThan(0.01));
    expect(dot.bounds.width, closeTo(2 * joint.radius, 0.01));
    expect(
      _dots(buildDrawPage(scene, ExportRegion(page, only: [_wires.first]))),
      isEmpty,
    );
    expect(
      _dots(buildDrawPage(scene, ExportRegion(page, only: _wires))),
      hasLength(1),
    );
  });

  test('the SVG and the PDF carry it', () async {
    final scene = _circuit();
    final page = scene.document.pages.single.id;
    final svg = SvgExporter.export(scene, page);
    final pdf = await PdfExporter.export(scene);
    scene.document.apply(
      Transaction([
        for (final w in _wires) UpdateOp(w, const {K.route: 'curve'}),
      ]),
    );
    expect(scene.wireJoints(page), isEmpty);
    int shapes(String s) => '<path'.allMatches(s).length;
    expect(shapes(svg), shapes(SvgExporter.export(scene, page)) + 1);
    expect(pdf.length, greaterThan(500));
  });
}
