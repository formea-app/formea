library;

import '../util/ids.dart';

enum RevealPhaseKind { travel, trace, body, text, fade }

enum RevealTarget { node, backdrop }

final class RevealPhase {
  const RevealPhase(this.kind, this.start, this.end);

  final RevealPhaseKind kind;

  final double start;

  final double end;

  double get duration => end - start;

  double progressAt(double t) {
    if (t <= start) return 0;
    if (t >= end || end <= start) return 1;
    return (t - start) / (end - start);
  }

  @override
  bool operator ==(Object other) =>
      other is RevealPhase &&
      other.kind == kind &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(kind, start, end);

  @override
  String toString() => 'RevealPhase(${kind.name}, $start–$end)';
}

final class RevealStep {
  const RevealStep({
    required this.id,
    required this.target,
    required this.weight,
    required this.phases,
  });

  final NodeId id;

  final RevealTarget target;

  final double weight;

  final List<RevealPhase> phases;

  double get start => phases.first.start;

  double get end => phases.last.end;

  double get duration => end - start;

  RevealPhase? phaseAt(double t) {
    if (t < start || t >= end) return null;
    for (final p in phases) {
      if (t < p.end) return p;
    }
    return phases.last;
  }

  RevealPhase? phaseOf(RevealPhaseKind kind) {
    for (final p in phases) {
      if (p.kind == kind) return p;
    }
    return null;
  }

  @override
  String toString() =>
      'RevealStep(${target.name} $id, $start–$end, ${phases.map((p) => p.kind.name).join('/')})';
}

enum RevealState { hidden, partial, done }

final class RevealPlan {
  RevealPlan({
    required this.duration,
    required this.lead,
    required this.hold,
    required List<RevealStep> steps,
  }) : steps = List.unmodifiable(steps);

  final double duration;

  final double lead;

  final double hold;

  final List<RevealStep> steps;

  double get drawEnd => duration - hold;

  bool get isEmpty => steps.isEmpty;

  int stepIndexAt(double t) {
    if (steps.isEmpty || t < steps.first.start) return -1;
    if (t >= steps.last.end) return steps.length;
    var lo = 0, hi = steps.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (t < steps[mid].end) {
        hi = mid;
      } else {
        lo = mid + 1;
      }
    }
    return lo;
  }

  RevealState stateOf(int index, double t) {
    final s = steps[index];
    if (t < s.start) return RevealState.hidden;
    if (t >= s.end) return RevealState.done;
    return RevealState.partial;
  }

  int frameCount(int fps) => (duration * fps).round();

  static double timeOfFrame(int index, int fps) => index / fps;
}
