import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_app/pdf/backdrop_sources.dart';
import 'package:board_app/pdf/pdf_backdrops.dart';
import 'package:board_app/pdf/pdf_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_pdf_engine.dart';

const String pdfId = 'pdf';

const FakePage page43 = (width: 400, height: 300, quarterTurns: 0);

Future<void> idle(PdfBackdrops b) async {
  for (var i = 0; i < 500; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 2));
    if (b.rendering == 0 && b.pending == 0) return;
  }
  fail('the backdrops never went idle');
}

Future<Uint8List> pngOf(int w, int h) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    ui.Paint()..color = const ui.Color(0xFFFF0000),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  picture.dispose();
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakePdfEngine engine;
  late Map<String, ({Uint8List bytes, String mime})> assets;
  late PdfBackdrops backdrops;
  late int notified;

  PdfBackdrops make({int maxPixels = 32 << 20, int maxPending = 6}) {
    final b = PdfBackdrops(
      engine: engine,
      lookup: (id) => assets[id],
      maxPixels: maxPixels,
      maxPending: maxPending,
    )..addListener(() => notified++);
    return b;
  }

  setUp(() {
    engine = FakePdfEngine(List.filled(200, page43));
    assets = {pdfId: (bytes: fakePdfBytes, mime: pdfMimeType)};
    notified = 0;
    backdrops = make();
  });
  tearDown(() => backdrops.dispose());

  test('nothing is opened or rendered until a page is asked for', () async {
    await idle(backdrops);
    expect(engine.opened, 0);
    expect(backdrops.imageFor(pdfId, 3, 500), isNull);
    await idle(backdrops);
    expect(engine.opened, 1);
    expect(engine.renders, [(3, 512)]);
    expect(notified, 1);
    final image = backdrops.imageFor(pdfId, 3, 500)!;
    expect(image.width, 512);
    expect(image.height, 384);
    expect(backdrops.imageFor(pdfId, 3, 510), same(image));
    expect(backdrops.imageFor(pdfId, 3, 200), same(image));
    await idle(backdrops);
    expect(engine.renders, hasLength(1));
  });

  test('a blurry image is shown while a sharper one renders', () async {
    expect(backdrops.imageFor(pdfId, 0, 500), isNull);
    await idle(backdrops);
    final blurry = backdrops.imageFor(pdfId, 0, 500)!;
    engine.holdRenders = true;
    expect(backdrops.imageFor(pdfId, 0, 700), same(blurry));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(backdrops.rendering, 1);
    engine.release();
    await idle(backdrops);
    final sharp = backdrops.imageFor(pdfId, 0, 700)!;
    expect(sharp.width, 768);
    expect(backdrops.cachedImages, 1);
    expect(backdrops.cachedPixels, 768 * 576);
  });

  test('the cache stays within its pixel budget, oldest out', () async {
    backdrops.dispose();
    backdrops = make(maxPixels: 2 * 512 * 384);
    for (var p = 0; p < 4; p++) {
      backdrops.imageFor(pdfId, p, 500);
      await idle(backdrops);
    }
    expect(backdrops.cachedImages, 2);
    expect(backdrops.cachedPixels, lessThanOrEqualTo(2 * 512 * 384));
    expect(backdrops.imageFor(pdfId, 3, 500), isNotNull);
    expect(backdrops.imageFor(pdfId, 2, 500), isNotNull);
    expect(backdrops.imageFor(pdfId, 0, 500), isNull);
    await idle(backdrops);
    expect(engine.renders.where((r) => r.$1 == 0), hasLength(2));
  });

  test('pages that scrolled away are dropped before they render', () async {
    backdrops.dispose();
    backdrops = make(maxPending: 2);
    engine.holdRenders = true;
    backdrops.imageFor(pdfId, 0, 500);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    for (var p = 1; p <= 10; p++) {
      backdrops.imageFor(pdfId, p, 500);
    }
    expect(backdrops.rendering, 1);
    expect(backdrops.pending, 2);
    for (var i = 0; i < 4; i++) {
      engine.release();
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await idle(backdrops);
    expect(engine.renders.map((r) => r.$1), [0, 10, 9]);
  });

  test('load waits for the image; missing and broken give null', () async {
    final image = await backdrops.load(pdfId, 5, 1000);
    expect(image, isNotNull);
    expect(image!.width, 1024);
    expect(await backdrops.load('nothing', 0, 100), isNull);
    expect(await backdrops.load(pdfId, 999, 100), isNull);
    expect(backdrops.imageFor(pdfId, -1, 100), isNull);

    engine.problem = PdfProblem.password;
    assets['locked'] = (bytes: fakePdfBytes, mime: pdfMimeType);
    expect(await backdrops.load('locked', 0, 100), isNull);
    expect(backdrops.imageFor('locked', 0, 100), isNull);
  });

  test('a picture asset is a one-page backdrop, never upscaled', () async {
    assets['pic'] = (bytes: await pngOf(300, 150), mime: 'image/png');
    final image = await backdrops.load('pic', 0, 1000);
    expect(image, isNotNull);
    expect(image!.width, 300);
    expect(image.height, 150);
    expect(await backdrops.load('pic', 1, 100), isNull);
  });

  test('a very wide request is rendered at the width that fits', () async {
    backdrops.dispose();
    backdrops = PdfBackdrops(
      engine: engine,
      lookup: (id) => assets[id],
      maxImagePixels: 300 * 225,
    );
    final image = await backdrops.load(pdfId, 0, 4000);
    expect(image!.width, lessThanOrEqualTo(300));
  });

  test('exports get encoded pages outside the cache', () async {
    final png = await backdrops.encodedPage(pdfId, 1, 200);
    expect(png, isNotNull);
    expect(png!.sublist(1, 4), 'PNG'.codeUnits);
    expect(backdrops.cachedImages, 0);
    expect(await backdrops.encodedPage(pdfId, 999, 200), isNull);
    expect(await backdrops.pageCountOf(pdfId), 200);
  });

  test('disposing releases everything and late renders are ignored', () async {
    engine.holdRenders = true;
    backdrops.imageFor(pdfId, 0, 500);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    backdrops.dispose();
    engine.release();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(backdrops.cachedImages, 0);
    expect(engine.closed, 1);
    expect(notified, 0);
    backdrops = make();
  });
}
