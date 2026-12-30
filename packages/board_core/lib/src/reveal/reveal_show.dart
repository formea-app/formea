library;

import 'dart:math' as math;

import '../scene/scene_geometry.dart';
import '../util/ids.dart';
import 'reveal_plan.dart';
import 'reveal_planner.dart';
import 'reveal_timing.dart';

const double revealSceneHold = 1.0;

const double revealSceneFade = 0.4;

final class RevealScene {
  const RevealScene({
    required this.page,
    required this.plan,
    required this.start,
    this.fade = 0,
  });

  final NodeId page;

  final RevealPlan plan;

  final double start;

  final double fade;

  double get end => start + plan.duration;
}

final class RevealShow {
  RevealShow(List<RevealScene> scenes)
    : assert(scenes.isNotEmpty, 'A show has at least one scene'),
      scenes = List.unmodifiable(scenes);

  final List<RevealScene> scenes;

  double get duration => scenes.last.end;

  bool get isEmpty => scenes.every((s) => s.plan.isEmpty);

  double get drawEnd => scenes.last.start + scenes.last.plan.drawEnd;

  int sceneIndexAt(double t) {
    for (var i = scenes.length - 1; i > 0; i--) {
      if (t >= scenes[i].start) return i;
    }
    return 0;
  }

  double fadeAt(double t) {
    final s = scenes[sceneIndexAt(t)];
    if (s.fade <= 0) return 0;
    final from = s.end - s.fade;
    return t <= from ? 0 : ((t - from) / s.fade).clamp(0.0, 1.0);
  }

  int frameCount(int fps) => (duration * fps).round();
}

RevealShow planRevealShow(
  SceneGeometry scene,
  List<NodeId> pages, {
  required double duration,
  RevealTiming timing = const RevealTiming(),
  double? hold,
}) {
  assert(pages.isNotEmpty, 'A show needs a page');
  final total = duration.isFinite && duration > 0 ? duration : 0.0;
  final weights = <NodeId, double>{
    for (final p in pages) p: revealWeight(scene, p, timing: timing),
  };
  final drawn = [
    for (final p in pages)
      if (weights[p]! > 0) p,
  ];
  if (drawn.length <= 1) {
    final page = drawn.isEmpty ? pages.first : drawn.first;
    return RevealShow([
      RevealScene(
        page: page,
        plan: planReveal(
          scene,
          page,
          duration: total,
          timing: timing,
          hold: hold,
        ),
        start: 0,
      ),
    ]);
  }
  final n = drawn.length;
  final lastHold = hold == null
      ? timing.holdOf(total)
      : math.min(math.max(0.0, hold), total);
  final between = math.min(
    revealSceneHold,
    math.max(0.0, total - lastHold) * 0.3 / (n - 1),
  );
  final drawing = math.max(0.0, total - lastHold - between * (n - 1));
  final shares = allocateDurations(
    [for (final p in drawn) weights[p]!],
    drawing,
    min: math.min(1.5, drawing / n),
    max: drawing,
  );
  final scenes = <RevealScene>[];
  var t = 0.0;
  for (var i = 0; i < n; i++) {
    final last = i == n - 1;
    final held = last ? lastHold : between;
    final length = last ? total - t : shares[i] + held;
    scenes.add(
      RevealScene(
        page: drawn[i],
        plan: planReveal(
          scene,
          drawn[i],
          duration: length,
          timing: timing,
          hold: held,
        ),
        start: t,
        fade: last ? 0 : math.min(revealSceneFade, held),
      ),
    );
    t += length;
  }
  return RevealShow(scenes);
}
