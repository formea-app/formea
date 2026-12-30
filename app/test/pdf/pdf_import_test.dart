import 'dart:typed_data';

import 'package:board_app/pdf/backdrop_sources.dart';
import 'package:board_app/pdf/pdf_engine.dart';
import 'package:board_app/pdf/pdf_import.dart';
import 'package:board_app/pdf/sheet_sources.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_pdf_engine.dart';
import 'pdf_fixtures.dart';

void main() {
  test('the outline of the file is kept on the pages it leads to', () async {
    final engine =
        FakePdfEngine([
            for (var i = 0; i < 3; i++)
              (width: 595, height: 842, quarterTurns: 0),
          ])
          ..outline = [
            (title: 'One', depth: 0, page: 0),
            (title: 'One, one\n ', depth: 1, page: 0),
            (title: ' ', depth: 1, page: 1),
            (title: 'Two', depth: 0, page: 2),
          ];
    final doc = (await importPdf(fakePdfBytes, engine: engine)).document;
    final ids = [for (final p in doc.pages) p.id];
    expect(documentOutline(doc), [
      (title: 'One', depth: 0, page: ids[0]),
      (title: 'One, one', depth: 1, page: ids[0]),
      (title: 'Two', depth: 0, page: ids[2]),
    ]);
    expect(doc.pages[1].data, isEmpty);

    final sheets = await pdfFileSheets(fakePdfBytes, engine: engine);
    expect(sheets.sheets.first.data, doc.pages.first.data);
    expect(sheets.sheets[1].data, isNull);
  });

  test('one sheet per page, in order, at each page\'s upright size', () async {
    final engine = FakePdfEngine([
      (width: 595.28, height: 841.89, quarterTurns: 0),
      (width: 612, height: 792, quarterTurns: 1),
      (width: 300, height: 200, quarterTurns: 2),
    ]);
    final r = await importPdf(
      fakePdfBytes,
      engine: engine,
      title: 'Slides',
      fileName: 'slides.pdf',
      pageName: (n) => 'Sheet $n',
    );
    final doc = r.document;
    expect(doc.root.profile, BoardProfile.notebook);
    expect(doc.root.title, 'Slides');
    expect(r.asset.mime, pdfMimeType);
    expect(r.asset.name, 'slides.pdf');
    expect(r.asset.id, BoardCodec.assetId(fakePdfBytes));
    final pages = doc.pages;
    expect(pages, hasLength(3));
    expect(
      [for (final p in pages) p.paperSize],
      const [Vec2(595.28, 841.89), Vec2(792, 612), Vec2(300, 200)],
    );
    expect([for (final p in pages) p.paperAssetPage], [0, 1, 2]);
    expect(pages.every((p) => p.paperAsset == r.asset.id), isTrue);
    expect(pages.every((p) => p.paper == null), isTrue);
    expect(pages.map((p) => p.name), ['Sheet 1', 'Sheet 2', 'Sheet 3']);
    for (final p in pages) {
      expect(doc.childrenOf(p.id).single, isA<LayerNode>());
    }
    expect(engine.closed, engine.opened);
    expect(engine.renders, isEmpty);
  });

  test('errors are told, never thrown as anything else', () async {
    final engine = FakePdfEngine([(width: 10, height: 10, quarterTurns: 0)]);
    Future<PdfProblem?> problemOf(Uint8List bytes) async {
      try {
        await importPdf(bytes, engine: engine);
        return null;
      } on PdfOpenException catch (e) {
        return e.problem;
      }
    }

    engine.problem = PdfProblem.password;
    expect(await problemOf(fakePdfBytes), PdfProblem.password);
    engine.problem = PdfProblem.broken;
    expect(await problemOf(fakePdfBytes), PdfProblem.broken);
    engine.problem = null;
    expect(
      await problemOf(Uint8List.fromList('not a pdf'.codeUnits)),
      PdfProblem.broken,
    );
    engine.pages = const [];
    expect(await problemOf(fakePdfBytes), PdfProblem.broken);
    engine.pages = List.filled(maxImportPdfPages + 1, (
      width: 10.0,
      height: 10.0,
      quarterTurns: 0,
    ));
    expect(await problemOf(fakePdfBytes), PdfProblem.tooLarge);
    expect(
      await problemOf(Uint8List(maxImportPdfBytes + 1)),
      PdfProblem.tooLarge,
    );
  });

  test(
    'a page without a usable size becomes A4; a huge one is capped',
    () async {
      final engine = FakePdfEngine([
        (width: 0, height: 0, quarterTurns: 0),
        (width: 1e9, height: 100, quarterTurns: 0),
      ]);
      final pages = (await importPdf(
        fakePdfBytes,
        engine: engine,
      )).document.pages;
      expect(pages[0].paperSize!.x, closeTo(595.28, 0.01));
      expect(pages[1].paperSize, const Vec2(maxSheetSide, 100));
    },
  );

  test('a real two-page PDF is recognised and imported', () async {
    final bytes = await twoSheetPdf();
    expect(looksLikePdf(bytes), isTrue);
    final r = await importPdf(
      bytes,
      engine: FakePdfEngine([
        (width: 595.28, height: 841.89, quarterTurns: 0),
        (width: 792, height: 612, quarterTurns: 0),
      ]),
    );
    expect(r.asset.bytes, bytes);
    expect(r.document.pages.map((p) => p.paperSize), const [
      Vec2(595.28, 841.89),
      Vec2(792, 612),
    ]);
  });
}
