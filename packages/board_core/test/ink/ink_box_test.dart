import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

void main() {
  const samples = [
    InkSample(10, 20, pressure: 0.5, altitude: 40, azimuth: 90, timeMs: 0),
    InkSample(30, 5, pressure: 0.7, timeMs: 12),
  ];

  test('scales from the reference box to the current box', () {
    final out = inkSamplesInBox(samples, bw: 40, bh: 20, w: 80, h: 10);
    expect(
      out[0],
      const InkSample(
        20,
        10,
        pressure: 0.5,
        altitude: 40,
        azimuth: 90,
        timeMs: 0,
      ),
    );
    expect(out[1], const InkSample(60, 2.5, pressure: 0.7, timeMs: 12));
  });

  test('unchanged box returns the same list', () {
    expect(
      identical(
        inkSamplesInBox(samples, bw: 40, bh: 20, w: 40, h: 20),
        samples,
      ),
      isTrue,
    );
  });

  test('degenerate reference boxes leave the axis unscaled, never NaN', () {
    for (final (bw, bh, w, h) in [
      (0.0, 20.0, 80.0, 10.0),
      (double.nan, -1.0, 80.0, 10.0),
      (40.0, 20.0, double.infinity, double.nan),
      (40.0, 20.0, 0.0, 0.0),
    ]) {
      for (final s in inkSamplesInBox(samples, bw: bw, bh: bh, w: w, h: h)) {
        expect(s.x.isFinite && s.y.isFinite, isTrue, reason: '$bw $bh $w $h');
      }
    }
    final collapsed = inkSamplesInBox(samples, bw: 40, bh: 20, w: 0, h: 0);
    expect(collapsed.every((s) => s.x == 0 && s.y == 0), isTrue);
  });

  test('an ink node maps its samples into its local box', () {
    final node =
        Node.decode(
              const NodeId('ink1'),
              NodeKind.ink,
              Props(
                InkNode.createProps(
                  x: 500,
                  y: 300,
                  w: 200,
                  h: 100,
                  bw: 100,
                  bh: 100,
                  samples: const [InkSample(10, 20), InkSample(50, 80)],
                ),
              ),
            )
            as InkNode;
    final local = inkNodeLocalSamples(node);
    expect(local.map((s) => (s.x, s.y)), [(20.0, 20.0), (100.0, 80.0)]);
  });
}
