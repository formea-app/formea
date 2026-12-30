library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/src/stencil/stencil_art.dart';
import 'package:board_shapes/src/stencil/stencil_shape_def.dart';
import 'package:test/test.dart';

const double _eps = 1e-6;

ColorValue _c(String hex) => ColorValue.fromJson(hex)!;

StencilArtLayer _layer(
  String d, {
  String fill = '#ED7100',
  String? stroke,
  double sw = 1,
}) => StencilArtLayer(
  path: PathData.parseSvg(d),
  fill: ArtColor(_c(fill)),
  stroke: stroke == null ? null : ArtColor(_c(stroke)),
  strokeWidth: sw,
);

List<StencilShapeDef> _defs() => [
  StencilShapeDef.fromLayers(
    id: 'test.square',
    name: 'Square',
    viewWidth: 48,
    viewHeight: 48,
    layers: [_layer('M8 8H40V40H8Z')],
  ),
  StencilShapeDef.fromLayers(
    id: 'test.wide',
    name: 'Wide',
    viewWidth: 100,
    viewHeight: 50,
    layers: [_layer('M0 0H100V50H0Z'), _layer('M10 10H90V40H10Z')],
  ),
  StencilShapeDef.fromLayers(
    id: 'test.tall',
    name: 'Tall',
    viewWidth: 20,
    viewHeight: 80,
    hasText: false,
    layers: [_layer('M0 0H20V80H0Z')],
  ),
  StencilShapeDef.fromLayers(
    id: 'test.overflow',
    name: 'Overflow',
    viewWidth: 32,
    viewHeight: 32,
    layers: [_layer('M-10 -10H50V50H-10Z')],
  ),
  StencilShapeDef.fromLayers(
    id: 'test.stroked',
    name: 'Stroked',
    viewWidth: 24,
    viewHeight: 24,
    layers: [_layer('M4 4L20 20', stroke: '#232F3E', sw: 2)],
  ),
  StencilShapeDef.fromLayers(
    id: 'test.empty',
    name: 'Empty',
    viewWidth: 18,
    viewHeight: 17.5,
    layers: const [],
  ),
];

bool _finite(Vec2 p) => p.x.isFinite && p.y.isFinite;

Iterable<Vec2> _points(PathData p) sync* {
  for (final c in p.commands) {
    switch (c) {
      case MoveTo(:final p) || LineTo(:final p):
        yield p;
      case QuadTo(:final c, :final p):
        yield c;
        yield p;
      case CubicTo(:final c1, :final c2, :final p):
        yield c1;
        yield c2;
        yield p;
      case ClosePath():
        break;
    }
  }
}

double _distance(PathData outline, Vec2 p) {
  final d = outline.nearestPoint(p).distance;
  if (d.isFinite) return d;
  final b = outline.bounds;
  final dx = p.x < b.left ? b.left - p.x : (p.x > b.right ? p.x - b.right : 0);
  final dy = p.y < b.top ? b.top - p.y : (p.y > b.bottom ? p.y - b.bottom : 0);
  return Vec2(dx.toDouble(), dy.toDouble()).length;
}

void _expectRect(Rect2 actual, Rect2 expected) {
  for (final (a, e) in [
    (actual.left, expected.left),
    (actual.top, expected.top),
    (actual.right, expected.right),
    (actual.bottom, expected.bottom),
  ]) {
    expect(a, closeTo(e, 1e-9), reason: '$actual vs $expected');
  }
}

void main() {
  for (final def in _defs()) {
    test('${def.id} honours the geometry contract at every size', () {
      for (final (w, h) in <(double, double)>[
        (0, 0),
        (1, 1),
        (def.defaultWidth, def.defaultHeight),
        (10, 400),
        (400, 10),
        (2000, 2000),
        (-5, 30),
      ]) {
        final at = '${def.id} at $w×$h';
        final g = def.build(ShapeBuildContext(w, h, def.resolveParams({})));
        final bw = w < 0 ? 0.0 : w, bh = h < 0 ? 0.0 : h;
        expect(g.outline.isEmpty, isFalse, reason: at);
        expect(g.outlinePaint, OutlinePaint.none, reason: at);
        for (final p in _points(g.outline)) {
          expect(_finite(p), isTrue, reason: '$at: outline $p');
        }
        for (final d in g.details) {
          expect(d.paint, DetailPaint.art, reason: at);
          for (final p in _points(d.path)) {
            expect(_finite(p), isTrue, reason: '$at: detail $p');
          }
        }
        final ob = g.outline.bounds;
        final slack = _eps + 1e-9 * (bw > bh ? bw : bh);
        expect(
          ob.left >= -slack &&
              ob.top >= -slack &&
              ob.right <= bw + slack &&
              ob.bottom <= bh + slack,
          isTrue,
          reason: '$at: outline $ob outside the box',
        );
        final t = g.textBox;
        expect(
          t.left >= -_eps &&
              t.top >= -_eps &&
              t.right <= bw + _eps &&
              t.bottom <= bh + _eps &&
              t.left <= t.right + _eps &&
              t.top <= t.bottom + _eps,
          isTrue,
          reason: '$at: text box $t',
        );
        expect(g.ports.map((p) => p.id), ['n', 'e', 's', 'w'], reason: at);
        for (final port in g.ports) {
          final pa = '$at: port ${port.id}';
          expect(port.u, inInclusiveRange(-_eps, 1 + _eps), reason: pa);
          expect(port.v, inInclusiveRange(-_eps, 1 + _eps), reason: pa);
          expect(port.direction.length, closeTo(1, 1e-9), reason: pa);
          final local = Vec2(port.u * bw, port.v * bh);
          expect(
            _distance(g.outline, local),
            lessThanOrEqualTo(1.5),
            reason: '$pa at $local is off the outline',
          );
        }
      }
    });
  }

  test('artwork keeps its aspect and stays centred in a non-square box', () {
    final wide = _defs()[1];
    for (final (w, h) in <(double, double)>[(300, 88), (64, 300), (64, 88)]) {
      final g = wide.build(ShapeBuildContext(w, h));
      final art = g.details.first.path.bounds;
      expect(
        art.width / art.height,
        closeTo(2, 1e-9),
        reason: 'the 100×50 view box stays 2:1 at $w×$h',
      );
      final areaH = h * (1 - stencilLabelHeight / wide.defaultHeight);
      expect(art.center.x, closeTo(w / 2, 1e-9), reason: 'centred at $w×$h');
      expect(art.center.y, closeTo(areaH / 2, 1e-9), reason: 'at $w×$h');
      expect(g.textBox.top, closeTo(areaH, 1e-9));
      expect(g.textBox.bottom, h);
    }
  });

  test('the outline is the artwork bounds, strokes and clipping included', () {
    final [square, _, tall, overflow, stroked, empty] = _defs();
    expect(square.artBounds, const Rect2.fromLTRB(8, 8, 40, 40));
    expect(overflow.artBounds, const Rect2.fromLTRB(0, 0, 32, 32));
    expect(stroked.artBounds, const Rect2.fromLTRB(3, 3, 21, 21));
    expect(empty.artBounds, const Rect2.fromLTRB(0, 0, 18, 17.5));

    expect((square.defaultWidth, square.defaultHeight), (64, 88));
    final g = square.build(const ShapeBuildContext(64, 88));
    _expectRect(
      g.outline.bounds,
      const Rect2.fromLTRB(32 / 3, 32 / 3, 160 / 3, 160 / 3),
    );
    expect(g.textBox, const Rect2.fromLTRB(0, 64, 64, 88));

    expect((tall.defaultWidth, tall.defaultHeight), (16, 64));
    final gt = tall.build(const ShapeBuildContext(16, 64));
    expect(gt.outline.bounds, const Rect2.fromLTRB(0, 0, 16, 64));
    expect(gt.textBox, const Rect2.fromLTRB(0, 0, 16, 64));
  });

  test('details carry their own paints, scaled with the artwork', () {
    final stroked = _defs()[4];
    final g = stroked.build(const ShapeBuildContext(48, 48 + 48 / 64 * 24 * 1));
    final d = g.details.single;
    expect(d.paint, DetailPaint.art);
    expect((d.stroke! as ArtColor).color, _c('#232F3E'));
    expect(d.strokeWidth, closeTo(4, 1e-9), reason: 'twice the view box');
  });

  test('gradients are placed with the artwork', () {
    final def = StencilShapeDef.fromLayers(
      id: 'test.gradient',
      name: 'Gradient',
      viewWidth: 10,
      viewHeight: 10,
      hasText: false,
      layers: [
        StencilArtLayer(
          path: PathData.parseSvg('M0 0H10V10H0Z'),
          fill: ArtLinearGradient(
            from: const Vec2(0, 0),
            to: const Vec2(10, 0),
            stops: const [0, 1],
            colors: [_c('#000000'), _c('#FFFFFF')],
          ),
          stroke: ArtRadialGradient(
            center: const Vec2(5, 5),
            radius: 5,
            stops: const [0, 1],
            colors: [_c('#000000'), _c('#FFFFFF')],
          ),
        ),
      ],
    );
    final d = def.build(const ShapeBuildContext(40, 20)).details.single;
    final lin = d.fill! as ArtLinearGradient;
    expect(lin.from, const Vec2(10, 0));
    expect(lin.to, const Vec2(30, 0));
    final rad = d.stroke! as ArtRadialGradient;
    expect(rad.center, const Vec2(20, 10));
    expect(rad.radius, 10);
  });

  test(
    'the loader runs once, on first use; a failing loader draws nothing',
    () {
      var calls = 0;
      final def = StencilShapeDef(
        id: 'test.lazy',
        name: 'Lazy',
        viewWidth: 10,
        viewHeight: 10,
        loadArt: () {
          calls++;
          return [_layer('M0 0H10V10H0Z')];
        },
      );
      expect(def.isArtLoaded, isFalse);
      expect(calls, 0);
      def.build(const ShapeBuildContext(64, 88));
      def.build(const ShapeBuildContext(30, 30));
      expect(calls, 1);
      expect(def.isArtLoaded, isTrue);

      final broken = StencilShapeDef(
        id: 'test.broken',
        name: 'Broken',
        viewWidth: 10,
        viewHeight: 10,
        loadArt: () => throw StateError('corrupt'),
      );
      final g = broken.build(const ShapeBuildContext(64, 88));
      expect(g.details, isEmpty);
      expect(g.outline.isEmpty, isFalse);
    },
  );

  test('properties of an artwork shape', () {
    final def = _defs().first;
    expect(def.library, 'test');
    expect(def.styleRole, StyleRole.artwork);
    expect(def.lockAspect, isTrue);
    expect(def.initialProps, isNotEmpty, reason: 'label below the icon');
    expect(_defs()[2].initialProps, isEmpty, reason: 'no label');
  });
}
