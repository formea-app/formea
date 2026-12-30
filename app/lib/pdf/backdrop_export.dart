library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';

import '../session/renderer.dart';
import 'pdf_backdrops.dart';
import 'pdf_engine.dart';

const double exportBackdropDpi = 200;

const int maxExportBackdropPixels = 4 << 20;

const int maxExportBackdropTotalPixels = 96 << 20;

abstract interface class BackdropPdfRenderer {
  Future<Uint8List> documentPdfWithBackdrops(
    EditorController c,
    Map<String, AssetBlob> assets,
    Map<BackdropRef, Uint8List> backdrops, {
    Map<BackdropRef, List<BackdropWord>> words,
  });
}

Future<Uint8List> documentPdfWithSheets(
  DocumentRenderer renderer,
  EditorController c,
  Map<String, AssetBlob> assets,
  PdfBackdrops backdrops,
) async {
  if (renderer is BackdropPdfRenderer) {
    final pictures = await exportBackdrops(c.document, backdrops);
    if (pictures.isNotEmpty) {
      return (renderer as BackdropPdfRenderer).documentPdfWithBackdrops(
        c,
        assets,
        pictures,
        words: await exportBackdropWords(pictures.keys, backdrops),
      );
    }
  }
  return renderer.documentPdf(c, assets);
}

Future<Map<BackdropRef, List<BackdropWord>>> exportBackdropWords(
  Iterable<BackdropRef> refs,
  PdfBackdrops backdrops,
) async {
  final out = <BackdropRef, List<BackdropWord>>{};
  for (final ref in refs) {
    final file = await backdrops.pdfOf(ref.asset);
    if (file == null || ref.page < 0 || ref.page >= file.pageCount) continue;
    final words = pageWords(await file.text(ref.page), file.pageSize(ref.page));
    if (words.isNotEmpty) out[ref] = words;
  }
  return out;
}

List<BackdropWord> pageWords(PdfPageText text, PdfPageSize size) {
  if (!(size.width > 0) || !(size.height > 0)) return const [];
  final out = <BackdropWord>[];
  final word = StringBuffer();
  ui.Rect? box;
  void close({bool space = false}) {
    final b = box;
    if (b != null) {
      out.add((
        text: space ? '$word ' : '$word',
        box: Rect2.fromLTRB(
          b.left / size.width,
          b.top / size.height,
          b.right / size.width,
          b.bottom / size.height,
        ),
      ));
    }
    word.clear();
    box = null;
  }

  final all = text.text;
  for (var i = 0; i < text.boxes.length; i++) {
    final b = text.boxes[i];
    final unit = all.codeUnitAt(i);
    if (unit <= 0x20 || unit == 0xA0) {
      close(space: true);
      continue;
    }
    if (unit & 0xFC00 == 0xDC00 && word.isNotEmpty) {
      word.writeCharCode(unit);
      continue;
    }
    if (b.width <= 0 || b.height <= 0) continue;
    final last = box;
    if (last != null && !PdfPageText.sameLine(last, b)) close();
    word.writeCharCode(unit);
    box = box?.expandToInclude(b) ?? b;
  }
  close();
  return out;
}

Future<Map<BackdropRef, Uint8List>> exportBackdrops(
  Document document,
  PdfBackdrops backdrops, {
  NodeId? only,
}) async {
  final wanted = <BackdropRef, Vec2>{};
  for (final page in document.pages) {
    if (only != null && page.id != only) continue;
    final size = page.paperSize;
    final asset = page.paperAsset;
    if (size == null || asset == null || document.isHidden(page.id)) continue;
    wanted.putIfAbsent(BackdropRef(asset, page.paperAssetPage), () => size);
  }
  if (wanted.isEmpty) return const {};
  final share = math.min(
    maxExportBackdropPixels,
    maxExportBackdropTotalPixels ~/ wanted.length,
  );
  final out = <BackdropRef, Uint8List>{};
  for (final MapEntry(key: ref, value: size) in wanted.entries) {
    final png = await backdrops.encodedPage(
      ref.asset,
      ref.page,
      exportBackdropWidth(size, share),
    );
    if (png != null) out[ref] = png;
  }
  return out;
}

int exportBackdropWidth(Vec2 size, int maxPixels) {
  final atDpi = size.x / 72 * exportBackdropDpi;
  final aspect = size.y / size.x;
  final fit = math.sqrt(maxPixels / aspect);
  return math.max(1, math.min(atDpi, fit).floor());
}
