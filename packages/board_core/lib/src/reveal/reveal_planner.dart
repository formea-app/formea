library;

import 'dart:math' as math;

import '../geometry/path_data.dart';
import '../geometry/rect2.dart';
import '../model/node.dart';
import '../scene/scene_geometry.dart';
import '../shape/shape_def.dart';
import '../util/ids.dart';
import '../values/endpoint.dart';
import '../values/enums.dart';
import '../values/fill.dart';
import 'reveal_plan.dart';
import 'reveal_timing.dart';

RevealPlan planReveal(
  SceneGeometry scene,
  NodeId page, {
  required double duration,
  RevealTiming timing = const RevealTiming(),
  double? hold,
}) {
  final pieces = revealOrder(
    scene,
    page,
  ).map((id) => _piecesOf(scene, id, timing)).whereType<_Pieces>().toList();
  final pageNode = scene.document.node(page);
  if (pageNode is PageNode &&
      pageNode.paperRect != null &&
      pageNode.paperAsset != null) {
    pieces.insert(
      0,
      _Pieces(page, RevealTarget.backdrop, [
        (RevealPhaseKind.fade, timing.backdropWeight),
      ]),
    );
  }

  final total = duration.isFinite && duration > 0 ? duration : 0.0;
  final held = hold == null
      ? timing.holdOf(total)
      : math.min(math.max(0.0, hold), total);
  final lead = math.min(timing.lead, total * 0.05);
  if (pieces.isEmpty) {
    return RevealPlan(duration: total, lead: 0, hold: total, steps: const []);
  }
  final drawing = math.max(0.0, total - lead - held);
  final n = pieces.length;
  final durations = allocateDurations(
    [for (final p in pieces) p.weight],
    drawing,
    min: math.min(timing.minStep, drawing / n),
    max: math.max(drawing * timing.maxStepShare, drawing / n),
  );

  final steps = <RevealStep>[];
  var t = lead;
  for (var i = 0; i < n; i++) {
    final piece = pieces[i];
    final d = durations[i];
    final end = i == n - 1 ? lead + drawing : t + d;
    steps.add(
      RevealStep(
        id: piece.id,
        target: piece.target,
        weight: piece.weight,
        phases: _phases(piece, t, end, timing),
      ),
    );
    t = end;
  }
  return RevealPlan(duration: total, lead: lead, hold: held, steps: steps);
}

double revealWeight(
  SceneGeometry scene,
  NodeId page, {
  RevealTiming timing = const RevealTiming(),
}) {
  var sum = 0.0;
  for (final id in revealOrder(scene, page)) {
    sum += _piecesOf(scene, id, timing)?.weight ?? 0;
  }
  final pageNode = scene.document.node(page);
  if (pageNode is PageNode &&
      pageNode.paperRect != null &&
      pageNode.paperAsset != null) {
    sum += timing.backdropWeight;
  }
  return sum;
}

List<NodeId> revealOrder(SceneGeometry scene, NodeId page) {
  final doc = scene.document;
  final pageNode = doc.node(page);
  final paper = pageNode is PageNode ? pageNode.paperRect : null;
  final query = paper ?? scene.boundsOf(page);
  if (query.isEmpty) return const [];
  final ids = scene.nodesInRect(page, query);
  final present = ids.toSet();

  final out = <NodeId>[];
  final emitted = <NodeId>{};
  final waiting = <NodeId, Set<NodeId>>{};

  void emit(NodeId id) {
    out.add(id);
    emitted.add(id);
    final ready = <NodeId>[];
    for (final e in waiting.entries) {
      e.value.remove(id);
      if (e.value.isEmpty) ready.add(e.key);
    }
    ready.forEach(waiting.remove);
    ready.forEach(emit);
  }

  for (final id in ids) {
    final node = doc.node(id);
    if (node is ConnectorNode) {
      final needs = <NodeId>{
        for (final end in [node.from, node.to])
          if (end case BoundEndpoint(:final node))
            if (present.contains(node) && !emitted.contains(node)) node,
      }..remove(id);
      if (needs.isNotEmpty) {
        waiting[id] = needs;
        continue;
      }
    }
    emit(id);
  }
  for (final c in waiting.keys.toList()) {
    if (!emitted.contains(c)) out.add(c);
  }
  return out;
}

typedef _Part = (RevealPhaseKind kind, double weight);

final class _Pieces {
  _Pieces(this.id, this.target, this.parts)
    : weight = parts.fold(0, (s, p) => s + p.$2);

  final NodeId id;
  final RevealTarget target;
  final List<_Part> parts;
  final double weight;
}

_Pieces? _piecesOf(SceneGeometry scene, NodeId id, RevealTiming timing) {
  final node = scene.document.node(id);
  if (node == null) return null;
  _Pieces make(List<_Part> parts) => _Pieces(id, RevealTarget.node, parts);
  switch (node) {
    case InkNode():
      if (node.opacity <= 0 || node.samples.isEmpty) return null;
      return make([
        (RevealPhaseKind.trace, math.max(4, _length(scene.outlineOf(id)))),
      ]);
    case ShapeNode():
      if (node.opacity <= 0) return null;
      final g = scene.shapeGeometry(node);
      final known = scene.shapes.has(node.shape);
      final outline = _length(scene.outlineOf(id));
      final traces =
          known && g.outlinePaint != OutlinePaint.none && node.stroke.isVisible;
      final body =
          !known ||
          g.details.isNotEmpty ||
          (g.outlinePaint == OutlinePaint.fillAndStroke &&
              node.fill is SolidFill);
      final chars = scene.textLayout(node) == null
          ? 0
          : node.text.plainText.runes.length;
      final parts = <_Part>[
        if (traces) (RevealPhaseKind.trace, math.max(4, outline)),
        if (body)
          (
            RevealPhaseKind.body,
            math.max(timing.bodyMin, outline * timing.bodyShare),
          ),
        if (chars > 0) (RevealPhaseKind.text, chars * timing.charWeight),
      ];
      return make(
        parts.isEmpty ? [(RevealPhaseKind.fade, timing.bodyMin)] : parts,
      );
    case ConnectorNode():
      if (node.opacity <= 0) return null;
      final length = _length(scene.outlineOf(id));
      final dressed =
          node.startMarker != Marker.none ||
          node.endMarker != Marker.none ||
          scene.labelsOf(id).isNotEmpty;
      if (!node.stroke.isVisible) {
        return dressed
            ? make([(RevealPhaseKind.fade, timing.labelWeight)])
            : null;
      }
      return make([
        (RevealPhaseKind.trace, math.max(4, length)),
        if (dressed) (RevealPhaseKind.body, timing.labelWeight),
      ]);
    case ImageNode():
      if (node.opacity <= 0) return null;
      final box = scene.boundsOf(id);
      final perimeter = 2 * (box.width + box.height);
      return make([
        (
          RevealPhaseKind.fade,
          (perimeter * 0.5).clamp(timing.fadeMin, timing.fadeMax),
        ),
      ]);
    case UnknownNode():
      if (scene.boxOf(id) == null) return null;
      return make([(RevealPhaseKind.fade, timing.unknownWeight)]);
    default:
      return null;
  }
}

List<RevealPhase> _phases(
  _Pieces piece,
  double start,
  double end,
  RevealTiming timing,
) {
  final d = end - start;
  final travel = math.min(timing.travelMax, d * timing.travelShare);
  final out = <RevealPhase>[];
  var t = start;
  if (travel > 0) {
    out.add(RevealPhase(RevealPhaseKind.travel, t, t + travel));
    t += travel;
  }
  final rest = end - t;
  for (var i = 0; i < piece.parts.length; i++) {
    final (kind, w) = piece.parts[i];
    final next = i == piece.parts.length - 1
        ? end
        : t + (piece.weight > 0 ? rest * w / piece.weight : 0);
    out.add(RevealPhase(kind, t, next));
    t = next;
  }
  return out;
}

double _length(PathData path) {
  var sum = 0.0;
  for (final line in path.flatten()) {
    sum += line.length;
  }
  return sum;
}

Rect2? revealContentBounds(SceneGeometry scene, NodeId page, RevealPlan plan) {
  final union = scene.boundsOfAll([
    for (final s in plan.steps)
      if (s.target == RevealTarget.node) s.id,
  ]);
  final pageNode = scene.document.node(page);
  final paper = pageNode is PageNode ? pageNode.paperRect : null;
  if (paper == null) return union;
  if (union == null || (pageNode as PageNode).paperAsset != null) return paper;
  final pad = 0.05 * math.min(paper.width, paper.height);
  final inside = union.inflate(pad).intersection(paper);
  if (inside == null) return paper;
  final wide = inside.width >= 0.75 * paper.width;
  final tall = inside.height >= 0.75 * paper.height;
  return Rect2.fromLTRB(
    wide ? paper.left : inside.left,
    tall ? paper.top : inside.top,
    wide ? paper.right : inside.right,
    tall ? paper.bottom : inside.bottom,
  );
}
