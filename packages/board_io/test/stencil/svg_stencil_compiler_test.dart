library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/src/stencil/pack_art.dart';
import 'package:board_io/src/stencil/svg_issue.dart';
import 'package:board_io/src/stencil/svg_stencil_compiler.dart';
import 'package:test/test.dart';

CompiledArt _compile(String body, {String viewBox = '0 0 100 100'}) =>
    const SvgStencilCompiler().compile(
      '<svg xmlns="http://www.w3.org/2000/svg" '
      'xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="$viewBox">'
      '$body</svg>',
    );

Rect2 _bounds(ArtLayer l) => PathData.parseSvg(l.d).bounds;

Set<SvgIssueKind> _kinds(CompiledArt a) => {for (final i in a.issues) i.kind};

ColorValue _c(String hex) => ColorValue.fromJson(hex)!;

ColorValue? _fill(ArtLayer l) => switch (l.fill) {
  ArtColor(:final color) => color,
  _ => null,
};

void _expectRect(Rect2 r, double l, double t, double rr, double b) {
  for (final (a, e) in [
    (r.left, l),
    (r.top, t),
    (r.right, rr),
    (r.bottom, b),
  ]) {
    expect(a, closeTo(e, 1e-3), reason: '$r vs ($l, $t, $rr, $b)');
  }
}

void main() {
  group('elements', () {
    test('every basic shape becomes one path in view-box coordinates', () {
      final a = _compile(
        '<rect x="10" y="20" width="30" height="10" fill="#f00"/>'
        '<rect x="0" y="0" width="20" height="20" rx="5" fill="#0f0"/>'
        '<circle cx="50" cy="50" r="10" fill="#00f"/>'
        '<ellipse cx="50" cy="80" rx="20" ry="5"/>'
        '<line x1="0" y1="100" x2="100" y2="90" stroke="#000" '
        'stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
        '<polyline points="0,0 10,10 20,0"/>'
        '<polygon points="60 10, 90 10, 75 40"/>'
        '<path d="M70 60 l10 0 a5 5 0 0 1 0 10 h-10 z"/>',
      );
      expect(a.ok, isTrue);
      expect(a.issues, isEmpty);
      expect((a.width, a.height), (100, 100));
      expect(a.layers, hasLength(8));
      _expectRect(_bounds(a.layers[0]), 10, 20, 40, 30);
      expect(_fill(a.layers[0]), _c('#FF0000'));
      _expectRect(_bounds(a.layers[1]), 0, 0, 20, 20);
      expect(
        PathData.parseSvg(a.layers[1].d).commands.whereType<CubicTo>(),
        isNotEmpty,
        reason: 'rounded corners',
      );
      _expectRect(_bounds(a.layers[2]), 40, 40, 60, 60);
      _expectRect(_bounds(a.layers[3]), 30, 75, 70, 85);
      expect(_fill(a.layers[3]), _c('#000000'), reason: 'default fill');
      final line = a.layers[4];
      expect(line.fill, isNull, reason: 'a line never fills');
      expect((line.stroke! as ArtColor).color, _c('#000000'));
      expect(line.strokeWidth, 2);
      _expectRect(_bounds(a.layers[5]), 0, 0, 20, 10);
      _expectRect(_bounds(a.layers[6]), 60, 10, 90, 40);
      _expectRect(_bounds(a.layers[7]), 70, 60, 85, 70);
    });

    test('the view box origin moves to zero', () {
      final a = _compile(
        '<rect x="10" y="20" width="100" height="50"/>',
        viewBox: '10 20 100 50',
      );
      expect((a.width, a.height), (100, 50));
      _expectRect(_bounds(a.layers.single), 0, 0, 100, 50);
    });

    test('width and height stand in for a missing view box', () {
      final a = const SvgStencilCompiler().compile(
        '<svg width="32px" height="16"><rect width="32" height="16"/></svg>',
      );
      expect((a.width, a.height), (32, 16));
      expect(a.ok, isTrue);
      final none = const SvgStencilCompiler().compile(
        '<svg><rect width="32" height="16"/></svg>',
      );
      expect(none.ok, isFalse);
      expect(_kinds(none), contains(SvgIssueKind.noSize));
    });

    test('a prefixed root and a nested svg are read', () {
      final a = const SvgStencilCompiler().compile(
        '<svg:svg xmlns:svg="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
        '<svg:svg x="50" y="0" width="50" height="50" viewBox="0 0 10 10">'
        '<svg:rect width="10" height="10"/></svg:svg></svg:svg>',
      );
      expect(a.ok, isTrue, reason: '${a.issues}');
      _expectRect(_bounds(a.layers.single), 50, 0, 100, 50);
    });

    test('hidden elements and empty documents', () {
      final a = _compile(
        '<rect width="10" height="10" display="none"/>'
        '<rect width="10" height="10" style="visibility:hidden"/>'
        '<g display="none"><rect width="10" height="10"/></g>'
        '<rect width="10" height="10" fill="none"/>',
      );
      expect(a.ok, isFalse);
      expect(_kinds(a), {SvgIssueKind.empty});
    });
  });

  group('transforms and use', () {
    test('nested transforms compose, the innermost applied first', () {
      final a = _compile(
        '<g transform="translate(10 10)"><g transform="scale(2)">'
        '<rect width="5" height="5"/></g></g>'
        '<g transform="rotate(90 50 50)"><rect x="0" y="0" width="10" '
        'height="20"/></g>'
        '<rect width="10" height="10" transform="matrix(1 0 0 1 80 80)"/>'
        '<rect width="10" height="10" transform="translate(0,60) skewX(45)"/>',
      );
      expect(a.layers, hasLength(4));
      _expectRect(_bounds(a.layers[0]), 10, 10, 20, 20);
      _expectRect(_bounds(a.layers[1]), 80, 0, 100, 10);
      _expectRect(_bounds(a.layers[2]), 80, 80, 90, 90);
      _expectRect(_bounds(a.layers[3]), 0, 60, 20, 70);
    });

    test('use places a referenced element or symbol', () {
      final a = _compile(
        '<defs><rect id="r" width="4" height="4" fill="#123456"/>'
        '<symbol id="s" viewBox="0 0 10 10"><circle cx="5" cy="5" r="5"/>'
        '</symbol></defs>'
        '<use href="#r" x="2" y="3"/>'
        '<use xlink:href="#r" x="10" transform="scale(2)"/>'
        '<use href="#s" x="50" y="50" width="20" height="20"/>'
        '<use href="#missing"/>',
      );
      expect(a.layers, hasLength(3));
      _expectRect(_bounds(a.layers[0]), 2, 3, 6, 7);
      expect(_fill(a.layers[0]), _c('#123456'));
      _expectRect(_bounds(a.layers[1]), 20, 0, 28, 8);
      _expectRect(_bounds(a.layers[2]), 50, 50, 70, 70);
    });

    test('a use that refers to its own ancestor stops', () {
      final a = _compile(
        '<g id="a"><rect width="5" height="5"/><use href="#a" x="5"/></g>'
        '<g id="b"><use href="#c"/></g><g id="c"><use href="#b"/></g>',
      );
      expect(a.ok, isTrue);
      expect(a.layers.length, lessThanOrEqualTo(2));
    });
  });

  group('styles', () {
    test('CSS classes, ids and tags with specificity; inline wins', () {
      final a = _compile(
        '<style>rect{fill:#ff0000} .cls-1{fill:#00ff00} '
        '#x{fill:#0000ff} .a .b{fill:#123456} '
        '/* a comment */ @media print{rect{fill:#999999}}</style>'
        '<rect width="1" height="1"/>'
        '<rect class="cls-1" width="1" height="1" fill="#ff00ff"/>'
        '<rect id="x" class="cls-1" width="1" height="1"/>'
        '<rect class="cls-1" style="fill:#abcdef" width="1" height="1"/>'
        '<rect class="cls-1 other" width="1" height="1"/>',
      );
      expect(
        [for (final l in a.layers) _fill(l)],
        [
          _c('#FF0000'),
          _c('#00FF00'),
          _c('#0000FF'),
          _c('#ABCDEF'),
          _c('#00FF00'),
        ],
      );
      expect(
        a.issues.where((i) => i.kind == SvgIssueKind.cssSelector),
        isNotEmpty,
        reason: 'descendant selector reported',
      );
    });

    test('inheritance, currentColor, opacities and the fill rule', () {
      final a = _compile(
        '<g fill="#00ff00" color="#abcdef" fill-rule="evenodd">'
        '<rect width="1" height="1"/>'
        '<rect width="1" height="1" fill="currentColor"/>'
        '<rect width="1" height="1" fill-opacity="0.5"/>'
        '<rect width="1" height="1" opacity="0.25"/>'
        '<rect width="1" height="1" style="fill-rule:nonzero"/>'
        '</g>',
      );
      final [plain, current, half, quarter, nonzero] = a.layers;
      expect(_fill(plain), _c('#00FF00'));
      expect(plain.evenOdd, isTrue);
      expect(_fill(current), _c('#ABCDEF'));
      expect(_fill(half)!.alpha, closeTo(128, 1));
      expect(quarter.opacity, 0.25);
      expect(nonzero.evenOdd, isFalse);
    });

    test('group opacity is folded into its children and reported', () {
      final a = _compile(
        '<g opacity="0.5"><rect width="1" height="1"/>'
        '<rect width="1" height="1" opacity="0.5"/></g>'
        '<g opacity="0.5"><rect width="1" height="1"/></g>',
      );
      expect([for (final l in a.layers) l.opacity], [0.5, 0.25, 0.5]);
      expect(
        a.issues.where((i) => i.kind == SvgIssueKind.groupOpacity),
        hasLength(1),
      );
    });

    test('strokes scale with the transform; their findings are reported', () {
      final round = _compile(
        '<g transform="scale(3)"><path d="M0 0L10 10" stroke="#000" '
        'stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/></g>',
      );
      expect(round.layers.single.strokeWidth, closeTo(6, 1e-9));
      expect(round.issues, isEmpty);
      final other = _compile(
        '<path d="M0 0L10 10" stroke="#000" stroke-dasharray="2 2" '
        'marker-end="url(#m)" vector-effect="non-scaling-stroke" '
        'transform="scale(1 3)"/>',
      );
      expect(_kinds(other), {
        SvgIssueKind.dash,
        SvgIssueKind.strokeShape,
        SvgIssueKind.strokeScale,
        SvgIssueKind.vectorEffect,
        SvgIssueKind.marker,
      });
      expect(other.ok, isTrue, reason: 'findings never drop the icon');
    });
  });

  group('gradients', () {
    String defs(String g) => '<defs>$g</defs>';
    const stops =
        '<stop offset="0" stop-color="#000"/>'
        '<stop offset="1" style="stop-color:#fff;stop-opacity:0.5"/>';

    test('linear, objectBoundingBox units on a wide box', () {
      final a = _compile(
        '${defs('<linearGradient id="g">$stops</linearGradient>')}'
        '<rect x="10" y="20" width="40" height="10" fill="url(#g)"/>',
      );
      final g = a.layers.single.fill! as ArtLinearGradient;
      expect(g.from.x, closeTo(10, 1e-9));
      expect(g.to.x, closeTo(50, 1e-9));
      expect(g.from.y, closeTo(g.to.y, 1e-9), reason: 'still horizontal');
      expect(g.stops, [0, 1]);
      expect(g.colors.first, _c('#000000'));
      expect(g.colors.last.alpha, closeTo(128, 1));
    });

    test('gradientTransform in bounding-box units turns the gradient', () {
      final a = _compile(
        '${defs('<linearGradient id="g" gradientTransform="rotate(90)">$stops'
        '</linearGradient>')}'
        '<rect x="10" y="10" width="20" height="20" fill="url(#g)"/>',
      );
      final g = a.layers.single.fill! as ArtLinearGradient;
      expect(g.from.x, closeTo(g.to.x, 1e-9), reason: 'vertical');
      expect(g.from.y, closeTo(10, 1e-9));
      expect(g.to.y, closeTo(30, 1e-9));
    });

    test('userSpaceOnUse follows the element transform; href inherits', () {
      final a = _compile(
        '${defs('<linearGradient id="base">$stops</linearGradient>'
        '<linearGradient id="g" href="#base" gradientUnits="userSpaceOnUse" '
        'x1="0" y1="0" x2="10" y2="0"/>')}'
        '<g transform="translate(5 0)">'
        '<rect width="20" height="20" fill="url(#g)"/></g>',
      );
      final g = a.layers.single.fill! as ArtLinearGradient;
      expect((g.from - const Vec2(5, 0)).length, lessThan(1e-9));
      expect((g.to - const Vec2(15, 0)).length, lessThan(1e-9));
      expect(g.colors, hasLength(2), reason: 'stops from the referenced one');
    });

    test('radial gradients and their approximations', () {
      final a = _compile(
        '${defs('<radialGradient id="r">$stops</radialGradient>'
        '<radialGradient id="f" fx="0.2" spreadMethod="reflect">$stops'
        '</radialGradient>')}'
        '<rect x="0" y="0" width="20" height="20" fill="url(#r)"/>'
        '<rect x="0" y="0" width="40" height="10" fill="url(#f)"/>',
      );
      final r = a.layers.first.fill! as ArtRadialGradient;
      expect(r.center, const Vec2(10, 10));
      expect(r.radius, closeTo(10, 1e-9));
      expect(_kinds(a), {
        SvgIssueKind.gradientFocus,
        SvgIssueKind.gradientSpread,
        SvgIssueKind.gradientShape,
      });
    });

    test('missing references use the fallback; patterns are reported', () {
      final a = _compile(
        '${defs('<pattern id="p" width="2" height="2"/>')}'
        '<rect width="1" height="1" fill="url(#nope) #ff0000"/>'
        '<rect width="1" height="1" fill="url(#nope)"/>'
        '<rect width="1" height="1" fill="url(#p)"/>',
      );
      expect(a.layers, hasLength(1));
      expect(_fill(a.layers.single), _c('#FF0000'));
      expect(_kinds(a), {SvgIssueKind.pattern});
    });
  });

  group('clips', () {
    const clip =
        '<defs><clipPath id="c"><rect x="0" y="0" width="50" height="50"/>'
        '</clipPath><clipPath id="round"><circle r="5"/></clipPath>'
        '<clipPath id="box" clipPathUnits="objectBoundingBox">'
        '<rect width="0.5" height="1"/></clipPath></defs>';

    test('rectangular clips keep, cut or drop', () {
      final a = _compile(
        '$clip'
        '<rect x="10" y="10" width="10" height="10" clip-path="url(#c)"/>'
        '<rect x="40" y="40" width="20" height="20" clip-path="url(#c)"/>'
        '<rect x="60" y="60" width="20" height="20" clip-path="url(#c)"/>'
        '<rect x="60" y="0" width="20" height="10" clip-path="url(#box)"/>',
      );
      expect(a.layers, hasLength(3));
      _expectRect(_bounds(a.layers[0]), 10, 10, 20, 20);
      _expectRect(_bounds(a.layers[1]), 40, 40, 50, 50);
      _expectRect(_bounds(a.layers[2]), 60, 0, 70, 10);
      expect(a.issues, isEmpty);
    });

    test('other clip shapes are reported and drawn unclipped', () {
      final a = _compile(
        '$clip<rect width="20" height="20" clip-path="url(#round)" '
        'stroke="#000" stroke-linejoin="round" stroke-linecap="round"/>'
        '<rect x="40" y="40" width="20" height="20" stroke="#000" '
        'stroke-linejoin="round" stroke-linecap="round" '
        'clip-path="url(#c)"/>',
      );
      _expectRect(_bounds(a.layers.first), 0, 0, 20, 20);
      expect(_kinds(a), {SvgIssueKind.clipShape, SvgIssueKind.clipStroke});
    });
  });

  group('what cannot be represented is reported', () {
    test('text, images, foreign content, filters, masks, blend modes', () {
      final a = _compile(
        '<rect width="10" height="10" filter="url(#f)" mask="url(#m)" '
        'style="mix-blend-mode:multiply"/>'
        '<text x="0" y="10">API</text>'
        '<image href="data:image/png;base64,AAAA" width="5" height="5"/>'
        '<foreignObject width="5" height="5"/>'
        '<blink/><blink/>'
        '<sodipodi:namedview xmlns:sodipodi="urn:x"/>',
      );
      expect(a.ok, isTrue);
      expect(a.layers, hasLength(1));
      expect(_kinds(a), {
        SvgIssueKind.filter,
        SvgIssueKind.mask,
        SvgIssueKind.blendMode,
        SvgIssueKind.text,
        SvgIssueKind.image,
        SvgIssueKind.foreignObject,
        SvgIssueKind.element,
      });
      expect(
        a.issues.where((i) => i.kind == SvgIssueKind.element).single.detail,
        'blink',
      );
    });
  });

  group('robustness', () {
    test('malformed input is reported, never thrown', () {
      const compiler = SvgStencilCompiler();
      for (final source in [
        '',
        'not xml at all',
        '<svg viewBox="0 0 10 10"><rect',
        '<html><body/></html>',
        '<?xml version="1.0"?><!DOCTYPE svg [<!ENTITY a "aaaaaaaa">'
            '<!ENTITY b "&a;&a;&a;&a;&a;&a;&a;&a;">]>'
            '<svg viewBox="0 0 1 1"><text>&b;</text></svg>',
        '<svg viewBox="0 0 10 10"><path d="M 0 0 L nonsense"/></svg>',
        '<svg viewBox="0 0 -10 10"><rect width="1" height="1"/></svg>',
        '<svg viewBox="0 0 10 10"><rect width="1e400" height="1"/></svg>',
        '<svg viewBox="0 0 10 10"><g transform="scale(0)">'
            '<rect width="1" height="1"/></g></svg>',
        '<svg viewBox="0 0 10 10"><rect width="1" height="1" '
            'transform="rotate(nope)"/></svg>',
      ]) {
        final a = compiler.compile(source);
        for (final l in a.layers) {
          expect(PathData.parseSvg(l.d).commands, isNotEmpty, reason: source);
        }
        if (!a.ok) expect(a.issues, isNotEmpty, reason: source);
      }
    });

    test('limits stop element floods, use bombs and huge files', () {
      final flood =
          const SvgStencilCompiler(
            limits: SvgCompileLimits(maxElements: 100),
          ).compile(
            '<svg viewBox="0 0 1 1">${'<rect width="1" height="1"/>' * 200}</svg>',
          );
      expect(_kinds(flood), {SvgIssueKind.tooLarge});

      final b = StringBuffer(
        '<svg viewBox="0 0 1 1"><defs><g id="l0">'
        '<rect width="1" height="1"/></g>',
      );
      for (var i = 1; i < 12; i++) {
        b.write('<g id="l$i">${'<use href="#l${i - 1}"/>' * 10}</g>');
      }
      b.write('</defs><use href="#l11"/></svg>');
      final bomb = const SvgStencilCompiler().compile(b.toString());
      expect(bomb.ok, isFalse);
      expect(_kinds(bomb), contains(SvgIssueKind.tooLarge));

      final huge = const SvgStencilCompiler(
        limits: SvgCompileLimits(maxBytes: 64),
      ).compileBytes(Uint8List(65));
      expect(_kinds(huge), {SvgIssueKind.tooLarge});
    });

    test('random damage to a valid icon never throws', () {
      final good = utf8.encode(
        '<svg viewBox="0 0 48 48"><style>.a{fill:#f90}</style>'
        '<defs><linearGradient id="g"><stop offset="0" stop-color="#000"/>'
        '<stop offset="1" stop-color="#fff"/></linearGradient></defs>'
        '<g transform="translate(2 2) rotate(10)"><path class="a" '
        'd="M0 0h40v40H0z"/><use href="#c"/><circle id="c" cx="20" cy="20" '
        'r="5" fill="url(#g)"/></g></svg>',
      );
      final rnd = math.Random(17);
      const compiler = SvgStencilCompiler();
      for (var i = 0; i < 400; i++) {
        final bytes = Uint8List.fromList(good);
        for (var k = 0; k < 1 + rnd.nextInt(6); k++) {
          bytes[rnd.nextInt(bytes.length)] = rnd.nextInt(128);
        }
        compiler.compileBytes(bytes);
      }
    });

    test('coordinates are written with precision for the view box size', () {
      final a = _compile(
        '<rect x="1.23456789" y="0" width="10" height="10"/>',
        viewBox: '0 0 48 48',
      );
      expect(a.layers.single.d, contains('1.235'));
      expect(a.layers.single.d, isNot(contains('1.2346')));
    });
  });
}
