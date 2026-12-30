library;

import 'package:board_core/board_core.dart';
import 'package:pdf/pdf.dart';

import '../container/board_file.dart';
import '../svg/draw_ops.dart';
import '../svg/export_options.dart';
import 'pdf_fonts.dart';

const double _underlineOffset = 0.1;

const double _strikeOffset = 0.3;

const double _decorationThickness = 1 / 14;

final class PdfPagePainter {
  PdfPagePainter({
    required this.document,
    required this.graphics,
    required this.fonts,
    required this.images,
    required Affine2 base,
  }) : _ctm = base;

  final PdfDocument document;

  final PdfGraphics graphics;

  final PdfFontBook fonts;

  final Map<String, PdfImage?> images;

  Affine2 _ctm;

  void paint(DrawPage page) {
    final bg = page.background;
    if (bg != null && bg.alpha > 0) {
      _fill(FillOp(PathData.rect(page.area), ArtColor(bg)), 1, false);
    }
    _ops(page.paper, 1, false);
    final clip = page.clip;
    if (clip != null) {
      graphics.saveContext();
      _path(PathData.rect(clip));
      graphics.clipPath();
    }
    for (final n in page.nodes) {
      _ops(n.ops, 1, false);
    }
    if (clip != null) graphics.restoreContext();
  }

  void _ops(List<DrawOp> ops, double alpha, bool multiply) {
    for (final op in ops) {
      switch (op) {
        case FillOp():
          _fill(op, alpha, multiply);
        case StrokeOp():
          _stroke(op, alpha, multiply);
        case ShadowOp():
          _shadow(op, alpha);
        case TextLineOp():
          _text(op, alpha, multiply);
        case ImageOp():
          _image(op, alpha, multiply);
        case GroupOp():
          _group(op, alpha, multiply);
      }
    }
  }

  void _group(GroupOp op, double alpha, bool multiply) {
    if (op.children.isEmpty) return;
    final g = graphics..saveContext();
    final saved = _ctm;
    if (op.transform != Affine2.identity) {
      _concat(op.transform);
    }
    final clip = op.clip;
    if (clip != null) {
      _path(clip);
      g.clipPath(evenOdd: op.clipEvenOdd);
    }
    _ops(
      op.children,
      alpha * op.opacity,
      multiply || op.blend == BlendKind.multiply,
    );
    g.restoreContext();
    _ctm = saved;
  }

  void _fill(FillOp op, double alpha, bool multiply) {
    if (op.path.isEmpty) return;
    final g = graphics;
    switch (op.paint) {
      case ArtColor(:final color):
        final a = color.opacity * alpha;
        if (a <= 0) return;
        g.saveContext();
        _state(fill: a, multiply: multiply);
        g.setFillColor(_rgb(color));
        _path(op.path);
        g
          ..fillPath(evenOdd: op.evenOdd)
          ..restoreContext();
      case final ArtPaint gradient:
        final a = _meanAlpha(gradient) * alpha;
        if (a <= 0) return;
        g.saveContext();
        _path(op.path);
        g.clipPath(evenOdd: op.evenOdd);
        _state(fill: a, multiply: multiply);
        g
          ..applyShader(_shading(gradient))
          ..restoreContext();
    }
  }

  void _stroke(StrokeOp op, double alpha, bool multiply) {
    if (op.path.isEmpty || !(op.width > 0)) return;
    final g = graphics..saveContext();
    final ArtPaint paint = op.paint;
    final double a;
    if (paint case ArtColor(:final color)) {
      a = color.opacity * alpha;
      g.setStrokeColor(_rgb(color));
    } else {
      a = _meanAlpha(paint) * alpha;
      final m = _ctm;
      final matrix = g.getTransform()
        ..setValues(
          m.a,
          m.b,
          0,
          0,
          m.c,
          m.d,
          0,
          0,
          0,
          0,
          1,
          0,
          m.tx,
          m.ty,
          0,
          1,
        );
      g.setStrokePattern(
        PdfShadingPattern(document, shading: _shading(paint), matrix: matrix),
      );
    }
    if (a > 0) {
      _state(stroke: a, multiply: multiply);
      g
        ..setLineWidth(op.width)
        ..setLineCap(
          op.cap == LineCap.round ? PdfLineCap.round : PdfLineCap.butt,
        )
        ..setLineJoin(
          op.join == LineJoin.round ? PdfLineJoin.round : PdfLineJoin.miter,
        )
        ..setMiterLimit(4);
      if (op.dash.isNotEmpty) g.setLineDashPattern(op.dash);
      _path(op.path);
      g.strokePath();
    }
    g.restoreContext();
  }

  void _shadow(ShadowOp op, double alpha) {
    if (op.path.isEmpty) return;
    final base = op.color.opacity * alpha;
    if (base <= 0) return;
    final color = ArtColor(op.color.withOpacity(1));
    _fill(
      FillOp(op.path, ArtColor(op.color.withOpacity(base * 0.5))),
      1,
      false,
    );
    for (final (width, share) in [(1.0, 0.35), (2.0, 0.2), (3.0, 0.1)]) {
      _stroke(
        StrokeOp(
          op.path,
          color,
          width: width * op.sigma,
          cap: LineCap.round,
          join: LineJoin.round,
        ),
        base * share,
        false,
      );
    }
  }

  void _text(TextLineOp op, double alpha, bool multiply) {
    final g = graphics;
    for (final s in op.spans) {
      final style = s.style;
      final a = style.color.opacity * alpha;
      if (a <= 0) continue;
      final font = fonts.fontFor(style);
      final size = style.fontSize;
      g.saveContext();
      _state(fill: a, stroke: a, multiply: multiply);
      g.setFillColor(_rgb(style.color));
      final saved = _ctm;
      g.saveContext();
      _concat(Affine2(1, 0, 0, -1, s.x, op.baseline));
      g
        ..drawString(font, size, drawableText(font, s.text), 0, 0)
        ..restoreContext();
      _ctm = saved;
      final lines = [
        if (style.underline) op.baseline + _underlineOffset * size,
        if (style.strike) op.baseline - _strikeOffset * size,
      ];
      if (lines.isNotEmpty) {
        g
          ..setStrokeColor(_rgb(style.color))
          ..setLineWidth(size * _decorationThickness)
          ..setLineCap(PdfLineCap.butt);
        for (final y in lines) {
          g
            ..moveTo(s.x, y)
            ..lineTo(s.x + s.width, y)
            ..strokePath();
        }
      }
      g.restoreContext();
    }
  }

  void _image(ImageOp op, double alpha, bool multiply) {
    final a = op.opacity * alpha;
    if (a <= 0) return;
    final image = _imageOf(op.asset);
    final c = op.crop;
    final w = op.dst.width / c.width;
    final h = op.dst.height / c.height;
    final x = op.dst.left - c.left * w;
    final y = op.dst.top - c.top * h;
    if (image == null) {
      _fill(
        FillOp(PathData.rect(op.dst), const ArtColor(ColorValue(0xFFE8EAED))),
        a,
        multiply,
      );
      return;
    }
    final saved = _ctm;
    final g = graphics..saveContext();
    _state(fill: a, multiply: multiply);
    _concat(Affine2(w, 0, 0, -h, x, y + h));
    g
      ..drawImage(image, 0, 0, 1, 1)
      ..restoreContext();
    _ctm = saved;
    _hiddenWords(op.words, Rect2.fromLTWH(x, y, w, h));
  }

  void _hiddenWords(List<BackdropWord> words, Rect2 frame) {
    if (words.isEmpty) return;
    final font = fonts.hidden;
    final saved = _ctm;
    graphics.saveContext();
    _concat(Affine2(1, 0, 0, -1, frame.left, frame.top));
    for (final (:text, :box) in words) {
      final size = box.height * frame.height;
      final width = box.width * frame.width;
      if (text.isEmpty || !(size > 0) || !(width > 0)) continue;
      graphics.drawString(
        font,
        size,
        text,
        box.left * frame.width,
        -box.bottom * frame.height - font.descent * size,
        scale: width / (font.widthOf(text) * size),
        mode: PdfTextRenderingMode.invisible,
      );
    }
    graphics.restoreContext();
    _ctm = saved;
  }

  PdfImage? _imageOf(AssetBlob asset) => images.putIfAbsent(asset.id, () {
    try {
      return PdfImage.file(document, bytes: asset.bytes);
    } on Object {
      return null;
    }
  });

  void _state({double fill = 1, double stroke = 1, bool multiply = false}) {
    if (fill >= 1 && stroke >= 1 && !multiply) return;
    graphics.setGraphicState(
      PdfGraphicState(
        fillOpacity: fill.clamp(0.0, 1.0),
        strokeOpacity: stroke.clamp(0.0, 1.0),
        blendMode: multiply ? PdfBlendMode.multiply : null,
      ),
    );
  }

  void _concat(Affine2 m) {
    final matrix = graphics.getTransform()
      ..setValues(m.a, m.b, 0, 0, m.c, m.d, 0, 0, 0, 0, 1, 0, m.tx, m.ty, 0, 1);
    graphics.setTransform(matrix);
    _ctm = m.then(_ctm);
  }

  void _path(PathData path) {
    final g = graphics;
    var current = Vec2.zero;
    var start = Vec2.zero;
    for (final c in path.commands) {
      switch (c) {
        case MoveTo(:final p):
          g.moveTo(p.x, p.y);
          current = start = p;
        case LineTo(:final p):
          g.lineTo(p.x, p.y);
          current = p;
        case QuadTo(c: final k, :final p):
          final c1 = current + (k - current) * (2 / 3);
          final c2 = p + (k - p) * (2 / 3);
          g.curveTo(c1.x, c1.y, c2.x, c2.y, p.x, p.y);
          current = p;
        case CubicTo(:final c1, :final c2, :final p):
          g.curveTo(c1.x, c1.y, c2.x, c2.y, p.x, p.y);
          current = p;
        case ClosePath():
          g.closePath();
          current = start;
      }
    }
  }

  PdfShading _shading(ArtPaint paint) {
    final (colors, stops) = switch (paint) {
      ArtLinearGradient(:final colors, :final stops) => (colors, stops),
      ArtRadialGradient(:final colors, :final stops) => (colors, stops),
      ArtColor(:final color) => ([color, color], const [0.0, 1.0]),
    };
    final function = PdfBaseFunction.colorsAndStops(document, [
      for (final c in colors) _rgb(c),
    ], stops);
    return switch (paint) {
      ArtRadialGradient(:final center, :final radius) => PdfShading(
        document,
        shadingType: PdfShadingType.radial,
        function: function,
        start: PdfPoint(center.x, center.y),
        end: PdfPoint(center.x, center.y),
        radius0: 0,
        radius1: radius,
        extendStart: true,
        extendEnd: true,
      ),
      ArtLinearGradient(:final from, :final to) => PdfShading(
        document,
        shadingType: PdfShadingType.axial,
        function: function,
        start: PdfPoint(from.x, from.y),
        end: PdfPoint(to.x, to.y),
        extendStart: true,
        extendEnd: true,
      ),
      ArtColor() => PdfShading(
        document,
        shadingType: PdfShadingType.axial,
        function: function,
        start: const PdfPoint(0, 0),
        end: const PdfPoint(1, 0),
        extendStart: true,
        extendEnd: true,
      ),
    };
  }
}

PdfColor _rgb(ColorValue c) => PdfColor.fromInt(c.argb | 0xFF000000);

double _meanAlpha(ArtPaint paint) {
  final colors = switch (paint) {
    ArtColor(:final color) => [color],
    ArtLinearGradient(:final colors) => colors,
    ArtRadialGradient(:final colors) => colors,
  };
  if (colors.isEmpty) return 0;
  var sum = 0.0;
  for (final c in colors) {
    sum += c.opacity;
  }
  return sum / colors.length;
}
