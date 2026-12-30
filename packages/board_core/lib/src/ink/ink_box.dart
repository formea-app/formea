library;

import '../model/node.dart';

List<InkSample> inkSamplesInBox(
  List<InkSample> samples, {
  required double bw,
  required double bh,
  required double w,
  required double h,
}) {
  final sx = _scale(w, bw);
  final sy = _scale(h, bh);
  if (sx == 1 && sy == 1) return samples;
  return List.unmodifiable([
    for (final s in samples)
      InkSample(
        s.x * sx,
        s.y * sy,
        pressure: s.pressure,
        altitude: s.altitude,
        azimuth: s.azimuth,
        timeMs: s.timeMs,
      ),
  ]);
}

List<InkSample> inkNodeLocalSamples(InkNode node) => inkSamplesInBox(
  node.samples,
  bw: node.bw,
  bh: node.bh,
  w: node.w,
  h: node.h,
);

double _scale(double target, double reference) =>
    (reference.isFinite && reference > 0 && target.isFinite)
    ? target / reference
    : 1.0;
