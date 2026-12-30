part of 'pen_tool.dart';

const double _scribblePens = 3;

const double _scribbleMinPx = 6;

bool _scratches(InkBrush brush) =>
    brush != InkBrush.pencil && brush != InkBrush.highlighter;

List<NodeId> _scratchedOut(
  EditorController c,
  NodeId ink,
  List<InkSample> samples,
  double size,
) {
  final scribble = readInkScribble([for (final p in samples) Vec2(p.x, p.y)]);
  if (scribble == null ||
      scribble.across < _scribblePens * size ||
      scribble.across * c.camera.zoom < _scribbleMinPx) {
    return const [];
  }
  final doc = c.document;
  final area = Rect2.fromPoints([for (final p in samples) Vec2(p.x, p.y)]);
  final under = [
    for (final id in c.scene.nodesInRect(c.pageId, area))
      if (id != ink && !doc.isLocked(id))
        if (doc.node(id) case final InkNode n) n,
  ];
  final taken = scribble.takes([
    for (final n in under)
      [for (final p in inkNodeLocalSamples(n)) n.toPage.apply(Vec2(p.x, p.y))],
  ]);
  return taken.isEmpty ? const [] : [ink, for (final i in taken) under[i].id];
}
