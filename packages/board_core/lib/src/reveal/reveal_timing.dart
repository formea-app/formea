library;

import 'dart:math' as math;

final class RevealTiming {
  const RevealTiming({
    this.lead = 0.6,
    this.holdShare = 0.12,
    this.holdMin = 1.5,
    this.holdMax = 4,
    this.minStep = 0.15,
    this.maxStepShare = 0.2,
    this.travelMax = 0.3,
    this.travelShare = 0.25,
    this.charWeight = 14,
    this.bodyShare = 0.3,
    this.bodyMin = 40,
    this.labelWeight = 30,
    this.fadeMin = 120,
    this.fadeMax = 1000,
    this.backdropWeight = 600,
    this.unknownWeight = 100,
  });

  final double lead;

  final double holdShare;

  final double holdMin;

  final double holdMax;

  final double minStep;

  final double maxStepShare;

  final double travelMax;

  final double travelShare;

  final double charWeight;

  final double bodyShare;

  final double bodyMin;

  final double labelWeight;

  final double fadeMin;

  final double fadeMax;

  final double backdropWeight;

  final double unknownWeight;

  double holdOf(double duration) =>
      math.min((duration * holdShare).clamp(holdMin, holdMax), duration * 0.3);

  double holdAfterNarration(double narration) =>
      (math.max(0.0, narration) * holdShare).clamp(holdMin, holdMax);

  double durationForNarration(double narration) =>
      math.max(0.0, narration) + holdAfterNarration(narration);
}

List<double> allocateDurations(
  List<double> weights,
  double total, {
  required double min,
  required double max,
}) {
  final n = weights.length;
  if (n == 0) return const [];
  final positive = weights.where((w) => w.isFinite && w > 0);
  final floor = positive.isEmpty ? 1.0 : positive.reduce(math.min);
  final w = [for (final v in weights) v.isFinite && v > 0 ? v : floor];
  final out = List<double?>.filled(n, null);
  var remaining = total;
  while (true) {
    final free = [
      for (var i = 0; i < n; i++)
        if (out[i] == null) i,
    ];
    if (free.isEmpty) break;
    final sum = free.fold<double>(0, (s, i) => s + w[i]);
    double share(int i) => remaining * w[i] / sum;
    final over = [
      for (final i in free)
        if (share(i) > max) i,
    ];
    if (over.isNotEmpty) {
      for (final i in over) {
        out[i] = max;
        remaining -= max;
      }
      continue;
    }
    final under = [
      for (final i in free)
        if (share(i) < min) i,
    ];
    if (under.isNotEmpty) {
      for (final i in under) {
        out[i] = min;
        remaining -= min;
      }
      continue;
    }
    for (final i in free) {
      out[i] = share(i);
    }
    break;
  }
  return [for (final d in out) d!];
}
