library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../cursor.dart';
import '../input.dart';
import 'tool.dart';

final class ShapeTool extends Tool {
  ShapeTool();

  String _shape = 'basic.rect';
  bool _sticky = false;
  Map<String, Object?> _extra = const {};
  DragTracker? _press;
  GestureTx? _tx;
  NodeId? _id;

  @override
  String get id => 'shape';

  @override
  bool get isBusy => _press != null;

  String get shapeId => _shape;

  @override
  CursorKind cursorFor(EditorController c, Vec2 pagePoint) =>
      CursorKind.crosshair;

  @override
  void activate(EditorController c, Map<String, Object?> args) {
    final s = args['shape'];
    _shape = s is String ? s : 'basic.rect';
    _sticky = args['sticky'] == true;
    final p = args['props'];
    _extra = p is Map<String, Object?> ? p : const {};
  }

  @override
  void pointer(EditorController c, PointerInput e, Vec2 page) {
    switch (e.phase) {
      case PointerPhase.down:
        _press = DragTracker(e, page);
      case PointerPhase.move:
        final p = _press;
        if (p == null || !p.update(e)) return;
        _drag(c, p, e, page);
      case PointerPhase.up:
        final p = _press;
        _press = null;
        if (p == null) return;
        final NodeId? placed;
        if (_tx != null) {
          _drag(c, p, e, page);
          placed = _id;
          _tx!
            ..settle([?placed])
            ..commit();
          _tx = null;
          _id = null;
        } else {
          final snap = c.snapEngine(
            exclude: const {},
            near: p.startPage,
            disable: e.modifiers.primary,
          );
          placed = c.insertShape(
            _shape,
            center: snap.snapPoint(p.startPage),
            props: _extra,
          );
        }
        _finish(c, placed);
      case PointerPhase.cancel:
        cancel(c);
      case PointerPhase.hover:
        break;
    }
  }

  void _finish(EditorController c, NodeId? placed) {
    if (placed != null && c.document.contains(placed)) c.select([placed]);
    if (!_sticky) c.setTool('select');
  }

  @override
  void cancel(EditorController c) {
    _tx?.cancel();
    _tx = null;
    _id = null;
    _press = null;
  }

  void _drag(EditorController c, DragTracker p, PointerInput e, Vec2 page) {
    final def = c.shapes.resolve(_shape);
    final snap = c.snapEngine(
      exclude: {?_id},
      near: page,
      disable: e.modifiers.primary,
    );
    final a = snap.snapPoint(p.startPage);
    var b = snap.snapPoint(page);
    final keep = def.lockAspect != e.modifiers.shift;
    var d = b - a;
    if (keep && def.defaultHeight > 0) {
      final ratio = def.defaultWidth / def.defaultHeight;
      final w = math.max(d.x.abs(), d.y.abs() * ratio);
      d = Vec2(_sign(d.x) * w, _sign(d.y) * w / ratio);
      b = a + d;
    }
    final Rect2 box;
    if (e.modifiers.alt) {
      box = Rect2.fromCenter(
        a,
        math.max(2 * d.x.abs(), def.minWidth),
        math.max(2 * d.y.abs(), def.minHeight),
      );
    } else {
      final r = Rect2.fromPoints([a, b]);
      box = Rect2.fromLTWH(
        d.x < 0 ? r.right - math.max(r.width, def.minWidth) : r.left,
        d.y < 0 ? r.bottom - math.max(r.height, def.minHeight) : r.top,
        math.max(r.width, def.minWidth),
        math.max(r.height, def.minHeight),
      );
    }
    final tx = _tx ??= c.beginGesture('Add ${def.name}');
    final id = _id;
    if (id == null) {
      final ops = <Op>[];
      final layer = c.ensureLayer(ops);
      final nid = c.newId();
      ops.add(
        CreateOp(
          nid,
          NodeKind.shape,
          Props(c.shapeProps(_shape, box, parent: layer, extra: _extra)),
        ),
      );
      tx.frame(ops);
      _id = nid;
    } else {
      final n = c.document.node(id);
      if (n is! ShapeNode) return;
      final patch = <String, Object?>{
        K.x: box.left,
        K.y: box.top,
        K.w: box.width,
        K.h: box.height,
      };
      if (n.textFit == TextFit.grow) {
        patch[K.h] = c.scene.sizeForText(n, width: box.width).h;
      }
      tx.frame([UpdateOp(id, patch)]);
    }
  }

  static double _sign(double v) => v < 0 ? -1 : 1;
}
