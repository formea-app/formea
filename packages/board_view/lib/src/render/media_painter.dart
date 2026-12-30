library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import 'asset_images.dart';
import 'convert.dart';
import 'paint_context.dart';

const double highlighterOpacity = 0.35;

const ColorValue imagePlaceholderFill = ColorValue(0xFFE8EAED);

const ColorValue imagePlaceholderGlyph = ColorValue(0xFF9AA0A6);

PathData inkOutline(InkNode node) => strokeOutline(
  inkNodeLocalSamples(node),
  StrokeOutlineOptions.forBrush(node.brush, node.size),
);

void paintInk(ui.Canvas canvas, InkNode node, {List<InkSample>? samples}) {
  final opacity = node.opacity;
  if (opacity <= 0) return;
  final outline = samples == null
      ? inkOutline(node)
      : strokeOutline(
          samples,
          StrokeOutlineOptions.forBrush(node.brush, node.size),
        );
  if (outline.isEmpty) return;
  final highlighter = node.brush == InkBrush.highlighter;
  final paint = ui.Paint()
    ..isAntiAlias = true
    ..color = toUiColorWithOpacity(
      node.color,
      opacity * (highlighter ? highlighterOpacity : 1),
    );
  if (highlighter) paint.blendMode = ui.BlendMode.multiply;
  canvas.drawPath(toUiPath(outline), paint);
}

AssetImageState imageStateOf(ImageNode node, AssetImages? images) {
  final asset = node.asset;
  if (asset == null || images == null) return AssetImageStates.missing;
  return images.stateOf(asset);
}

void paintImage(ui.Canvas canvas, ImageNode node, PaintContext ctx) {
  final opacity = node.opacity;
  if (opacity <= 0) return;
  final w = node.w, h = node.h;
  final dst = ui.Rect.fromLTRB(
    math.min(0, w),
    math.min(0, h),
    math.max(0, w),
    math.max(0, h),
  );
  if (dst.isEmpty) return;
  final radius = math.min(node.corner, math.min(dst.width, dst.height) / 2);
  final clipped = radius > 0;
  if (clipped) {
    canvas
      ..save()
      ..clipRRect(ui.RRect.fromRectAndRadius(dst, ui.Radius.circular(radius)));
  }
  final state = imageStateOf(node, ctx.images);
  if (state is AssetImageReady) {
    final image = state.image;
    final iw = image.width.toDouble(), ih = image.height.toDouble();
    final c = node.crop;
    final l = (math.min(c.left, c.right).clamp(0.0, 1.0)) * iw;
    final r = (math.max(c.left, c.right).clamp(0.0, 1.0)) * iw;
    final t = (math.min(c.top, c.bottom).clamp(0.0, 1.0)) * ih;
    final b = (math.max(c.top, c.bottom).clamp(0.0, 1.0)) * ih;
    final src = (r - l > 0 && b - t > 0)
        ? ui.Rect.fromLTRB(l, t, r, b)
        : ui.Rect.fromLTWH(0, 0, iw, ih);
    canvas.drawImageRect(
      image,
      src,
      dst,
      ui.Paint()
        ..filterQuality = ui.FilterQuality.medium
        ..color = ui.Color.fromRGBO(0, 0, 0, opacity),
    );
  } else {
    _paintImagePlaceholder(
      canvas,
      dst,
      opacity,
      missing: state is AssetImageMissing,
    );
  }
  if (clipped) canvas.restore();
}

void _paintImagePlaceholder(
  ui.Canvas canvas,
  ui.Rect dst,
  double opacity, {
  required bool missing,
}) {
  canvas.drawRect(
    dst,
    ui.Paint()..color = toUiColorWithOpacity(imagePlaceholderFill, opacity),
  );
  final s = math.min(dst.width, dst.height) * 0.3;
  if (s < 4) return;
  final c = dst.center;
  final frame = ui.Rect.fromCenter(center: c, width: s, height: s * 0.8);
  final paint = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = math.max(1, s / 16)
    ..strokeJoin = ui.StrokeJoin.round
    ..strokeCap = ui.StrokeCap.round
    ..color = toUiColorWithOpacity(imagePlaceholderGlyph, opacity);
  canvas
    ..drawRRect(
      ui.RRect.fromRectAndRadius(frame, ui.Radius.circular(s / 10)),
      paint,
    )
    ..drawCircle(
      frame.topLeft.translate(frame.width * 0.7, frame.height * 0.3),
      s / 12,
      paint,
    )
    ..drawPath(
      ui.Path()
        ..moveTo(frame.left, frame.bottom - frame.height * 0.15)
        ..lineTo(
          frame.left + frame.width * 0.35,
          frame.top + frame.height * 0.5,
        )
        ..lineTo(
          frame.left + frame.width * 0.6,
          frame.top + frame.height * 0.75,
        )
        ..lineTo(
          frame.left + frame.width * 0.75,
          frame.top + frame.height * 0.6,
        )
        ..lineTo(frame.right, frame.bottom - frame.height * 0.2),
      paint,
    );
  if (missing) {
    canvas.drawLine(
      frame.bottomLeft.translate(-s * 0.1, s * 0.1),
      frame.topRight.translate(s * 0.1, -s * 0.1),
      paint,
    );
  }
}
