library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'svg_issue.dart';
import 'svg_style.dart';
import 'svg_tree.dart';
import 'svg_values.dart';

final class PaintResolver {
  PaintResolver({
    required this.byId,
    required this.cascade,
    required this.viewport,
    required this.report,
  });

  final Map<String, SvgElement> byId;

  final StyleCascade cascade;

  final Vec2 viewport;

  final void Function(SvgIssueKind kind, [String detail]) report;

  ArtPaint? resolve(
    String raw,
    double opacity,
    Rect2 bbox,
    Affine2 ctm,
    ComputedStyle style,
  ) {
    final v = raw.trim();
    if (v.isEmpty || v == 'none') return null;
    if (v.startsWith('url(')) {
      final close = v.indexOf(')');
      if (close < 0) return null;
      var ref = v.substring(4, close).trim();
      if (ref.length > 1 && (ref.startsWith('"') || ref.startsWith("'"))) {
        ref = ref.substring(1, ref.length - 1);
      }
      final target = ref.startsWith('#') ? byId[ref.substring(1)] : null;
      final fallback = v.substring(close + 1).trim();
      if (target != null &&
          (target.name == 'linearGradient' ||
              target.name == 'radialGradient')) {
        return _gradient(target, bbox, ctm, opacity, style);
      }
      if (target?.name == 'pattern') report(SvgIssueKind.pattern);
      return fallback.isEmpty
          ? null
          : resolve(fallback, opacity, bbox, ctm, style);
    }
    final c = colorOf(v, style);
    if (c == null) return null;
    return ArtColor(c.withOpacity(c.opacity * opacity));
  }

  ColorValue? colorOf(String v, ComputedStyle style) {
    if (v == 'currentColor' || v == 'currentcolor') {
      return parseColor(style['color'] ?? 'black') ?? ColorValue.black;
    }
    return parseColor(v);
  }

  ArtPaint? _gradient(
    SvgElement g,
    Rect2 bbox,
    Affine2 ctm,
    double opacity,
    ComputedStyle style,
  ) {
    final chain = <SvgElement>[g];
    var cur = g;
    while (chain.length < 8) {
      final id = cur.localHref;
      final next = id == null ? null : byId[id];
      if (next == null || chain.contains(next)) break;
      if (next.name != 'linearGradient' && next.name != 'radialGradient') break;
      chain.add(next);
      cur = next;
    }
    String? attr(String name) {
      for (final e in chain) {
        final v = e[name];
        if (v != null) return v;
      }
      return null;
    }

    final stopOwner = chain.firstWhere(
      (e) => e.children.any((c) => c.name == 'stop'),
      orElse: () => g,
    );
    final stops = <double>[];
    final colors = <ColorValue>[];
    var last = 0.0;
    for (final s in stopOwner.children) {
      if (s.name != 'stop') continue;
      final st = cascade.compute(s, const {});
      final offset = (parseFraction(s['offset']) ?? 0).clamp(0.0, 1.0);
      final at = offset < last ? last : offset;
      last = at;
      final c = colorOf(st['stop-color'] ?? 'black', style) ?? ColorValue.black;
      final a =
          (parseFraction(st['stop-opacity']) ?? 1).clamp(0.0, 1.0) * opacity;
      stops.add(at);
      colors.add(c.withOpacity(c.opacity * a));
    }
    if (colors.isEmpty) return null;
    if (colors.length == 1) return ArtColor(colors.single);

    final userSpace = attr('gradientUnits') == 'userSpaceOnUse';
    if (!userSpace && (!(bbox.width > 0) || !(bbox.height > 0))) {
      return null;
    }
    final spread = attr('spreadMethod');
    if (spread != null && spread != 'pad') report(SvgIssueKind.gradientSpread);
    final gt = parseTransform(attr('gradientTransform')) ?? Affine2.identity;
    final units = userSpace
        ? Affine2.identity
        : Affine2(bbox.width, 0, 0, bbox.height, bbox.left, bbox.top);
    final m = gt.then(units).then(ctm);
    final diag = viewport.length / math.sqrt2;
    double coord(String name, double fallback, double of) {
      final raw = attr(name);
      if (raw == null) return fallback;
      return (userSpace
              ? parseLength(raw, percentOf: of)
              : parseFraction(raw)) ??
          fallback;
    }

    final w = userSpace ? viewport.x : 1.0;
    final h = userSpace ? viewport.y : 1.0;
    final r = userSpace ? diag : 1.0;
    if (g.name == 'linearGradient') {
      final p1 = Vec2(coord('x1', 0, w), coord('y1', 0, h));
      final p2 = Vec2(coord('x2', w, w), coord('y2', 0, h));
      return _linear(m, p1, p2, stops, colors);
    }
    final cx = coord('cx', w / 2, w);
    final cy = coord('cy', h / 2, h);
    final radius = coord('r', r / 2, r);
    final fx = coord('fx', cx, w);
    final fy = coord('fy', cy, h);
    if ((fx - cx).abs() > 1e-9 || (fy - cy).abs() > 1e-9) {
      report(SvgIssueKind.gradientFocus);
    }
    if (!_conformal(m)) report(SvgIssueKind.gradientShape);
    final scale = math.sqrt(m.determinant.abs());
    if (!(radius > 0) || !(scale > 0)) return ArtColor(colors.last);
    return ArtRadialGradient(
      center: m.apply(Vec2(cx, cy)),
      radius: radius * scale,
      stops: List.unmodifiable(stops),
      colors: List.unmodifiable(colors),
    );
  }
}

ArtPaint _linear(
  Affine2 m,
  Vec2 p1,
  Vec2 p2,
  List<double> stops,
  List<ColorValue> colors,
) {
  final v = p2 - p1;
  final vv = v.x * v.x + v.y * v.y;
  final det = m.determinant;
  if (!(vv > 0) || det == 0 || !det.isFinite) return ArtColor(colors.last);
  final nx = (m.d * v.x - m.b * v.y) / det / vv;
  final ny = (-m.c * v.x + m.a * v.y) / det / vv;
  final nn = nx * nx + ny * ny;
  if (!(nn > 0) || !nn.isFinite) return ArtColor(colors.last);
  final from = m.apply(p1);
  return ArtLinearGradient(
    from: from,
    to: Vec2(from.x + nx / nn, from.y + ny / nn),
    stops: List.unmodifiable(stops),
    colors: List.unmodifiable(colors),
  );
}

bool _conformal(Affine2 m) {
  final s = (m.a.abs() + m.b.abs() + m.c.abs() + m.d.abs()) * 1e-6;
  final rotation = (m.a - m.d).abs() <= s && (m.b + m.c).abs() <= s;
  final mirrored = (m.a + m.d).abs() <= s && (m.b - m.c).abs() <= s;
  return rotation || mirrored;
}

bool isConformal(Affine2 m) => _conformal(m);

void reportStrokeFindings(
  ComputedStyle style,
  Affine2 ctm,
  void Function(SvgIssueKind kind) report,
) {
  final dash = style['stroke-dasharray'];
  if (dash != null &&
      dash != 'none' &&
      parseNumberList(dash).any((v) => v > 0)) {
    report(SvgIssueKind.dash);
  }
  final join = style['stroke-linejoin'] ?? 'miter';
  final cap = style['stroke-linecap'] ?? 'butt';
  if (join != 'round' || cap != 'round') report(SvgIssueKind.strokeShape);
  if (!isConformal(ctm)) report(SvgIssueKind.strokeScale);
  if (style['vector-effect'] == 'non-scaling-stroke') {
    report(SvgIssueKind.vectorEffect);
  }
}
