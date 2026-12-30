part of 'cover_design.dart';

double _spine(double w) => w * CoverDesigns.spineFraction;

List<ShapeDetail> _pressedFrame(double w, double h, double inset) {
  final s = math.min(w, h);
  final line = math.max(0.75, s * 0.006);
  final frame = Rect2.fromLTRB(_spine(w) + inset, inset, w - inset, h - inset);
  final light = PathBuilder()..addRoundedRect(frame, s * 0.02);
  final shade = PathBuilder()
    ..addRoundedRect(frame.translate(Vec2(line, line)), s * 0.02);
  return [_lined(shade, _black(0.16), line), _lined(light, _white(0.3), line)];
}

final class _Plain extends CoverDesign {
  const _Plain();

  @override
  String get id => 'plain';

  @override
  String get group => 'plain';

  @override
  ColorValue get defaultColor => const ColorValue(0xFF2F6FED);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h);
    final cx = (_spine(w) + w) / 2, cy = h * 0.84;
    final seal = PathBuilder()
      ..addEllipse(Rect2.fromCenter(Vec2(cx, cy), s * 0.12, s * 0.12))
      ..addEllipse(Rect2.fromCenter(Vec2(cx, cy), s * 0.085, s * 0.085));
    final dot = PathBuilder()
      ..addEllipse(Rect2.fromCenter(Vec2(cx, cy), s * 0.03, s * 0.03));
    return [
      _ground(w, h, color, 0.12),
      ShapeDetail.art(
        PathData.rect(_bounds(w, h)),
        fill: _glow(Vec2(w * 0.4, 0), h * 0.9, ColorValue.white, 0.12),
      ),
      ..._pressedFrame(w, h, s * 0.055),
      _lined(seal, _white(0.28), math.max(0.75, s * 0.006)),
      _flat(dot, _white(0.28)),
    ];
  }
}

final class _Linen extends CoverDesign {
  const _Linen();

  @override
  String get id => 'linen';

  @override
  String get group => 'plain';

  @override
  ColorValue get defaultColor => const ColorValue(0xFF46A758);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h);
    final rows = (h / 4.5).clamp(28, 120).round();
    final t = h / rows;
    final cols = math.max(1, (w / t).round());
    final tx = w / cols;
    final weft = PathBuilder(), warp = PathBuilder(), slub = PathBuilder();
    final rand = _Rand(11);
    for (var i = 0; i < rows; i++) {
      final y = (i + 0.5) * t;
      weft
        ..moveTo(0, y)
        ..lineTo(w, y);
      if (rand.next() < 0.22) {
        final x0 = rand.range(0, w * 0.85);
        slub
          ..moveTo(x0, y)
          ..lineTo(math.min(w, x0 + rand.range(0.06, 0.3) * w), y);
      }
    }
    for (var i = 0; i < cols; i++) {
      final x = (i + 0.5) * tx;
      warp
        ..moveTo(x, 0)
        ..lineTo(x, h);
    }
    final inset = s * 0.05;
    final stitch = PathBuilder();
    _stitches(
      stitch,
      Rect2.fromLTRB(_spine(w) + inset, inset, w - inset, h - inset),
      s * 0.03,
      s * 0.02,
    );
    return [
      _ground(w, h, color, 0.06),
      _lined(weft, _white(0.07), t * 0.5),
      _lined(warp, _black(0.07), tx * 0.5),
      _lined(slub, _white(0.08), t * 0.9),
      ShapeDetail.art(
        PathData.rect(_bounds(w, h)),
        fill: ArtRadialGradient(
          center: Vec2(w * 0.54, h * 0.42),
          radius: math.max(w, h) * 0.8,
          stops: const [0.45, 1],
          colors: [_black(0), _black(0.22)],
        ),
      ),
      _lined(stitch, _white(0.5), math.max(0.6, s * 0.006)),
    ];
  }
}

final class _Ribbon extends CoverDesign {
  const _Ribbon();

  @override
  String get id => 'ribbon';

  @override
  String get group => 'plain';

  @override
  ColorValue get defaultColor => const ColorValue(0xFFE5484D);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h);
    final bw = w * 0.075, x0 = w * 0.78, x1 = x0 + bw;
    final band = PathBuilder()..addRect(Rect2.fromLTRB(x0, 0, x1, h));
    final shadow = PathBuilder()
      ..addRect(Rect2.fromLTRB(x0 - bw * 0.4, 0, x1 + bw * 0.4, h));
    final edges = PathBuilder()
      ..moveTo(x0, 0)
      ..lineTo(x0, h)
      ..moveTo(x1, 0)
      ..lineTo(x1, h);
    final sheen = PathBuilder()
      ..moveTo(x0 + bw * 0.4, 0)
      ..lineTo(x0 + bw * 0.4, h);
    return [
      _ground(w, h, color, 0.1),
      ..._pressedFrame(w, h, s * 0.055),
      _filled(
        shadow,
        ArtLinearGradient(
          from: Vec2(x0 - bw * 0.4, 0),
          to: Vec2(x1 + bw * 0.4, 0),
          stops: const [0, 0.29, 0.71, 1],
          colors: [_black(0), _black(0.24), _black(0.24), _black(0)],
        ),
      ),
      _filled(
        band,
        ArtLinearGradient(
          from: Vec2(x0, 0),
          to: Vec2(x1, 0),
          stops: const [0, 0.42, 1],
          colors: [
            coverShade(color, 0.3),
            coverShade(color, 0.55),
            coverShade(color, 0.34),
          ],
        ),
      ),
      _lined(sheen, _white(0.4), bw * 0.08),
      _lined(edges, _black(0.16), math.max(0.5, s * 0.004)),
    ];
  }
}

final class _Marble extends CoverDesign {
  const _Marble();

  @override
  String get id => 'marble';

  @override
  String get group => 'plain';

  @override
  ColorValue get defaultColor => const ColorValue(0xFF8E4EC6);

  @override
  List<ShapeDetail> build(double width, double height, ColorValue color) {
    final w = width, h = height, s = math.min(w, h), r = _bounds(w, h);
    const bands = [
      (0.10, 0.05, 1.3, 0.4, 0.16, 0.10),
      (0.40, 0.07, 1.1, 2.1, 0.22, -0.12),
      (0.66, 0.06, 0.9, 4.0, 0.18, 0.08),
      (0.90, 0.05, 1.2, 1.2, 0.2, -0.06),
    ];
    final tones = [
      ArtColor(coverShade(color, 0.3).withOpacity(0.6)),
      ArtColor(_black(0.18)),
      ArtColor(coverShade(color, 0.5).withOpacity(0.4)),
      ArtColor(_black(0.12)),
    ];
    final out = <ShapeDetail>[
      _ground(w, h, color, 0.06),
      ShapeDetail.art(
        PathData.rect(r),
        fill: _glow(Vec2(w * 0.72, h * 0.18), h * 0.7, ColorValue.white, 0.14),
      ),
    ];
    final veins = PathBuilder(), fine = PathBuilder();
    for (var k = 0; k < bands.length; k++) {
      final (base, swing, period, phase, thick, rise) = bands[k];
      final n = (w / 4).clamp(24, 160).round();
      final top = <Vec2>[], bottom = <Vec2>[];
      for (var i = 0; i <= n; i++) {
        final x = w * (-0.05 + 1.1 * i / n);
        final u = x / w;
        final y =
            h * (base + rise * (u - 0.5)) +
            h * swing * math.sin(2 * math.pi * u / period + phase);
        final bulge = math.sin(math.pi * u.clamp(0.0, 1.0));
        final half = h * thick * (0.3 + 0.7 * bulge * bulge) / 2;
        top.add(Vec2(x, y - half));
        bottom.add(Vec2(x, y + half * 0.8));
      }
      final band = PathBuilder();
      _polygon(band, [...top, ...bottom.reversed], r);
      out.add(_filled(band, tones[k]));
      _polyline(veins, top, r);
      _polyline(fine, [for (final p in bottom) p + Vec2(0, -h * 0.012)], r);
    }
    out
      ..add(_lined(veins, _white(0.38), math.max(0.6, s * 0.005)))
      ..add(_lined(fine, _white(0.2), math.max(0.5, s * 0.003)));
    return out;
  }
}
