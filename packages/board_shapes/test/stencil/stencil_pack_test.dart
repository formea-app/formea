library;

import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

Map<String, Object?> _stencil(
  String id, {
  String? name,
  int? cat,
  double w = 48,
  double h = 48,
  List<Object?>? art,
  Map<String, Object?> extra = const {},
}) => {
  'id': id,
  'name': ?name,
  'cat': ?cat,
  'w': w,
  'h': h,
  'art':
      art ??
      [
        {'d': 'M0 0H$w V$h H0Z', 'fill': '#ED7100'},
      ],
  ...extra,
};

Map<String, Object?> _pack({
  String id = 'aws',
  List<Map<String, Object?>>? stencils,
  Map<String, Object?> extra = const {},
}) => {
  'format': 'boardpack',
  'version': 1,
  'id': id,
  'name': 'AWS',
  'group': 'Cloud',
  'notice': 'Trademarks of their owner.',
  'source': {
    'name': 'Architecture Icons',
    'release': '2026-07-31',
    'url': 'https://example.com/icons',
  },
  'categories': ['Compute', 'Storage'],
  'stencils':
      stencils ??
      [
        _stencil(
          'aws.lambda',
          name: 'Lambda',
          cat: 0,
          extra: {
            'kw': ['serverless', 'function'],
            'aliases': ['aws.lambdaFunction'],
          },
        ),
        _stencil('aws.s3', name: 'S3', cat: 1, w: 80, h: 40),
        _stencil('aws.oldThing', name: 'Old thing', extra: {'legacy': true}),
      ],
  ...extra,
};

Uint8List _bytes(Map<String, Object?> json) =>
    Uint8List.fromList(utf8.encode(jsonEncode(json)));

Uint8List _gz(Map<String, Object?> json) =>
    Uint8List.fromList(gzip.encode(utf8.encode(jsonEncode(json))));

void main() {
  group('decode', () {
    test('reads the index from gzip and from plain JSON alike', () {
      for (final bytes in [_gz(_pack()), _bytes(_pack())]) {
        final p = StencilPack.decode(bytes);
        expect(p.id, 'aws');
        expect(p.name, 'AWS');
        expect(p.group, 'Cloud');
        expect(p.notice, 'Trademarks of their owner.');
        expect(p.source.name, 'Architecture Icons');
        expect(p.source.release, '2026-07-31');
        expect(p.source.url, 'https://example.com/icons');
        expect(p.categories, ['Compute', 'Storage']);
        expect(p.stencils.map((s) => s.id), [
          'aws.lambda',
          'aws.s3',
          'aws.oldThing',
        ]);
        final lambda = p.stencils.first;
        expect(lambda.name, 'Lambda');
        expect(lambda.library, 'aws');
        expect(lambda.category, 'Compute');
        expect(lambda.keywords, ['serverless', 'function']);
        expect(lambda.hasText, isTrue);
        expect(lambda.styleRole, StyleRole.artwork);
        expect(lambda.lockAspect, isTrue);
      }
    });

    test('the library lists current icons in pack order, not legacy', () {
      final p = StencilPack.decode(_gz(_pack()));
      final lib = p.library;
      expect(lib.id, 'aws');
      expect(lib.name, 'AWS');
      expect(lib.group, 'Cloud');
      expect(lib.notice, 'Trademarks of their owner.');
      expect(lib.shapes.map((s) => s.id), ['aws.lambda', 'aws.s3']);
      expect(identical(p.library, lib), isTrue);
    });

    test('aliases and legacy ids resolve; unknown ids do not', () {
      final p = StencilPack.decode(_gz(_pack()));
      final lambda = p.resolve('aws.lambda');
      expect(lambda, isNotNull);
      expect(p.resolve('aws.lambdaFunction'), same(lambda));
      expect(p.resolve('aws.oldThing')?.legacy, isTrue);
      expect(p.resolve('aws.nothing'), isNull);
      expect(p.resolve(''), isNull);
      expect(p.aliases.keys, ['aws.lambdaFunction']);
    });

    test('defaults: name from id, group General, labels on', () {
      final p = StencilPack.decode(
        _bytes({
          'format': 'boardpack',
          'version': 1,
          'id': 'k8s',
          'stencils': [
            {'id': 'k8s.pod', 'w': 18, 'h': 17.5, 'art': <Object?>[]},
          ],
        }),
      );
      expect(p.name, 'k8s');
      expect(p.group, 'General');
      expect(p.notice, isNull);
      expect(p.categories, isEmpty);
      final pod = p.stencils.single;
      expect(pod.name, 'pod');
      expect(pod.category, isNull);
      expect(pod.hasText, isTrue);
    });

    test('per-stencil options: label false, default size, bad category', () {
      final p = StencilPack.decode(
        _gz(
          _pack(
            stencils: [
              _stencil('aws.a', cat: 7, extra: {'label': false}),
              _stencil('aws.b', extra: {'dw': 120, 'dh': 90}),
              _stencil('aws.c', w: 100, h: 50),
            ],
          ),
        ),
      );
      final [a, b, c] = p.stencils;
      expect(a.hasText, isFalse);
      expect(a.category, isNull);
      expect(a.defaultWidth, stencilArtSide);
      expect(a.defaultHeight, stencilArtSide);
      expect((b.defaultWidth, b.defaultHeight), (120, 90));
      expect(c.defaultWidth, stencilArtSide);
      expect(c.defaultHeight, stencilArtSide / 2 + stencilLabelHeight);
    });

    test('unknown keys are ignored at every level', () {
      final p = StencilPack.decode(
        _gz(
          _pack(
            extra: {
              'future': {
                'nested': [1, 2, 'x'],
              },
              'zz': null,
            },
            stencils: [
              _stencil(
                'aws.a',
                art: [
                  {'d': 'M0 0H10V10Z', 'fill': '#000000', 'blend': 'multiply'},
                ],
                extra: {
                  'tooltip': {'en': 'A'},
                  'v2': true,
                },
              ),
            ],
          ),
        ),
      );
      expect(p.stencils.single.art, hasLength(1));
    });

    test('malformed stencils are skipped, the first of a duplicate wins', () {
      final first = _stencil('aws.a', name: 'First');
      final p = StencilPack.decode(
        _gz(
          _pack(
            stencils: [
              first,
              _stencil('aws.a', name: 'Second'),
              _stencil('gcp.x'),
              _stencil('aws.bad-id'),
              _stencil('aws.noSize', w: 0),
              {'id': 'aws.noBox', 'art': []},
              {'name': 'no id'},
              _stencil(
                'aws.b',
                extra: {
                  'aliases': ['aws.a', 'aws.c', 'gcp.c', 'aws.bad-alias'],
                },
              ),
              _stencil(
                'aws.d',
                extra: {
                  'aliases': ['aws.c'],
                },
              ),
            ],
          ),
        ),
      );
      expect(p.stencils.map((s) => s.id), ['aws.a', 'aws.b', 'aws.d']);
      expect(p.stencils.first.name, 'First');
      expect(p.resolve('aws.a')?.id, 'aws.a', reason: 'alias never shadows');
      expect(p.resolve('aws.c')?.id, 'aws.b', reason: 'first claim wins');
      expect(p.resolve('gcp.c'), isNull);
    });

    test('rejects what is not a pack this version reads', () {
      void bad(Object? json, [String? why]) => expect(
        () => StencilPack.decode(
          json is Uint8List ? json : _bytes(json! as Map<String, Object?>),
        ),
        throwsFormatException,
        reason: why,
      );
      bad({..._pack(), 'format': 'drawio'}, 'format');
      bad({..._pack()}..remove('format'), 'no format');
      bad({..._pack(), 'version': 2}, 'newer version');
      bad({..._pack(), 'version': '1'}, 'version not a number');
      bad({..._pack(), 'id': 'AWS'}, 'pack id');
      bad({..._pack()}..remove('id'), 'no pack id');
      bad(Uint8List.fromList(utf8.encode('[1, 2]')), 'not an object');
      bad(Uint8List.fromList(utf8.encode('{"format": "boardpack"')), 'cut');
      bad(
        Uint8List.fromList(utf8.encode('${jsonEncode(_pack())} {}')),
        'trailing data',
      );
      bad(Uint8List(0), 'empty');
      final gz = _gz(_pack());
      bad(Uint8List.sublistView(gz, 0, gz.length - 9), 'truncated gzip');
    });

    test('a byte-order mark before the JSON is accepted', () {
      final p = StencilPack.decode(
        Uint8List.fromList([0xEF, 0xBB, 0xBF, ..._bytes(_pack())]),
      );
      expect(p.id, 'aws');
    });
  });

  group('lazy artwork', () {
    test('decoding parses no path; geometry parses only its own icon', () {
      final p = StencilPack.decode(_gz(_pack()));
      expect(p.stencils.every((s) => !s.isArtLoaded), isTrue);
      final s3 = p.resolve('aws.s3')!;
      final g = s3.build(const ShapeBuildContext(80, 64));
      expect(g.details, hasLength(1));
      expect(s3.isArtLoaded, isTrue);
      expect(p.stencils.where((s) => s.isArtLoaded).map((s) => s.id), [
        'aws.s3',
      ]);
    });

    test('layers keep paints, stroke width, opacity and fill rule', () {
      final p = StencilPack.decode(
        _gz(
          _pack(
            stencils: [
              _stencil(
                'aws.a',
                art: [
                  {'d': 'M0 0H48V48H0Z', 'fill': '#ED7100'},
                  {
                    'd': 'M12 36L20 12L28 36Z',
                    'fill': '#FFFFFF',
                    'rule': 'evenodd',
                  },
                  {
                    'd': 'M4 4H44V44H4Z',
                    'fill': {
                      'linear': [0, 0, 48, 48],
                      'stops': [
                        [0, '#F78E04'],
                        [1, '#C8511B'],
                      ],
                    },
                    'stroke': '#232F3E',
                    'sw': 2,
                    'o': 0.5,
                  },
                  {'d': 'M0 0H1', 'fill': 'none', 'stroke': 'none'},
                ],
              ),
            ],
          ),
        ),
      );
      final art = p.stencils.single.art;
      expect(art, hasLength(4));
      expect((art[0].fill! as ArtColor).color, ColorValue.fromJson('#ED7100'));
      expect(art[0].evenOdd, isFalse);
      expect(art[1].evenOdd, isTrue);
      final grad = art[2].fill! as ArtLinearGradient;
      expect(grad.from, const Vec2(0, 0));
      expect(grad.to, const Vec2(48, 48));
      expect(grad.stops, [0, 1]);
      expect(
        (art[2].stroke! as ArtColor).color,
        ColorValue.fromJson('#232F3E'),
      );
      expect(art[2].strokeWidth, 2);
      expect(art[2].opacity, 0.5);
      expect(art[3].fill, isNull);
      expect(art[3].stroke, isNull);
    });

    test('damaged artwork gives no layers but a usable icon', () {
      final p = StencilPack.decode(
        _gz(
          _pack(
            stencils: [
              _stencil('aws.a', art: [42, 'x', <String, Object?>{}]),
              _stencil(
                'aws.b',
                art: [
                  {'d': 'not a path', 'fill': '#000000'},
                ],
              ),
            ],
          ),
        ),
      );
      for (final s in p.stencils) {
        final g = s.build(const ShapeBuildContext(64, 88));
        expect(g.outline.isEmpty, isFalse, reason: s.id);
        expect(g.ports, hasLength(4), reason: s.id);
      }
    });
  });

  group('in a registry', () {
    test('a switched-off pack falls back and recovers on changed', () {
      final p = StencilPack.decode(_gz(_pack()));
      final registry = MapShapeRegistry(libraries: StandardShapes.libraries);
      var fired = 0;
      registry.changed.listen((_) => fired++);

      expect(registry.resolve('aws.lambda'), same(registry.fallback));
      expect(registry.resolve('aws.lambdaFunction'), same(registry.fallback));

      registry.addLibrary(p.library, resolver: p.resolve);
      expect(fired, 1, reason: 'nodes repaint on changed');
      expect(registry.resolve('aws.lambda'), same(p.resolve('aws.lambda')));
      expect(
        registry.resolve('aws.lambdaFunction'),
        same(p.resolve('aws.lambda')),
      );
      expect(registry.resolve('aws.oldThing').id, 'aws.oldThing');
      expect(
        registry.shapes.where((s) => s.library == 'aws').map((s) => s.id),
        ['aws.lambda', 'aws.s3'],
        reason: 'legacy icons are not offered',
      );

      registry.removeLibrary('aws');
      expect(fired, 2);
      expect(registry.resolve('aws.lambda'), same(registry.fallback));
      expect(registry.resolve('aws.oldThing'), same(registry.fallback));
    });
  });
}
