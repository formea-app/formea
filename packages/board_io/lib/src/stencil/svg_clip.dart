library;

import 'package:board_core/board_core.dart';

import 'svg_geometry.dart';
import 'svg_tree.dart';
import 'svg_values.dart';

Rect2? rectangularClip(
  String ref,
  SvgElement e,
  Affine2 ctm,
  Map<String, SvgElement> byId,
  Vec2 viewport,
) {
  final m = RegExp(
    r'url\(\s*["'
    "'"
    r']?#([^)"'
    "'"
    r']+)',
  ).firstMatch(ref);
  final target = m == null ? null : byId[m[1]!];
  if (target == null || target.name != 'clipPath') return null;
  var space = ctm;
  final t = parseTransform(target['transform']);
  if (t != null) space = t.then(space);
  if (target['clipPathUnits'] == 'objectBoundingBox') {
    final local = shapePath(e, viewport);
    final b = local?.bounds;
    if (b == null || !(b.width > 0) || !(b.height > 0)) return null;
    space = Affine2(b.width, 0, 0, b.height, b.left, b.top).then(space);
  }
  Rect2? out;
  final parts = target.children.where(paintsByItself).toList();
  if (parts.isEmpty) return null;
  for (final c in parts) {
    if (c.name != 'rect' && c.name != 'path' && c.name != 'polygon') {
      return null;
    }
    final shape = shapePath(c, viewport);
    if (shape == null) return null;
    var cm = space;
    final ct = parseTransform(c['transform']);
    if (ct != null) cm = ct.then(cm);
    if (cm.b.abs() > 1e-9 || cm.c.abs() > 1e-9) return null;
    final mapped = shape.transformed(cm);
    if (!_isAxisRect(mapped)) return null;
    final r = mapped.bounds;
    out = out == null ? r : _unionIfSame(out, r);
    if (out == null) return null;
  }
  return out;
}

Rect2? _unionIfSame(Rect2 a, Rect2 b) {
  const eps = 1e-6;
  final same =
      (a.left - b.left).abs() < eps &&
      (a.top - b.top).abs() < eps &&
      (a.right - b.right).abs() < eps &&
      (a.bottom - b.bottom).abs() < eps;
  return same ? a : null;
}

bool _isAxisRect(PathData p) {
  final b = p.bounds;
  if (!(b.width > 0) || !(b.height > 0)) return false;
  const eps = 1e-6;
  var moves = 0;
  for (final c in p.commands) {
    final Vec2 pt;
    switch (c) {
      case MoveTo(:final p):
        if (++moves > 1) return false;
        pt = p;
      case LineTo(:final p):
        pt = p;
      case ClosePath():
        continue;
      case QuadTo() || CubicTo():
        return false;
    }
    final onX = (pt.x - b.left).abs() < eps || (pt.x - b.right).abs() < eps;
    final onY = (pt.y - b.top).abs() < eps || (pt.y - b.bottom).abs() < eps;
    if (!onX || !onY) return false;
  }
  return true;
}
