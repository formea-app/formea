part of 'select_tool.dart';

final class HeldDrag {
  HeldDrag._(this._drag);

  final _Drag _drag;

  static HeldDrag? start(
    EditorController c,
    Vec2 startPage, {
    required bool onNode,
  }) {
    if (!onNode) return HeldDrag._(_MarqueeDrag(c, startPage, additive: false));
    if (c.movableSelection.isEmpty) return null;
    return HeldDrag._(_MoveDrag(c, startPage, duplicate: false));
  }

  void update(EditorController c, PointerInput e, Vec2 page) {
    _drag.update(c, e, page);
    c.setCursor(_drag.cursor);
  }

  void end(EditorController c) => _drag.end(c);

  void cancel(EditorController c) => _drag.cancel(c);
}

NodeId? _smallSelectedAt(EditorController c, PointerInput e, Vec2 page) {
  if (!isTouchKind(e.kind)) return null;
  final id = c.selection.single;
  final n = id == null ? null : c.document.node(id);
  if (n == null || c.document.isLocked(n.id)) return null;
  final f = n is BoxedNode
      ? SelectionFrame.ofBox(n)
      : SelectionFrame.fromRect(c.scene.frameOf(n.id));
  final zoom = c.camera.zoom;
  if (f.width * zoom >= touchSmallNodePx ||
      f.height * zoom >= touchSmallNodePx) {
    return null;
  }
  final grow = touchSmallNodeGrowPx / zoom;
  final local = f.toLocal(page);
  return local.x.abs() <= f.width / 2 + grow &&
          local.y.abs() <= f.height / 2 + grow
      ? n.id
      : null;
}

bool _inSelectedContainer(EditorController c, PointerInput e, Vec2 page) {
  if (e.kind != PointerKind.touch) return false;
  final n = c.document.node(c.selection.single ?? NodeId.root);
  if (n is! ShapeNode || !isContainerNode(c.scene, n)) return false;
  if (c.document.isLocked(n.id)) return false;
  final f = SelectionFrame.ofBox(n);
  final local = f.toLocal(page);
  return local.x.abs() <= f.width / 2 && local.y.abs() <= f.height / 2;
}

Vec2 _octant(Vec2 v) {
  final ax = v.x.abs(), ay = v.y.abs();
  const tan22 = 0.41421356237309503;
  if (ay <= ax * tan22) return Vec2(v.x, 0);
  if (ax <= ay * tan22) return Vec2(0, v.y);
  final d = (ax + ay) / 2;
  return Vec2(v.x.sign * d, v.y.sign * d);
}

Object? _snapKey(Vec2 raw, Vec2 delta) {
  final x = (delta.x - raw.x).abs() > 1e-9 ? delta.x : null;
  final y = (delta.y - raw.y).abs() > 1e-9 ? delta.y : null;
  return x == null && y == null ? null : (x, y);
}

Object? _edgeSnapKey(Rect2 loose, Rect2 snapped) {
  double? edge(double a, double b) => (a - b).abs() > 1e-9 ? b : null;
  final l = edge(loose.left, snapped.left);
  final t = edge(loose.top, snapped.top);
  final r = edge(loose.right, snapped.right);
  final b = edge(loose.bottom, snapped.bottom);
  return l == null && t == null && r == null && b == null ? null : (l, t, r, b);
}

typedef _SizeMatched = ({Rect2 rect, SizeMatchHint hint});

_SizeMatched? _matchSize(
  EditorController c, {
  required SelectionFrame frame,
  required Rect2 rect,
  required int ax,
  required int ay,
  required NodeId exclude,
  required bool skip,
  required bool keepAspect,
}) {
  final target = c.touchAssist?.target;
  if (skip || target == null || target == exclude || !frame.isAxisAligned) {
    return null;
  }
  final other = c.document.node(target);
  if (other == null) return null;
  final otherBox = other is BoxedNode ? other.box : c.scene.frameOf(target);
  final tw = otherBox.width, th = otherBox.height;
  final tol = sizeMatchPx / c.camera.zoom;
  var w = rect.width, h = rect.height;
  var mw = false, mh = false;
  if (keepAspect) {
    if (ax == 0 || ay == 0 || frame.width <= 0 || frame.height <= 0) {
      return null;
    }
    if ((w - tw).abs() <= tol) {
      w = tw;
      h = frame.height * tw / frame.width;
      mw = true;
    } else if ((h - th).abs() <= tol) {
      h = th;
      w = frame.width * th / frame.height;
      mh = true;
    }
    final exact = 0.5 / c.camera.zoom;
    if (mw && (h - th).abs() <= exact) mh = true;
    if (mh && (w - tw).abs() <= exact) mw = true;
  } else {
    if (ax != 0 && (w - tw).abs() <= tol) {
      w = tw;
      mw = true;
    }
    if (ay != 0 && (h - th).abs() <= tol) {
      h = th;
      mh = true;
    }
  }
  if (!mw && !mh) return null;
  double lo(int role, double a, double b, double size) => role > 0
      ? a
      : role < 0
      ? b - size
      : (a + b - size) / 2;
  final out = Rect2.fromLTWH(
    lo(ax, rect.left, rect.right, w),
    lo(ay, rect.top, rect.bottom, h),
    w,
    h,
  );
  final match = mw && mh
      ? SizeMatch.both
      : (mw ? SizeMatch.width : SizeMatch.height);
  return (
    rect: out,
    hint: SizeMatchHint(
      match: match,
      target: target,
      position: frame.toPage(Vec2(out.center.x, out.top)),
    ),
  );
}
