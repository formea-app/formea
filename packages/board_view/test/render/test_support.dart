library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/src/render/fonts.dart';
import 'package:board_view/src/render/text_layout.dart';

Future<void> loadBoardFontsForTest() => BoardFonts.loadWith(
  (asset) async => ByteData.sublistView(await File(asset).readAsBytes()),
);

Future<ByteData> rgbaOf(ui.Image image) async =>
    (await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!;

final class Pixels {
  Pixels._(this.width, this.height, this._data);

  static Future<Pixels> of(ui.Image image) async =>
      Pixels._(image.width, image.height, await rgbaOf(image));

  final int width;

  final int height;
  final ByteData _data;

  int at(int x, int y) {
    final i = (y * width + x) * 4;
    final r = _data.getUint8(i);
    final g = _data.getUint8(i + 1);
    final b = _data.getUint8(i + 2);
    final a = _data.getUint8(i + 3);
    return (a << 24) | (r << 16) | (g << 8) | b;
  }

  bool near(int x, int y, int argb, {int tolerance = 8}) {
    final c = at(x, y);
    for (final shift in const [24, 16, 8, 0]) {
      if ((((c >> shift) & 0xFF) - ((argb >> shift) & 0xFF)).abs() >
          tolerance) {
        return false;
      }
    }
    return true;
  }

  int count(int l, int t, int r, int b, bool Function(int argb) test) {
    var n = 0;
    for (var y = t; y < b; y++) {
      for (var x = l; x < r; x++) {
        if (test(at(x, y))) n++;
      }
    }
    return n;
  }
}

String hex(int argb) => '0x${argb.toRadixString(16).padLeft(8, '0')}';

final class TestBoard {
  TestBoard({ShapeRegistry? shapes})
    : doc = Document.blank(ids: SequentialIdGenerator(prefix: 'p')) {
    page = doc.pages.first.id;
    layer = doc.childrenOf(page).first.id;
    scene = SceneGeometry(
      doc,
      shapes ?? StandardShapes.registry(),
      textMeasurer: measurer,
      router: const StandardConnectorRouter(),
    );
  }

  final Document doc;

  final FlutterTextMeasurer measurer = FlutterTextMeasurer();

  late final SceneGeometry scene;

  late final NodeId page;

  late final NodeId layer;

  int _next = 0;

  NodeId add(String kind, Map<String, Object?> props) {
    final id = NodeId('t${++_next}');
    doc.apply(
      Transaction([
        CreateOp(
          id,
          kind,
          Props({
            ...props,
            K.parent: layer.value,
            K.order: doc.orderAtEnd(layer),
          }),
        ),
      ]),
    );
    return id;
  }

  NodeId shape(Map<String, Object?> props) => add(NodeKind.shape, props);

  void update(NodeId id, Map<String, Object?> patch) =>
      doc.apply(Transaction([UpdateOp(id, patch)]));

  Node node(NodeId id) => doc.node(id)!;
}
