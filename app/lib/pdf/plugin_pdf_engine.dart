library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:pdfrx/pdfrx.dart' as plugin;

import 'pdf_engine.dart';

final class PluginPdfEngine implements PdfEngine {
  PluginPdfEngine();

  static Future<void>? _ready;
  static int _serial = 0;

  @override
  Future<PdfFile> open(Uint8List bytes) async {
    if (!looksLikePdf(bytes)) {
      throw const PdfOpenException(PdfProblem.broken, 'no %PDF- header');
    }
    final plugin.PdfDocument doc;
    try {
      await (_ready ??= plugin.pdfrxFlutterInitialize());
      doc = await plugin.PdfDocument.openData(
        bytes,
        sourceName: 'memory:${++_serial}',
      );
    } on plugin.PdfPasswordException catch (e) {
      throw PdfOpenException(PdfProblem.password, e.message);
    } on Object catch (e) {
      throw PdfOpenException(PdfProblem.broken, '$e');
    }
    if (doc.pages.isEmpty) {
      await doc.dispose();
      throw const PdfOpenException(PdfProblem.broken, 'no pages');
    }
    return _PluginPdfFile(doc);
  }
}

final class _PluginPdfFile implements PdfFile {
  _PluginPdfFile(this._doc);

  final plugin.PdfDocument _doc;
  bool _closed = false;

  @override
  int get pageCount => _doc.pages.length;

  @override
  PdfPageSize pageSize(int index) {
    final p = _doc.pages[index];
    return (width: p.width, height: p.height);
  }

  @override
  Future<ui.Image> render(int index, int widthPx) async {
    if (_closed) throw StateError('the PDF is closed');
    final page = _doc.pages[index];
    final w = widthPx < 1 ? 1 : widthPx;
    final h = page.width > 0
        ? (w * page.height / page.width).round().clamp(1, 1 << 15)
        : w;
    final raw = await page.render(
      fullWidth: w.toDouble(),
      fullHeight: h.toDouble(),
      backgroundColor: 0xFFFFFFFF,
    );
    if (raw == null) throw StateError('page $index did not render');
    try {
      return await raw.createImage();
    } finally {
      raw.dispose();
    }
  }

  @override
  Future<PdfPageText> text(int index) async {
    if (_closed) return PdfPageText.none;
    try {
      final page = _doc.pages[index];
      final raw = await page.loadText();
      if (raw == null) return PdfPageText.none;
      final text = raw.fullText, rects = raw.charRects;
      final boxes = <ui.Rect>[];
      var i = 0;
      for (final r in text.runes) {
        final box = i < rects.length
            ? rects[i].toRect(page: page)
            : ui.Rect.zero;
        i++;
        boxes.add(box);
        if (r > 0xFFFF) boxes.add(box);
      }
      final known = i == rects.length && boxes.length == text.length;
      return PdfPageText(text, known ? boxes : const []);
    } on Object {
      return PdfPageText.none;
    }
  }

  static const int _maxOutline = 5000;

  @override
  Future<List<PdfOutlineEntry>> outline() async {
    if (_closed) return const [];
    try {
      final out = <PdfOutlineEntry>[];
      final pages = pageCount;
      final left = [
        for (final n in (await _doc.loadOutline()).reversed) (n, 0),
      ];
      var seen = 0;
      while (left.isNotEmpty && ++seen <= _maxOutline) {
        final (node, depth) = left.removeLast();
        final page = (node.dest?.pageNumber ?? 0) - 1;
        if (page >= 0 && page < pages) {
          out.add((title: node.title, depth: depth, page: page));
        }
        for (final n in node.children.reversed) {
          left.add((n, depth + 1));
        }
      }
      return out;
    } on Object {
      return const [];
    }
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _doc.dispose();
  }
}
