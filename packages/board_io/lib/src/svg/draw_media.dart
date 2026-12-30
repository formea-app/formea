library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../container/board_file.dart';
import 'draw_ops.dart';
import 'draw_paint.dart';
import 'draw_style.dart';
import 'draw_text.dart';

List<DrawOp> inkOps(InkNode node) {
  final opacity = node.opacity;
  if (opacity <= 0) return const [];
  final outline = strokeOutline(
    inkNodeLocalSamples(node),
    StrokeOutlineOptions.forBrush(node.brush, node.size),
  );
  if (outline.isEmpty) return const [];
  final highlighter = node.brush == InkBrush.highlighter;
  final fill = FillOp(
    outline,
    ArtColor(
      scaleAlpha(node.color, opacity * (highlighter ? highlighterOpacity : 1)),
    ),
  );
  return highlighter
      ? [
          GroupOp([fill], blend: BlendKind.multiply),
        ]
      : [fill];
}

List<DrawOp> imageOps(ImageNode node, Map<String, AssetBlob> assets) {
  final opacity = node.opacity;
  if (opacity <= 0) return const [];
  final w = node.w, h = node.h;
  final dst = Rect2.fromLTRB(
    math.min(0, w),
    math.min(0, h),
    math.max(0, w),
    math.max(0, h),
  );
  if (dst.isEmpty) return const [];
  final radius = math.min(node.corner, math.min(dst.width, dst.height) / 2);
  final id = node.asset;
  final blob = id == null ? null : assets[id];
  final crop = _crop(node.crop);
  final ops = blob != null
      ? <DrawOp>[
          ImageOp(
            dst: dst,
            crop: crop,
            asset: blob,
            opacity: opacity,
            alt: node.alt,
          ),
        ]
      : _imagePlaceholder(dst, opacity);
  if (radius > 0) {
    return [GroupOp(ops, clip: PathData.roundedRect(dst, radius))];
  }
  if (blob != null && crop != ImageNode.fullCrop) {
    return [GroupOp(ops, clip: PathData.rect(dst))];
  }
  return ops;
}

Rect2 _crop(Rect2 c) {
  final l = math.min(c.left, c.right).clamp(0.0, 1.0);
  final r = math.max(c.left, c.right).clamp(0.0, 1.0);
  final t = math.min(c.top, c.bottom).clamp(0.0, 1.0);
  final b = math.max(c.top, c.bottom).clamp(0.0, 1.0);
  return (r - l > 0 && b - t > 0)
      ? Rect2.fromLTRB(l, t, r, b)
      : ImageNode.fullCrop;
}

List<DrawOp> _imagePlaceholder(Rect2 dst, double opacity) {
  final ops = <DrawOp>[
    FillOp(
      PathData.rect(dst),
      ArtColor(scaleAlpha(imagePlaceholderFill, opacity)),
    ),
  ];
  final s = math.min(dst.width, dst.height) * 0.3;
  if (s < 4) return ops;
  final c = dst.center;
  final frame = Rect2.fromCenter(c, s, s * 0.8);
  final glyph = PathData.build((b) {
    b
      ..addRoundedRect(frame, s / 10)
      ..addEllipse(
        Rect2.fromCenter(
          Vec2(frame.left + frame.width * 0.7, frame.top + frame.height * 0.3),
          s / 6,
          s / 6,
        ),
      );
    final hills = [
      Vec2(frame.left, frame.bottom - frame.height * 0.15),
      Vec2(frame.left + frame.width * 0.35, frame.top + frame.height * 0.5),
      Vec2(frame.left + frame.width * 0.6, frame.top + frame.height * 0.75),
      Vec2(frame.left + frame.width * 0.75, frame.top + frame.height * 0.6),
      Vec2(frame.right, frame.bottom - frame.height * 0.2),
    ];
    b.moveTo(hills.first.x, hills.first.y);
    for (final p in hills.skip(1)) {
      b.lineTo(p.x, p.y);
    }
    b
      ..moveTo(frame.left - s * 0.1, frame.bottom + s * 0.1)
      ..lineTo(frame.right + s * 0.1, frame.top - s * 0.1);
  });
  ops.add(
    StrokeOp(
      glyph,
      ArtColor(scaleAlpha(imagePlaceholderGlyph, opacity)),
      width: math.max(1, s / 16),
      cap: LineCap.round,
      join: LineJoin.round,
    ),
  );
  return ops;
}

List<DrawOp> placeholderOps(
  Rect2 area,
  String label,
  TextMeasurer measurer, {
  bool centred = false,
}) {
  final rect = Rect2.fromLTRB(
    math.min(area.left, area.right),
    math.min(area.top, area.bottom),
    math.max(area.left, area.right),
    math.max(area.top, area.bottom),
  );
  final box = PathData.rect(rect);
  final ops = <DrawOp>[
    FillOp(box, const ArtColor(placeholderFill)),
    ...strokeOps(
      box,
      const StrokeSpec(color: placeholderColor, width: 1, dash: Dash.dashed),
    ),
  ];
  const pad = placeholderLabelPadding;
  if (label.isEmpty || rect.width <= 2 * pad || rect.height <= 2 * pad) {
    return ops;
  }
  final result = measurer.layout(
    TextLayoutRequest(
      text: RichText.plain(label),
      style: const TextStyleSpec(
        fontSize: placeholderLabelSize,
        color: placeholderColor,
      ),
      maxWidth: rect.width - 2 * pad,
      align: centred ? HAlign.center : HAlign.left,
    ),
  );
  final drop = centred
      ? math.max(0.0, (rect.height - result.height) / 2 - pad)
      : 0.0;
  final lines = textLineOps(result, rect.topLeft + Vec2(pad, pad + drop));
  if (lines.isNotEmpty) ops.add(GroupOp(lines, clip: box));
  return ops;
}
