import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_app/session/renderer.dart';
import 'package:board_app/templates/template_builder.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fonts.dart';
import '../support/preview.dart' show previewDir;
import '../support/store_boards.dart';
import '../support/store_docs.dart';
import '../support/store_paper.dart';

String _en(String en, String es) => en;

void main() {
  ShapeRegistry shapes() => StandardShapes.registry();
  EditorController build(
    BoardProfile profile,
    void Function(TemplateBuilder b) draw,
  ) {
    final c = blankDocument(profile, 'Private title', shapes());
    draw(TemplateBuilder(c));
    return c;
  }

  final pages = <String, EditorController Function()>{
    'three_shapes': () => build(BoardProfile.diagram, (b) {
      b
        ..shape('basic.roundRect', 0, 0, w: 120, h: 64, text: 'Browser')
        ..shape('basic.roundRect', 220, 0, w: 120, h: 64, text: 'Web server')
        ..shape('basic.roundRect', 440, 0, w: 120, h: 64, text: 'Database');
    }),
    'uml': () =>
        build(BoardProfile.diagram, (b) => buildUml(b, _en, tall: false)),
    'brainstorm': () =>
        build(BoardProfile.board, (b) => buildBrainstorm(b, _en, tall: false)),
    'handwritten': () => buildMitosisNotebook(_en, shapes()),
  };

  for (final MapEntry(key: name, value: make) in pages.entries) {
    testWidgets('$name comes back as it was from a PNG and an SVG', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await loadAppFonts();
        final renderer = FlutterDocumentRenderer();
        final images = MemoryAssetImages();
        addTearDown(images.dispose);
        final c = make();
        addTearDown(c.dispose);

        final png = (await renderer.pagePng(c, images))!;
        final page = carriedPage(c.scene, c.pageId)!;
        final carrying = pngWithDocument(png, page);
        final plainSvg = await renderer.pageSvg(c, const {});
        final svg = await renderer.pageSvg(c, const {}, carry: true);
        final copied = await renderer.selectionPng(c, [
          for (final n in c.document.childrenOf(c.pageId)) n.id,
        ], images);
        for (final file in [png, plainSvg, copied!]) {
          expect(documentInPicture(file), isNull);
        }
        expect(await _pixels(carrying), await _pixels(png));

        for (final file in [carrying, svg]) {
          final back = documentInPicture(file)!;
          expect(back.document.root.title, isNull);
          final again = EditorController(
            document: back.document,
            shapes: shapes(),
            textMeasurer: FlutterTextMeasurer(),
          );
          addTearDown(again.dispose);
          expect(await renderer.pagePng(again, images), png);
        }

        final dir = previewDir;
        if (dir == null) return;
        File('$dir/reopen_$name.png').writeAsBytesSync(carrying);
        File('$dir/reopen_$name.svg').writeAsBytesSync(svg);
        final whole = utf8.encode(SvgExporter.export(c.scene, c.pageId)).length;
        // ignore: avoid_print
        print(
          'SIZE $name: PNG ${png.length} + ${carrying.length - png.length}; '
          'SVG drawing $whole, with fonts ${plainSvg.length}, '
          'with the document ${svg.length}',
        );
      });
    });
  }
}

Future<Uint8List> _pixels(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final frame = await codec.getNextFrame();
  final data = await frame.image.toByteData();
  frame.image.dispose();
  return data!.buffer.asUint8List();
}
