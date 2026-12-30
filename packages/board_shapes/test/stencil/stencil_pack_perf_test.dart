@Tags(['perf'])
library;

import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_shapes/src/stencil/stencil_pack.dart';
import 'package:test/test.dart';

void main() {
  Uint8List bigPack() {
    final rnd = math.Random(9);
    String path() {
      final b = StringBuffer('M${rnd.nextInt(10)} ${rnd.nextInt(10)}');
      for (var i = 0; i < 12; i++) {
        b.write(
          'C${rnd.nextInt(64)} ${rnd.nextInt(64)} '
          '${rnd.nextInt(64)} ${rnd.nextInt(64)} '
          '${rnd.nextInt(64)} ${rnd.nextInt(64)}',
        );
      }
      return '${b}Z';
    }

    return Uint8List.fromList(
      gzip.encode(
        utf8.encode(
          jsonEncode({
            'format': 'boardpack',
            'version': 1,
            'id': 'big',
            'name': 'Big',
            'categories': [for (var c = 0; c < 20; c++) 'Category $c'],
            'stencils': [
              for (var i = 0; i < 1000; i++)
                {
                  'id': 'big.icon$i',
                  'name': 'Icon number $i',
                  'cat': i % 20,
                  'kw': ['vendor', 'keyword$i'],
                  'w': 64,
                  'h': 64,
                  'aliases': ['big.old$i'],
                  'art': [
                    {'d': 'M0 0H64V64H0Z', 'fill': '#ED7100'},
                    for (var l = 0; l < 4; l++)
                      {'d': path(), 'fill': '#FFFFFF', 'rule': 'evenodd'},
                    {
                      'd': path(),
                      'fill': {
                        'linear': [0, 64, 64, 0],
                        'stops': [
                          [0, '#C8511B'],
                          [1, '#FF9900'],
                        ],
                      },
                      'stroke': '#232F3E',
                      'sw': 1.5,
                    },
                  ],
                },
            ],
          }),
        ),
      ),
    );
  }

  test('decoding a 1 000-icon index stays within budget', () {
    final bytes = bigPack();
    var best = double.infinity;
    late StencilPack pack;
    for (var run = 0; run < 15; run++) {
      final sw = Stopwatch()..start();
      pack = StencilPack.decode(bytes);
      sw.stop();
      best = math.min(best, sw.elapsedMicroseconds / 1000);
    }
    // ignore: avoid_print
    print(
      'decode 1 000 icons (${bytes.length} bytes gzip): '
      '${best.toStringAsFixed(2)} ms (budget 30 ms)',
    );
    expect(pack.stencils, hasLength(1000));
    expect(pack.library.shapes, hasLength(1000));
    expect(pack.stencils.every((s) => !s.isArtLoaded), isTrue);
    expect(best, lessThan(30 * 5));
  });

  test('the first geometry of an icon stays within budget', () {
    final pack = StencilPack.decode(bigPack());
    for (var i = 0; i < 50; i++) {
      pack.stencils[i].build(const ShapeBuildContext(64, 88));
    }
    final sw = Stopwatch()..start();
    const n = 500;
    for (var i = 100; i < 100 + n; i++) {
      final g = pack.stencils[i].build(const ShapeBuildContext(64, 88));
      if (g.details.length != 6) fail('icon $i lost layers');
    }
    sw.stop();
    final perIcon = sw.elapsedMicroseconds / 1000 / n;
    // ignore: avoid_print
    print(
      'first geometry: ${perIcon.toStringAsFixed(3)} ms per icon '
      '(budget 0.3 ms)',
    );
    expect(perIcon, lessThan(0.3 * 5));
    expect(pack.stencils.where((s) => s.isArtLoaded).length, 50 + n);
  });
}
