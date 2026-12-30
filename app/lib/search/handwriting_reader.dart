library;

import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:flutter/foundation.dart';

import '../recognition/text_recognizer.dart';
import '../session/clock.dart';
import 'ink_sheet.dart';

typedef InkPicture =
    Future<Uint8List> Function(InkSheet sheet, Rect2 area, double scale);

final class HandwritingReader {
  HandwritingReader({
    required this.recognizer,
    required this.clock,
    List<String> Function()? languages,
    this.picture = drawInk,
  }) : languages = languages ?? (() => const []);

  final TextRecognizer recognizer;

  final AppClock clock;

  final List<String> Function() languages;

  final InkPicture picture;

  static const Duration rest = Duration(seconds: 1);

  static const Duration longRest = Duration(seconds: 4);

  static const int _kept = 400;

  static const double _side = 2600;
  static const double _overlap = 0.15;

  static const int _pieces = 40;

  static const double _strokeHeight = 14;

  final LinkedHashMap<String, InkWords> _words = LinkedHashMap();
  Future<void> _turn = Future.value();
  DateTime? _touchedAt;

  bool get isAvailable => recognizer.isAvailable;

  void touched() => _touchedAt = clock.now();

  Future<InkWords?> wordsOf(InkSheet sheet, {bool patient = false}) async {
    if (sheet.isEmpty) return InkWords.none;
    if (_words.remove(sheet.key) case final known?) {
      return _words[sheet.key] = known;
    }
    final before = _turn;
    final mine = Completer<void>();
    _turn = mine.future;
    await before;
    try {
      if (_words[sheet.key] case final known?) return known;
      await quiet(patient: patient);
      final time = Stopwatch()..start();
      final words = await _read(sheet, patient);
      if (words != null) {
        _words[sheet.key] = words;
        while (_words.length > _kept) {
          _words.remove(_words.keys.first);
        }
      }
      if (patient) {
        await _wait(
          Duration(milliseconds: math.max(250, time.elapsedMilliseconds * 3)),
        );
      }
      return words;
    } on Object {
      return null;
    } finally {
      mine.complete();
    }
  }

  Future<void> _wait(Duration time) {
    final done = Completer<void>();
    clock.schedule(time, done.complete);
    return done.future;
  }

  Future<void> quiet({bool patient = false}) async {
    final need = patient ? longRest : rest;
    while (_touchedAt != null) {
      final left = need - clock.now().difference(_touchedAt!);
      if (left <= Duration.zero || left > need) return;
      await _wait(left);
    }
  }

  Future<InkWords?> _read(InkSheet sheet, bool patient) async {
    final boxes = sheet.strokeBoxes();
    final scale = scaleFor(boxes);
    final lines = <InkTextLine>[];
    for (final area in areasOf(boxes, scale)) {
      if (patient) await quiet(patient: true);
      final found = await recognizer.recognize(
        await picture(sheet, area.whole, scale),
        languages: languages(),
        background: patient,
      );
      if (found == null) return null;
      for (final f in found) {
        final line = inkTextIn(area.whole, f);
        if (area.own.contains(line.box.center)) lines.add(line);
      }
    }
    return inkWordsOf(lines);
  }

  @visibleForTesting
  static double scaleFor(List<Rect2> boxes) {
    final tall = [
      for (final b in boxes)
        if (b.height > 1) b.height,
    ]..sort();
    if (tall.isEmpty) return 2;
    return (_strokeHeight / tall[tall.length ~/ 2]).clamp(0.25, 3.0);
  }

  @visibleForTesting
  static List<({Rect2 whole, Rect2 own})> areasOf(
    List<Rect2> boxes,
    double scale,
  ) {
    var all = boxes.first;
    for (final b in boxes.skip(1)) {
      all = all.union(b);
    }
    final page = all.inflate(24 / scale);
    final side = _side / scale;
    if (page.width <= side && page.height <= side) {
      return [(whole: page, own: page)];
    }
    final step = side * (1 - _overlap), margin = side * _overlap / 2;
    final out = <({Rect2 whole, Rect2 own})>[];
    for (var top = page.top; top < page.bottom; top += step) {
      for (var left = page.left; left < page.right; left += step) {
        final whole = Rect2.fromLTWH(left, top, side, side);
        if (!boxes.any(whole.overlaps)) continue;
        out.add((whole: whole, own: whole.inflate(-margin)));
        if (out.length == _pieces) return out;
      }
    }
    return out;
  }
}

const double _line = 2.2;

Future<Uint8List> drawInk(InkSheet sheet, Rect2 area, double scale) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawColor(const ui.Color(0xFFFFFFFF), ui.BlendMode.src)
    ..scale(scale)
    ..translate(-area.left, -area.top);
  final paint = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round
    ..strokeWidth = _line / scale
    ..color = const ui.Color(0xFF000000);
  final boxes = sheet.strokeBoxes();
  var start = 0;
  for (final (i, end) in sheet.ends.indexed) {
    if (boxes[i].inflate(_line / scale).overlaps(area)) {
      final path = ui.Path()
        ..moveTo(sheet.points[2 * start], sheet.points[2 * start + 1]);
      if (end == start + 1) {
        path.lineTo(sheet.points[2 * start], sheet.points[2 * start + 1]);
      }
      for (var k = start + 1; k < end; k++) {
        path.lineTo(sheet.points[2 * k], sheet.points[2 * k + 1]);
      }
      canvas.drawPath(path, paint);
    }
    start = end;
  }
  final drawing = recorder.endRecording();
  final image = await drawing.toImage(
    math.max(1, (area.width * scale).ceil()),
    math.max(1, (area.height * scale).ceil()),
  );
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } finally {
    image.dispose();
    drawing.dispose();
  }
}
