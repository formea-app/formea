import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_app/app/app_services.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/pdf/backdrop_export.dart';
import 'package:board_app/pdf/backdrop_sources.dart';
import 'package:board_app/pdf/pdf_backdrops.dart';
import 'package:board_app/pdf/pdf_engine.dart';
import 'package:board_app/pdf/pdf_import.dart';
import 'package:board_app/pdf/plugin_pdf_engine.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/shell/workspace_page.dart';
import 'package:board_app/storage/document_source.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'pdf_real_fixtures.dart';

const Size _tablet = Size(820, 1180);

void _say(String line) {
  // ignore: avoid_print
  print('REAL $line');
}

String _hex(ColorValue c) => c.toHex();

Future<bool> _settle(
  WidgetTester tester,
  bool Function() done, {
  int seconds = 30,
}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (DateTime.now().isBefore(end)) {
    await Future<void>.delayed(const Duration(milliseconds: 40));
    await tester.pump();
    if (done()) return true;
  }
  return false;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final engine = PluginPdfEngine();
  late Uint8List pdfBytes;
  late String assetId;

  setUpAll(() async {
    await BoardFonts.load();
    pdfBytes = await buildTestPdf();
    assetId = BoardCodec.assetId(pdfBytes);
    _say('test PDF: ${pdfBytes.length} bytes');
  });

  testWidgets('opens the PDF: page count and page sizes', (tester) async {
    final file = await engine.open(pdfBytes);
    try {
      expect(file.pageCount, testPages.length);
      for (var i = 0; i < testPages.length; i++) {
        final s = file.pageSize(i);
        _say('page ${i + 1}: ${s.width} x ${s.height} pt');
        expect(s.width, closeTo(testPages[i].size.x, 0.5));
        expect(s.height, closeTo(testPages[i].size.y, 0.5));
      }
    } finally {
      await file.close();
    }
  });

  testWidgets('renders each page: its shape, its text, white margins', (
    tester,
  ) async {
    final file = await engine.open(pdfBytes);
    try {
      const widths = [600, 800, 400];
      for (var i = 0; i < testPages.length; i++) {
        final page = testPages[i];
        final sw = Stopwatch()..start();
        final image = await file.render(i, widths[i]);
        final ms = sw.elapsedMilliseconds;
        final px = await Pixels.of(image);
        image.dispose();
        final k = widths[i] / page.size.x;
        expect(px.width, widths[i]);
        expect(px.height, (widths[i] * page.size.y / page.size.x).round());
        final b = page.box;
        final inside = [
          for (final (fx, fy) in const [(.2, .2), (.5, .5), (.8, .8), (.8, .2)])
            px.at((b.left + b.width * fx) * k, (b.top + b.height * fy) * k),
        ];
        final margin = px.at(6 * k, 6 * k);
        final corner = px.at(px.width - 3, px.height - 3);
        final text = page.textBox;
        final dark = px.darkIn(
          Rect2.fromLTRB(
            text.left * k,
            text.top * k,
            text.right * k,
            text.bottom * k,
          ),
        );
        _say(
          'render ${i + 1} at ${px.width}x${px.height} in $ms ms: shape '
          '${inside.map(_hex).join(' ')} (want ${_hex(page.fill)}), margin '
          '${_hex(margin)}, corner ${_hex(corner)}, dark text pixels $dark',
        );
        for (final c in inside) {
          expect(near(c, page.fill), isTrue, reason: 'shape on page ${i + 1}');
        }
        expect(near(margin, ColorValue.white, 3), isTrue);
        expect(near(corner, ColorValue.white, 3), isTrue);
        expect(dark, greaterThan(20), reason: 'the line of text is drawn');
      }
    } finally {
      await file.close();
    }
  });

  testWidgets('bytes that are not a PDF, or a truncated PDF, are broken', (
    tester,
  ) async {
    final text = Uint8List.fromList(utf8.encode('Not a PDF, only some text.'));
    final header = Uint8List.fromList([
      ...ascii.encode('%PDF-1.7\n'),
      for (var i = 0; i < 4096; i++) (i * 131 + 7) % 251,
    ]);
    final truncated = Uint8List.sublistView(pdfBytes, 0, pdfBytes.length ~/ 2);
    for (final (name, bytes) in [
      ('text', text),
      ('header and noise', header),
      ('first half', truncated),
    ]) {
      Object? error;
      try {
        final f = await engine.open(bytes);
        _say('$name: opened with ${f.pageCount} pages');
        await f.close();
      } on Object catch (e) {
        error = e;
      }
      _say('$name: $error');
      expect(
        error,
        isA<PdfOpenException>().having(
          (e) => e.problem,
          'problem',
          PdfProblem.broken,
        ),
        reason: name,
      );
    }
  });

  testWidgets('importPdf makes three sheets of the pages\' sizes', (
    tester,
  ) async {
    final result = await importPdf(
      pdfBytes,
      engine: engine,
      title: 'Lecture 3',
      fileName: 'lecture-3.pdf',
    );
    final pages = result.document.pages;
    expect(pages, hasLength(testPages.length));
    expect(result.asset.id, assetId);
    expect(result.asset.mime, pdfMimeType);
    for (var i = 0; i < pages.length; i++) {
      final size = pages[i].paperSize!;
      _say('sheet ${i + 1}: ${size.x} x ${size.y}');
      expect(size.x, closeTo(testPages[i].size.x, 0.5));
      expect(size.y, closeTo(testPages[i].size.y, 0.5));
      expect(pages[i].paperAsset, assetId);
      expect(pages[i].paperAssetPage, i);
    }
  });

  testWidgets('the backdrop cache hands out pages and keeps to its limits', (
    tester,
  ) async {
    final backdrops = PdfBackdrops(
      engine: engine,
      lookup: (id) =>
          id == assetId ? (bytes: pdfBytes, mime: pdfMimeType) : null,
    );
    addTearDown(backdrops.dispose);
    var notified = 0;
    backdrops.addListener(() => notified++);
    expect(backdrops.imageFor(assetId, 0, 600), isNull);
    final sw = Stopwatch()..start();
    while (notified == 0 && sw.elapsed < const Duration(seconds: 30)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      backdrops.imageFor(assetId, 0, 600);
    }
    expect(notified, greaterThan(0), reason: 'a render arrives');
    final image = backdrops.imageFor(assetId, 0, 600)!;
    final px = await Pixels.of(image);
    final page = testPages.first;
    final k = image.width / page.size.x;
    final centre = px.at(page.box.center.x * k, page.box.center.y * k);
    _say(
      'backdrop after ${sw.elapsedMilliseconds} ms: ${image.width}x'
      '${image.height}, centre ${_hex(centre)}',
    );
    expect(image.width, 768);
    expect(near(centre, page.fill), isTrue);

    for (var i = 0; i < testPages.length; i++) {
      final big = (await backdrops.load(assetId, i, 4096))!;
      final pixels = big.width * big.height;
      _say(
        'large ${i + 1}: ${big.width}x${big.height} = $pixels px; cache '
        '${backdrops.cachedImages} images, ${backdrops.cachedPixels} px',
      );
      expect(pixels, lessThanOrEqualTo(backdrops.maxImagePixels));
      expect(backdrops.cachedPixels, lessThanOrEqualTo(backdrops.maxPixels));
    }
    expect(backdrops.cachedImages, lessThan(testPages.length));
    expect(backdrops.rendering, 0);
    expect(backdrops.pending, 0);
  });

  testWidgets('the workspace paints the PDF page under the ink; the export '
      'reads back', (tester) async {
    final services = await AppServices.memory(
      clock: const SystemClock(),
      renderer: FlutterDocumentRenderer(),
      dialogs: FileSelectorDialogs(null),
    );
    final shell = ShellController(services);
    final imported = await importPdf(
      pdfBytes,
      engine: services.env.pdfEngine,
      title: 'Lecture 3',
      fileName: 'lecture-3.pdf',
    );
    final session = DocumentSession(
      document: imported.document,
      source: FileSource(services.fs, '/notes/lecture-3.board'),
      env: services.env,
      assets: {imported.asset.id: imported.asset},
    );
    final shot = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: boardThemeData(Brightness.light),
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppL10n.delegate,
          BoardL10n.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppL10n.supportedLocales,
        home: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: _tablet.width,
          maxWidth: _tablet.width,
          minHeight: _tablet.height,
          maxHeight: _tablet.height,
          child: RepaintBoundary(
            key: shot,
            child: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(size: _tablet, devicePixelRatio: 2),
                child: Material(
                  child: WorkspacePage(shell: shell, session: session),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final backdrops = session.backdrops;
    bool idle() =>
        backdrops.cachedImages > 0 &&
        backdrops.rendering == 0 &&
        backdrops.pending == 0;
    expect(await _settle(tester, idle), isTrue, reason: 'page 1 rendered');

    final doc = session.document;
    final first = doc.pages.first;
    final layer = doc.childrenOf(first.id).whereType<LayerNode>().first.id;
    doc.apply(Transaction(annotations(doc, layer), label: 'Annotate'));
    await _settle(tester, () => false, seconds: 1);
    expect(await _settle(tester, idle), isTrue, reason: 'nothing pending');

    final c = session.controller;
    expect(c.pageId, first.id);
    final boundary =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    final temp = (await getTemporaryDirectory())..createSync(recursive: true);
    final out = File(p.join(temp.path, 'pdf_real_engine_tablet.png'))
      ..writeAsBytesSync(png.buffer.asUint8List(), flush: true);
    // ignore: avoid_print
    print('PNG ${out.path}');
    final px = await Pixels.of(image);
    image.dispose();
    final canvas = find.byWidgetPredicate(
      (w) => w is BoardView && identical(w.controller, c),
    );
    final origin =
        tester.getTopLeft(canvas.first) - tester.getTopLeft(find.byKey(shot));
    ColorValue at(Vec2 page) {
      final s = c.camera.toScreen(page);
      return px.at((origin.dx + s.x) * 2, (origin.dy + s.y) * 2);
    }

    final page = testPages.first;
    final red = at(Vec2(page.box.center.x, page.box.top + 30));
    final ink = at((zigzag[0] + zigzag[1]) * 0.5);
    final margin = at(const Vec2(20, 20));
    final sticky = at(Vec2(stickyBox.left + 20, stickyBox.bottom - 20));
    final sheet = c.camera.toScreen(Vec2.zero);
    final textFrom = c.camera.toScreen(page.textBox.topLeft);
    final textTo = c.camera.toScreen(page.textBox.bottomRight);
    final dark = px.darkIn(
      Rect2.fromLTRB(
        (origin.dx + textFrom.x) * 2,
        (origin.dy + textFrom.y) * 2,
        (origin.dx + textTo.x) * 2,
        (origin.dy + textTo.y) * 2,
      ),
    );
    _say(
      'workspace ${px.width}x${px.height}: zoom ${c.camera.zoom}, sheet at '
      '$sheet, backdrop cache ${backdrops.cachedImages} images '
      '${backdrops.cachedPixels} px; shape ${_hex(red)}, ink ${_hex(ink)}, '
      'margin ${_hex(margin)}, sticky ${_hex(sticky)}, dark text pixels '
      '$dark',
    );
    expect(near(red, page.fill, 12), isTrue, reason: 'the PDF page is drawn');
    expect(near(ink, inkColour, 40), isTrue, reason: 'ink over the page');
    expect(near(margin, ColorValue.white, 4), isTrue, reason: 'paper margin');
    expect(near(sticky, stickyColour, 40), isTrue, reason: 'sticky over it');
    expect(dark, greaterThan(40), reason: 'the PDF text is drawn');

    final exported = await documentPdfWithSheets(
      services.env.renderer,
      c,
      session.usedAssets(),
      backdrops,
    );
    final again = await engine.open(exported);
    try {
      expect(again.pageCount, testPages.length);
      for (var i = 0; i < testPages.length; i++) {
        final s = again.pageSize(i);
        _say('export page ${i + 1}: ${s.width} x ${s.height}');
        expect(s.width, closeTo(testPages[i].size.x, 0.5));
        expect(s.height, closeTo(testPages[i].size.y, 0.5));
      }
      final back = await again.render(0, 600);
      final bpx = await Pixels.of(back);
      back.dispose();
      final k = 600 / page.size.x;
      final bRed = bpx.at(page.box.center.x * k, (page.box.top + 30) * k);
      final mid = (zigzag[0] + zigzag[1]) * 0.5;
      final bInk = bpx.at(mid.x * k, mid.y * k);
      _say(
        'export: ${exported.length} bytes; page 1 shape ${_hex(bRed)}, ink '
        '${_hex(bInk)}',
      );
      expect(near(bRed, page.fill, 12), isTrue, reason: 'exported backdrop');
      expect(near(bInk, inkColour, 40), isTrue, reason: 'exported ink');
    } finally {
      await again.close();
    }

    await tester.pumpWidget(const SizedBox.shrink());
    session.dispose();
    shell.dispose();
  });
}
