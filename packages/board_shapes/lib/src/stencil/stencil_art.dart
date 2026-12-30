library;

import 'package:board_core/board_core.dart';

final class StencilArtLayer {
  const StencilArtLayer({
    required this.path,
    this.fill,
    this.stroke,
    this.strokeWidth = 1,
    this.opacity = 1,
    this.evenOdd = false,
  });

  final PathData path;

  final ArtPaint? fill;

  final ArtPaint? stroke;

  final double strokeWidth;

  final double opacity;

  final bool evenOdd;

  ShapeDetail placed(double s, double dx, double dy) {
    final m = Affine2(s, 0, 0, s, dx, dy);
    return ShapeDetail.art(
      path.transformed(m),
      fill: _placePaint(fill, m, s),
      stroke: _placePaint(stroke, m, s),
      strokeWidth: strokeWidth * s,
      opacity: opacity,
      evenOdd: evenOdd,
    );
  }
}

ArtPaint? _placePaint(ArtPaint? p, Affine2 m, double s) => switch (p) {
  null => null,
  ArtColor() => p,
  ArtLinearGradient(:final from, :final to, :final stops, :final colors) =>
    ArtLinearGradient(
      from: m.apply(from),
      to: m.apply(to),
      stops: stops,
      colors: colors,
    ),
  ArtRadialGradient(
    :final center,
    :final radius,
    :final stops,
    :final colors,
  ) =>
    ArtRadialGradient(
      center: m.apply(center),
      radius: radius * s,
      stops: stops,
      colors: colors,
    ),
};

List<StencilArtLayer> decodeStencilArt(Object? json) {
  if (json is! List<Object?>) return const [];
  final out = <StencilArtLayer>[];
  for (final item in json) {
    if (item is! Map<String, Object?>) continue;
    final d = item['d'];
    if (d is! String) continue;
    final path = PathData.parseSvg(d);
    if (path.isEmpty) continue;
    final fill = decodeArtPaint(item['fill']);
    final stroke = decodeArtPaint(item['stroke']);
    final sw = item['sw'];
    final o = item['o'];
    out.add(
      StencilArtLayer(
        path: path,
        fill: fill,
        stroke: stroke,
        strokeWidth: sw is num && sw.isFinite && sw >= 0 ? sw.toDouble() : 1,
        opacity: o is num && o.isFinite ? o.toDouble().clamp(0, 1) : 1,
        evenOdd: item['rule'] == 'evenodd',
      ),
    );
  }
  return List.unmodifiable(out);
}

ArtPaint? decodeArtPaint(Object? json) {
  if (json is String) {
    final c = ColorValue.fromJson(json);
    return c == null ? null : ArtColor(c);
  }
  if (json is! Map<String, Object?>) return null;
  final stops = <double>[];
  final colors = <ColorValue>[];
  final rawStops = json['stops'];
  if (rawStops is List<Object?>) {
    for (final s in rawStops) {
      if (s is! List<Object?> || s.length < 2) continue;
      final offset = s[0];
      final color = ColorValue.fromJson(s[1]);
      if (offset is! num || !offset.isFinite || color == null) continue;
      stops.add(offset.toDouble());
      colors.add(color);
    }
  }
  if (colors.isEmpty) return null;
  if (colors.length == 1) return ArtColor(colors.single);
  final linear = _numbers(json['linear'], 4);
  if (linear != null) {
    return ArtLinearGradient(
      from: Vec2(linear[0], linear[1]),
      to: Vec2(linear[2], linear[3]),
      stops: List.unmodifiable(stops),
      colors: List.unmodifiable(colors),
    );
  }
  final radial = _numbers(json['radial'], 3);
  if (radial != null) {
    return ArtRadialGradient(
      center: Vec2(radial[0], radial[1]),
      radius: radial[2],
      stops: List.unmodifiable(stops),
      colors: List.unmodifiable(colors),
    );
  }
  return null;
}

List<double>? _numbers(Object? json, int count) {
  if (json is! List<Object?> || json.length != count) return null;
  final out = <double>[];
  for (final v in json) {
    if (v is! num || !v.isFinite) return null;
    out.add(v.toDouble());
  }
  return out;
}
