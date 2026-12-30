library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../cursor.dart';
import '../edit/contents.dart';
import '../edit/messages.dart';
import '../edit/style.dart';
import '../edit/transform_plan.dart';
import '../edit/tree.dart';
import '../events.dart';
import '../handles.dart';
import '../input.dart';
import '../notebook/page_places.dart';
import '../overlay.dart';
import '../snapping.dart';
import '../text_edit.dart';
import '../touch.dart';
import 'attach.dart';
import 'connector_tool.dart';
import 'tool.dart';
import 'wire.dart';

part 'select_lasso.dart';
part 'select_text.dart';
part 'select_touch.dart';

sealed class _Press {
  const _Press();
}

final class _OnHandle extends _Press {
  const _OnHandle(this.handle);
  final Handle handle;
}

final class _OnArrow extends _Press {
  const _OnArrow(this.arrow);
  final QuickConnectArrow arrow;
}

final class _OnNode extends _Press {
  const _OnNode(
    this.id, {
    this.collapseTo,
    this.preselected = false,
    this.editsAt,
  });
  final NodeId id;

  final NodeId? collapseTo;

  final bool preselected;

  final Vec2? editsAt;
}

final class _OnEmpty extends _Press {
  const _OnEmpty({required this.additive, this.inSelected = false});
  final bool additive;

  final bool inSelected;
}

final class _Consumed extends _Press {
  const _Consumed();
}

abstract class _Drag {
  void update(EditorController c, PointerInput e, Vec2 page);
  void end(EditorController c);
  void cancel(EditorController c);
  CursorKind get cursor;
}

final class SelectTool extends Tool {
  SelectTool();

  static const String lassoArg = 'lasso';

  bool _lasso = false;

  bool get lasso => _lasso;

  DragTracker? _tracker;
  _Press? _press;
  _Drag? _drag;

  @override
  String get id => 'select';

  @override
  bool get isBusy => _tracker != null;

  @override
  bool get acceptsHold {
    final t = _tracker;
    if (t == null || t.kind != PointerKind.touch || t.clickCount != 1) {
      return false;
    }
    if (_drag != null) return false;
    return switch (_press) {
      _OnNode() => true,
      _OnEmpty(:final additive) || _OnLoop(:final additive) => !additive,
      _ => false,
    };
  }

  @override
  bool get acceptsAssist {
    if (_tracker?.kind != PointerKind.touch) return false;
    return switch (_press) {
      _OnHandle(:final handle) => handle.kind.isResize,
      _OnNode(:final preselected) => preselected && _drag is _MoveDrag,
      _ => false,
    };
  }

  @override
  bool get autoPans => _drag != null;

  @override
  void activate(EditorController c, Map<String, Object?> args) =>
      _lasso = args[lassoArg] == true;

  @override
  void deactivate(EditorController c) {
    c.setHovered(null);
    c.setToolOverlay(ToolOverlay.none);
  }

  @override
  CursorKind cursorFor(EditorController c, Vec2 pagePoint) {
    final d = _drag;
    if (d != null) return d.cursor;
    if (_onEditedFrame(c, pagePoint, PointerKind.mouse)) return CursorKind.move;
    final screen = c.camera.toScreen(pagePoint);
    final h = _handleAt(c, screen, PointerKind.mouse);
    if (h != null) return _handleCursor(h);
    if (_arrowAt(c, screen, PointerKind.mouse) != null) return CursorKind.click;
    if (_lasso) {
      return _onSelectionFrame(c, pagePoint, PointerKind.mouse)
          ? CursorKind.move
          : CursorKind.crosshair;
    }
    final t = c.selectableAt(pagePoint);
    if (t != null) {
      return c.selection.contains(t) ? CursorKind.move : CursorKind.basic;
    }
    return CursorKind.basic;
  }

  static CursorKind _handleCursor(Handle h) {
    if (h.kind.isResize) {
      return resizeCursorForAngle(resizeHandleDirection(h.kind, h.angle));
    }
    return switch (h.kind) {
      HandleKind.rotate => CursorKind.rotate,
      HandleKind.connectorStart ||
      HandleKind.connectorEnd ||
      HandleKind.waypoint ||
      HandleKind.segmentMid ||
      HandleKind.param => CursorKind.move,
      _ => CursorKind.basic,
    };
  }

  @override
  void pointer(EditorController c, PointerInput e, Vec2 page) {
    switch (e.phase) {
      case PointerPhase.hover:
        c.setHovered(_lasso ? null : c.selectableAt(page, kind: e.kind));
      case PointerPhase.down:
        c.setHovered(null);
        _tracker = DragTracker(e, page);
        _press = _pressAt(c, e, page);
      case PointerPhase.move:
        final t = _tracker;
        if (t == null || !t.update(e)) return;
        _drag ??= _startDrag(c, t, e);
        final d = _drag;
        if (d != null) {
          d.update(c, e, page);
          c.setCursor(d.cursor);
        }
      case PointerPhase.up:
        final d = _drag;
        final p = _press;
        _tracker = null;
        _press = null;
        _drag = null;
        if (d != null) {
          d.update(c, e, page);
          d.end(c);
        } else if (p != null) {
          _click(c, p, e);
        }
      case PointerPhase.cancel:
        cancel(c);
    }
  }

  @override
  void cancel(EditorController c) {
    _drag?.cancel(c);
    _drag = null;
    _press = null;
    _tracker = null;
    c.setToolOverlay(ToolOverlay.none);
  }

  static Vec2? editGripCenter(EditorController c) => _editGripCenter(c);

  static double editGripDiameter(EditorController c) => _editGripDiameter(c);

  static bool onEditedFrame(EditorController c, Vec2 page, PointerKind kind) =>
      _onEditedFrame(c, page, kind);

  bool takesStylusAt(EditorController c, PointerInput e, Vec2 page) =>
      _grabsStylus(this, c, e, page);

  _Press? _pressAt(EditorController c, PointerInput e, Vec2 page) {
    final edited = c.textEdit;
    if (edited != null && _onEditedFrame(c, page, e.kind)) {
      return _OnEditFrame(edited.nodeId);
    }
    final double2 = e.clickCount >= 2;
    final h = _handleAt(c, e.position, e.kind);
    if (h != null && double2 && h.kind == HandleKind.waypoint) {
      _removeWaypoint(c, h);
      return const _Consumed();
    }
    if (h != null && !double2) return _OnHandle(h);
    final a = _arrowAt(c, e.position, e.kind);
    if (a != null) return _OnArrow(a);
    if (_lasso && !double2) return _lassoPress(c, e, page);

    final hit = c.hitAt(page, kind: e.kind);
    if (hit == null && !double2) {
      final small = _smallSelectedAt(c, e, page);
      if (small != null) {
        return _OnNode(
          small,
          preselected: true,
          editsAt: _editsOnSecondTap(c, small, e) ? page : null,
        );
      }
    }
    if (hit == null) {
      if (double2) {
        if (isTouchKind(e.kind) && c.profile.id == BoardProfile.diagram) {
          c.requestQuickInsert(screenPosition: e.position, pagePosition: page);
        } else if (c.profile.textOnDoubleClick) {
          c.createTextAt(page);
        }
        return const _Consumed();
      }
      final additive = e.modifiers.shift || e.modifiers.primary;
      if (!additive && e.kind != PointerKind.touch) c.clearSelection();
      c.enteredGroup = null;
      return _OnEmpty(
        additive: additive,
        inSelected: !additive && _inSelectedContainer(c, e, page),
      );
    }
    final entered = c.enteredGroup;
    if (entered != null &&
        !c.document.ancestorsOf(hit.id).any((n) => n.id == entered)) {
      c.enteredGroup = null;
    }
    final target = c.selectionTargetFor(hit.id);
    if (double2) {
      _doubleClick(c, hit, target, page);
      return const _Consumed();
    }
    if (e.modifiers.alt && !e.modifiers.shift) {
      final node = c.document.node(target);
      if (node?.link case final link?) {
        c.requests.emit(OpenLinkRequest(link));
        return const _Consumed();
      }
      if (linkedPageOf(c, target) case final page?) {
        goToPage(c, page);
        return const _Consumed();
      }
    }
    if (e.modifiers.shift || e.modifiers.primary) {
      final ids = c.selection.ids.toList();
      if (!ids.remove(target)) ids.add(target);
      c.select(ids);
      return c.selection.contains(target) ? _OnNode(target) : const _Consumed();
    }
    if (c.selection.contains(target)) {
      return _OnNode(
        target,
        collapseTo: c.selection.length > 1 ? target : null,
        preselected: true,
        editsAt: _editsOnSecondTap(c, target, e) ? page : null,
      );
    }
    c.select([target]);
    return _OnNode(target);
  }

  _Press _lassoPress(EditorController c, PointerInput e, Vec2 page) {
    final additive = e.modifiers.shift || e.modifiers.primary;
    final target = c.selectableAt(page, kind: e.kind);
    if (!additive) {
      if (target != null && c.selection.contains(target)) {
        return _OnNode(
          target,
          collapseTo: c.selection.length > 1 ? target : null,
          preselected: true,
          editsAt: _editsOnSecondTap(c, target, e) ? page : null,
        );
      }
      final held = c.selection.ids.firstOrNull;
      if (held != null && _onSelectionFrame(c, page, e.kind)) {
        return _OnNode(held, preselected: true);
      }
    }
    if (target == null) c.enteredGroup = null;
    return _OnLoop(target, additive: additive);
  }

  void _doubleClick(
    EditorController c,
    HitResult hit,
    NodeId target,
    Vec2 page,
  ) {
    if (target != hit.id) {
      c.enteredGroup = target;
      c.select([c.selectionTargetFor(hit.id)]);
      return;
    }
    final n = c.document.node(target);
    if (n is ConnectorNode) {
      var slot = TextSlot.main;
      for (final l in c.scene.labelsOf(n.id)) {
        if (l.plate.contains(page)) {
          slot = switch (l.slot) {
            ConnectorLabelSlot.main => TextSlot.main,
            ConnectorLabelSlot.start => TextSlot.start,
            ConnectorLabelSlot.end => TextSlot.end,
          };
        }
      }
      c.beginTextEdit(n.id, slot: slot, caretAt: page);
    } else if (n is ShapeNode && c.shapes.resolve(n.shape).hasText) {
      c.beginTextEdit(n.id, caretAt: page);
    }
  }

  void _click(EditorController c, _Press p, PointerInput e) {
    switch (p) {
      case _OnArrow(:final arrow):
        c.quickConnect(arrow.node, arrow.side);
      case _OnNode(:final id, :final collapseTo, :final editsAt):
        if (collapseTo != null) {
          c.select([collapseTo]);
        } else if (editsAt != null) {
          c.beginTextEdit(id, caretAt: editsAt);
        }
      case _OnEditFrame():
        c.commitTextEdit();
      case _OnEmpty(:final additive):
        if (!additive && e.kind == PointerKind.touch) c.clearSelection();
      case _OnLoop(:final target, :final additive):
        if (!additive) {
          c.select([?target]);
        } else if (target != null) {
          final ids = c.selection.ids.toList();
          if (!ids.remove(target)) ids.add(target);
          c.select(ids);
        }
      case _OnHandle() || _Consumed():
        break;
    }
  }

  _Drag? _startDrag(EditorController c, DragTracker t, PointerInput e) {
    final p = _press;
    switch (p) {
      case null || _Consumed():
        return null;
      case _OnEmpty(inSelected: true):
        return _MoveDrag(c, t.startPage, duplicate: false);
      case _OnEmpty(:final additive):
        if (t.kind == PointerKind.touch && !additive) {
          _tracker = null;
          _press = null;
          c.continueAsPan(e, t.start);
          return null;
        }
        return _MarqueeDrag(c, t.startPage, additive: additive);
      case _OnLoop(:final additive):
        if (t.kind == PointerKind.touch && c.fingerNavigates) {
          _tracker = null;
          _press = null;
          c.continueAsPan(e, t.start);
          return null;
        }
        return _LassoDrag(c, t.startPage, additive: additive);
      case _OnArrow(:final arrow):
        return _QuickArrowDrag(c, arrow, t.start);
      case _OnNode():
        if (c.movableSelection.isEmpty) return null;
        return _MoveDrag(c, t.startPage, duplicate: t.modifiers.alt);
      case _OnEditFrame():
        final edit = c.textEditGesture;
        if (edit == null || c.movableSelection.isEmpty) return null;
        return _MoveDrag(c, t.startPage, duplicate: false, within: edit);
      case _OnHandle(:final handle):
        if (handle.kind.isResize) return _ResizeDrag(c, handle, t.startPage);
        final sel = c.selection.single;
        final n = sel == null ? null : c.document.node(sel);
        return switch (handle.kind) {
          HandleKind.rotate => _RotateDrag(c, t.startPage),
          HandleKind.param when n is ShapeNode => _ParamDrag(
            c,
            n,
            handle.data! as String,
            handle.position - t.startPage,
          ),
          HandleKind.connectorStart when n is ConnectorNode => _EndpointDrag(
            c,
            n.id,
            start: true,
          ),
          HandleKind.connectorEnd when n is ConnectorNode => _EndpointDrag(
            c,
            n.id,
            start: false,
          ),
          HandleKind.waypoint when n is ConnectorNode => _WaypointDrag(
            c,
            n,
            handle.data! as int,
            insert: false,
          ),
          HandleKind.segmentMid when n is ConnectorNode => _WaypointDrag(
            c,
            n,
            handle.data! as int,
            insert: true,
          ),
          _ => null,
        };
    }
  }

  static const List<List<HandleKind>> _priority = [
    [HandleKind.param],
    [HandleKind.connectorStart, HandleKind.connectorEnd],
    [HandleKind.waypoint],
    [
      HandleKind.resizeNW,
      HandleKind.resizeNE,
      HandleKind.resizeSE,
      HandleKind.resizeSW,
    ],
    [HandleKind.rotate],
    [
      HandleKind.resizeN,
      HandleKind.resizeE,
      HandleKind.resizeS,
      HandleKind.resizeW,
    ],
    [HandleKind.segmentMid],
  ];

  static double _grabRadius(EditorController c, PointerKind kind) =>
      isTouchKind(kind)
      ? touchHandleHitPx / 2
      : c.settings.handleSizePx / 2 + 3;

  Handle? _handleAt(EditorController c, Vec2 screen, PointerKind kind) {
    final handles = c.overlay.handles;
    if (handles.isEmpty) return null;
    final r = _grabRadius(c, kind);
    for (final group in _priority) {
      Handle? best;
      var bestD = r;
      for (final h in handles) {
        if (!group.contains(h.kind)) continue;
        final d = c.camera.toScreen(h.position).distanceTo(screen);
        if (d <= bestD) {
          bestD = d;
          best = h;
        }
      }
      if (best != null) return best;
    }
    return null;
  }

  QuickConnectArrow? _arrowAt(
    EditorController c,
    Vec2 screen,
    PointerKind kind,
  ) {
    final r = isTouchKind(kind)
        ? touchHandleHitPx / 2
        : _grabRadius(c, kind) + 4;
    for (final a in c.overlay.quickArrows) {
      if (c.camera.toScreen(a.position).distanceTo(screen) <= r) return a;
    }
    return null;
  }

  void _removeWaypoint(EditorController c, Handle h) {
    final id = c.selection.single;
    final n = id == null ? null : c.document.node(id);
    final i = h.data;
    if (n is! ConnectorNode || i is! int || i >= n.points.length) return;
    final pts = [...n.points]..removeAt(i);
    c.apply([
      UpdateOp(n.id, {K.points: pts.isEmpty ? null : _encode(pts)}),
    ], label: 'Remove waypoint');
  }

  @override
  bool key(EditorController c, KeyInput e) {
    if (!e.isDown) return false;
    final arrow = switch (e.key) {
      'ArrowLeft' => const Vec2(-1, 0),
      'ArrowRight' => const Vec2(1, 0),
      'ArrowUp' => const Vec2(0, -1),
      'ArrowDown' => const Vec2(0, 1),
      _ => null,
    };
    if (arrow != null) {
      if (e.modifiers.anyCommand) return false;
      if (c.movableSelection.isEmpty) return false;
      final page = c.document.node(c.pageId);
      final step = c.settings.snapToGrid && page is PageNode
          ? page.gridSize
          : (e.modifiers.shift ? 10.0 : 1.0);
      c.moveSelectionBy(
        arrow * step,
        mergeKey: 'nudge:${c.selection.ids.map((i) => i.value).join(',')}',
      );
      return true;
    }
    final ch = e.printable;
    final id = c.selection.single;
    if (ch != null && id != null && !c.document.isLocked(id)) {
      final n = c.document.node(id);
      if (n is ShapeNode && c.shapes.resolve(n.shape).hasText) {
        c
          ..beginTextEdit(id)
          ..updateTextEdit(RichText.plain(ch));
        return true;
      }
    }
    return false;
  }
}

List<List<double>> _encode(List<Vec2> pts) => [
  for (final p in pts) [p.x, p.y],
];

final class _MoveDrag implements _Drag {
  _MoveDrag(
    EditorController c,
    this.startPage, {
    required bool duplicate,
    GestureTx? within,
  }) : tx = within ?? c.beginGesture(duplicate ? 'Duplicate' : 'Move'),
       ownsTx = within == null,
       originals = c.movableSelection {
    var ids = originals;
    if (duplicate) {
      final dup = c.duplicatePlan(topLevelOf(c.document, ids), Vec2.zero);
      tx.frame(dup.ops);
      ids = dup.roots;
      c.select(ids);
      _duplicated = true;
    }
    plan = TransformPlan.capture(c.document, c.scene, ids);
    final f = plan.frame;
    snap = f == null
        ? SnapEngine.disabled
        : c.snapEngine(exclude: plan.moving, near: f.center);
  }

  final Vec2 startPage;
  final GestureTx tx;

  final bool ownsTx;
  final List<NodeId> originals;
  late final TransformPlan plan;
  late final SnapEngine snap;
  bool _duplicated = false;

  @override
  CursorKind get cursor => CursorKind.grabbing;

  @override
  void update(EditorController c, PointerInput e, Vec2 page) {
    if (!tx.isOpen) return;
    var raw = page - startPage;
    final assisted = !e.modifiers.shift && c.touchAssist != null;
    if (e.modifiers.shift) {
      raw = raw.x.abs() >= raw.y.abs() ? Vec2(raw.x, 0) : Vec2(0, raw.y);
    } else if (assisted) {
      raw = _octant(raw);
    }
    final f = plan.frame;
    var guides = const <GuideLine>[];
    var delta = raw;
    if (f != null && !e.modifiers.primary) {
      final r = snap.move(f, raw);
      delta = r.delta;
      guides = r.guides;
      if (e.modifiers.shift || assisted) {
        if (raw.y == 0) {
          delta = Vec2(delta.x, 0);
        } else if (raw.x == 0) {
          delta = Vec2(0, delta.y);
        } else {
          delta = raw;
          guides = const [];
        }
      }
    }
    tx.frame(plan.translate(delta));
    c
      ..snapFeedback(_snapKey(raw, delta))
      ..setToolOverlay(
        ToolOverlay(guides: guides, into: _into(c), hideHandles: true),
      );
  }

  NodeId? _into(EditorController c) {
    final n = c.document.node(plan.roots.firstOrNull ?? NodeId.root);
    final home = n == null ? null : homeOf(c.document, c.scene, n.id);
    if (home == null || home == n?.parent) return null;
    return holdsNodes(c.scene, c.document.node(home)) ? home : null;
  }

  @override
  void end(EditorController c) {
    tx.settle(plan.roots);
    if (ownsTx) tx.commit();
    c
      ..snapFeedback(null)
      ..setToolOverlay(ToolOverlay.none);
  }

  @override
  void cancel(EditorController c) {
    if (ownsTx) {
      tx.cancel();
    } else if (tx.isOpen) {
      tx.frame(plan.translate(Vec2.zero));
    }
    if (_duplicated) c.select(originals);
    c
      ..snapFeedback(null)
      ..setToolOverlay(ToolOverlay.none);
  }
}

final class _ResizeDrag implements _Drag {
  _ResizeDrag(EditorController c, Handle handle, Vec2 startPage)
    : tx = c.beginGesture('Resize'),
      role = resizeRole(handle.kind),
      grab = handle.position - startPage,
      kind = handle.kind {
    final sel = c.movableSelection;
    final n = sel.length == 1 ? c.document.node(sel.single) : null;
    if (n is BoxedNode) {
      single = n;
      frame = SelectionFrame.ofBox(n);
    } else {
      plan = TransformPlan.capture(c.document, c.scene, sel);
      frame = SelectionFrame.fromRect(plan!.frame ?? Rect2.zero);
    }
    snap = c.snapEngine(
      exclude: plan?.moving ?? {?single?.id},
      near: frame.center,
    );
  }

  final GestureTx tx;
  final ({int ax, int ay}) role;
  final Vec2 grab;
  final HandleKind kind;
  BoxedNode? single;
  TransformPlan? plan;
  late final SelectionFrame frame;
  late final SnapEngine snap;

  @override
  CursorKind get cursor =>
      resizeCursorForAngle(resizeHandleDirection(kind, frame.rotation));

  @override
  void update(EditorController c, PointerInput e, Vec2 page) {
    final local = frame.toLocal(page + grab);
    final n = single;
    if (n != null) {
      _single(c, e, n, local);
    } else {
      _multi(c, e, local);
    }
  }

  void _single(EditorController c, PointerInput e, BoxedNode n, Vec2 local) {
    final def = n is ShapeNode ? c.shapes.resolve(n.shape) : null;
    final lockAspect = (def?.lockAspect ?? false) || n is ImageNode;
    final keep = lockAspect != e.modifiers.shift;
    final minW = def?.minWidth ?? (n is ImageNode ? 8.0 : 1.0);
    final minH = def?.minHeight ?? (n is ImageNode ? 8.0 : 1.0);
    final fromCenter = e.modifiers.alt;
    var r = resizeLocal(
      w: frame.width,
      h: frame.height,
      ax: role.ax,
      ay: role.ay,
      pointer: local,
      keepAspect: keep,
      fromCenter: fromCenter,
      minW: minW,
      minH: minH,
    );
    final fits = n is ShapeNode && n.textFit == TextFit.grow;
    final bornToFit =
        def != null &&
        def.styleRole != StyleRole.text &&
        def.initialProps[K.tFit] == TextFit.grow.id;
    final takesHeight = n is ShapeNode && (fits || bornToFit) && role.ay != 0;
    final grow = fits && !takesHeight;
    var ownHeight = false;
    if (takesHeight) {
      final fh = c.scene.sizeForText(n, width: r.rect.width).h;
      r = resizeLocal(
        w: frame.width,
        h: frame.height,
        ax: role.ax,
        ay: role.ay,
        pointer: local,
        fromCenter: fromCenter,
        minW: minW,
        minH: math.max(minH, fh),
      );
      ownHeight = r.rect.height > fh + 0.5;
    }
    if (grow) {
      final fh = c.scene.sizeForText(n, width: r.rect.width).h;
      r = resizeLocal(
        w: frame.width,
        h: frame.height,
        ax: role.ax,
        ay: role.ay,
        pointer: local,
        fromCenter: fromCenter,
        minW: minW,
        minH: minH,
        fixedHeight: fh,
      );
    }
    final loose = r.rect;
    var guides = const <GuideLine>[];
    if (frame.isAxisAligned &&
        !keep &&
        !grow &&
        !fromCenter &&
        !e.modifiers.primary) {
      final s = snap.resize(
        r.rect.translate(frame.center),
        ax: r.flipX ? -role.ax : role.ax,
        ay: r.flipY ? -role.ay : role.ay,
      );
      r = ResizeResult(
        s.rect.translate(-frame.center),
        flipX: r.flipX,
        flipY: r.flipY,
      );
      guides = s.guides;
    }
    final match = _matchSize(
      c,
      frame: frame,
      rect: r.rect,
      ax: role.ax,
      ay: role.ay,
      exclude: n.id,
      skip: grow || fromCenter || r.flipX || r.flipY,
      keepAspect: keep,
    );
    if (match != null) {
      r = ResizeResult(match.rect, flipX: r.flipX, flipY: r.flipY);
      guides = const [];
    }
    final center = frame.toPage(r.rect.center);
    final w = r.rect.width, h = r.rect.height;
    tx.frame([
      UpdateOp(n.id, {
        K.x: center.x - w / 2,
        K.y: center.y - h / 2,
        K.w: w,
        K.h: h,
        if (r.flipX) K.flipH: n.flipH ? null : true,
        if (r.flipY) K.flipV: n.flipV ? null : true,
        if (takesHeight) K.tFit: ownHeight ? TextFit.none.id : TextFit.grow.id,
      }),
    ]);
    c
      ..snapFeedback(
        match != null
            ? (match.hint.target, match.hint.match)
            : _edgeSnapKey(loose, r.rect),
      )
      ..setToolOverlay(ToolOverlay(guides: guides, sizeMatch: match?.hint));
  }

  void _multi(EditorController c, PointerInput e, Vec2 local) {
    final p = plan;
    if (p == null || p.isEmpty) return;
    var r = resizeLocal(
      w: frame.width,
      h: frame.height,
      ax: role.ax,
      ay: role.ay,
      pointer: local,
      keepAspect: e.modifiers.shift,
      fromCenter: e.modifiers.alt,
      minW: 1,
      minH: 1,
      allowFlip: false,
    );
    final old = Rect2.fromCenter(frame.center, frame.width, frame.height);
    var target = r.rect.translate(frame.center);
    var guides = const <GuideLine>[];
    if (!e.modifiers.shift && !e.modifiers.alt && !e.modifiers.primary) {
      final s = snap.resize(target, ax: role.ax, ay: role.ay);
      target = s.rect;
      guides = s.guides;
    }
    r = ResizeResult(target);
    final sx = old.width > 1e-9 ? target.width / old.width : 1.0;
    final sy = old.height > 1e-9 ? target.height / old.height : 1.0;
    double originOf(double a0, double a1, double s) =>
        (1 - s).abs() < 1e-12 ? a0 : (a1 - a0 * s) / (1 - s);
    final origin = Vec2(
      originOf(old.left, target.left, sx),
      originOf(old.top, target.top, sy),
    );
    tx.frame(
      p.scale(
        origin,
        sx,
        sy,
        minSize: (n) {
          if (n is ShapeNode) {
            final d = c.shapes.resolve(n.shape);
            return (w: d.minWidth, h: d.minHeight);
          }
          return (w: 1.0, h: 1.0);
        },
        growHeight: (n, w) => n.textFit == TextFit.grow
            ? c.scene.sizeForText(n, width: w).h
            : null,
      ),
    );
    c.setToolOverlay(ToolOverlay(guides: guides));
  }

  @override
  void end(EditorController c) {
    final n = single;
    tx
      ..settle([
        ...?plan?.roots,
        if (n != null && isContainerNode(c.scene, n))
          for (final child in c.document.childrenOf(n.id)) child.id,
      ])
      ..commit();
    c
      ..snapFeedback(null)
      ..setToolOverlay(ToolOverlay.none);
  }

  @override
  void cancel(EditorController c) {
    tx.cancel();
    c
      ..snapFeedback(null)
      ..setToolOverlay(ToolOverlay.none);
  }
}

final class _RotateDrag implements _Drag {
  _RotateDrag(EditorController c, Vec2 startPage)
    : tx = c.beginGesture('Rotate') {
    final sel = c.movableSelection;
    final n = sel.length == 1 ? c.document.node(sel.single) : null;
    plan = TransformPlan.capture(c.document, c.scene, sel);
    if (n is BoxedNode) {
      center = n.toPage.apply(Vec2(n.w / 2, n.h / 2));
      rot0 = n.rotation;
      single = true;
    } else {
      center = (plan.frame ?? Rect2.zero).center;
    }
    a0 = _angle(startPage - center);
  }

  final GestureTx tx;
  late final TransformPlan plan;
  late final Vec2 center;
  late final double a0;
  double rot0 = 0;
  bool single = false;

  static double _angle(Vec2 v) => math.atan2(v.y, v.x) * 180 / math.pi;

  @override
  CursorKind get cursor => CursorKind.rotate;

  @override
  void update(EditorController c, PointerInput e, Vec2 page) {
    final v = page - center;
    if (v.length < 1e-9) return;
    var delta = _angle(v) - a0;
    if (e.modifiers.shift) {
      if (single) {
        final target = ((rot0 + delta) / 15).roundToDouble() * 15;
        delta = target - rot0;
      } else {
        delta = (delta / 15).roundToDouble() * 15;
      }
    }
    tx.frame(plan.rotate(center, delta));
    c.setToolOverlay(const ToolOverlay(hideHandles: true));
  }

  @override
  void end(EditorController c) {
    tx
      ..settle(plan.roots)
      ..commit();
    c.setToolOverlay(ToolOverlay.none);
  }

  @override
  void cancel(EditorController c) {
    tx.cancel();
    c.setToolOverlay(ToolOverlay.none);
  }
}

final class _ParamDrag implements _Drag {
  _ParamDrag(EditorController c, this.node, this.key, this.grab)
    : tx = c.beginGesture('Adjust shape');

  final GestureTx tx;
  final ShapeNode node;
  final String key;
  final Vec2 grab;

  @override
  CursorKind get cursor => CursorKind.move;

  @override
  void update(EditorController c, PointerInput e, Vec2 page) {
    final def = c.shapes.resolve(node.shape);
    ShapeParam? param;
    for (final p in def.params) {
      if (p.key == key) param = p;
    }
    final inv = node.toPage.inverted();
    if (param == null || inv == null) return;
    final local = inv.apply(page + grab);
    final value = param.clamp(param.valueAt(node.w, node.h, local));
    final params = <String, Object?>{...?node.props.map(K.params), key: value};
    final patch = <String, Object?>{K.params: params};
    patch.addAll(growPatch(c.scene, node.patched(patch) as ShapeNode));
    tx.frame([UpdateOp(node.id, patch)]);
  }

  @override
  void end(EditorController c) => tx.commit();

  @override
  void cancel(EditorController c) => tx.cancel();
}

final class _EndpointDrag implements _Drag {
  _EndpointDrag(EditorController c, this.id, {required this.start})
    : tx = c.beginGesture('Reconnect');

  final GestureTx tx;
  final NodeId id;
  final bool start;

  @override
  CursorKind get cursor => CursorKind.grabbing;

  @override
  void update(EditorController c, PointerInput e, Vec2 page) {
    final n = c.document.node(id);
    if (n is! ConnectorNode) return;
    final fixed = start ? n.to : n.from;
    var t = attachAt(
      c,
      page,
      exclude: {id},
      invertPorts: e.modifiers.alt,
      wire: startsWire(c, fixed),
      other: fixed,
      level: !e.modifiers.primary && n.points.isEmpty,
    );
    if (t.node == null && !e.modifiers.primary) {
      final snap = c.snapEngine(exclude: {id}, near: page);
      t = AttachTarget(FreeEndpoint(snap.snapPoint(page)));
    }
    final x = endpointHint(c, t.endpoint).x;
    final turned = n.points.isEmpty
        ? facing(c.document, c.scene, fixed, x)
        : fixed;
    tx.frame([
      UpdateOp(id, {
        (start ? K.from : K.to): t.endpoint.toJson(),
        if (!identical(turned, fixed)) (start ? K.to : K.from): turned.toJson(),
      }),
    ]);
    PortHint? active;
    for (final p in t.ports) {
      if (p.active) active = p;
    }
    c
      ..snapFeedback(active == null ? null : (active.node, active.portId))
      ..setToolOverlay(ToolOverlay(ports: t.ports, hideHandles: true));
  }

  @override
  void end(EditorController c) {
    tx
      ..settle([id])
      ..commit();
    c
      ..snapFeedback(null)
      ..setToolOverlay(ToolOverlay.none);
  }

  @override
  void cancel(EditorController c) {
    tx.cancel();
    c
      ..snapFeedback(null)
      ..setToolOverlay(ToolOverlay.none);
  }
}

final class _WaypointDrag implements _Drag {
  _WaypointDrag(
    EditorController c,
    ConnectorNode node,
    this.index, {
    required bool insert,
  }) : tx = c.beginGesture(insert ? 'Add waypoint' : 'Move waypoint'),
       id = node.id,
       points = [...node.points] {
    if (insert) points.insert(math.min(index, points.length), Vec2.zero);
  }

  final GestureTx tx;
  final NodeId id;
  final int index;
  final List<Vec2> points;

  @override
  CursorKind get cursor => CursorKind.grabbing;

  @override
  void update(EditorController c, PointerInput e, Vec2 page) {
    if (index >= points.length) return;
    final snap = e.modifiers.primary
        ? SnapEngine.disabled
        : c.snapEngine(exclude: {id}, near: page);
    points[index] = snap.snapPoint(page);
    tx.frame([
      UpdateOp(id, {K.points: _encode(points)}),
    ]);
  }

  @override
  void end(EditorController c) => tx.commit();

  @override
  void cancel(EditorController c) => tx.cancel();
}

final class _MarqueeDrag implements _Drag {
  _MarqueeDrag(EditorController c, this.start, {required bool additive})
    : base = additive ? c.selection.ids : const [];

  final Vec2 start;
  final List<NodeId> base;

  @override
  CursorKind get cursor => CursorKind.crosshair;

  @override
  void update(EditorController c, PointerInput e, Vec2 page) {
    final rect = Rect2.fromPoints([start, page]);
    final contain = e.modifiers.alt;
    final doc = c.document;
    final picked = <NodeId>{};
    for (final id in c.scene.nodesInRect(
      c.pageId,
      rect,
      fullyContained: contain,
    )) {
      if (doc.isLocked(id)) continue;
      final t = c.selectionTargetFor(id);
      if (contain && t != id && !rect.containsRect(c.scene.frameOf(t))) {
        continue;
      }
      picked.add(t);
    }
    c
      ..select([...base, ...picked])
      ..setToolOverlay(ToolOverlay(marquee: rect));
  }

  @override
  void end(EditorController c) => c.setToolOverlay(ToolOverlay.none);

  @override
  void cancel(EditorController c) {
    c
      ..select(base)
      ..setToolOverlay(ToolOverlay.none);
  }
}

final class _QuickArrowDrag implements _Drag {
  _QuickArrowDrag(EditorController c, QuickConnectArrow arrow, Vec2 screen)
    : drag = NewConnectorDrag(_fromSide(c, arrow), startScreen: screen);

  final NewConnectorDrag drag;
  PointerInput? _last;

  static Endpoint _fromSide(EditorController c, QuickConnectArrow a) =>
      switch (c.document.node(a.node)) {
        final BoxedNode n => endAtSide(c, n, a.position),
        _ => FreeEndpoint(a.position),
      };

  @override
  CursorKind get cursor => CursorKind.crosshair;

  @override
  void update(EditorController c, PointerInput e, Vec2 page) {
    _last = e;
    drag.update(c, e, page);
  }

  @override
  void end(EditorController c) {
    final e = _last;
    if (e == null) return;
    if (isTouchKind(e.kind) && drag.endsFree(e)) {
      drag.askQuickInsert(c, e, c.camera.toPage(e.position));
      return;
    }
    drag.finish(c, e);
  }

  @override
  void cancel(EditorController c) => drag.cancel(c);
}
