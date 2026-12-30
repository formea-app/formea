library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

final class ArtLayer {
  const ArtLayer({
    required this.d,
    this.fill,
    this.stroke,
    this.strokeWidth = 1,
    this.opacity = 1,
    this.evenOdd = false,
    this.extra = const {},
  });

  final String d;

  final ArtPaint? fill;

  final ArtPaint? stroke;

  final double strokeWidth;

  final double opacity;

  final bool evenOdd;

  final Map<String, Object?> extra;

  static ArtLayer? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final d = json['d'];
    if (d is! String) return null;
    final sw = json['sw'];
    final o = json['o'];
    return ArtLayer(
      d: d,
      fill: paintFromJson(json['fill']),
      stroke: paintFromJson(json['stroke']),
      strokeWidth: sw is num ? sw.toDouble() : 1,
      opacity: o is num ? o.toDouble() : 1,
      evenOdd: json['rule'] == 'evenodd',
      extra: packExtraKeys(json, const {
        'd',
        'fill',
        'stroke',
        'sw',
        'o',
        'rule',
      }),
    );
  }

  Map<String, Object?> toJson({int precision = 3}) => {
    'd': d,
    if (fill != null) 'fill': paintToJson(fill!, precision),
    if (stroke != null) 'stroke': paintToJson(stroke!, precision),
    if (stroke != null && strokeWidth != 1)
      'sw': roundTo(strokeWidth, precision),
    if (opacity != 1) 'o': roundTo(opacity, 4),
    if (evenOdd) 'rule': 'evenodd',
    ...extra,
  };
}

Object paintToJson(ArtPaint p, int precision) => switch (p) {
  ArtColor(:final color) => color.toHex(),
  ArtLinearGradient(:final from, :final to, :final stops, :final colors) => {
    'linear': [
      roundTo(from.x, precision),
      roundTo(from.y, precision),
      roundTo(to.x, precision),
      roundTo(to.y, precision),
    ],
    'stops': _stops(stops, colors),
  },
  ArtRadialGradient(
    :final center,
    :final radius,
    :final stops,
    :final colors,
  ) =>
    {
      'radial': [
        roundTo(center.x, precision),
        roundTo(center.y, precision),
        roundTo(radius, precision),
      ],
      'stops': _stops(stops, colors),
    },
};

List<Object?> _stops(List<double> stops, List<ColorValue> colors) => [
  for (var i = 0; i < stops.length && i < colors.length; i++)
    [roundTo(stops[i], 4), colors[i].toHex()],
];

ArtPaint? paintFromJson(Object? json) {
  if (json is String) {
    final c = ColorValue.fromJson(json);
    return c == null ? null : ArtColor(c);
  }
  if (json is! Map<String, Object?>) return null;
  final stops = <double>[];
  final colors = <ColorValue>[];
  final raw = json['stops'];
  if (raw is List<Object?>) {
    for (final s in raw) {
      if (s is List<Object?> && s.length >= 2 && s[0] is num) {
        final c = ColorValue.fromJson(s[1]);
        if (c == null) continue;
        stops.add((s[0]! as num).toDouble());
        colors.add(c);
      }
    }
  }
  final lin = json['linear'];
  if (lin is List<Object?> && lin.length == 4 && lin.every((v) => v is num)) {
    final v = [for (final n in lin) (n! as num).toDouble()];
    return ArtLinearGradient(
      from: Vec2(v[0], v[1]),
      to: Vec2(v[2], v[3]),
      stops: stops,
      colors: colors,
    );
  }
  final rad = json['radial'];
  if (rad is List<Object?> && rad.length == 3 && rad.every((v) => v is num)) {
    final v = [for (final n in rad) (n! as num).toDouble()];
    return ArtRadialGradient(
      center: Vec2(v[0], v[1]),
      radius: v[2],
      stops: stops,
      colors: colors,
    );
  }
  return null;
}

num roundTo(double v, int digits) {
  if (!v.isFinite) return 0;
  final f = math.pow(10, digits).toDouble();
  final r = (v * f).round() / f;
  return r == r.roundToDouble() && r.abs() < 1e15 ? r.round() : r;
}

Map<String, Object?> packExtraKeys(
  Map<Object?, Object?> json,
  Set<String> known,
) => {
  for (final e in json.entries)
    if (e.key is String && !known.contains(e.key)) e.key! as String: e.value,
};
