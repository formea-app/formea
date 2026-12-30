part of 'select_tool.dart';

const double _editFrameGrabPx = 8;

const double _editGripPx = 20;

const double _editGripTouchPx = 28;

const double _editGripGapPx = 6;

double _editGripDiameter(EditorController c) =>
    c.touchDensity ? _editGripTouchPx : _editGripPx;

Vec2? _editGripCenter(EditorController c) {
  final s = c.textEdit;
  if (s == null) return null;
  final n = c.document.node(s.nodeId);
  if (n is! ShapeNode || c.document.isLocked(n.id)) return null;
  final f = SelectionFrame.ofBox(n);
  final below = (_editGripDiameter(c) / 2 + _editGripGapPx) / c.camera.zoom;
  return f.toPage(Vec2(0, f.height / 2 + below));
}

final class _OnEditFrame extends _Press {
  const _OnEditFrame(this.id);

  final NodeId id;
}

bool _onEditedFrame(EditorController c, Vec2 page, PointerKind kind) {
  final s = c.textEdit;
  if (s == null) return false;
  final n = c.document.node(s.nodeId);
  if (n is! ShapeNode || c.document.isLocked(n.id)) return false;
  final grip = _editGripCenter(c);
  if (grip != null) {
    final reachPx = isTouchKind(kind)
        ? touchHandleHitPx / 2
        : _editGripDiameter(c) / 2 + 2;
    if ((page - grip).length <= reachPx / c.camera.zoom) return true;
  }
  final field = SelectionFrame(
    center: s.box.center,
    width: s.box.width,
    height: s.box.height,
    rotation: s.rotation,
  );
  if (_inside(field, page, 0)) return false;
  final grabPx = isTouchKind(kind) ? touchHandleHitPx / 2 : _editFrameGrabPx;
  return _inside(SelectionFrame.ofBox(n), page, grabPx / c.camera.zoom);
}

bool _inside(SelectionFrame frame, Vec2 page, double margin) {
  final local = frame.toLocal(page);
  return local.x.abs() <= frame.width / 2 + margin &&
      local.y.abs() <= frame.height / 2 + margin;
}

bool _isFreeTextBox(EditorController c, NodeId id) {
  final n = c.document.node(id);
  if (n is! ShapeNode) return false;
  final def = c.shapes.resolve(n.shape);
  return def.hasText && def.styleRole == StyleRole.text;
}

bool _editsOnSecondTap(EditorController c, NodeId target, PointerInput e) =>
    e.clickCount == 1 &&
    !e.modifiers.shift &&
    !e.modifiers.anyCommand &&
    c.selection.single == target &&
    !c.document.isLocked(target) &&
    _isFreeTextBox(c, target);

bool _grabsStylus(
  SelectTool tool,
  EditorController c,
  PointerInput e,
  Vec2 page,
) {
  if (_onEditedFrame(c, page, e.kind)) return true;
  if (tool._handleAt(c, e.position, e.kind) != null) return true;
  if (tool._arrowAt(c, e.position, e.kind) != null) return true;
  if (_smallSelectedAt(c, e, page) != null) return true;
  final hit = c.hitAt(page, kind: e.kind);
  if (hit == null) return false;
  return c.selection.contains(c.selectionTargetFor(hit.id)) ||
      _isFreeTextBox(c, hit.id);
}
