part of 'cover_design.dart';

final class _Terrazzo extends CoverDesign {
  const _Terrazzo();

  @override
  String get id => 'terrazzo';

  @override
  String get group => 'pattern';

  @override
  ColorValue get defaultColor => const ColorValue(0xFFD6409F);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h), r = _bounds(w, h);
    final chips = [PathBuilder(), PathBuilder(), PathBuilder(), PathBuilder()];
    final rand = _Rand(23);
    for (var i = 0; i < 78; i++) {
      final cx = rand.next() * w, cy = rand.next() * h;
      final big = rand.next();
      final size = s * (0.012 + 0.042 * big * big);
      final sides = 4 + (rand.next() * 3).floor();
      final turn = rand.next() * 2 * math.pi;
      final pts = [
        for (var v = 0; v < sides; v++)
          () {
            final a = turn + 2 * math.pi * v / sides + rand.range(-0.35, 0.35);
            final d = size * rand.range(0.55, 1);
            return Vec2(cx + d * math.cos(a), cy + d * math.sin(a));
          }(),
      ];
      final pick = rand.next();
      final group = pick < 0.18 ? 0 : (pick < 0.5 ? 1 : (pick < 0.8 ? 2 : 3));
      _polygon(chips[group], pts, r);
    }
    return [
      _ground(w, h, color, 0.06),
      _flat(chips[3], coverShade(color, 0.22)),
      _flat(chips[2], _black(0.26)),
      _flat(chips[1], coverShade(color, 0.5)),
      _flat(chips[0], _white(0.85)),
    ];
  }
}

final class _Waves extends CoverDesign {
  const _Waves();

  @override
  String get id => 'waves';

  @override
  String get group => 'pattern';

  @override
  ColorValue get defaultColor => const ColorValue(0xFF12A594);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h), r = _bounds(w, h);
    final out = <ShapeDetail>[
      ShapeDetail.art(
        PathData.rect(r),
        fill: ArtLinearGradient(
          from: Vec2.zero,
          to: Vec2(0, h * 0.5),
          stops: const [0, 1],
          colors: [coverShade(color, -0.1), coverShade(color, 0.14)],
        ),
      ),
    ];
    final crests = PathBuilder();
    for (var k = 0; k < 6; k++) {
      final top = _wave(
        0,
        w,
        h * (0.46 + 0.095 * k),
        h * (0.02 + 0.004 * k),
        w * (0.55 + 0.08 * (k % 3)),
        k * 1.3,
      );
      final swell = PathBuilder();
      _polygon(swell, [...top, Vec2(w, h), Vec2(0, h)], r);
      out.add(_flat(swell, coverShade(color, 0.34 - 0.13 * k)));
      _polyline(crests, top, r);
    }
    return out..add(_lined(crests, _white(0.32), math.max(0.6, s * 0.005)));
  }
}

final class _Constellation extends CoverDesign {
  const _Constellation();

  @override
  String get id => 'constellation';

  @override
  String get group => 'pattern';

  @override
  ColorValue get defaultColor => const ColorValue(0xFF1F2328);

  static const List<(List<(double, double)>, List<(int, int)>)> _figures = [
    (
      [
        (0.24, 0.56),
        (0.36, 0.63),
        (0.5, 0.58),
        (0.63, 0.68),
        (0.6, 0.8),
        (0.76, 0.78),
        (0.87, 0.66),
      ],
      [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 3), (5, 6)],
    ),
    (
      [(0.16, 0.86), (0.27, 0.91), (0.36, 0.83), (0.46, 0.93)],
      [(0, 1), (1, 2), (2, 3)],
    ),
    ([(0.66, 0.06), (0.77, 0.1), (0.88, 0.05)], [(0, 1), (1, 2)]),
  ];

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h), r = _bounds(w, h);
    final small = PathBuilder(), medium = PathBuilder();
    final links = PathBuilder(), nodes = PathBuilder();
    final rand = _Rand(5);
    void star(PathBuilder b, double x, double y) => b
      ..moveTo(x, y)
      ..lineTo(x, y);
    for (var i = 0; i < 92; i++) {
      final x = rand.range(0.01, 0.99) * w, y = rand.range(0.01, 0.99) * h;
      star(i < 70 ? small : medium, x, y);
    }
    for (final (pts, pairs) in _figures) {
      final at = [for (final (x, y) in pts) Vec2(x * w, y * h)];
      for (final (a, b) in pairs) {
        _polyline(links, [at[a], at[b]], r);
      }
      for (final p in at) {
        star(nodes, p.x, p.y);
      }
    }
    return [
      ShapeDetail.art(
        PathData.rect(r),
        fill: ArtRadialGradient(
          center: Vec2(w * 0.6, h * 0.35),
          radius: math.max(w, h) * 1.1,
          stops: const [0, 1],
          colors: [coverShade(color, 0.14), coverShade(color, -0.4)],
        ),
      ),
      ShapeDetail.art(
        PathData.rect(r),
        fill: _glow(Vec2(w * 0.72, h * 0.3), w * 0.7, ColorValue.white, 0.1),
      ),
      _lined(small, _white(0.45), math.max(0.8, s * 0.007)),
      _lined(medium, _white(0.7), math.max(1.1, s * 0.012)),
      _lined(links, _white(0.38), math.max(0.5, s * 0.004)),
      _lined(nodes, _white(0.16), math.max(2.6, s * 0.045)),
      _lined(nodes, _white(0.95), math.max(1.5, s * 0.02)),
    ];
  }
}

final class _Halftone extends CoverDesign {
  const _Halftone();

  @override
  String get id => 'halftone';

  @override
  String get group => 'pattern';

  @override
  ColorValue get defaultColor => const ColorValue(0xFFE5484D);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, left = _spine(w);
    final p = (w - left) / 10;
    final rows = math.max(1, (h / p).floor());
    final top = (h - rows * p) / 2;
    final light = PathBuilder(), dark = PathBuilder();
    for (var j = 0; j < rows; j++) {
      for (var i = 0; i < 10; i++) {
        final x = left + p * (i + 0.5), y = top + p * (j + 0.5);
        final t = ((i + 0.5) / 10 * 0.45 + (j + 0.5) / rows * 0.55);
        final big = p * 0.46 * math.pow(t, 1.6).toDouble();
        if (big > p * 0.05) {
          light.addEllipse(Rect2.fromCenter(Vec2(x, y), big * 2, big * 2));
        }
        final small = p * 0.3 * (1 - t) * (1 - t);
        if (i < 9 && j < rows - 1 && small > p * 0.04) {
          dark.addEllipse(
            Rect2.fromCenter(Vec2(x + p / 2, y + p / 2), small * 2, small * 2),
          );
        }
      }
    }
    return [
      _ground(w, h, color, 0.1),
      _flat(dark, _black(0.16)),
      _flat(light, _white(0.26)),
    ];
  }
}

final class _Chevron extends CoverDesign {
  const _Chevron();

  @override
  String get id => 'chevron';

  @override
  String get group => 'pattern';

  @override
  ColorValue get defaultColor => const ColorValue(0xFFF5A524);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, r = _bounds(w, h);
    final band = h / 12, rise = band * 0.8, period = (w - _spine(w)) / 4;
    final x0 = (_spine(w) + w) / 2 - period * 4;
    List<Vec2> zigzag(double y) => [
      for (var i = 0; i <= 16; i++)
        Vec2(x0 + i * period / 2, y + (i.isOdd ? -rise : 0)),
    ];
    final wash = PathBuilder(), accent = PathBuilder();
    for (var k = -1; k < 13; k++) {
      if (k.isOdd) continue;
      final upper = zigzag(k * band), lower = zigzag((k + 1) * band);
      _polygon(k == 8 ? accent : wash, [...upper, ...lower.reversed], r);
    }
    return [
      _ground(w, h, color, 0.1),
      _flat(wash, _white(0.13)),
      _flat(accent, coverShade(color, 0.5).withOpacity(0.85)),
    ];
  }
}
