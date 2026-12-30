part of 'cover_design.dart';

final class _Bands extends CoverDesign {
  const _Bands();

  @override
  String get id => 'bands';

  @override
  String get group => 'geometric';

  @override
  ColorValue get defaultColor => const ColorValue(0xFF12A594);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h), r = _bounds(w, h);
    const angle = 32 * math.pi / 180;
    final n = Vec2(math.sin(angle), math.cos(angle));
    final t = Vec2(math.cos(angle), -math.sin(angle));
    final d = w * n.x + h * n.y, far = w + h;
    List<Vec2> band(double a, double b) => [
      n * (a * d) - t * far,
      n * (a * d) + t * far,
      n * (b * d) + t * far,
      n * (b * d) - t * far,
    ];
    final stripes = [
      (0.56, 0.64, coverShade(color, 0.55)),
      (0.67, 0.74, coverShade(color, 0.3)),
      (0.77, 0.83, coverShade(color, -0.22)),
      (0.86, 1.01, coverShade(color, -0.4)),
    ];
    final out = <ShapeDetail>[_ground(w, h, color, 0.1)];
    final edges = PathBuilder();
    for (final (a, b, tone) in stripes) {
      final p = PathBuilder();
      _polygon(p, band(a, b), r);
      out.add(_flat(p, tone));
      _polyline(edges, [n * (a * d) - t * far, n * (a * d) + t * far], r);
    }
    final thin = PathBuilder();
    _polyline(thin, [n * (0.52 * d) - t * far, n * (0.52 * d) + t * far], r);
    return out
      ..add(_lined(edges, _white(0.3), math.max(0.5, s * 0.004)))
      ..add(_lined(thin, _white(0.45), math.max(0.75, s * 0.008)));
  }
}

final class _Circles extends CoverDesign {
  const _Circles();

  @override
  String get id => 'circles';

  @override
  String get group => 'geometric';

  @override
  ColorValue get defaultColor => const ColorValue(0xFFD6409F);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h), r = _bounds(w, h);
    PathBuilder disc(double x, double y, double rad) {
      final b = PathBuilder();
      _polygon(b, _circle(x * w, y * h, rad * w), r);
      return b;
    }

    final ring = PathBuilder()
      ..addEllipse(
        Rect2.fromCenter(Vec2(w * 0.3, h * 0.6), w * 0.22, w * 0.22),
      );
    final inner = PathBuilder();
    final innerPts = _circle(w * 0.8, h * 0.66, w * 0.3);
    _polyline(inner, [...innerPts, innerPts.first], r);
    final dot = PathBuilder()
      ..addEllipse(
        Rect2.fromCenter(Vec2(w * 0.9, h * 0.45), w * 0.06, w * 0.06),
      );
    return [
      _ground(w, h, color, 0.1),
      _flat(disc(0.8, 0.66, 0.4), _white(0.14)),
      _flat(disc(0.42, 0.85, 0.33), _black(0.16)),
      _flat(disc(0.7, 0.98, 0.26), coverShade(color, 0.45).withOpacity(0.55)),
      _lined(inner, _white(0.2), math.max(0.6, s * 0.005)),
      _lined(ring, _white(0.65), math.max(1, s * 0.014)),
      _flat(dot, _white(0.85)),
    ];
  }
}

final class _Sunrise extends CoverDesign {
  const _Sunrise();

  @override
  String get id => 'sunrise';

  @override
  String get group => 'geometric';

  @override
  ColorValue get defaultColor => const ColorValue(0xFFF5A524);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h), r = _bounds(w, h);
    final cx = (_spine(w) + w) / 2, cy = h * 1.02, big = h * 0.6;
    const radii = [1.0, 0.84, 0.69, 0.55, 0.42, 0.3];
    final out = <ShapeDetail>[
      ShapeDetail.art(
        PathData.rect(r),
        fill: ArtLinearGradient(
          from: Vec2.zero,
          to: Vec2(0, h),
          stops: const [0, 1],
          colors: [coverShade(color, -0.12), coverShade(color, 0.06)],
        ),
      ),
      ShapeDetail.art(
        PathData.rect(r),
        fill: _glow(Vec2(cx, cy), h * 0.95, ColorValue.white, 0.16),
      ),
    ];
    final rims = PathBuilder();
    for (var k = 0; k < radii.length; k++) {
      final pts = _circle(cx, cy, big * radii[k], 144);
      final disc = PathBuilder();
      _polygon(disc, pts, r);
      out.add(_flat(disc, coverShade(color, 0.12 + 0.1 * k)));
      _polyline(rims, [...pts, pts.first], r);
    }
    return out..add(_lined(rims, _white(0.3), math.max(0.5, s * 0.004)));
  }
}

final class _Mountains extends CoverDesign {
  const _Mountains();

  @override
  String get id => 'mountains';

  @override
  String get group => 'geometric';

  @override
  ColorValue get defaultColor => const ColorValue(0xFF46A758);

  static const List<List<(double, double)>> _ridges = [
    [
      (0, 0.66),
      (0.12, 0.58),
      (0.25, 0.63),
      (0.38, 0.52),
      (0.52, 0.61),
      (0.66, 0.54),
      (0.8, 0.6),
      (0.92, 0.5),
      (1, 0.56),
    ],
    [
      (0, 0.75),
      (0.16, 0.63),
      (0.31, 0.72),
      (0.47, 0.6),
      (0.63, 0.73),
      (0.79, 0.64),
      (1, 0.77),
    ],
    [
      (0, 0.87),
      (0.2, 0.77),
      (0.37, 0.85),
      (0.57, 0.75),
      (0.75, 0.86),
      (0.9, 0.8),
      (1, 0.84),
    ],
  ];

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, r = _bounds(w, h);
    final sun = PathBuilder()
      ..addEllipse(
        Rect2.fromCenter(Vec2(w * 0.72, h * 0.46), w * 0.15, w * 0.15),
      );
    final out = <ShapeDetail>[
      ShapeDetail.art(
        PathData.rect(r),
        fill: ArtLinearGradient(
          from: Vec2.zero,
          to: Vec2(0, h * 0.7),
          stops: const [0, 1],
          colors: [coverShade(color, -0.06), coverShade(color, 0.38)],
        ),
      ),
      ShapeDetail.art(
        PathData.rect(r),
        fill: _glow(Vec2(w * 0.72, h * 0.46), w * 0.45, ColorValue.white, 0.2),
      ),
      _flat(sun, _white(0.6)),
    ];
    const tones = [0.48, 0.22, -0.2];
    final snow = PathBuilder();
    for (var k = 0; k < _ridges.length; k++) {
      final pts = [for (final (x, y) in _ridges[k]) Vec2(x * w, y * h)];
      final ridge = PathBuilder();
      _polygon(ridge, [...pts, Vec2(w, h), Vec2(0, h)], r);
      out.add(_flat(ridge, coverShade(color, tones[k])));
      if (k != 1) continue;
      for (var i = 1; i < pts.length - 1; i += 2) {
        final p = pts[i],
            a = p.lerp(pts[i - 1], 0.3),
            b = p.lerp(pts[i + 1], 0.3);
        _polygon(snow, [
          p,
          b,
          a.lerp(b, 0.7) + Vec2(0, h * 0.012),
          a.lerp(b, 0.45) - Vec2(0, h * 0.004),
          a.lerp(b, 0.2) + Vec2(0, h * 0.014),
          a,
        ], r);
      }
    }
    out.insert(out.length - 1, _flat(snow, _white(0.78)));
    return out;
  }
}

final class _Tiles extends CoverDesign {
  const _Tiles();

  @override
  String get id => 'tiles';

  @override
  String get group => 'geometric';

  @override
  ColorValue get defaultColor => const ColorValue(0xFF2F6FED);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h);
    final left = _spine(w), front = w - left;
    const cols = 4;
    final g = front * 0.045;
    final q = (front - (cols + 1) * g) / cols;
    final room = h * 0.58;
    final rows = math.max(1, ((room + g) / (q + g)).floor());
    final top = h - g - (rows * (q + g) - g);
    final light = PathBuilder(), dark = PathBuilder(), tint = PathBuilder();
    final outline = PathBuilder(), pip = PathBuilder();
    for (var j = 0; j < rows; j++) {
      for (var i = 0; i < cols; i++) {
        final tile = Rect2.fromLTWH(
          left + g + i * (q + g),
          top + j * (q + g),
          q,
          q,
        );
        switch ((i + 2 * j + j ~/ 2) % 4) {
          case 0:
            light.addRoundedRect(tile, q * 0.22);
          case 1:
            dark.addRoundedRect(tile, q * 0.22);
          case 2:
            tint.addRoundedRect(tile, q * 0.22);
          default:
            final inset = q * 0.04;
            outline.addRoundedRect(tile.inflate(-inset), q * 0.2);
            pip.addEllipse(Rect2.fromCenter(tile.center, q * 0.36, q * 0.36));
        }
      }
    }
    return [
      _ground(w, h, color, 0.1),
      _flat(light, _white(0.16)),
      _flat(dark, _black(0.16)),
      _flat(tint, coverShade(color, 0.4).withOpacity(0.75)),
      _lined(outline, _white(0.4), math.max(0.75, s * 0.008)),
      _flat(pip, _white(0.4)),
    ];
  }
}
