import 'dart:io';
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_support.dart';

final String? _dir = Platform.environment['BOARD_PREVIEW_DIR'];

const List<String> _engineering = [
  'bpmn',
  'ui',
  'elec',
  'logic',
  'pid',
  'plan',
];

const double _cellW = 190, _cellH = 150;

const double _nameH = 30, _gap = 24;

const int _columns = 6;

EditorController _board() => EditorController(
  document: Document.blank(
    profile: BoardProfile.diagram,
    ids: SequentialIdGenerator(prefix: 'p'),
  ),
  shapes: StandardShapes.registry(),
  textMeasurer: FlutterTextMeasurer(),
  ids: SequentialIdGenerator(prefix: 'e'),
  profile: ProfileSpec.diagram,
);

EditorController _sheet(ShapeLibrary library) {
  final c = _board();
  for (var i = 0; i < library.shapes.length; i++) {
    final def = library.shapes[i];
    final col = i % _columns, row = i ~/ _columns;
    final left = _gap + col * (_cellW + _gap);
    final top = _gap + row * (_cellH + _nameH + _gap);
    var w = def.defaultWidth, h = def.defaultHeight;
    final k = [1.0, _cellW / w, _cellH / h].reduce((a, b) => a < b ? a : b);
    w *= k;
    h *= k;
    c.insertShape(
      def.id,
      center: Vec2(left + _cellW / 2, top + _cellH / 2),
      w: w,
      h: h,
      select: false,
      props: {if (def.hasText) K.text: RichText.plain('Text').toJson()},
    );
    c.insertShape(
      'basic.text',
      center: Vec2(left + _cellW / 2, top + _cellH + _nameH / 2),
      w: _cellW,
      h: _nameH,
      select: false,
      props: {
        K.text: RichText.plain('${def.name}\n${def.id}').toJson(),
        K.fontSize: 10,
        K.tAlign: 'center',
        K.tVAlign: 'middle',
        K.tFit: 'none',
        K.tColor: '#60646C',
      },
    );
  }
  return c;
}

Future<void> _write(EditorController c, String name, double ratio) async {
  final rows =
      (c.document.allNodes.whereType<ShapeNode>().length / 2 / _columns).ceil();
  final area = Rect2.fromLTWH(
    0,
    0,
    _gap + _columns * (_cellW + _gap),
    _gap + rows * (_cellH + _nameH + _gap),
  );
  final image = await renderPageToImage(
    c.scene,
    c.document.pages.first.id,
    area: area,
    pixelRatio: ratio,
    background: ColorValue.white,
  );
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  File('$_dir/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBoardFontsForTest);

  final only = Platform.environment['BOARD_PREVIEW_LIBS'];
  final ids = only == null || only.trim().isEmpty
      ? _engineering
      : only.split(',').map((s) => s.trim()).toList();

  for (final id in ids) {
    test(
      'library sheet $id',
      () async {
        final library = StandardShapes.libraries.firstWhere((l) => l.id == id);
        final c = _sheet(library);
        await _write(c, 'library_$id', 2);
        await _write(c, 'library_${id}_x4', 4);
      },
      skip: _dir == null ? 'BOARD_PREVIEW_DIR is not set' : false,
    );
  }
}
