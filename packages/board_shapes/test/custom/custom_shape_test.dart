library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const String _hash =
    '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

CustomShapeSpec _pump() => const CustomShapeSpec(
  name: '  Centrifugal pump ',
  keywords: ['pump', ' ', 'liquid'],
  width: 100,
  height: 100,
  parts: [
    CustomShapePart(
      'M10 50 A40 40 0 1 1 90 50 A40 40 0 1 1 10 50 Z',
      CustomPartPaint.body,
    ),
    CustomShapePart('M50 10 H100', CustomPartPaint.line),
    CustomShapePart('M45 45 L55 50 L45 55 Z', CustomPartPaint.solid),
  ],
  ports: [
    CustomShapePort(0, 50, 'w'),
    CustomShapePort(100, 10, 'e'),
    CustomShapePort(500, 500, 'e'),
  ],
);

Map<String, Object?> _json({List<Object?>? parts}) => {
  'format': 'formea-shape',
  'version': 1,
  'name': 'Box',
  'w': 100,
  'h': 100,
  'parts':
      parts ??
      [
        {'d': 'M0 0 H100 V100 H0 Z', 'paint': 'body'},
      ],
};

Matcher _fails(CustomShapeProblem p) =>
    throwsA(isA<CustomShapeException>().having((e) => e.problem, 'problem', p));

void main() {
  group('ids', () {
    test('a custom id carries its asset hash', () {
      expect(customShapeIdOf(_hash), 'custom.$_hash');
      expect(customShapeAssetOf('custom.$_hash'), _hash);
    });

    test('anything else is not a custom id', () {
      expect(customShapeAssetOf('basic.rect'), isNull);
      expect(customShapeAssetOf('custom.abc'), isNull);
      expect(customShapeAssetOf('custom.${_hash.toUpperCase()}'), isNull);
      expect(customShapeAssetOf('customx.$_hash'), isNull);
    });
  });

  group('validation', () {
    test('cleans names, keywords and stray ports', () {
      final s = _pump().validate();
      expect(s.name, 'Centrifugal pump');
      expect(s.keywords, ['pump', 'liquid']);
      expect(s.ports, hasLength(2));
    });

    test('round-trips to the same bytes', () {
      final s = _pump().validate();
      final again = CustomShapeSpec.decode(s.encode());
      expect(again.encode(), s.encode());
      expect(again.parts.map((p) => p.paint), [
        CustomPartPaint.body,
        CustomPartPaint.line,
        CustomPartPaint.solid,
      ]);
    });

    test('refuses what is not a shape', () {
      expect(
        () => CustomShapeSpec.decode(Uint8List.fromList([0xff, 0xfe, 0x00])),
        _fails(CustomShapeProblem.notAShape),
      );
      expect(
        () => CustomShapeSpec.fromJson({..._json(), 'format': 'boardpack'}),
        _fails(CustomShapeProblem.notAShape),
      );
      expect(
        () => CustomShapeSpec.fromJson({..._json(), 'version': 99}),
        _fails(CustomShapeProblem.notAShape),
      );
    });

    test('refuses a missing or absurd view box', () {
      expect(
        () => CustomShapeSpec.fromJson({..._json(), 'w': 0}),
        _fails(CustomShapeProblem.badViewBox),
      );
      expect(
        () => CustomShapeSpec.fromJson({..._json(), 'h': 1e9}),
        _fails(CustomShapeProblem.badViewBox),
      );
    });

    test('refuses an empty drawing', () {
      expect(
        () => CustomShapeSpec.fromJson(_json(parts: [])),
        _fails(CustomShapeProblem.empty),
      );
    });

    test('refuses markup, scripts and broken path data', () {
      for (final d in [
        '<script>alert(1)</script>',
        'M0 0 L10 10 url(https://example.com/x)',
        'M0 0 L10',
        'M0 0 L10 10 X20 20',
        'M0 0 L1e400 10',
        '',
      ]) {
        expect(
          () => CustomShapeSpec.fromJson(
            _json(
              parts: [
                {'d': d, 'paint': 'line'},
              ],
            ),
          ),
          _fails(CustomShapeProblem.badPath),
          reason: d,
        );
      }
    });

    test('refuses an unknown paint', () {
      expect(
        () => CustomShapeSpec.fromJson(
          _json(
            parts: [
              {'d': 'M0 0 H10', 'paint': 'gradient'},
            ],
          ),
        ),
        _fails(CustomShapeProblem.badPath),
      );
    });

    test('refuses oversized paths and too many parts', () {
      final long = 'M0 0 ${List.filled(3000, 'L10 10').join(' ')}';
      expect(long.length, greaterThan(CustomShapeLimits.maxPathChars));
      expect(
        () => CustomShapeSpec.fromJson(
          _json(
            parts: [
              {'d': long, 'paint': 'line'},
            ],
          ),
        ),
        _fails(CustomShapeProblem.tooLarge),
      );
      expect(
        () => CustomShapeSpec.fromJson(
          _json(
            parts: [
              for (var i = 0; i <= CustomShapeLimits.maxParts; i++)
                {'d': 'M0 0 H10', 'paint': 'line'},
            ],
          ),
        ),
        _fails(CustomShapeProblem.tooLarge),
      );
    });

    test('refuses a drawing far outside its view box', () {
      expect(
        () => CustomShapeSpec.fromJson(
          _json(
            parts: [
              {'d': 'M0 0 L900 900', 'paint': 'line'},
            ],
          ),
        ),
        _fails(CustomShapeProblem.outOfBox),
      );
      expect(
        CustomShapeSpec.fromJson(
          _json(
            parts: [
              {'d': 'M-2 0 L102 100', 'paint': 'line'},
            ],
          ),
        ).parts,
        hasLength(1),
      );
    });

    test('a text box outside the drawing moves the text below', () {
      final s = CustomShapeSpec.fromJson({
        ..._json(),
        'text': 'inside',
        'box': [200, 200, 300, 300],
      });
      expect(s.text, CustomTextPlace.below);
      expect(s.textBox, isNull);
      final inside = CustomShapeSpec.fromJson({
        ..._json(),
        'text': 'inside',
        'box': [20, 20, 80, 80],
      });
      expect(inside.text, CustomTextPlace.inside);
      expect(inside.textBox, const Rect2.fromLTRB(20, 20, 80, 80));
    });
  });

  group('definition', () {
    final def = _pump().validate().toShapeDef('custom.$_hash');

    test('follows the node style and keeps its proportions', () {
      expect(def.id, 'custom.$_hash');
      expect(def.library, 'custom');
      expect(def.lockAspect, isTrue);
      expect(def.styleRole, isNot(StyleRole.artwork));
      final g = def.build(
        ShapeBuildContext(def.defaultWidth, def.defaultHeight),
      );
      expect(g.details.map((d) => d.paint), [
        DetailPaint.fillAndStroke,
        DetailPaint.stroke,
        DetailPaint.strokeFill,
      ]);
      expect(g.outlinePaint, OutlinePaint.none);
    });

    test('its ports are the sides plus the ports it was given', () {
      final g = def.build(
        ShapeBuildContext(def.defaultWidth, def.defaultHeight),
      );
      expect(g.ports.map((p) => p.id), ['n', 'e', 's', 'w', 'p1', 'p2']);
      final w = g.ports.firstWhere((p) => p.id == 'w');
      final p1 = g.ports.firstWhere((p) => p.id == 'p1');
      expect(w.u, closeTo(p1.u, 1e-9));
      expect(w.v, closeTo(p1.v, 1e-9));
    });

    test('its default size is a pack icon’s plus a label line', () {
      expect(def.defaultWidth, closeTo(customShapeSide, 1e-9));
      expect(def.hasText, isTrue);
      expect(def.defaultHeight, greaterThan(customShapeSide));
    });

    test('a display name replaces the stored one', () {
      final renamed = _pump().validate().toShapeDef(
        'custom.$_hash',
        displayName: 'Bomba',
      );
      expect(renamed.name, 'Bomba');
    });

    test('a shape without text has no label band', () {
      final plain = CustomShapeSpec.fromJson({
        ..._json(),
        'text': 'none',
      }).toShapeDef('custom.$_hash');
      expect(plain.hasText, isFalse);
      expect(plain.defaultHeight, closeTo(customShapeSide, 1e-9));
    });

    test('draws at awkward sizes without leaving its box', () {
      for (final (w, h) in [
        (0.0, 0.0),
        (1.0, 1.0),
        (10.0, 400.0),
        (400.0, 10.0),
      ]) {
        final g = def.build(ShapeBuildContext(w, h));
        for (final p in g.ports) {
          expect(p.u, inInclusiveRange(0, 1));
          expect(p.v, inInclusiveRange(0, 1));
        }
      }
    });
  });
}
