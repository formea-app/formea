part of '../controller.dart';

extension _Reach on EditorController {
  bool _stylusWrites(PointerInput e, Vec2 page) {
    if (_profile.id == BoardProfile.diagram) return false;
    final select = _tool;
    if (select is! SelectTool) return true;
    return !select.lasso && !select.takesStylusAt(this, e, page);
  }

  bool get _inkToolArmed => _tool is PenTool || _tool is EraserTool;

  NodeId? _inkPickAt(Vec2 page) {
    if (!_inkToolArmed) return null;
    final hits = scene.hitTestAll(
      _pageId,
      page,
      tolerance: hitTolerance(PointerKind.touch),
    );
    for (final h in hits) {
      final n = document.node(h.id);
      if (n is InkNode) continue;
      if (n is! ShapeNode || document.isLocked(n.id)) return null;
      final def = shapes.resolve(n.shape);
      final role = def.styleRole;
      final picks =
          def.hasText && (role == StyleRole.text || role == StyleRole.note);
      return picks ? selectionTargetFor(n.id) : null;
    }
    return null;
  }

  void _leaveInkForInsert() {
    if (!_inkToolArmed || _router.anyDown) return;
    setTool('select');
  }
}
