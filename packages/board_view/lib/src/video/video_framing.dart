library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

final class VideoFraming {
  const VideoFraming({
    required this.width,
    required this.height,
    required this.scale,
    required this.origin,
  });

  factory VideoFraming.ofView(
    Rect2 view, {
    required double width,
    required double height,
  }) => VideoFraming(
    width: width,
    height: height,
    scale: math.max(1e-6, width / math.max(view.width, 1e-9)),
    origin: view.topLeft,
  );

  factory VideoFraming.fit(
    Rect2 content, {
    required double width,
    required double height,
    double margin = 0.06,
  }) {
    final m = margin * math.min(width, height);
    final cw = math.max(content.width, 1.0);
    final ch = math.max(content.height, 1.0);
    final scale = math.max(
      1e-6,
      math.min((width - 2 * m) / cw, (height - 2 * m) / ch),
    );
    final c = content.center;
    return VideoFraming(
      width: width,
      height: height,
      scale: scale,
      origin: Vec2(c.x - width / 2 / scale, c.y - height / 2 / scale),
    );
  }

  final double width;

  final double height;

  final double scale;

  final Vec2 origin;

  Rect2 get visibleRect =>
      Rect2.fromLTWH(origin.x, origin.y, width / scale, height / scale);

  ui.Offset toFrame(Vec2 p) =>
      ui.Offset((p.x - origin.x) * scale, (p.y - origin.y) * scale);

  Vec2 toPage(ui.Offset o) =>
      Vec2(origin.x + o.dx / scale, origin.y + o.dy / scale);

  void apply(ui.Canvas canvas) {
    canvas
      ..scale(scale)
      ..translate(-origin.x, -origin.y);
  }
}
