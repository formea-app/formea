import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';

Future<Uint8List> twoSheetPdf() {
  Node n(String id, String kind, Map<String, Object?> props) =>
      Node.decode(NodeId(id), kind, Props(props));
  final doc = Document.fromNodes([
    n('root', NodeKind.doc, const {}),
    n(
      'p1',
      NodeKind.page,
      PageNode.createProps(order: 'V', paperSize: const Vec2(595.28, 841.89)),
    ),
    n(
      'p2',
      NodeKind.page,
      PageNode.createProps(order: 'W', paperSize: const Vec2(792, 612)),
    ),
  ]);
  return PdfExporter.export(
    SceneGeometry(
      doc,
      StandardShapes.registry(),
      textMeasurer: const FakeTextMeasurer(),
      router: const StandardConnectorRouter(),
    ),
  );
}
