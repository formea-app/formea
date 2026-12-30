part of 'select_tool.dart';

const double _lassoShare = 2 / 3;

const int _linePieces = 48;

const double _lassoStepPx = 2;

final class _OnLoop extends _Press {
  const _OnLoop(this.target, {required this.additive});

  final NodeId? target;

  final bool additive;
}

bool _onSelectionFrame(EditorController c, Vec2 page, PointerKind kind) {
  if (c.movableSelection.isEmpty) return false;
  final frame = c.overlay.frame;
  if (frame == null) return false;
  return _inside(frame, page, c.hitTolerance(kind));
}

final class _LassoDrag implements _Drag {
  _LassoDrag(EditorController c, Vec2 start, {required bool additive})
    : _before = c.selection.ids.toList(),
      _base = additive ? c.selection.ids.toList() : const [],
      _loop = [start] {
    if (!additive) c.clearSelection();
  }

  final List<NodeId> _before;
  final List<NodeId> _base;
  final List<Vec2> _loop;

  @override
  CursorKind get cursor => CursorKind.crosshair;

  @override
  void update(EditorController c, PointerInput e, Vec2 page) {
    if (page.distanceTo(_loop.last) >= _lassoStepPx * c.pixel) _loop.add(page);
    c.setToolOverlay(ToolOverlay(loop: List.unmodifiable(_loop)));
  }

  @override
  void end(EditorController c) {
    c
      ..select([..._base, ...nodesInLoop(c, _loop)])
      ..setToolOverlay(ToolOverlay.none);
  }

  @override
  void cancel(EditorController c) {
    c
      ..select(_before.where(c.document.contains))
      ..setToolOverlay(ToolOverlay.none);
  }
}

List<NodeId> nodesInLoop(EditorController c, List<Vec2> loop) {
  final area = LoopArea(loop);
  final doc = c.document;
  final seen = <NodeId>{};
  final out = <NodeId>[];
  for (final id in c.scene.nodesInRect(c.pageId, area.bounds)) {
    if (doc.isLocked(id)) continue;
    final target = c.selectionTargetFor(id);
    if (!seen.add(target)) continue;
    if (_shareInside(c, target, area) >= _lassoShare) out.add(target);
  }
  return out;
}

double _shareInside(EditorController c, NodeId id, LoopArea area) {
  switch (c.document.node(id)) {
    case final InkNode ink:
      final toPage = ink.toPage;
      return _lineInside([
        for (final s in inkNodeLocalSamples(ink)) toPage.apply(Vec2(s.x, s.y)),
      ], area);
    case ConnectorNode():
      final lines = c.scene.routeOf(id).path.flatten();
      return _lineInside([for (final l in lines) ...l.points], area);
    case final BoxedNode box:
      return _frameInside(SelectionFrame.ofBox(box), area);
    case null:
      return 0;
    default:
      return _frameInside(SelectionFrame.fromRect(c.scene.frameOf(id)), area);
  }
}

double _lineInside(List<Vec2> line, LoopArea area) {
  if (line.isEmpty) return 0;
  var total = 0.0;
  for (var i = 1; i < line.length; i++) {
    total += line[i].distanceTo(line[i - 1]);
  }
  final piece = total / _linePieces;
  var inside = 0.0;
  var from = area.contains(line.first);
  for (var i = 1; i < line.length; i++) {
    final length = line[i].distanceTo(line[i - 1]);
    if (length == 0) continue;
    final cuts = (length / piece).ceil();
    for (var k = 1; k <= cuts; k++) {
      final to = area.contains(line[i - 1].lerp(line[i], k / cuts));
      if (from && to) {
        inside += length / cuts;
      } else if (from || to) {
        inside += length / cuts / 2;
      }
      from = to;
    }
  }
  return total > 0 ? inside / total : (from ? 1 : 0);
}

double _frameInside(SelectionFrame frame, LoopArea area) {
  const side = 7;
  var inside = 0;
  for (var row = 0; row < side; row++) {
    for (var column = 0; column < side; column++) {
      final p = frame.toPage(
        Vec2(
          ((column + 0.5) / side - 0.5) * frame.width,
          ((row + 0.5) / side - 0.5) * frame.height,
        ),
      );
      if (area.contains(p)) inside++;
    }
  }
  return inside / (side * side);
}
