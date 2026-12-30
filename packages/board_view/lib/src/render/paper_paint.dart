library;

import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';

import 'art_paint.dart';
import 'convert.dart';
import 'page_backdrops.dart';

final class PaperArtCache {
  PaperArtCache({this.capacity = 16});

  final int capacity;

  final LinkedHashMap<(String, double, double, int), ui.Picture?> _pictures =
      LinkedHashMap();

  int get length => _pictures.length;

  ui.Picture? pictureFor(String? template, Vec2 size, ColorValue paper) {
    if (template == null) return null;
    final key = (template, size.x, size.y, paper.argb);
    if (_pictures.containsKey(key)) {
      final p = _pictures.remove(key);
      _pictures[key] = p;
      return p;
    }
    final p = recordPaperArt(template, size, paper);
    _pictures[key] = p;
    while (_pictures.length > capacity) {
      final oldest = _pictures.keys.first;
      _pictures.remove(oldest)?.dispose();
    }
    return p;
  }

  void dispose() {
    for (final p in _pictures.values) {
      p?.dispose();
    }
    _pictures.clear();
  }
}

ui.Picture? recordPaperArt(String template, Vec2 size, ColorValue paper) {
  final t = PaperTemplates.resolve(template);
  if (t == null) return null;
  final details = t.build(PaperContext(size.x, size.y, background: paper));
  if (details.isEmpty) return null;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  for (final d in details) {
    paintArtDetail(canvas, d);
  }
  return recorder.endRecording();
}

final ui.Paint _paperPaint = ui.Paint();
final ui.Paint _imagePaint = ui.Paint()
  ..filterQuality = ui.FilterQuality.medium
  ..isAntiAlias = true;

void paintSheetPaper(
  ui.Canvas canvas,
  PageNode page, {
  required double widthPx,
  PaperArtCache? art,
  PageBackdrops? backdrops,
}) {
  final paper = page.paperRect;
  if (paper == null) return;
  final colour = page.background ?? ColorValue.white;
  _paperPaint.color = toUiColor(colour);
  canvas.drawRect(toUiRect(paper), _paperPaint);
  final asset = page.paperAsset;
  if (asset != null) {
    final image = backdrops?.imageFor(asset, page.paperAssetPage, widthPx);
    if (image != null) _drawContained(canvas, image, paper);
    return;
  }
  if (art != null) {
    final p = art.pictureFor(page.paper, paper.size, colour);
    if (p != null) canvas.drawPicture(p);
    return;
  }
  final template = page.paper;
  if (template == null) return;
  final p = recordPaperArt(template, paper.size, colour);
  if (p == null) return;
  canvas.drawPicture(p);
  p.dispose();
}

void _drawContained(ui.Canvas canvas, ui.Image image, Rect2 box) {
  final iw = image.width.toDouble();
  final ih = image.height.toDouble();
  if (iw <= 0 || ih <= 0) return;
  final s = math.min(box.width / iw, box.height / ih);
  final w = iw * s;
  final h = ih * s;
  final dst = ui.Rect.fromLTWH(
    box.left + (box.width - w) / 2,
    box.top + (box.height - h) / 2,
    w,
    h,
  );
  canvas.drawImageRect(image, ui.Rect.fromLTWH(0, 0, iw, ih), dst, _imagePaint);
}
