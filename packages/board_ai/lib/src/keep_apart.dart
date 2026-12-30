library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

Rect2? _textRect(EditorController c, ShapeNode s) {
  if (s.text.isEmpty) return null;
  final r = c.scene.textLayout(s)?.localContentRect;
  return r == null
      ? null
      : Rect2.fromLTWH(
          s.box.left + r.left,
          s.box.top + r.top,
          r.width,
          r.height,
        );
}

List<(Vec2, Vec2)> _segments(EditorController c, List<NodeId> connectors) => [
  for (final id in connectors)
    for (final line in c.scene.routeOf(id).path.flatten())
      for (var i = 1; i < line.points.length; i++)
        (line.points[i - 1], line.points[i]),
];

List<Rect2> _plates(EditorController c, Iterable<NodeId> connectors) => [
  for (final id in connectors)
    for (final label in c.scene.labelsOf(id)) label.plate,
];

void keepTextsApart(
  EditorController c, {
  required List<NodeId> zones,
  required Iterable<NodeId> elements,
  required List<NodeId> connectors,
  required String label,
  required String mergeKey,
}) {
  void set(NodeId id, Map<String, Object?> props) =>
      c.apply([UpdateOp(id, props)], label: label, mergeKey: mergeKey);

  for (final id in connectors) {
    final k = c.document.node(id)! as ConnectorNode;
    if (k.route == RouteKind.elbow) continue;
    final ends = [
      for (final end in [k.from, k.to])
        if (end case BoundEndpoint(:final node)) node,
    ];
    final path = _segments(c, [id]);
    final struck = elements.where((e) => !ends.contains(e)).any((e) {
      final box = (c.document.node(e)! as ShapeNode).box;
      return path.any((s) => crossesInterior(s.$1, s.$2, box));
    });
    if (struck) set(id, {K.route: RouteKind.elbow.id});
  }

  final lines = _segments(c, connectors);
  for (final id in zones) {
    int over() {
      final title = _textRect(c, c.document.node(id)! as ShapeNode);
      if (title == null) return 0;
      final room = title.inflate(ConnectorLabel.platePadding);
      return lines.where((s) => crossesInterior(s.$1, s.$2, room)).length +
          _plates(c, connectors).where(room.overlaps).length;
    }

    var best = HAlign.left, least = over();
    if (least == 0) continue;
    for (final align in const [HAlign.right, HAlign.center]) {
      set(id, {K.tAlign: align.id});
      final n = over();
      if (n < least) (best, least) = (align, n);
      if (n == 0) break;
    }
    set(id, {K.tAlign: best.id});
  }

  final fixed = [
    for (final id in zones) ?_textRect(c, c.document.node(id)! as ShapeNode),
    for (final id in elements) (c.document.node(id)! as ShapeNode).box,
  ];
  final frames = [
    for (final id in zones) (c.document.node(id)! as ShapeNode).box,
  ];
  bool clashes(NodeId id) {
    final others = _plates(c, connectors.where((o) => o != id));
    return _plates(c, [id]).any(
      (p) =>
          fixed.any(p.overlaps) ||
          others.any(p.overlaps) ||
          frames.any((f) => f.overlaps(p) && !f.containsRect(p)),
    );
  }

  for (final id in connectors) {
    final k = c.document.node(id)! as ConnectorNode;
    if (k.text.isEmpty || !k.textStart.isEmpty || !k.textEnd.isEmpty) continue;
    if (!clashes(id)) continue;
    final text = k.text.toJson();
    var placed = false;
    for (final slot in const [K.textEnd, K.textStart]) {
      set(id, {K.text: null, K.textEnd: null, K.textStart: null, slot: text});
      if (placed = !clashes(id)) break;
    }
    if (!placed) set(id, {K.text: text, K.textStart: null, K.textEnd: null});
  }
}
