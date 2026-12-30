library;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../cursor.dart';
import '../edit/structure.dart';
import '../input.dart';
import '../overlay.dart';
import 'tool.dart';

final class EraserTool extends Tool {
  EraserTool();

  GestureTx? _tx;
  Vec2? _last;

  @override
  String get id => 'eraser';

  @override
  bool get isBusy => _tx != null;

  @override
  CursorKind cursorFor(EditorController c, Vec2 pagePoint) => CursorKind.eraser;

  static double radiusOf(EditorController c) =>
      c.settings.eraser.size.diameterPx / 2 * c.pixel;

  @override
  void pointer(EditorController c, PointerInput e, Vec2 page) {
    switch (e.phase) {
      case PointerPhase.down:
        _tx = c.beginGesture('Erase');
        _rub(c, page, page);
        _last = page;
        _showTip(c, page);
      case PointerPhase.move:
        final last = _last;
        if (_tx == null || last == null) return;
        _rub(c, last, page);
        _last = page;
        _showTip(c, page);
      case PointerPhase.up:
        _tx?.commit();
        _end(c);
      case PointerPhase.cancel:
        cancel(c);
      case PointerPhase.hover:
        break;
    }
  }

  @override
  void cancel(EditorController c) {
    _tx?.cancel();
    _end(c);
  }

  void _end(EditorController c) {
    if (_tx == null) return;
    _tx = null;
    _last = null;
    c.setToolOverlay(ToolOverlay.none);
  }

  void _showTip(EditorController c, Vec2 page) => c.setToolOverlay(
    ToolOverlay(
      tip: PenTipPreview(center: page, radius: radiusOf(c)),
    ),
  );

  void _rub(EditorController c, Vec2 a, Vec2 b) {
    final doc = c.document;
    final how = c.settings.eraser;
    final radius = radiusOf(c);
    final path = Rect2.fromPoints([a, b]).inflate(radius);
    final ops = <Op>[];
    final fresh = <NodeId>{};
    final figures = <NodeId>[];
    for (final id in c.scene.nodesInRect(c.pageId, path)) {
      final n = doc.node(id);
      if (n != null && !how.highlighterOnly && _isFigure(c, n)) {
        if (_touches(c, n, a, b, radius)) figures.add(id);
        continue;
      }
      if (n is! InkNode || doc.isLocked(id)) continue;
      if (how.highlighterOnly && n.brush != InkBrush.highlighter) continue;
      final pieces = rubInkNode(n, from: a, to: b, radius: radius);
      if (pieces == null) continue;
      if (how.wholeStrokes || pieces.isEmpty) {
        ops.add(DeleteOp(id));
      } else {
        _cut(c, n, pieces, ops, fresh);
      }
    }
    ops.addAll(deleteOps(doc, c.scene, figures));
    if (ops.isNotEmpty) _tx!.frame(ops);
  }

  static bool _isFigure(EditorController c, Node n) =>
      switch (n) {
        ShapeNode(:final isDrawn) => isDrawn,
        ConnectorNode(:final isDrawn) => isDrawn,
        _ => false,
      } &&
      !c.document.isLocked(n.id) &&
      c.document.childrenOf(n.id).isEmpty;

  static bool _touches(
    EditorController c,
    Node n,
    Vec2 a,
    Vec2 b,
    double radius,
  ) {
    final line = c.scene.outlineOf(n.id);
    if (line.intersectSegment(a, b).isNotEmpty) return true;
    final width = switch (n) {
      ShapeNode(:final stroke) || ConnectorNode(:final stroke) => stroke.width,
      _ => 0.0,
    };
    final steps = (a.distanceTo(b) / radius).ceil();
    for (var i = 0; i <= steps; i++) {
      final at = steps == 0 ? a : a.lerp(b, i / steps);
      if (line.nearestPoint(at).distance <= radius + width / 2) return true;
    }
    return false;
  }

  void _cut(
    EditorController c,
    InkNode n,
    List<Map<String, Object?>> pieces,
    List<Op> ops,
    Set<NodeId> fresh,
  ) {
    ops.add(UpdateOp(n.id, pieces.first));
    final parent = n.parent;
    if (pieces.length == 1 || parent == null) return;
    final from = FractionalIndex.isValid(n.order) ? n.order : null;
    final above = c.document
        .childrenOf(parent)
        .skipWhile((s) => s.id != n.id)
        .map((s) => s.order)
        .where((o) => FractionalIndex.isValid(o) && o.compareTo(n.order) > 0)
        .firstOrNull;
    final orders = FractionalIndex.nBetween(from, above, pieces.length - 1);
    for (final (i, patch) in pieces.skip(1).indexed) {
      final id = c.newId(exclude: fresh);
      fresh.add(id);
      ops.add(
        CreateOp(
          id,
          NodeKind.ink,
          n.props.merged({...patch, K.order: orders[i]}),
        ),
      );
    }
  }
}
