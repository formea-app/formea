library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'reveal_video.dart';

Future<ui.Image> renderRevealFrame(RevealVideo video, double t) async {
  final recorder = ui.PictureRecorder();
  video.paint(ui.Canvas(recorder), t);
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(video.width, video.height);
  } finally {
    picture.dispose();
  }
}

Future<Uint8List> renderRevealFrameRgba(RevealVideo video, double t) async {
  final image = await renderRevealFrame(video, t);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) {
      throw StateError('The frame at $t s could not be read back.');
    }
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } finally {
    image.dispose();
  }
}

class RevealVideoPainter extends CustomPainter {
  RevealVideoPainter(this.video, this.time) : super(repaint: time);

  final RevealVideo video;

  final ValueListenable<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final s = (size.width / video.width) < (size.height / video.height)
        ? size.width / video.width
        : size.height / video.height;
    if (!(s > 0)) return;
    canvas
      ..save()
      ..translate(
        (size.width - video.width * s) / 2,
        (size.height - video.height * s) / 2,
      )
      ..scale(s);
    video.paint(canvas, time.value);
    canvas.restore();
  }

  @override
  bool shouldRepaint(RevealVideoPainter old) =>
      old.video != video || old.time != time;
}
