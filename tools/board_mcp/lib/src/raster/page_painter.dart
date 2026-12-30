library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart' show AssetBlob, sniffImage;
import 'package:board_io/draw.dart';
import 'package:image/image.dart' as img;

import 'coverage.dart';
import 'stroker.dart';
import 'surface.dart';

final class _Picture {
  _Picture(this.width, this.height, this.rgba);
  final int width, height;
  final Uint8List rgba;

  _Picture reduced(int f) {
    final w = math.max(1, width ~/ f), h = math.max(1, height ~/ f);
    final out = Uint8List(w * h * 4);
    final n = f * f;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        var r = 0, g = 0, b = 0, a = 0;
        for (var j = 0; j < f; j++) {
          var i = ((y * f + j) * width + x * f) * 4;
          for (var k = 0; k < f; k++, i += 4) {
            final pa = rgba[i + 3];
            r += rgba[i] * pa;
            g += rgba[i + 1] * pa;
            b += rgba[i + 2] * pa;
            a += pa;
          }
        }
        final o = (y * w + x) * 4;
        if (a > 0) {
          out[o] = r ~/ a;
          out[o + 1] = g ~/ a;
          out[o + 2] = b ~/ a;
          out[o + 3] = a ~/ n;
        }
      }
    }
    return _Picture(w, h, out);
  }
}

final class _Glyph {
  _Glyph(this.width, this.height, this.alpha, this.dx, this.dy, this.advance);
  final int width, height;
  final Uint8List alpha;
  final int dx, dy, advance;
}

final class PagePainter {
  PagePainter(int width, int height) : surface = Surface(0, 0, width, height) {
    surface.clear(255, 255, 255);
  }

  static const int maxImagePixels = 40 * 1000 * 1000;

  static const int maxImageBytes = 48 << 20;

  final Surface surface;

  int undecodedImages = 0;

  bool approximatedText = false;

  final Map<String, _Picture?> _pictures = {};
  final Map<(String, int), _Picture> _reduced = {};
  final Map<(int, int), _Glyph?> _glyphs = {};

  void paint(DrawPage page, Affine2 toDevice) {
    final all = Clip(0, 0, surface.width, surface.height);
    if (page.background case final colour?) {
      _fill(
        _polygons(PathData.rect(page.area), toDevice),
        ArtColor(colour),
        toDevice,
        surface,
        all,
      );
    }
    for (final op in page.paper) {
      _op(op, toDevice, surface, all);
    }
    final clip = switch (page.clip) {
      null => all,
      final r => _clipTo(PathData.rect(r), toDevice, all, evenOdd: false),
    };
    if (clip.isEmpty) return;
    for (final node in page.nodes) {
      for (final op in node.ops) {
        _op(op, toDevice, surface, clip);
      }
    }
  }

  void _op(DrawOp op, Affine2 m, Surface dst, Clip clip) {
    switch (op) {
      case FillOp():
        _fill(
          _polygons(op.path, m),
          op.paint,
          m,
          dst,
          clip,
          evenOdd: op.evenOdd,
        );
      case StrokeOp():
        final unit = _unit(m);
        final polygons = strokePolygons(
          op.path,
          width: op.width,
          cap: op.cap,
          join: op.join,
          dash: op.dash,
          tolerance: _tolerance(unit),
          detail: unit,
        );
        _fill(
          [for (final p in polygons) _mapped(p, m)],
          op.paint,
          m,
          dst,
          clip,
        );
      case ShadowOp():
        break;
      case TextLineOp():
        _text(op, m, dst, clip);
      case ImageOp():
        _image(op, m, dst, clip);
      case GroupOp():
        _group(op, m, dst, clip);
    }
  }

  void _group(GroupOp op, Affine2 parent, Surface dst, Clip outer) {
    if (op.opacity <= 0) return;
    final m = op.transform.then(parent);
    final clip = switch (op.clip) {
      null => outer,
      final path => _clipTo(path, m, outer, evenOdd: op.clipEvenOdd),
    };
    if (clip.isEmpty) return;
    if (!op.isComposited) {
      for (final child in op.children) {
        _op(child, m, dst, clip);
      }
      return;
    }
    final box = _pixels(m.applyToRect(op.innerBounds), clip, dst);
    if (box == null) return;
    final layer = Surface(box.$1, box.$2, box.$3 - box.$1, box.$4 - box.$2);
    for (final child in op.children) {
      _op(child, m, layer, clip);
    }
    dst.composite(
      layer,
      opacity: op.opacity,
      multiply: op.blend == BlendKind.multiply,
    );
  }

  static double _unit(Affine2 m) {
    final d = math.sqrt(m.determinant.abs());
    return d.isFinite && d > 0 ? d : 1;
  }

  static double _tolerance(double unit) => (0.3 / unit).clamp(0.01, 0.25);

  List<List<double>> _polygons(PathData path, Affine2 m) => [
    for (final line in path.flatten(tolerance: _tolerance(_unit(m))))
      [
        for (final p in line.points) ...[
          m.a * p.x + m.c * p.y + m.tx,
          m.b * p.x + m.d * p.y + m.ty,
        ],
      ],
  ];

  static List<double> _mapped(List<double> xy, Affine2 m) {
    final out = List<double>.filled(xy.length, 0);
    for (var i = 0; i + 1 < xy.length; i += 2) {
      out[i] = m.a * xy[i] + m.c * xy[i + 1] + m.tx;
      out[i + 1] = m.b * xy[i] + m.d * xy[i + 1] + m.ty;
    }
    return out;
  }

  static (int, int, int, int)? _pixels(Rect2 r, Clip clip, Surface dst) {
    if (!(r.left.isFinite &&
        r.top.isFinite &&
        r.right.isFinite &&
        r.bottom.isFinite)) {
      return null;
    }
    final lo = math.max(clip.left, dst.left);
    final to = math.max(clip.top, dst.top);
    final ro = math.min(clip.right, dst.left + dst.width);
    final bo = math.min(clip.bottom, dst.top + dst.height);
    if (r.right <= lo || r.bottom <= to || r.left >= ro || r.top >= bo) {
      return null;
    }
    final l = math.max(lo, r.left.floor());
    final t = math.max(to, r.top.floor());
    final rr = math.min(ro, r.right.ceil());
    final b = math.min(bo, r.bottom.ceil());
    return rr > l && b > t ? (l, t, rr, b) : null;
  }

  static Rect2? _boundsOf(List<List<double>> polygons) {
    var l = double.infinity, t = double.infinity;
    var r = double.negativeInfinity, b = double.negativeInfinity;
    for (final p in polygons) {
      for (var i = 0; i + 1 < p.length; i += 2) {
        final x = p[i], y = p[i + 1];
        if (!x.isFinite || !y.isFinite) return null;
        if (x < l) l = x;
        if (x > r) r = x;
        if (y < t) t = y;
        if (y > b) b = y;
      }
    }
    return l <= r && t <= b ? Rect2.fromLTRB(l, t, r, b) : null;
  }

  void _fill(
    List<List<double>> polygons,
    ArtPaint paint,
    Affine2 m,
    Surface dst,
    Clip clip, {
    bool evenOdd = false,
  }) {
    final bounds = _boundsOf(polygons);
    if (bounds == null) return;
    final box = _pixels(bounds, clip, dst);
    if (box == null) return;
    final (l, t, r, b) = box;
    final mask = Coverage(l, t, r - l, b - t);
    for (final p in polygons) {
      mask.polygon(p);
    }
    final shade = _shader(paint, m);
    if (shade == null) return;
    final row = Float32List(r - l);
    final first = math.max(0, mask.firstRow);
    final last = math.min(b - t - 1, mask.lastRow);
    for (var y = first; y <= last; y++) {
      mask.row(y, row, evenOdd: evenOdd);
      final py = t + y;
      var i = ((py - dst.top) * dst.width + (l - dst.left)) * 4;
      for (var x = 0; x < row.length; x++, i += 4) {
        final cover = row[x];
        if (cover <= 0.002) continue;
        final argb = shade(l + x, py);
        final a = ((argb >>> 24) * cover * clip.at(l + x, py) / 255 + 0.5)
            .floor();
        if (a <= 0) continue;
        dst.over(
          i,
          (((argb >> 16) & 0xFF) * a + 127) ~/ 255,
          (((argb >> 8) & 0xFF) * a + 127) ~/ 255,
          ((argb & 0xFF) * a + 127) ~/ 255,
          a,
        );
      }
    }
  }

  static int Function(int x, int y)? _shader(ArtPaint paint, Affine2 m) {
    switch (paint) {
      case ArtColor(:final color):
        final argb = color.argb;
        if (argb >>> 24 == 0) return null;
        return (_, _) => argb;
      case ArtLinearGradient(
        :final from,
        :final to,
        :final stops,
        :final colors,
      ):
        final inv = m.inverted();
        final d = to - from;
        final len2 = d.lengthSquared;
        if (inv == null || colors.isEmpty) return null;
        return (x, y) {
          final p = inv.apply(Vec2(x + 0.5, y + 0.5));
          final t = len2 == 0
              ? 0.0
              : ((p.x - from.x) * d.x + (p.y - from.y) * d.y) / len2;
          return _ramp(stops, colors, t);
        };
      case ArtRadialGradient(
        :final center,
        :final radius,
        :final stops,
        :final colors,
      ):
        final inv = m.inverted();
        if (inv == null || colors.isEmpty) return null;
        return (x, y) {
          final p = inv.apply(Vec2(x + 0.5, y + 0.5));
          final t = radius > 0 ? (p - center).length / radius : 0.0;
          return _ramp(stops, colors, t);
        };
    }
  }

  static int _ramp(List<double> stops, List<ColorValue> colors, double t) {
    final n = math.min(stops.length, colors.length);
    if (n == 0) return colors.first.argb;
    if (!(t > stops[0])) return colors[0].argb;
    for (var i = 1; i < n; i++) {
      if (t <= stops[i]) {
        final span = stops[i] - stops[i - 1];
        final k = span > 0 ? (t - stops[i - 1]) / span : 1.0;
        final a = colors[i - 1].argb, b = colors[i].argb;
        int mix(int shift) {
          final x = (a >> shift) & 0xFF, y = (b >> shift) & 0xFF;
          return (x + (y - x) * k).round().clamp(0, 255);
        }

        return (mix(24) << 24) | (mix(16) << 16) | (mix(8) << 8) | mix(0);
      }
    }
    return colors[n - 1].argb;
  }

  Clip _clipTo(PathData path, Affine2 m, Clip outer, {required bool evenOdd}) {
    final polygons = _polygons(path, m);
    final bounds = _boundsOf(polygons);
    const nothing = Clip(0, 0, 0, 0);
    if (bounds == null) return nothing;
    final box = _pixels(bounds, outer, surface);
    if (box == null) return nothing;
    final (l, t, r, b) = box;
    final w = r - l, h = b - t;
    final mask = Coverage(l, t, w, h);
    for (final p in polygons) {
      mask.polygon(p);
    }
    final alpha = Uint8List(w * h);
    final row = Float32List(w);
    var whole = true;
    for (var y = 0; y < h; y++) {
      mask.row(y, row, evenOdd: evenOdd);
      for (var x = 0; x < w; x++) {
        final a = (row[x] * outer.at(l + x, t + y) + 0.5).floor();
        alpha[y * w + x] = a;
        if (a < 255) whole = false;
      }
    }
    return Clip(l, t, r, b, whole ? null : alpha);
  }

  _Picture? _decode(AssetBlob asset) => _pictures.putIfAbsent(asset.id, () {
    final bytes = asset.bytes;
    if (bytes.length > maxImageBytes) return null;
    final sniffed = sniffImage(bytes);
    final w = sniffed?.width, h = sniffed?.height;
    if (w == null || h == null || w <= 0 || h <= 0 || w * h > maxImagePixels) {
      return null;
    }
    try {
      var image = img.decodeImage(bytes);
      if (image == null) return null;
      image = img.bakeOrientation(image);
      if (image.numChannels != 4 ||
          image.format != img.Format.uint8 ||
          image.hasPalette) {
        image = image.convert(format: img.Format.uint8, numChannels: 4);
      }
      return _Picture(
        image.width,
        image.height,
        Uint8List.fromList(image.getBytes(order: img.ChannelOrder.rgba)),
      );
    } on Object {
      return null;
    }
  });

  void _image(ImageOp op, Affine2 m, Surface dst, Clip clip) {
    if (op.opacity <= 0 || op.dst.isEmpty || op.crop.isEmpty) return;
    final box = _pixels(m.applyToRect(op.dst), clip, dst);
    final inv = m.inverted();
    if (box == null || inv == null) return;
    var picture = _decode(op.asset);
    if (picture == null) {
      undecodedImages++;
      _fill(
        _polygons(PathData.rect(op.dst), m),
        const ArtColor(ColorValue(0xFFE8EAED)),
        m,
        dst,
        clip,
      );
      return;
    }
    final across = op.crop.width * picture.width / (op.dst.width * _unit(m));
    final factor = across.isFinite ? across.floor().clamp(1, 64) : 1;
    if (factor > 1) {
      final whole = picture;
      picture = _reduced.putIfAbsent((
        op.asset.id,
        factor,
      ), () => whole.reduced(factor));
    }
    final pw = picture.width, ph = picture.height;
    final src = picture.rgba;
    final cx = op.crop.left * pw, cy = op.crop.top * ph;
    final cw = op.crop.width * pw, ch = op.crop.height * ph;
    final opacity = op.opacity.clamp(0.0, 1.0);
    final (l, t, r, b) = box;
    for (var y = t; y < b; y++) {
      var i = ((y - dst.top) * dst.width + (l - dst.left)) * 4;
      for (var x = l; x < r; x++, i += 4) {
        final px = inv.a * (x + 0.5) + inv.c * (y + 0.5) + inv.tx;
        final py = inv.b * (x + 0.5) + inv.d * (y + 0.5) + inv.ty;
        final u = (px - op.dst.left) / op.dst.width;
        final v = (py - op.dst.top) / op.dst.height;
        if (u < 0 || u > 1 || v < 0 || v > 1) continue;
        final sx = (cx + u * cw - 0.5).clamp(0.0, pw - 1.0);
        final sy = (cy + v * ch - 0.5).clamp(0.0, ph - 1.0);
        final x0 = sx.floor(), y0 = sy.floor();
        final x1 = math.min(x0 + 1, pw - 1), y1 = math.min(y0 + 1, ph - 1);
        final fx = sx - x0, fy = sy - y0;
        final i00 = (y0 * pw + x0) * 4, i10 = (y0 * pw + x1) * 4;
        final i01 = (y1 * pw + x0) * 4, i11 = (y1 * pw + x1) * 4;
        double mix(int k) =>
            (src[i00 + k] * (1 - fx) + src[i10 + k] * fx) * (1 - fy) +
            (src[i01 + k] * (1 - fx) + src[i11 + k] * fx) * fy;
        final a = (mix(3) * opacity * clip.at(x, y) / 255 + 0.5).floor();
        if (a <= 0) continue;
        dst.over(
          i,
          (mix(0) * a / 255).round(),
          (mix(1) * a / 255).round(),
          (mix(2) * a / 255).round(),
          a,
        );
      }
    }
  }

  static final Map<int, int> _folded = Map.fromIterables(
    'ÀÁÂÃÄÅàáâãäåÇçÈÉÊËèéêëÌÍÎÏìíîïÑñÒÓÔÕÖØòóôõöøÙÚÛÜùúûüÝýÿ¿¡«»“”‘’–—…'.runes,
    'AAAAAAaaaaaaCcEEEEeeeeIIIIiiiiNnOOOOOOooooooUUUUuuuuYyy?!""""\'\'--.'
        .runes,
  );

  _Glyph? _glyph(img.BitmapFont font, int size, int code) =>
      _glyphs.putIfAbsent((size, code), () {
        final ch = font.characters[code];
        if (ch == null) return null;
        final alpha = Uint8List(ch.width * ch.height);
        for (var y = 0; y < ch.height; y++) {
          for (var x = 0; x < ch.width; x++) {
            alpha[y * ch.width + x] = ch.image.getPixel(x, y).a.toInt();
          }
        }
        return _Glyph(
          ch.width,
          ch.height,
          alpha,
          ch.xOffset,
          ch.yOffset,
          ch.xAdvance,
        );
      });

  void _text(TextLineOp line, Affine2 m, Surface dst, Clip clip) {
    final inv = m.inverted();
    if (inv == null) return;
    final unit = _unit(m);
    for (final span in line.spans) {
      final size = span.style.fontSize;
      if (!(size > 0) || !size.isFinite || span.text.trim().isEmpty) continue;
      final pixels = size * unit;
      final argb = span.style.color.argb;
      if (pixels < 4) {
        _fill(
          _polygons(
            PathData.rect(
              Rect2.fromLTWH(
                span.x,
                line.baseline - size * 0.55,
                span.width,
                size * 0.4,
              ),
            ),
            m,
          ),
          ArtColor(ColorValue((argb & 0x00FFFFFF) | 0x66000000)),
          m,
          dst,
          clip,
        );
        continue;
      }
      final (font, fontSize) = pixels <= 17
          ? (img.arial14, 14)
          : pixels <= 30
          ? (img.arial24, 24)
          : (img.arial48, 48);
      final g = size / fontSize;
      final glyphs = <_Glyph>[];
      for (final rune in span.text.runes) {
        var code = rune;
        if (_folded[rune] case final plain?) {
          code = plain;
          approximatedText = true;
        }
        var glyph = _glyph(font, fontSize, code);
        if (glyph == null) {
          approximatedText = true;
          glyph = _glyph(font, fontSize, 0x3F);
        }
        if (glyph != null) glyphs.add(glyph);
      }
      final natural = glyphs.fold<double>(0, (w, c) => w + c.advance) * g;
      if (natural <= 0) continue;
      final k = span.width > 0 ? (span.width / natural).clamp(0.6, 1.25) : 1.0;
      var pen = span.x + (span.width > 0 ? (span.width - natural * k) / 2 : 0);
      final top = line.baseline - font.base * g;
      for (final glyph in glyphs) {
        if (glyph.width > 0 && glyph.height > 0) {
          _paintGlyph(
            glyph,
            Rect2.fromLTWH(
              pen + glyph.dx * g * k,
              top + glyph.dy * g,
              glyph.width * g * k,
              glyph.height * g,
            ),
            m,
            inv,
            argb,
            bold: span.style.bold,
            dst: dst,
            clip: clip,
          );
        }
        pen += glyph.advance * g * k;
      }
    }
  }

  void _paintGlyph(
    _Glyph glyph,
    Rect2 at,
    Affine2 m,
    Affine2 inv,
    int argb, {
    required bool bold,
    required Surface dst,
    required Clip clip,
  }) {
    final box = _pixels(m.applyToRect(at).inflate(1), clip, dst);
    if (box == null) return;
    final (l, t, r, b) = box;
    final gw = glyph.width, gh = glyph.height;
    final alpha = glyph.alpha;
    double sample(double u, double v) {
      if (u <= -1 || v <= -1 || u >= gw || v >= gh) return 0;
      final x0 = u.floor(), y0 = v.floor();
      final fx = u - x0, fy = v - y0;
      double px(int x, int y) =>
          x < 0 || y < 0 || x >= gw || y >= gh ? 0 : alpha[y * gw + x] / 255;
      return (px(x0, y0) * (1 - fx) + px(x0 + 1, y0) * fx) * (1 - fy) +
          (px(x0, y0 + 1) * (1 - fx) + px(x0 + 1, y0 + 1) * fx) * fy;
    }

    final shift = bold ? 0.8 * gw / (at.width * _unit(m)) : 0.0;
    final colourA = argb >>> 24;
    final cr = (argb >> 16) & 0xFF, cg = (argb >> 8) & 0xFF, cb = argb & 0xFF;
    for (var y = t; y < b; y++) {
      var i = ((y - dst.top) * dst.width + (l - dst.left)) * 4;
      for (var x = l; x < r; x++, i += 4) {
        final px = inv.a * (x + 0.5) + inv.c * (y + 0.5) + inv.tx;
        final py = inv.b * (x + 0.5) + inv.d * (y + 0.5) + inv.ty;
        final u = (px - at.left) / at.width * gw - 0.5;
        final v = (py - at.top) / at.height * gh - 0.5;
        var cover = sample(u, v);
        if (bold) cover = math.max(cover, sample(u - shift, v));
        if (cover <= 0.01) continue;
        final a = (colourA * cover * clip.at(x, y) / 255 + 0.5).floor();
        if (a <= 0) continue;
        dst.over(
          i,
          (cr * a + 127) ~/ 255,
          (cg * a + 127) ~/ 255,
          (cb * a + 127) ~/ 255,
          a,
        );
      }
    }
  }
}
