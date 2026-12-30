library;

import 'dart:collection';
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/widgets.dart';

Map<String, Object?> thumbnailProps(ShapeDef def, StyleTheme style) => {
  ...style.propsFor(def.styleRole),
  ...def.initialProps,
};

final class ShapeThumbnailCache {
  ShapeThumbnailCache({this.capacity = 800});

  static final ShapeThumbnailCache shared = ShapeThumbnailCache();

  final int capacity;

  final LinkedHashMap<String, ui.Picture> _pictures =
      LinkedHashMap<String, ui.Picture>();

  int recorded = 0;

  int get length => _pictures.length;

  ui.Picture pictureFor(
    ShapeDef def,
    Map<String, Object?> props,
    double side, {
    ColorValue? ink,
  }) {
    final key =
        '${def.id}|${identityHashCode(def)}|${jsonHash(props)}|$side|'
        '${ink?.argb}';
    final hit = _pictures.remove(key);
    if (hit != null) {
      _pictures[key] = hit;
      return hit;
    }
    final picture = recordThumbnail(def, props, side, ink: ink);
    recorded++;
    _pictures[key] = picture;
    while (_pictures.length > capacity) {
      final oldest = _pictures.keys.first;
      _pictures.remove(oldest)!.dispose();
    }
    return picture;
  }

  void clear() {
    for (final p in _pictures.values) {
      p.dispose();
    }
    _pictures.clear();
  }
}

ui.Picture recordThumbnail(
  ShapeDef def,
  Map<String, Object?> props,
  double side, {
  ColorValue? ink,
}) {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final w = def.defaultWidth > 0 ? def.defaultWidth : 120.0;
  final h = def.defaultHeight > 0 ? def.defaultHeight : 80.0;
  final inner = side * 0.86;
  final ShapeGeometry geometry;
  try {
    geometry = def.build(ShapeBuildContext(w, h, def.resolveParams(const {})));
  } on Object {
    return recorder.endRecording();
  }
  final outline = toUiPath(geometry.outline);
  final drawnDetails = [
    for (final d in geometry.details)
      if (d.paint != DetailPaint.art) toUiPath(d.path).getBounds(),
  ];
  var bounds =
      geometry.outlinePaint == OutlinePaint.none && drawnDetails.isNotEmpty
      ? drawnDetails.first
      : outline.getBounds();
  for (final b in drawnDetails) {
    bounds = bounds.expandToInclude(b);
  }
  if (!bounds.isFinite || bounds.longestSide <= 0) {
    bounds = ui.Rect.fromLTWH(0, 0, w, h);
  }
  final scale = inner / bounds.longestSide;
  canvas
    ..translate(side / 2, side / 2)
    ..scale(scale)
    ..translate(-bounds.center.dx, -bounds.center.dy);

  var fill = Fill.fromJson(props[K.fill]);
  if (ink != null && fill is SolidFill) {
    final l = toUiColor(fill.color).computeLuminance();
    if (l > 0.85) {
      fill = const NoFill();
    } else if (l < 0.04) {
      fill = SolidFill(ink);
    }
  }
  final raw = StrokeSpec.fromProps(Props(props));
  final screenWidth = raw.isVisible ? 1.2 : 0.0;
  var stroke = raw.isVisible ? raw.copyWith(width: screenWidth / scale) : raw;
  if (ink != null && stroke.isVisible) stroke = stroke.copyWith(color: ink);
  final textColor =
      ink ?? ColorValue.fromJson(props[K.tColor]) ?? ColorValue.ink;

  final paintsFill =
      geometry.outlinePaint == OutlinePaint.fillAndStroke && fill is SolidFill;
  final paintsStroke =
      geometry.outlinePaint != OutlinePaint.none && stroke.isVisible;
  if (paintsFill) {
    canvas.drawPath(outline, ui.Paint()..color = toUiColor(fill.color));
  }
  if (paintsStroke) {
    drawStroke(canvas, outline, stroke);
  }
  for (final d in geometry.details) {
    _paintDetail(canvas, d, fill, stroke, textColor);
  }
  if (!paintsFill && !paintsStroke && geometry.details.isEmpty) {
    drawStroke(
      canvas,
      outline,
      StrokeSpec(
        color: ink ?? const ColorValue(0xFF9A9DA3),
        width: 1 / scale,
        dash: Dash.dashed,
      ),
    );
  }
  return recorder.endRecording();
}

void _paintDetail(
  ui.Canvas canvas,
  ShapeDetail d,
  Fill fill,
  StrokeSpec stroke,
  ColorValue textColor,
) {
  if (d.paint == DetailPaint.art) {
    paintArtDetail(canvas, d);
    return;
  }
  final path = toUiPath(d.path);
  void fillWith(ColorValue? c) {
    if (c != null) canvas.drawPath(path, ui.Paint()..color = toUiColor(c));
  }

  void strokeIt() => drawStroke(canvas, path, stroke);

  switch (d.paint) {
    case DetailPaint.stroke:
      strokeIt();
    case DetailPaint.fill:
      if (fill is SolidFill) fillWith(fill.color);
    case DetailPaint.fillAndStroke:
      if (fill is SolidFill) fillWith(fill.color);
      strokeIt();
    case DetailPaint.strokeFill:
      if (stroke.isVisible) fillWith(stroke.color);
    case DetailPaint.textFill:
      fillWith(textColor);
    case DetailPaint.art:
      break;
  }
}

class ShapeThumbnail extends StatelessWidget {
  const ShapeThumbnail({
    super.key,
    required this.def,
    required this.style,
    this.side = 36,
    this.cache,
    this.ink,
  });

  final ShapeDef def;

  final StyleTheme style;

  final double side;

  final ShapeThumbnailCache? cache;

  final Color? ink;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(side),
      painter: _ThumbnailPainter(
        def,
        thumbnailProps(def, style),
        side,
        cache ?? ShapeThumbnailCache.shared,
        ink == null ? null : ColorValue(ink!.toARGB32()),
      ),
    ),
  );
}

class _ThumbnailPainter extends CustomPainter {
  _ThumbnailPainter(this.def, this.props, this.side, this.cache, this.ink);

  final ShapeDef def;
  final Map<String, Object?> props;
  final double side;
  final ShapeThumbnailCache cache;
  final ColorValue? ink;

  @override
  void paint(ui.Canvas canvas, Size size) {
    canvas.drawPicture(cache.pictureFor(def, props, side, ink: ink));
  }

  @override
  bool shouldRepaint(_ThumbnailPainter old) =>
      !identical(old.def, def) ||
      old.side != side ||
      !jsonEquals(old.props, props) ||
      !identical(old.cache, cache) ||
      old.ink != ink;
}
