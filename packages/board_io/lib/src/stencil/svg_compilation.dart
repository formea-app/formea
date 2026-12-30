library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'pack_art.dart';
import 'svg_clip.dart';
import 'svg_css.dart';
import 'svg_geometry.dart';
import 'svg_issue.dart';
import 'svg_paint.dart';
import 'svg_stencil_compiler.dart' show SvgCompileLimits;
import 'svg_style.dart';
import 'svg_tree.dart';
import 'svg_values.dart';

final class SvgLayerLimitExceeded implements Exception {
  const SvgLayerLimitExceeded();
}

final class _Layer {
  _Layer(
    this.path,
    this.fill,
    this.stroke,
    this.strokeWidth,
    this.opacity,
    this.evenOdd,
  );

  final PathData path;
  final ArtPaint? fill;
  final ArtPaint? stroke;
  final double strokeWidth;
  final double opacity;
  final bool evenOdd;
}

final class SvgCompilation {
  SvgCompilation(this.root, this.limits);

  final SvgElement root;

  final SvgCompileLimits limits;

  final Map<String, SvgElement> _byId = {};
  final StyleSheet _sheet = StyleSheet();
  final List<SvgIssue> _issues = [];
  final Set<String> _reported = {};
  final List<_Layer> _layers = [];
  late final StyleCascade _cascade = StyleCascade(_sheet);
  late PaintResolver _paints;
  late Vec2 _viewport;

  void _report(SvgIssueKind kind, [String detail = '']) {
    final perName =
        kind == SvgIssueKind.element || kind == SvgIssueKind.cssSelector;
    final key = perName ? '${kind.name}:$detail' : kind.name;
    if (_reported.add(key)) _issues.add(SvgIssue(kind, detail));
  }

  CompiledArt run() {
    _index(root);
    for (final s in _sheet.skippedSelectors) {
      _report(SvgIssueKind.cssSelector, s);
    }
    final box = rootViewBox(root);
    if (box == null) {
      return CompiledArt(
        width: 0,
        height: 0,
        layers: const [],
        issues: [..._issues, const SvgIssue(SvgIssueKind.noSize)],
      );
    }
    _viewport = Vec2(box.width, box.height);
    _paints = PaintResolver(
      byId: _byId,
      cascade: _cascade,
      viewport: _viewport,
      report: _report,
    );
    final rootCtm = Affine2.translation(-box.left, -box.top);
    _container(root, rootCtm, const {}, 1, null, 0);
    final digits = _precision(math.max(box.width, box.height));
    final out = <ArtLayer>[
      for (final l in _layers)
        ArtLayer(
          d: l.path.toSvg(precision: digits),
          fill: l.fill,
          stroke: l.stroke,
          strokeWidth: l.strokeWidth,
          opacity: l.opacity,
          evenOdd: l.evenOdd,
        ),
    ];
    if (out.isEmpty) _report(SvgIssueKind.empty);
    return CompiledArt(
      width: box.width,
      height: box.height,
      layers: List.unmodifiable(out),
      issues: List.unmodifiable(_issues),
    );
  }

  void _index(SvgElement e) {
    final id = e['id'];
    if (id != null) _byId.putIfAbsent(id, () => e);
    if (e.name == 'style') _sheet.addText(e.text.toString());
    for (final c in e.children) {
      _index(c);
    }
  }

  void _container(
    SvgElement e,
    Affine2 ctm,
    ComputedStyle parentStyle,
    double groupOpacity,
    Rect2? clip,
    int depth,
  ) {
    final style = _cascade.compute(e, parentStyle);
    if (style['display'] == 'none') return;
    final own = _own(e, style, ctm, clip);
    if (own == null) return;
    var opacity = groupOpacity * own.opacity;
    if (own.opacity < 1 && e.children.where(paintsByItself).length > 1) {
      _report(SvgIssueKind.groupOpacity);
    }
    if (!(opacity > 0)) opacity = 0;
    for (final c in e.children) {
      _element(c, own.ctm, style, opacity, own.clip, depth);
    }
  }

  void _element(
    SvgElement e,
    Affine2 ctm,
    ComputedStyle parentStyle,
    double groupOpacity,
    Rect2? clip,
    int depth,
  ) {
    if (e.isForeign || svgSilentElements.contains(e.name)) return;
    switch (e.name) {
      case 'g' || 'a' || 'svg':
        _container(
          e,
          e.name == 'svg' ? _nestedSvg(e, ctm) : ctm,
          parentStyle,
          groupOpacity,
          clip,
          depth,
        );
      case 'switch':
        _switch(e, ctm, parentStyle, groupOpacity, clip, depth);
      case 'use':
        _use(e, ctm, parentStyle, groupOpacity, clip, depth);
      case 'path' ||
          'rect' ||
          'circle' ||
          'ellipse' ||
          'line' ||
          'polyline' ||
          'polygon':
        _shape(e, ctm, parentStyle, groupOpacity, clip);
      case 'text':
        _report(SvgIssueKind.text);
      case 'image':
        _report(SvgIssueKind.image);
      case 'foreignObject':
        _report(SvgIssueKind.foreignObject);
      default:
        _report(SvgIssueKind.element, e.name);
    }
  }

  ({Affine2 ctm, double opacity, Rect2? clip})? _own(
    SvgElement e,
    ComputedStyle style,
    Affine2 parentCtm,
    Rect2? clip,
  ) {
    final t = e == root ? null : parseTransform(e['transform']);
    final ctm = t == null ? parentCtm : t.then(parentCtm);
    if (ctm.determinant == 0 || !ctm.determinant.isFinite) return null;
    final opacity = (parseFraction(style['opacity']) ?? 1).clamp(0.0, 1.0);
    final mask = style['mask'];
    if (mask != null && mask != 'none') _report(SvgIssueKind.mask);
    final filter = style['filter'];
    if (filter != null && filter != 'none') _report(SvgIssueKind.filter);
    final blend = style['mix-blend-mode'];
    if (blend != null && blend != 'normal') _report(SvgIssueKind.blendMode);
    var outClip = clip;
    final clipRef = style['clip-path'];
    if (clipRef != null && clipRef != 'none') {
      final r = rectangularClip(clipRef, e, ctm, _byId, _viewport);
      if (r == null) {
        _report(SvgIssueKind.clipShape);
      } else {
        outClip = outClip == null ? r : outClip.intersection(r);
        if (outClip == null) return null;
      }
    }
    return (ctm: ctm, opacity: opacity, clip: outClip);
  }

  Affine2 _nestedSvg(SvgElement e, Affine2 ctm) {
    final x = parseLength(e['x'], percentOf: _viewport.x) ?? 0;
    final y = parseLength(e['y'], percentOf: _viewport.y) ?? 0;
    final place = Affine2.translation(x, y);
    final vb = parseNumberList(e['viewBox'] ?? '');
    final w = parseLength(e['width'], percentOf: _viewport.x);
    final h = parseLength(e['height'], percentOf: _viewport.y);
    if (vb.length != 4 ||
        !(vb[2] > 0) ||
        !(vb[3] > 0) ||
        w == null ||
        h == null) {
      return place.then(ctm);
    }
    return viewBoxFit(vb, w, h).then(place).then(ctm);
  }

  void _switch(
    SvgElement e,
    Affine2 ctm,
    ComputedStyle parentStyle,
    double groupOpacity,
    Rect2? clip,
    int depth,
  ) {
    final style = _cascade.compute(e, parentStyle);
    if (style['display'] == 'none') return;
    final own = _own(e, style, ctm, clip);
    if (own == null) return;
    for (final c in e.children) {
      if (!paintsByItself(c)) continue;
      _element(c, own.ctm, style, groupOpacity * own.opacity, own.clip, depth);
      return;
    }
  }

  void _use(
    SvgElement e,
    Affine2 ctm,
    ComputedStyle parentStyle,
    double groupOpacity,
    Rect2? clip,
    int depth,
  ) {
    final id = e.localHref;
    final target = id == null ? null : _byId[id];
    if (target == null || depth >= limits.maxUseDepth) return;
    for (SvgElement? a = e; a != null; a = a.parent) {
      if (identical(a, target)) return;
    }
    final style = _cascade.compute(e, parentStyle);
    if (style['display'] == 'none') return;
    final own = _own(e, style, ctm, clip);
    if (own == null) return;
    final x = parseLength(e['x'], percentOf: _viewport.x) ?? 0;
    final y = parseLength(e['y'], percentOf: _viewport.y) ?? 0;
    var inner = Affine2.translation(x, y).then(own.ctm);
    final opacity = groupOpacity * own.opacity;
    if (target.name == 'symbol') {
      final vb = parseNumberList(target['viewBox'] ?? '');
      final w = parseLength(e['width'], percentOf: _viewport.x);
      final h = parseLength(e['height'], percentOf: _viewport.y);
      if (vb.length == 4 && vb[2] > 0 && vb[3] > 0 && w != null && h != null) {
        inner = viewBoxFit(vb, w, h).then(inner);
      }
      final symStyle = _cascade.compute(target, style);
      for (final c in target.children) {
        _element(c, inner, symStyle, opacity, own.clip, depth + 1);
      }
      return;
    }
    if (svgSilentElements.contains(target.name)) return;
    _element(target, inner, style, opacity, own.clip, depth + 1);
  }

  void _shape(
    SvgElement e,
    Affine2 parentCtm,
    ComputedStyle parentStyle,
    double groupOpacity,
    Rect2? parentClip,
  ) {
    final style = _cascade.compute(e, parentStyle);
    if (style['display'] == 'none') return;
    final own = _own(e, style, parentCtm, parentClip);
    if (own == null) return;
    final vis = style['visibility'];
    if (vis == 'hidden' || vis == 'collapse') return;
    final local = shapePath(e, _viewport);
    if (local == null) return;
    final ctm = own.ctm;
    final bbox = local.bounds;

    final fillOpacity = (parseFraction(style['fill-opacity']) ?? 1).clamp(
      0.0,
      1.0,
    );
    final strokeOpacity = (parseFraction(style['stroke-opacity']) ?? 1).clamp(
      0.0,
      1.0,
    );
    final fill = e.name == 'line'
        ? null
        : _paints.resolve(
            style['fill'] ?? 'black',
            fillOpacity,
            bbox,
            ctm,
            style,
          );
    var stroke = _paints.resolve(
      style['stroke'] ?? 'none',
      strokeOpacity,
      bbox,
      ctm,
      style,
    );
    final diag = _viewport.length / math.sqrt2;
    var sw = parseLength(style['stroke-width'], percentOf: diag) ?? 1;
    if (!(sw > 0)) stroke = null;
    final scale = math.sqrt(ctm.determinant.abs());
    if (stroke != null) {
      reportStrokeFindings(style, ctm, _report);
      sw *= scale;
    }
    if (fill == null && stroke == null) return;
    for (final m in const [
      'marker',
      'marker-start',
      'marker-mid',
      'marker-end',
    ]) {
      final v = style[m];
      if (v != null && v != 'none') _report(SvgIssueKind.marker);
    }

    var path = local.transformed(ctm);
    final clip = own.clip;
    if (clip != null) {
      final b = path.bounds.inflate(stroke == null ? 0 : sw / 2);
      const eps = 1e-6;
      final inside =
          b.left >= clip.left - eps &&
          b.top >= clip.top - eps &&
          b.right <= clip.right + eps &&
          b.bottom <= clip.bottom + eps;
      if (!inside) {
        if (clip.intersection(b) == null) return;
        if (stroke != null) _report(SvgIssueKind.clipStroke);
        final tol = math.max(_viewport.x, _viewport.y) / 4000;
        path = clipPathToRect(path, clip, tol);
        if (path.isEmpty) return;
      }
    }
    final opacity = groupOpacity * own.opacity;
    if (!(opacity > 0)) return;
    if (_layers.length >= limits.maxLayers) throw const SvgLayerLimitExceeded();
    _layers.add(
      _Layer(
        path,
        fill,
        stroke,
        stroke == null ? 1 : sw,
        opacity,
        style['fill-rule'] == 'evenodd',
      ),
    );
  }
}

int _precision(double side) {
  if (!(side > 0)) return 3;
  final d = (math.log(20000 / side) / math.ln10).ceil();
  return d.clamp(1, 5);
}
