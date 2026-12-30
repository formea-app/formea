library;

import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../carry/picture_document.dart';
import '../drawio/drawio_original.dart' show isDrawioKey;
import '../font/font_subset.dart';
import 'draw_ops.dart';
import 'export_options.dart';
import 'svg_markup.dart';

final class SvgWriter {
  SvgWriter({
    required this.metadata,
    this.fonts = const [],
    String idPrefix = 'board',
  }) : _prefix = safeIdPrefix(idPrefix);

  final ExportMetadata metadata;

  final List<ExportFont> fonts;

  final String _prefix;
  final StringBuffer _defs = StringBuffer();
  final StringBuffer _body = StringBuffer();
  final Map<ExportFont, Set<int>> _characters = {};
  int _nextId = 0;
  String? _shadowFilter;
  Rect2 _area = Rect2.zero;

  String write(DrawPage page, {Uint8List? document}) {
    _area = page.area;
    final a = page.area;
    final bg = page.background;
    if (bg != null && bg.alpha > 0) {
      _body.write(
        '<rect x="${svgNumber(a.left)}" y="${svgNumber(a.top)}" '
        'width="${svgNumber(a.width)}" height="${svgNumber(a.height)}"'
        '${_paint(ArtColor(bg), 'fill')}/>\n',
      );
    }
    _ops(page.paper);
    final clip = page.clip;
    if (clip != null) {
      final id = _newId('clip');
      _defs.write(
        '<clipPath id="$id" clipPathUnits="userSpaceOnUse">'
        '<path d="${svgPath(PathData.rect(clip))}"/></clipPath>\n',
      );
      _body.write('<g clip-path="url(#$id)">\n');
    }
    for (final n in page.nodes) {
      _node(n);
    }
    if (clip != null) _body.write('</g>\n');
    _fontFaces();

    final out = StringBuffer()
      ..write(
        '<svg xmlns="http://www.w3.org/2000/svg" '
        'xmlns:xlink="http://www.w3.org/1999/xlink" version="1.1" '
        'width="${svgNumber(a.width)}" height="${svgNumber(a.height)}" '
        'viewBox="${svgNumber(a.left)} ${svgNumber(a.top)} '
        '${svgNumber(a.width)} ${svgNumber(a.height)}">\n',
      );
    if (document != null) out.write(svgDocument(document));
    if (_defs.isNotEmpty) {
      out
        ..write('<defs>\n')
        ..write(_defs)
        ..write('</defs>\n');
    }
    out
      ..write(_body)
      ..write('</svg>\n');
    return out.toString();
  }

  String _newId(String kind) => '$_prefix-$kind${++_nextId}';

  void _node(NodeDrawing n) {
    final node = n.node;
    final attrs = StringBuffer(' data-id="${xmlAttr(node.id.value)}"');
    final name = node.name;
    if (metadata.names && name != null && name.isNotEmpty) {
      attrs.write(' data-name="${xmlAttr(name)}"');
    }
    final sorted = SplayTreeMap<String, String>.of(node.data)
      ..removeWhere((key, _) => isDrawioKey(key));
    if (metadata.data && sorted.isNotEmpty) {
      attrs.write(' data-node-data="${xmlAttr(jsonEncode(sorted))}"');
    }
    _body.write('<g$attrs>\n');
    final link = metadata.links ? node.link : null;
    if (link != null) _body.write('<a xlink:href="${xmlAttr(link)}">\n');
    _ops(n.ops);
    if (link != null) _body.write('</a>\n');
    _body.write('</g>\n');
  }

  void _ops(List<DrawOp> ops) {
    for (final op in ops) {
      switch (op) {
        case FillOp():
          _fill(op);
        case StrokeOp():
          _stroke(op);
        case ShadowOp():
          _shadow(op);
        case TextLineOp():
          _textLine(op);
        case ImageOp():
          _image(op);
        case GroupOp():
          _group(op);
      }
    }
  }

  void _fill(FillOp op) {
    if (op.path.isEmpty) return;
    _body.write(
      '<path d="${svgPath(op.path)}"${_paint(op.paint, 'fill')}'
      '${op.evenOdd ? ' fill-rule="evenodd"' : ''}/>\n',
    );
  }

  void _stroke(StrokeOp op) {
    if (op.path.isEmpty) return;
    final b = StringBuffer(
      '<path d="${svgPath(op.path)}" fill="none"${_paint(op.paint, 'stroke')}'
      ' stroke-width="${svgNumber(op.width)}"',
    );
    if (op.cap == LineCap.round) b.write(' stroke-linecap="round"');
    if (op.join == LineJoin.round) b.write(' stroke-linejoin="round"');
    if (op.dash.isNotEmpty) {
      b.write(' stroke-dasharray="${op.dash.map(svgNumber).join(' ')}"');
    }
    _body.write('$b/>\n');
  }

  void _shadow(ShadowOp op) {
    if (op.path.isEmpty) return;
    final filter = _shadowFilter ??= _defineShadow(op.sigma);
    _body.write(
      '<path d="${svgPath(op.path)}"${_paint(ArtColor(op.color), 'fill')}'
      ' filter="url(#$filter)"/>\n',
    );
  }

  String _defineShadow(double sigma) {
    final id = _newId('shadow');
    final r = _area.inflate(4 * sigma + 2);
    _defs.write(
      '<filter id="$id" filterUnits="userSpaceOnUse" '
      'x="${svgNumber(r.left)}" y="${svgNumber(r.top)}" '
      'width="${svgNumber(r.width)}" height="${svgNumber(r.height)}" '
      'color-interpolation-filters="sRGB">'
      '<feGaussianBlur stdDeviation="${svgNumber(sigma)}"/></filter>\n',
    );
    return id;
  }

  void _group(GroupOp op) {
    if (op.children.isEmpty) return;
    final attrs = StringBuffer();
    final t = svgTransform(op.transform);
    if (t != null) attrs.write(' transform="$t"');
    final clip = op.clip;
    if (clip != null) {
      final id = _newId('clip');
      _defs.write(
        '<clipPath id="$id" clipPathUnits="userSpaceOnUse">'
        '<path d="${svgPath(clip)}"'
        '${op.clipEvenOdd ? ' clip-rule="evenodd"' : ''}/></clipPath>\n',
      );
      attrs.write(' clip-path="url(#$id)"');
    }
    if (op.opacity < 1) attrs.write(' opacity="${svgNumber(op.opacity)}"');
    if (op.blend == BlendKind.multiply) {
      attrs.write(' style="mix-blend-mode:multiply"');
    }
    if (attrs.isEmpty) {
      _ops(op.children);
      return;
    }
    _body.write('<g$attrs>\n');
    _ops(op.children);
    _body.write('</g>\n');
  }

  void _textLine(TextLineOp op) {
    final y = svgNumber(op.baseline);
    for (final s in op.spans) {
      _useFont(s.style, s.text);
    }
    if (op.spans.length == 1) {
      final s = op.spans.single;
      _body.write(
        '<text xml:space="preserve" x="${svgNumber(s.x)}" y="$y"'
        '${_textStyle(s.style)}>${xmlText(s.text)}</text>\n',
      );
      return;
    }
    _body.write('<text xml:space="preserve" y="$y">');
    for (final s in op.spans) {
      _body.write(
        '<tspan x="${svgNumber(s.x)}"${_textStyle(s.style)}>'
        '${xmlText(s.text)}</tspan>',
      );
    }
    _body.write('</text>\n');
  }

  String _textStyle(TextStyleSpec s) {
    final b = StringBuffer(
      ' font-family="${xmlAttr(svgFontFamily(s.font))}"'
      ' font-size="${svgNumber(s.fontSize)}"',
    );
    if (s.bold) b.write(' font-weight="700"');
    if (s.italic) b.write(' font-style="italic"');
    b.write(_paint(ArtColor(s.color), 'fill'));
    final deco = [if (s.underline) 'underline', if (s.strike) 'line-through'];
    if (deco.isNotEmpty) b.write(' text-decoration="${deco.join(' ')}"');
    return b.toString();
  }

  void _useFont(TextStyleSpec style, String text) {
    int misses(ExportFont f) =>
        (f.italic == style.italic ? 0 : 2) + (f.bold == style.bold ? 0 : 1);
    final family = style.font.toLowerCase();
    ExportFont? best;
    for (final f in fonts) {
      if (f.family.toLowerCase() != family) continue;
      if (best == null || misses(f) < misses(best)) best = f;
    }
    if (best != null) (_characters[best] ??= {}).addAll(text.runes);
  }

  void _fontFaces() {
    if (_characters.isEmpty) return;
    final css = StringBuffer();
    for (final f in fonts) {
      final characters = _characters[f];
      if (characters == null) continue;
      final part = ExportFont(
        family: f.family,
        bold: f.bold,
        italic: f.italic,
        bytes: subsetFont(f.bytes, characters),
      );
      final family = f.family.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
      css.write(
        '@font-face{font-family:"$family";'
        'font-weight:${f.bold ? 700 : 400};'
        'font-style:${f.italic ? 'italic' : 'normal'};'
        'src:url("data:${part.mime};base64,${base64.encode(part.bytes)}")}\n',
      );
    }
    _defs.write('<style type="text/css">${xmlText(css.toString())}</style>\n');
  }

  void _image(ImageOp op) {
    final c = op.crop;
    final w = op.dst.width / c.width;
    final h = op.dst.height / c.height;
    final x = op.dst.left - c.left * w;
    final y = op.dst.top - c.top * h;
    final b = StringBuffer(
      '<image x="${svgNumber(x)}" y="${svgNumber(y)}" '
      'width="${svgNumber(w)}" height="${svgNumber(h)}" '
      'preserveAspectRatio="none"',
    );
    if (op.opacity < 1) b.write(' opacity="${svgNumber(op.opacity)}"');
    final alt = op.alt;
    if (metadata.names && alt != null && alt.isNotEmpty) {
      b.write(' aria-label="${xmlAttr(alt)}"');
    }
    b.write(
      ' xlink:href="data:${safeImageMime(op.asset.mime)};base64,'
      '${base64.encode(op.asset.bytes)}"/>\n',
    );
    _body.write(b);
  }

  String _paint(ArtPaint paint, String prop) {
    switch (paint) {
      case ArtColor(:final color):
        final a = color.alpha < 255
            ? ' $prop-opacity="${svgAlpha(color)}"'
            : '';
        return ' $prop="${svgColor(color)}"$a';
      case ArtLinearGradient(
        :final from,
        :final to,
        :final stops,
        :final colors,
      ):
        final id = _newId('grad');
        _defs.write(
          '<linearGradient id="$id" gradientUnits="userSpaceOnUse" '
          'x1="${svgNumber(from.x)}" y1="${svgNumber(from.y)}" '
          'x2="${svgNumber(to.x)}" y2="${svgNumber(to.y)}">'
          '${_stops(stops, colors)}</linearGradient>\n',
        );
        return ' $prop="url(#$id)"';
      case ArtRadialGradient(
        :final center,
        :final radius,
        :final stops,
        :final colors,
      ):
        final id = _newId('grad');
        _defs.write(
          '<radialGradient id="$id" gradientUnits="userSpaceOnUse" '
          'cx="${svgNumber(center.x)}" cy="${svgNumber(center.y)}" '
          'r="${svgNumber(radius)}">'
          '${_stops(stops, colors)}</radialGradient>\n',
        );
        return ' $prop="url(#$id)"';
    }
  }

  String _stops(List<double> stops, List<ColorValue> colors) {
    final b = StringBuffer();
    for (var i = 0; i < stops.length && i < colors.length; i++) {
      final c = colors[i];
      b.write(
        '<stop offset="${svgNumber(stops[i])}" stop-color="${svgColor(c)}"'
        '${c.alpha < 255 ? ' stop-opacity="${svgAlpha(c)}"' : ''}/>',
      );
    }
    return b.toString();
  }
}
