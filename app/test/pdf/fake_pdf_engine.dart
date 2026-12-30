import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_app/pdf/pdf_engine.dart';

typedef FakePage = ({double width, double height, int quarterTurns});

final class FakePdfEngine implements PdfEngine {
  FakePdfEngine([this.pages = const []]);

  List<FakePage> pages;

  PdfProblem? problem;

  Map<int, String> words = {};

  List<PdfOutlineEntry> outline = [];

  final List<int> reads = [];

  bool holdRenders = false;

  int opened = 0, closed = 0;

  final List<(int, int)> renders = [];

  final List<Completer<void>> _held = [];

  void release() {
    for (final c in _held) {
      c.complete();
    }
    _held.clear();
  }

  @override
  Future<PdfFile> open(Uint8List bytes) async {
    final p = problem;
    if (p != null) throw PdfOpenException(p, 'fake');
    if (!looksLikePdf(bytes)) {
      throw const PdfOpenException(PdfProblem.broken, 'fake');
    }
    opened++;
    return _FakeFile(this);
  }

  Future<void> _hold() {
    if (!holdRenders) return Future<void>.value();
    final c = Completer<void>();
    _held.add(c);
    return c.future;
  }
}

final class _FakeFile implements PdfFile {
  _FakeFile(this.engine);

  final FakePdfEngine engine;

  @override
  int get pageCount => engine.pages.length;

  @override
  PdfPageSize pageSize(int index) {
    final p = engine.pages[index];
    return p.quarterTurns.isOdd
        ? (width: p.height, height: p.width)
        : (width: p.width, height: p.height);
  }

  @override
  Future<ui.Image> render(int index, int widthPx) async {
    engine.renders.add((index, widthPx));
    await engine._hold();
    final s = pageSize(index);
    final h = (widthPx * s.height / s.width).round();
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawRect(
      ui.Rect.fromLTWH(0, 0, widthPx.toDouble(), h.toDouble()),
      ui.Paint()..color = const ui.Color(0xFF336699),
    );
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(widthPx, h);
    } finally {
      picture.dispose();
    }
  }

  @override
  Future<List<PdfOutlineEntry>> outline() async => engine.outline;

  @override
  Future<PdfPageText> text(int index) async {
    engine.reads.add(index);
    await engine._hold();
    final words = engine.words[index];
    if (words == null) return PdfPageText.none;
    final boxes = <ui.Rect>[];
    var line = 0, column = 0;
    for (final unit in words.codeUnits) {
      if (unit == 0x0A) {
        boxes.add(ui.Rect.zero);
        line++;
        column = 0;
        continue;
      }
      boxes.add(ui.Rect.fromLTWH(40 + 8.0 * column, 40 + 20.0 * line, 8, 16));
      column++;
    }
    return PdfPageText(words, boxes);
  }

  @override
  Future<void> close() async => engine.closed++;
}

final Uint8List fakePdfBytes = Uint8List.fromList(
  '%PDF-1.7\n% fake\n%%EOF\n'.codeUnits,
);
