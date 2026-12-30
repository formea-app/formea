library;

import 'package:board_core/board_core.dart';
import 'package:board_io/src/stencil/svg_css.dart';
import 'package:board_io/src/stencil/svg_values.dart';
import 'package:test/test.dart';

void main() {
  test('colours in every notation vendor files use', () {
    String? hex(String s) => parseColor(s)?.toHex();
    expect(hex('#f90'), hex('#FF9900'));
    expect(hex('#ff990080'), hex('#FF990080'));
    expect(hex('#f908'), hex('#FF990088'));
    expect(hex('rgb(255, 153, 0)'), hex('#FF9900'));
    expect(hex('rgb(100%,60%,0%)'), hex('#FF9900'));
    expect(hex('rgba(255,153,0,0.5)'), hex('#FF990080'));
    expect(hex('hsl(36, 100%, 50%)'), hex('#FF9900'));
    expect(hex('DarkOrange'), hex('#FF8C00'));
    expect(parseColor('transparent')?.alpha, 0);
    for (final bad in ['', '#12', 'rgb(1,2)', 'notacolour', 'url(#g)']) {
      expect(parseColor(bad), isNull, reason: bad);
    }
  });

  test('lengths with units and percentages', () {
    expect(parseLength('12'), 12);
    expect(parseLength('12px'), 12);
    expect(parseLength('1in'), 96);
    expect(parseLength('72pt'), 96);
    expect(parseLength('25.4mm'), closeTo(96, 1e-9));
    expect(parseLength('50%', percentOf: 64), 32);
    expect(parseLength('2em'), 32);
    expect(parseLength(null), isNull);
    expect(parseLength('wide'), isNull);
  });

  test('transform lists apply right to left', () {
    final t = parseTransform('translate(10,0) scale(2)')!;
    expect(t.apply(const Vec2(1, 1)), const Vec2(12, 2));
    final r = parseTransform('rotate(90 5 5)')!;
    final p = r.apply(const Vec2(10, 5));
    expect(p.x, closeTo(5, 1e-9));
    expect(p.y, closeTo(10, 1e-9));
    final m = parseTransform('matrix(1,0,0,1,3,4)')!;
    expect(m.apply(Vec2.zero), const Vec2(3, 4));
    final k = parseTransform('skewX(45)')!;
    expect(k.apply(const Vec2(0, 1)).x, closeTo(1, 1e-9));
    expect(parseTransform(null), isNull);
    expect(parseTransform('wobble(3)'), isNull);
  });

  test('points and number lists', () {
    expect(parsePoints('0,0 10,10 20 0'), [
      Vec2.zero,
      const Vec2(10, 10),
      const Vec2(20, 0),
    ]);
    expect(parsePoints('1 2 3'), [const Vec2(1, 2)], reason: 'odd count');
    expect(parseNumberList('1-2.5e1.5'), [1, -25, 0.5]);
  });

  test('CSS declarations and simple selectors with specificity', () {
    expect(parseDeclarations('fill: #f00 ; stroke:none;;bad'), {
      'fill': '#f00',
      'stroke': 'none',
    });
    final sheet = StyleSheet()
      ..addText(
        '/* c */ .a{fill:red} rect.a{fill:green} #i{fill:blue} '
        'g rect{fill:black} @media print{.a{fill:gray}} .a, .b{stroke:red}',
      );
    final rules = sheet.matching('rect', 'i', {'a', 'b'});
    expect(
      [for (final r in rules) r['fill']].whereType<String>(),
      ['red', 'green', 'blue'],
      reason: 'ascending specificity',
    );
    expect(sheet.skippedSelectors, contains('g rect'));
  });
}
