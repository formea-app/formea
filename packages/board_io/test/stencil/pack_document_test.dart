library;

import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/src/stencil/pack_art.dart';
import 'package:board_io/src/stencil/pack_document.dart';
// ignore: implementation_imports
import 'package:board_shapes/src/stencil/stencil_pack.dart';
import 'package:test/test.dart';

Map<String, Object?> _json() => {
  'format': 'boardpack',
  'version': 1,
  'id': 'aws',
  'name': 'AWS',
  'group': 'Cloud',
  'notice': 'Trademarks of their owner.',
  'source': {
    'name': 'Architecture Icons',
    'release': '2026-07-31',
    'url': 'https://example.com',
    'sha256': 'abc',
  },
  'categories': ['Compute', 'Storage'],
  'stencils': [
    {
      'id': 'aws.lambda',
      'name': 'Lambda',
      'cat': 0,
      'kw': ['serverless'],
      'w': 48,
      'h': 48,
      'aliases': ['aws.lambdaFunction'],
      'tooltip': 'kept',
      'art': [
        {'d': 'M0 0H48V48H0Z', 'fill': '#ED7100'},
        {'d': 'M12 36L20 12Z', 'fill': '#FFFFFF', 'rule': 'evenodd'},
        {
          'd': 'M4 4H44V44H4Z',
          'fill': {
            'linear': [0, 0, 48, 48],
            'stops': [
              [0, '#F78E04'],
              [1, '#C8511B80'],
            ],
          },
          'stroke': {
            'radial': [24, 24, 20],
            'stops': [
              [0, '#000000'],
              [1, '#FFFFFF'],
            ],
          },
          'sw': 1.5,
          'o': 0.9,
          'blend': 'multiply',
        },
      ],
    },
    {
      'id': 'aws.old',
      'name': 'Old',
      'w': 32,
      'h': 16,
      'legacy': true,
      'label': false,
      'dw': 100,
      'dh': 50,
      'art': [
        {'d': 'M0 0H32V16H0Z', 'fill': '#000000'},
      ],
    },
  ],
  'future': {'x': 1},
};

void main() {
  test('round trip keeps every key, unknown ones included', () {
    final doc = PackDocument.fromJson(_json());
    expect(doc.toJson(), _json());
    final again = PackDocument.decode(doc.encode());
    expect(again.toJson(), _json());
    expect(again.stencils.first.extra, {'tooltip': 'kept'});
    expect(again.extra, {
      'future': {'x': 1},
    });
    expect(again.sourceExtra, {'sha256': 'abc'});
  });

  test('typed values: paints, defaults and options', () {
    final doc = PackDocument.fromJson(_json());
    final [lambda, old] = doc.stencils;
    expect(lambda.category, 0);
    expect(lambda.aliases, ['aws.lambdaFunction']);
    final [base, cut, grad] = lambda.art;
    expect((base.fill! as ArtColor).color, ColorValue.fromJson('#ED7100'));
    expect(base.stroke, isNull);
    expect(base.strokeWidth, 1);
    expect(cut.evenOdd, isTrue);
    final lin = grad.fill! as ArtLinearGradient;
    expect(lin.to, const Vec2(48, 48));
    expect(lin.colors.last.alpha, 0x80);
    final rad = grad.stroke! as ArtRadialGradient;
    expect(rad.radius, 20);
    expect(grad.opacity, 0.9);
    expect(old.legacy, isTrue);
    expect(old.label, isFalse);
    expect((old.defaultWidth, old.defaultHeight), (100, 50));
  });

  test('encoding is deterministic gzip without a timestamp', () {
    final doc = PackDocument.fromJson(_json());
    final a = doc.encode(), b = doc.encode();
    expect(a, b);
    expect(a.sublist(0, 2), [0x1F, 0x8B]);
    expect(a.sublist(4, 8), [0, 0, 0, 0], reason: 'mtime zero');
    expect(
      jsonDecode(utf8.decode(gzip.decode(a))),
      _json(),
      reason: 'standard gzip any tool can open',
    );
  });

  test('numbers are rounded to the requested precision', () {
    const layer = ArtLayer(d: 'M0 0H1', strokeWidth: 1.234567, opacity: 1);
    expect(layer.toJson(), {'d': 'M0 0H1'}, reason: 'no stroke, no sw');
    final stroked = ArtLayer(
      d: 'M0 0H1',
      stroke: ArtColor(ColorValue.fromJson('#000000')!),
      strokeWidth: 1.234567,
      opacity: 0.333333,
    );
    expect(stroked.toJson(precision: 2)['sw'], 1.23);
    expect(stroked.toJson()['o'], 0.3333);
  });

  test('plain JSON is read; what is not a pack is rejected', () {
    final plain = Uint8List.fromList(utf8.encode(jsonEncode(_json())));
    expect(PackDocument.decode(plain).id, 'aws');
    for (final bad in [
      {..._json(), 'format': 'other'},
      {..._json(), 'version': 99},
      {..._json(), 'id': 'Bad Id'},
    ]) {
      expect(
        () => PackDocument.fromJson(bad),
        throwsFormatException,
        reason: '$bad',
      );
    }
    expect(
      () => PackDocument.decode(Uint8List.fromList(utf8.encode('[]'))),
      throwsFormatException,
    );
  });

  test('the runtime reads what the tools write', () {
    final pack = StencilPack.decode(PackDocument.fromJson(_json()).encode());
    expect(pack.id, 'aws');
    expect(pack.source.release, '2026-07-31');
    expect(pack.library.shapes.map((s) => s.id), ['aws.lambda']);
    expect(pack.resolve('aws.lambdaFunction')?.id, 'aws.lambda');
    final old = pack.resolve('aws.old')!;
    expect(old.legacy, isTrue);
    expect(old.hasText, isFalse);
    expect(old.art.single.path.bounds, const Rect2.fromLTRB(0, 0, 32, 16));
    final lambda = pack.resolve('aws.lambda')!;
    expect(lambda.art, hasLength(3));
    expect(lambda.art.last.strokeWidth, 1.5);
  });
}
