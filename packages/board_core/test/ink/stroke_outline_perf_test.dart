@Tags(['perf'])
library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

void main() {
  List<InkSample> scribble(int n) {
    final rnd = math.Random(3);
    var x = 0.0, y = 0.0, a = 0.0;
    return [
      for (var i = 0; i < n; i++)
        () {
          a += (rnd.nextDouble() - 0.5) * 0.8;
          x += math.cos(a) * 2.5;
          y += math.sin(a) * 2.5;
          return InkSample(
            x,
            y,
            pressure: 0.3 + 0.6 * rnd.nextDouble(),
            timeMs: i * 4,
          );
        }(),
    ];
  }

  double bestMicros(List<InkSample> s, StrokeOutlineOptions o) {
    var best = double.infinity;
    for (var run = 0; run < 60; run++) {
      final sw = Stopwatch()..start();
      strokeOutline(s, o);
      sw.stop();
      best = math.min(best, sw.elapsedMicroseconds.toDouble());
    }
    return best;
  }

  test('1 000 samples in under 1 ms (5 ms in a debug run), linear', () {
    final o = StrokeOutlineOptions.forBrush(InkBrush.pen, 4);
    final small = scribble(1000);
    final large = scribble(8000);
    final t1 = bestMicros(small, o);
    final t8 = bestMicros(large, o);
    // ignore: avoid_print
    print(
      'strokeOutline: 1 000 samples ${t1 / 1000} ms, 8 000 samples ${t8 / 1000} ms',
    );
    expect(t1, lessThan(5000));
    expect(t8, lessThan(t1 * 20));
  });
}
