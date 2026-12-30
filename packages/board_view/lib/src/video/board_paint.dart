library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import '../render/convert.dart';

const ColorValue videoDeskColor = ColorValue(0xFFE9E7E2);

void paintVideoBoard(
  ui.Canvas canvas,
  VideoBoard board,
  ui.Rect frame, {
  required ColorValue whiteboard,
}) {
  final base = board.background ?? whiteboard;
  switch (board) {
    case VideoBoard.whiteboard || VideoBoard.greenScreen:
      canvas.drawRect(frame, ui.Paint()..color = toUiColor(base));
    case VideoBoard.chalkboard:
      canvas.drawRect(frame, ui.Paint()..color = toUiColor(base));
      _vignette(canvas, frame, 0.3);
    case VideoBoard.glass:
      canvas.drawRect(
        frame,
        ui.Paint()
          ..shader = ui.Gradient.linear(
            frame.topLeft,
            frame.bottomRight,
            const [
              ui.Color(0xFF17263D),
              ui.Color(0xFF0D1524),
              ui.Color(0xFF090E18),
            ],
            const [0, 0.55, 1],
          ),
      );
      _sheen(canvas, frame);
      _vignette(canvas, frame, 0.35);
  }
}

void _vignette(ui.Canvas canvas, ui.Rect frame, double strength) {
  canvas.drawRect(
    frame,
    ui.Paint()
      ..shader = ui.Gradient.radial(
        frame.center,
        frame.size.longestSide * 0.72,
        [const ui.Color(0x00000000), ui.Color.fromRGBO(0, 0, 0, strength)],
        const [0.55, 1],
      ),
  );
}

void _sheen(ui.Canvas canvas, ui.Rect frame) {
  final side = frame.size.shortestSide;
  canvas
    ..save()
    ..clipRect(frame);
  for (final (offset, width, alpha) in const [
    (0.18, 0.2, 0.04),
    (0.46, 0.07, 0.03),
  ]) {
    final x = frame.left + frame.width * offset;
    final w = side * width;
    final lean = frame.height * 0.35;
    canvas.drawPath(
      ui.Path()
        ..moveTo(x + lean, frame.top)
        ..lineTo(x + lean + w, frame.top)
        ..lineTo(x + w, frame.bottom)
        ..lineTo(x, frame.bottom)
        ..close(),
      ui.Paint()..color = ui.Color.fromRGBO(255, 255, 255, alpha),
    );
  }
  canvas.restore();
}

ui.Paint? videoInkLayerPaint(VideoBoard board) {
  final m = board.inkMatrix;
  if (m == null) return null;
  return ui.Paint()
    ..colorFilter = ui.ColorFilter.matrix(m)
    ..blendMode = ui.BlendMode.screen;
}

abstract final class ChalkGrain {
  static const int size = 256;

  static ui.Image? _tile;

  static ui.Image get tile => _tile ??= _make();

  static ui.Paint paint({required double pixel, required ui.Offset origin}) {
    final matrix = Float64List.fromList([
      pixel,
      0,
      0,
      0,
      0,
      pixel,
      0,
      0,
      0,
      0,
      1,
      0,
      origin.dx,
      origin.dy,
      0,
      1,
    ]);
    return ui.Paint()
      ..blendMode = ui.BlendMode.dstIn
      ..shader = ui.ImageShader(
        tile,
        ui.TileMode.repeated,
        ui.TileMode.repeated,
        matrix,
        filterQuality: ui.FilterQuality.low,
      );
  }

  static ui.Image _make() {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    const s = size;
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, s.toDouble(), s.toDouble()),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
    final random = _Sequence(0x9E3779B9);
    final hole = ui.Paint()..blendMode = ui.BlendMode.dstOut;
    for (var i = 0; i < 2600; i++) {
      hole.color = ui.Color.fromRGBO(0, 0, 0, 0.15 + 0.4 * random.next());
      canvas.drawCircle(
        ui.Offset(random.next() * s, random.next() * s),
        0.5 + 1.0 * random.next(),
        hole,
      );
    }
    hole
      ..style = ui.PaintingStyle.stroke
      ..strokeCap = ui.StrokeCap.round;
    for (var i = 0; i < 300; i++) {
      final x = random.next() * s, y = random.next() * s;
      final angle = -0.35 + 0.5 * (random.next() - 0.5);
      final length = 4 + 12 * random.next();
      hole
        ..strokeWidth = 0.6 + 0.8 * random.next()
        ..color = ui.Color.fromRGBO(0, 0, 0, 0.15 + 0.3 * random.next());
      canvas.drawLine(
        ui.Offset(x, y),
        ui.Offset(x + math.cos(angle) * length, y + math.sin(angle) * length),
        hole,
      );
    }
    final picture = recorder.endRecording();
    try {
      return picture.toImageSync(s, s);
    } finally {
      picture.dispose();
    }
  }
}

final class _Sequence {
  _Sequence(this._state);

  int _state;

  double next() {
    var x = _state;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _state = x & 0xFFFFFFFF;
    return _state / 0x100000000;
  }
}
