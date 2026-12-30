import 'dart:convert';

import 'package:board_app/pdf/backdrop_export.dart';
import 'package:board_app/pdf/pdf_engine.dart';
import 'package:board_app/pdf/plugin_pdf_engine.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart' show FlutterTextMeasurer;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart' show Pdfrx;

import '../support/fonts.dart';
import '../support/store_library.dart' show storePdfium;
import '../support/store_pdf.dart';

Future<Uint8List> pdfWith(String text, double x, double y, double w) async {
  final c = EditorController(
    document: notebookDocument(
      title: 't',
      size: const Vec2(595.28, 841.89),
      plainPaper: true,
    ),
    shapes: StandardShapes.registry(),
    textMeasurer: FlutterTextMeasurer(),
  );
  c.apply([
    CreateOp(
      const NodeId('t'),
      NodeKind.shape,
      Props({
        ...ShapeNode.createProps(
          parent: c.activeLayerId,
          order: 'V',
          shape: 'basic.text',
          x: x,
          y: y,
          w: w,
          h: 40,
        ),
        K.text: RichText.plain(text).toJson(),
        K.fontSize: 12.0,
        K.tAlign: 'left',
        K.tVAlign: 'top',
      }),
    ),
  ]);
  try {
    return await PdfExporter.export(
      c.scene,
      fonts: await FlutterDocumentRenderer().fonts(),
    );
  } finally {
    c.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final skip = storePdfium.existsSync() ? false : 'no PDF library here';

  setUpAll(() async {
    if (skip != false) return;
    Pdfrx.pdfiumModulePath = storePdfium.absolute.path;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => '/tmp',
        );
    await loadAppFonts();
  });

  Future<PdfPageText> read(Uint8List pdf) async {
    final file = await PluginPdfEngine().open(pdf);
    try {
      return await file.text(0);
    } finally {
      await file.close();
    }
  }

  test('a word is found, with its letters where they are drawn', () async {
    final text = await read(
      await pdfWith('La circulación menor', 100, 300, 300),
    );
    final m = findInText(text.text, searchQuery('CIRCULACION')).single;
    final line = text.linesOf(m.start, m.end).single;
    expect(line.left, inInclusiveRange(110, 135));
    expect(line.top, inInclusiveRange(296, 312));
    expect(line.height, inInclusiveRange(6, 20));
    expect(line.width, inInclusiveRange(50, 80));
  }, skip: skip);

  test('a phrase over two lines has two boxes, one under the other', () async {
    final text = await read(
      await pdfWith('the resistance of the conductor', 100, 300, 110),
    );
    final m = findInText(text.text, searchQuery('resistance of the')).single;
    final lines = text.linesOf(m.start, m.end);
    expect(lines.length, greaterThan(1));
    expect(lines.last.top, greaterThan(lines.first.top + 8));
  }, skip: skip);

  test('a whole handout, in Spanish', () async {
    final text = await read(
      await buildOhmHandoutPdf((_, es) => es, StandardShapes.registry()),
    );
    for (final phrase in [
      'ley de ohm',
      'resistencia',
      'si r se duplica',
      '450',
    ]) {
      expect(
        findInText(text.text, searchQuery(phrase)),
        isNotEmpty,
        reason: phrase,
      );
    }
  }, skip: skip);

  test('a PDF that was imported and exported again keeps its words, in any '
      'script, where they were', () async {
    const words = 'La circulación menor 日本語 Привет';
    final original = await pdfWith('La circulación menor', 100, 300, 300);
    final from = await read(original);
    final c = EditorController(
      document: notebookDocument(
        title: 't',
        size: const Vec2(595.28, 841.89),
        plainPaper: true,
      ),
      shapes: StandardShapes.registry(),
      textMeasurer: FlutterTextMeasurer(),
    );
    addTearDown(c.dispose);
    final page = c.document.pages.single.id;
    c.apply([
      UpdateOp(page, const {K.paperAsset: 'a'}),
    ]);
    const ref = BackdropRef('a');
    final picture = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAE'
      'hQGAhKmMIQAAAABJRU5ErkJggg==',
    );
    const top = (841.89 - 595.28) / 2;
    final kept = pageWords(from, (width: 595.28, height: 595.28));
    final again = await read(
      await PdfExporter.export(
        c.scene,
        backdrops: {ref: picture},
        backdropWords: {
          ref: [
            ...kept,
            (text: '日本語 ', box: const Rect2.fromLTWH(.1, .1, .1, .02)),
            (text: 'Привет ', box: const Rect2.fromLTWH(.3, .1, .1, .02)),
          ],
        },
      ),
    );
    for (final w in words.split(' ')) {
      expect(again.text, contains(w));
    }
    final m = findInText(again.text, searchQuery('circulacion menor')).single;
    final was = findInText(from.text, searchQuery('circulacion menor')).single;
    final now = again.linesOf(m.start, m.end).single;
    final then = from.linesOf(was.start, was.end).single;
    expect(now.left, closeTo(then.left, 2));
    expect(now.right, closeTo(then.right, 6));
    expect(now.center.dy - top, closeTo(then.center.dy, 4));
    expect(now.height, inInclusiveRange(6, 20));
  }, skip: skip);
}
