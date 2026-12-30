library;

import 'package:board_core/board_core.dart';

import '../render/convert.dart';
import 'reveal_parts.dart';

const double videoHandExit = 0.8;

final class RevealPen {
  RevealPen({
    required this.scene,
    required this.plan,
    required this.awayIn,
    required this.awayOut,
  });

  final SceneGeometry scene;

  final RevealPlan plan;

  final Vec2 awayIn;

  final Vec2 awayOut;

  final Map<int, StepGeometry> _geometry = {};

  Vec2? tipAt(double t) {
    if (plan.isEmpty) return null;
    if (t < plan.lead) {
      return lerpVec(awayIn, _phaseStartTip(0, 0), ease(t / plan.lead));
    }
    final index = plan.stepIndexAt(t);
    if (index >= plan.steps.length) {
      final last = _phaseEndTip(
        plan.steps.length - 1,
        plan.steps.last.phases.length - 1,
      );
      final f = (t - plan.drawEnd) / videoHandExit;
      return f >= 1 ? null : lerpVec(last, awayOut, ease(f));
    }
    if (index < 0) return _phaseStartTip(0, 0);
    final step = plan.steps[index];
    final phase = step.phaseAt(t)!;
    final j = step.phases.indexOf(phase);
    final p = phase.progressAt(t);
    switch (phase.kind) {
      case RevealPhaseKind.travel:
        final to = j + 1 < step.phases.length
            ? _innerTip(index, step.phases[j + 1].kind, 0)
            : _innerTip(index, phase.kind, 1);
        return lerpVec(_phaseStartTip(index, j), to, ease(p));
      case RevealPhaseKind.trace:
        return _innerTip(index, phase.kind, p);
      case RevealPhaseKind.text:
        final glide = textGlideOf(phase);
        if (p < glide) {
          return lerpVec(
            _phaseStartTip(index, j),
            _innerTip(index, phase.kind, 0),
            ease(p / glide),
          );
        }
        return _innerTip(index, phase.kind, textWritten(p, glide));
      case RevealPhaseKind.body || RevealPhaseKind.fade:
        const glide = 0.15;
        if (p < glide) {
          return lerpVec(
            _phaseStartTip(index, j),
            _innerTip(index, phase.kind, glide),
            ease(p / glide),
          );
        }
        return _innerTip(index, phase.kind, p);
    }
  }

  Vec2 _phaseStartTip(int index, int j) {
    if (j > 0) return _phaseEndTip(index, j - 1);
    if (index > 0) {
      return _phaseEndTip(index - 1, plan.steps[index - 1].phases.length - 1);
    }
    final phases = plan.steps[0].phases;
    final first = phases.length > 1 && phases[0].kind == RevealPhaseKind.travel
        ? phases[1].kind
        : phases[0].kind;
    return _innerTip(0, first, 0);
  }

  Vec2 _phaseEndTip(int index, int j) {
    final phases = plan.steps[index].phases;
    if (phases[j].kind == RevealPhaseKind.travel && j + 1 < phases.length) {
      return _innerTip(index, phases[j + 1].kind, 0);
    }
    return _innerTip(index, phases[j].kind, 1);
  }

  Vec2 _innerTip(int index, RevealPhaseKind kind, double p) {
    final g = geometryOf(index);
    switch (kind) {
      case RevealPhaseKind.trace:
        if (g.samples case final s?) {
          final local = s.pointAt(p);
          if (local != null) return g.toPage.apply(local);
        }
        if (g.path case final path?) {
          final o = path.pointAt(p);
          if (o != null) return g.toPage.apply(fromUiOffset(o));
        }
        return g.bounds.center;
      case RevealPhaseKind.text:
        return g.textTip(p) ?? shadingPoint(g.bounds, p);
      case RevealPhaseKind.body when g.isRoute:
        return _innerTip(index, RevealPhaseKind.trace, 1);
      case RevealPhaseKind.travel ||
          RevealPhaseKind.body ||
          RevealPhaseKind.fade:
        return shadingPoint(g.bounds, p);
    }
  }

  StepGeometry geometryOf(int index) =>
      _geometry[index] ??= StepGeometry.of(scene, plan.steps[index]);
}

final class StepGeometry {
  StepGeometry({
    required this.toPage,
    required this.bounds,
    this.path,
    this.samples,
    this.sweep,
    this.isRoute = false,
  });

  factory StepGeometry.of(SceneGeometry scene, RevealStep step) {
    final doc = scene.document;
    if (step.target == RevealTarget.backdrop) {
      final p = doc.node(step.id);
      final paper = p is PageNode ? p.paperRect : null;
      return StepGeometry(
        toPage: Affine2.identity,
        bounds: paper ?? const Rect2.fromLTWH(0, 0, 1, 1),
      );
    }
    final node = doc.node(step.id);
    final bounds = scene.boundsOf(step.id);
    switch (node) {
      case InkNode():
        return StepGeometry(
          toPage: node.toPage,
          bounds: bounds,
          samples: MeasuredSamples(inkNodeLocalSamples(node)),
        );
      case ShapeNode():
        return StepGeometry(
          toPage: node.toPage,
          bounds: bounds,
          path: MeasuredPath(toUiPath(scene.shapeGeometry(node).outline)),
          sweep: switch (scene.textLayout(node)) {
            final layout? => TextSweep(layout),
            null => null,
          },
        );
      case ConnectorNode():
        return StepGeometry(
          toPage: Affine2.identity,
          bounds: bounds,
          path: MeasuredPath(toUiPath(scene.routeOf(node.id).path)),
          isRoute: true,
        );
      default:
        return StepGeometry(toPage: Affine2.identity, bounds: bounds);
    }
  }

  final Affine2 toPage;

  final Rect2 bounds;

  final MeasuredPath? path;

  final MeasuredSamples? samples;

  final TextSweep? sweep;

  final bool isRoute;

  Vec2? textTip(double p) {
    final s = sweep;
    final local = s?.tip(p);
    if (s == null || local == null) return null;
    return toPage.apply(s.layout.frame.apply(local));
  }
}
