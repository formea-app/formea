library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

Map<String, (double, double)> _ports(List<ShapePort> ports) => {
  for (final p in ports) p.id: (p.u, p.v),
};

Matcher _near((double, double) e) => predicate<(double, double)>(
  (a) => (a.$1 - e.$1).abs() < 1e-6 && (a.$2 - e.$2).abs() < 1e-6,
  'close to $e',
);

void main() {
  group('svg helpers', () {
    test('produce paths with the bounds they promise', () {
      Rect2 b(String d) => parseUnitSvg(d).bounds;
      expect(b(rectSvg(10, 20, 30, 50)), const Rect2.fromLTRB(10, 20, 30, 50));
      final circle = b(circleSvg(50, 50, 20));
      expect(circle.left, closeTo(30, 1e-6));
      expect(circle.right, closeTo(70, 1e-6));
      expect(circle.top, closeTo(30, 1e-6));
      expect(circle.bottom, closeTo(70, 1e-6));
      final ellipse = b(ellipseSvg(50, 40, 30, 10));
      expect(ellipse.width, closeTo(60, 1e-6));
      expect(ellipse.height, closeTo(20, 1e-6));
      final rr = b(roundRectSvg(0, 0, 100, 40, 8));
      expect(rr.width, closeTo(100, 1e-6));
      expect(rr.height, closeTo(40, 1e-6));
      expect(b(polygonSvg([0, 0, 100, 0, 50, 80])).bottom, 80);
    });

    test('round radii larger than the rectangle are limited', () {
      final p = parseUnitSvg(roundRectSvg(0, 0, 20, 10, 50));
      expect(p.bounds.width, closeTo(20, 1e-6));
      expect(p.bounds.height, closeTo(10, 1e-6));
      expect(roundRectSvg(0, 0, 0, 10, 4), rectSvg(0, 0, 0, 10));
    });

    test('an empty polygon is an empty path', () {
      expect(polygonSvg(const []), isEmpty);
    });

    test('malformed artwork fails loudly while authoring', () {
      expect(
        () => parseUnitSvg('M0 0 L10 10 Lx 5 Z'),
        throwsA(isA<AssertionError>()),
      );
      expect(parseUnitSvg('M0 0 L1e2 0 Z').bounds.right, 100);
    });
  });

  group('ports', () {
    test('polygonPorts take the outermost axis crossings', () {
      final ports = polygonPorts(
        const [Vec2(0, 50), Vec2(100, 0), Vec2(100, 100)],
        100,
        100,
      );
      final m = _ports(ports);
      expect(ports.map((p) => p.id), ['n', 'e', 's', 'w']);
      expect(m['n'], _near((0.5, 0.25)));
      expect(m['s'], _near((0.5, 0.75)));
      expect(m['e'], _near((1, 0.5)));
      expect(m['w'], _near((0, 0.5)));
    });

    test('a degenerate polygon falls back to the box edge midpoints', () {
      final m = _ports(
        polygonPorts(const [Vec2(0, 0), Vec2(1, 0), Vec2(0, 1)], 100, 100),
      );
      expect(m['n'], _near((0.5, 0)));
      expect(m['e'], _near((1, 0.5)));
      expect(m['s'], _near((0.5, 1)));
      expect(m['w'], _near((0, 0.5)));
    });

    test('a collapsed box puts every port at its centre', () {
      final ports = polygonPorts(const [Vec2.zero, Vec2.zero], 0, 0);
      for (final p in ports) {
        expect((p.u, p.v), _near((0.5, 0.5)), reason: p.id);
      }
    });

    test('pathPorts agree with polygonPorts on straight outlines', () {
      const pts = [Vec2(20, 0), Vec2(100, 30), Vec2(70, 100), Vec2(0, 60)];
      final a = _ports(polygonPorts(pts, 100, 100));
      final b = _ports(pathPorts(PathData.polygon(pts), 100, 100));
      for (final id in ['n', 'e', 's', 'w']) {
        expect(b[id], _near(a[id]!), reason: id);
      }
    });

    test('rectPorts sit on the edge midpoints of the rectangle', () {
      final m = _ports(rectPorts(const Rect2.fromLTRB(10, 20, 30, 60), 40, 80));
      expect(m['n'], _near((0.5, 0.25)));
      expect(m['e'], _near((0.75, 0.5)));
      expect(m['s'], _near((0.5, 0.75)));
      expect(m['w'], _near((0.25, 0.5)));
      expect(normalized(5, 0), 0.5);
    });
  });

  group('params', () {
    test('paramOf reads, defaults and clamps', () {
      final p = widthFractionParam(key: 'k', defaultValue: 0.3, atY: 0);
      expect(paramOf(const ShapeBuildContext(10, 10), p), 0.3);
      expect(paramOf(const ShapeBuildContext(10, 10, {'k': 0.7}), p), 0.7);
      expect(paramOf(const ShapeBuildContext(10, 10, {'k': 4}), p), 1);
      expect(paramOf(const ShapeBuildContext(10, 10, {'k': -4}), p), 0);
    });

    test('every factory maps handle and value both ways', () {
      final params = [
        widthFractionParam(key: 'a', defaultValue: 0.3, atY: 0.5),
        widthFractionFromRightParam(key: 'b', defaultValue: 0.3, atY: 0.5),
        heightFractionParam(key: 'c', defaultValue: 0.3, atX: 0.5),
        centredBandParam(key: 'd', defaultValue: 0.5, atX: 0.2),
        cornerRadiusParam(),
        insetParam(),
        absoluteXParam(key: 'e', defaultValue: 20, max: 300, atY: 0),
        absoluteYParam(key: 'f', defaultValue: 20, max: 300, atX: 0.5),
      ];
      for (final p in params) {
        for (final (w, h) in [(120.0, 80.0), (37.0, 211.0)]) {
          for (var i = 0; i <= 4; i++) {
            final v = p.min + (p.max - p.min) * i / 4;
            expect(
              p.valueAt(w, h, p.handleAt(w, h, v)),
              closeTo(v, 1e-9 * (1 + v)),
              reason: '${p.key} at $w×$h, $v',
            );
          }
        }
        if (p.unit != ParamUnit.absolute) {
          expect(p.valueAt(0, 0, Vec2.zero), p.defaultValue, reason: p.key);
        }
      }
    });
  });

  group('definitions', () {
    final unit = UnitShapeDef(
      id: 'test.unit',
      name: 'Unit',
      outline: polygonSvg([50, 0, 100, 50, 50, 100, 0, 50]),
      details: [UnitDetail.stroke('M0 50 H100')],
      textBox: const Rect2.fromLTRB(25, 25, 75, 75),
      extraPorts: const [ShapePort('x', 0.25, 0.25, Vec2(-1, 0))],
    );

    test('the library id is the id prefix', () {
      expect(unit.library, 'test');
      expect(unit.toString(), 'ShapeDef(test.unit)');
    });

    test('unit shapes stretch outline, details and text box', () {
      final g = unit.build(const ShapeBuildContext(200, 40));
      expect(g.outline.bounds, const Rect2.fromLTRB(0, 0, 200, 40));
      expect(g.details.single.path.bounds.right, 200);
      expect(g.details.single.paint, DetailPaint.stroke);
      expect(g.textBox, const Rect2.fromLTRB(50, 10, 150, 30));
      final m = _ports(g.ports);
      expect(m['n'], _near((0.5, 0)));
      expect(m['e'], _near((1, 0.5)));
      expect(m['x'], _near((0.25, 0.25)));
    });

    test('fitPath maps bounds exactly onto a target', () {
      final p = fitPath(
        PathData.rect(const Rect2.fromLTRB(-1, 2, 101, 52)),
        unitBox,
      );
      final b = p.bounds;
      expect(b.left, closeTo(0, 1e-9));
      expect(b.top, closeTo(0, 1e-9));
      expect(b.right, closeTo(100, 1e-9));
      expect(b.bottom, closeTo(100, 1e-9));
    });

    test('icons keep their proportions and leave a label band', () {
      final icon = IconShapeDef(
        id: 'test.icon',
        name: 'Icon',
        art: [UnitDetail.body(rectSvg(10, 10, 90, 90))],
      );
      for (final (w, h) in [(80.0, 92.0), (300.0, 92.0), (80.0, 400.0)]) {
        final g = icon.build(ShapeBuildContext(w, h));
        final art = g.details.single.path.bounds;
        expect(art.width, closeTo(art.height, 1e-9), reason: '$w×$h');
        final o = g.outline.bounds;
        expect(o.left, closeTo(art.left, 1e-9));
        expect(o.top, closeTo(art.top, 1e-9));
        expect(o.right, closeTo(art.right, 1e-9));
        expect(o.bottom, closeTo(art.bottom, 1e-9));
        expect(g.outlinePaint, OutlinePaint.none);
        expect(g.textBox.top, closeTo(h * (1 - 28 / 92), 1e-9));
        expect(g.textBox.bottom, h);
        expect(art.bottom, lessThanOrEqualTo(g.textBox.top + 1e-9));
        expect((art.left + art.right) / 2, closeTo(w / 2, 1e-9));
      }
      expect(icon.initialProps[K.tVAlign], 'top');
      expect(icon.lockAspect, isTrue);
      expect(icon.styleRole, StyleRole.icon);
    });

    test('custom shapes delegate to their builder', () {
      final def = CustomShapeDef(
        id: 'test.custom',
        name: 'Custom',
        builder: (c) => ellipseGeometry(c.w, c.h),
      );
      final g = def.build(const ShapeBuildContext(60, 30));
      expect(g.outline.bounds.width, closeTo(60, 1e-6));
      expect(g.textBox.width, lessThan(60));
    });
  });

  group('builders', () {
    test('diamond insets keep a constant distance from the outline', () {
      final outer = diamondPoints(200, 100, 0);
      final inner = diamondPoints(200, 100, 5);
      final a = outer[0], b = outer[1];
      final p = inner[0];
      final n = Vec2(b.y - a.y, a.x - b.x);
      final d = ((p.x - a.x) * n.x + (p.y - a.y) * n.y).abs() / n.length;
      expect(d, closeTo(5, 1e-9));
    });

    test('dashes are real segments within the range', () {
      final dashes = verticalDashes(10, 0, 100);
      final b = dashes.bounds;
      expect(b.left, 10);
      expect(b.top, 0);
      expect(b.bottom, lessThanOrEqualTo(100));
      expect(dashes.commands.whereType<MoveTo>().length, greaterThan(5));
      expect(verticalDashes(10, 50, 50).commands, isEmpty);
    });
  });

  group('SymbolShapeDef', () {
    final symbol = SymbolShapeDef(
      id: 'test.symbol',
      name: 'Symbol',
      art: [UnitDetail.stroke('M0 10 H60 M20 0 V20')],
      terminals: [westTerminal('a', 0, 10), northTerminal('top', 20, 0)],
      anchors: const {'n': 'top'},
    );

    test('takes its default size from the drawing plus the label band', () {
      expect(symbol.defaultWidth, 60);
      expect(symbol.defaultHeight, 20 + SymbolShapeDef.symbolLabelHeight);
      expect(symbol.hasText, isTrue);
      expect(symbol.lockAspect, isTrue);
    });

    test('scales uniformly, centres the drawing and maps its terminals', () {
      final g = symbol.build(const ShapeBuildContext(120, 80));
      final b = g.outline.bounds;
      expect(b.width, closeTo(120, 1e-6));
      expect(b.height, closeTo(40, 1e-6));
      expect(g.textBox.top, closeTo(40, 1e-6));
      final ports = _ports(g.ports);
      expect(ports['a'], _near((0, 0.25)));
      expect(ports['top'], _near((40 / 120, 0)));
      expect(ports['n'], _near((40 / 120, 0)));
      expect(ports['s'], _near((0.5, 0.5)));
    });

    test('a silhouette replaces the bounds as the outline', () {
      final ring = SymbolShapeDef(
        id: 'test.ring',
        name: 'Ring',
        art: [UnitDetail.stroke(circleSvg(10, 10, 10))],
        outlineSvg: circleSvg(10, 10, 10),
        labelHeight: 0,
      );
      expect(ring.hasText, isFalse);
      final g = ring.build(const ShapeBuildContext(20, 20));
      expect(g.outline.nearestPoint(Vec2.zero).distance, greaterThan(2));
    });
  });
}
