import 'package:test/test.dart';

import 'support.dart';

void main() {
  group('parseSvg accepts extreme arc radii', () {
    for (final d in [
      'M0 0 A1e999 5 0 0 1 10 10',
      'M0 0 A1e200 1 0 0 1 10 10',
      'M0 0 A1e-200 1e-200 0 0 1 10 10',
    ]) {
      test('parseSvg("$d") returns normally', () {
        expect(() => PathData.parseSvg(d), returnsNormally);
      });
    }

    test('PathBuilder.arcTo with a huge radius returns normally', () {
      expect(
        () => PathData.build(
          (b) => b
            ..moveTo(0, 0)
            ..arcTo(1e200, 1, 0, false, true, 10, 10),
        ),
        returnsNormally,
      );
    });
  });

  group('measurements work on paths with huge coordinates', () {
    final quad = PathData.parseSvg('M0 0 Q1e200 0 10 10 Z');
    final cubic = PathData.parseSvg('M0 0 C1e999 0 0 1e999 10 10 Z');

    test('flatten of a quad with a 1e200 control point', () {
      expect(quad.flatten, returnsNormally);
    });
    test('contains on that quad (hit testing)', () {
      expect(() => quad.contains(const Vec2(1, 1)), returnsNormally);
    });
    test('nearestPoint / intersectSegment on a cubic with an infinite '
        'control point', () {
      expect(() => cubic.nearestPoint(const Vec2(1, 1)), returnsNormally);
      expect(
        () => cubic.intersectSegment(const Vec2(-5, 5), const Vec2(20, 5)),
        returnsNormally,
      );
    });
  });

  group('toSvg keeps numbers printed in exponent form', () {
    test('a coordinate of 2.5e30 survives toSvg/parseSvg', () {
      final p = PathData.polygon(const [Vec2(0, 0), Vec2(2.5e30, 0)]);
      final svg = p.toSvg();
      expect(svg, isNot(contains('e+3 ')));
      final back = PathData.parseSvg(svg);
      expect((back.commands[1] as LineTo).p.x, closeTo(2.5e30, 1e25));
    });
  });
}
