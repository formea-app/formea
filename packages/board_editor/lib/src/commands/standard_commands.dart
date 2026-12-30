library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../clipboard.dart';
import '../controller.dart';
import '../edit/structure.dart';
import '../edit/style.dart';
import '../edit/transform_plan.dart';
import '../edit/tree.dart';
import '../events.dart';
import '../notebook/page_commands.dart';
import '../notebook/page_places.dart';
import '../placement.dart';
import '../tools/attach.dart';
import '../tools/select_tool.dart';
import '../tools/wire.dart';
import 'command.dart';

const List<double> zoomSteps = [
  0.02,
  0.05,
  0.1,
  0.25,
  0.33,
  0.5,
  0.67,
  0.75,
  1,
  1.25,
  1.5,
  2,
  3,
  4,
  6,
  8,
  12,
  16,
  24,
  32,
  48,
  64,
];

const List<double> fontSizeSteps = [
  8,
  9,
  10,
  11,
  12,
  14,
  16,
  18,
  20,
  24,
  28,
  32,
  36,
  48,
  64,
  72,
  96,
  128,
];

void registerStandardCommands(CommandRegistry r) {
  void add(
    String id,
    bool Function(EditorController c) enabled,
    void Function(EditorController c, Object? arg) run, {
    bool Function(EditorController c)? checked,
  }) => r.register(
    Command(id: id, isEnabled: enabled, run: run, isChecked: checked),
  );

  bool always(EditorController c) => true;
  bool hasSel(EditorController c) => c.selection.isNotEmpty;
  bool hasMovable(EditorController c) => c.movableSelection.isNotEmpty;
  bool hasTwo(EditorController c) =>
      topLevelOf(c.document, c.movableSelection).length >= 2;
  bool hasThree(EditorController c) =>
      topLevelOf(c.document, c.movableSelection).length >= 3;

  add('edit.undo', (c) => c.canUndo, (c, _) => c.undo());
  add('edit.redo', (c) => c.canRedo, (c, _) => c.redo());
  add('edit.cut', hasMovable, (c, _) {
    c.copySelection();
    c.deleteSelection(label: 'Cut');
  });
  add('edit.copy', hasSel, (c, _) => c.copySelection());
  add('edit.paste', always, (c, arg) {
    final payload = switch (arg) {
      final ClipboardPayload p => p,
      final String s => ClipboardPayload.tryParse(s),
      _ => c.copiedPayload,
    };
    if (payload != null) c.paste(payload);
  });
  add('edit.openLink', (c) => webLinkOf(c) != null, (c, _) {
    if (webLinkOf(c) case final link?) c.requests.emit(OpenLinkRequest(link));
  });
  add('edit.duplicate', hasSel, (c, _) => c.duplicateSelection());
  add('edit.delete', hasMovable, (c, _) => c.deleteSelection());
  add('edit.selectAll', (c) => _selectableContent(c).isNotEmpty, (c, _) {
    c.enteredGroup = null;
    c.select(_selectableContent(c));
  });
  add(
    'edit.deselect',
    (c) => c.selection.isNotEmpty || c.enteredGroup != null,
    (c, _) {
      final g = c.enteredGroup;
      if (g != null) {
        c
          ..enteredGroup = null
          ..select([g]);
      } else {
        c.clearSelection();
      }
    },
  );
  add('edit.selectParent', (c) => _parentGroupOfSelection(c) != null, (c, _) {
    final g = _parentGroupOfSelection(c)!;
    final outer = c.document.node(g)?.parent;
    c.enteredGroup = c.document.node(outer ?? g) is GroupNode ? outer : null;
    c.select([g]);
  });
  add('edit.editText', (c) => _textTarget(c) != null, (c, _) {
    final n = _textTarget(c)!;
    c.beginTextEdit(n.id, selectAll: true);
  });

  add('insert.shape', always, (c, arg) {
    c.insertShape(arg is String ? arg : 'basic.rect');
  });
  add('insert.sticky', always, (c, arg) {
    final palette = c.profile.style.stickyPalette;
    final id = c.insertShape(
      'note.sticky',
      center: arg is Vec2 ? arg : null,
      props: {if (palette.isNotEmpty) K.fill: palette.first.toHex()},
    );
    if (c.touchDensity) c.beginTextEdit(id);
  });
  add('insert.text', always, (c, _) {
    final def = c.shapes.resolve('basic.text');
    final at = insertionSpot(c, def.defaultWidth, def.defaultHeight);
    c.createTextAt(Vec2(at.x - def.defaultWidth / 2, at.y));
  });
  add(
    'insert.line',
    always,
    (c, _) => c.setTool('connector', args: const {'endMarker': 'none'}),
  );
  add(
    'insert.arrow',
    always,
    (c, _) => c.setTool('connector', args: const {'endMarker': 'arrow'}),
  );
  add('insert.connector', always, (c, _) {
    final pair = [
      for (final id in topLevelOf(c.document, c.selection.ids))
        if (c.document.node(id) case final Node n when isBindable(n)) id,
    ];
    if (pair.length == 2) {
      final a = c.document.node(pair[0])! as BoxedNode;
      final b = c.document.node(pair[1])! as BoxedNode;
      Vec2 middle(BoxedNode n) => n.toPage.apply(Vec2(n.w / 2, n.h / 2));
      Endpoint end(BoxedNode n, BoxedNode other) => isWiredNode(c, n.id)
          ? endAtSide(c, n, middle(other))
          : BoundEndpoint(
              n.id,
              anchor: const AutoAnchor(),
              fallback: middle(n),
            );
      c.insertConnector(end(a, b), end(b, a));
    } else {
      c.setTool('connector');
    }
  });

  void z(String id, ZMove m) => add(
    id,
    (c) => hasMovable(c) && canMoveZ(c.document, c.movableSelection, m),
    (c, _) =>
        c.apply(zOrderOps(c.document, c.movableSelection, m), label: 'Arrange'),
  );
  z('arrange.bringForward', ZMove.forward);
  z('arrange.bringToFront', ZMove.front);
  z('arrange.sendBackward', ZMove.backward);
  z('arrange.sendToBack', ZMove.back);
  add('arrange.group', hasTwo, (c, _) {
    final id = c.newId();
    final ops = groupOps(c.document, c.movableSelection, id);
    if (ops.isEmpty) return;
    c
      ..apply(ops, label: 'Group')
      ..select([id]);
  });
  add(
    'arrange.ungroup',
    (c) => c.movableSelection.any((id) => comesApart(c.document, c.scene, id)),
    (c, _) {
      final out = <NodeId>[];
      final ops = <Op>[];
      for (final id in c.movableSelection) {
        if (!comesApart(c.document, c.scene, id)) {
          out.add(id);
          continue;
        }
        out.addAll([for (final n in c.document.childrenOf(id)) n.id]);
        ops.addAll(ungroupOps(c.document, c.scene, id));
      }
      c
        ..enteredGroup = null
        ..apply(ops, label: 'Ungroup')
        ..select(out);
    },
  );
  add('arrange.lock', hasSel, (c, _) {
    final lock = !_allLocked(c);
    c.apply([
      for (final id in c.selection.ids)
        UpdateOp(id, {K.locked: lock ? true : null}),
    ], label: lock ? 'Lock' : 'Unlock');
  }, checked: (c) => c.selection.isNotEmpty && _allLocked(c));
  add('arrange.unlockAll', (c) => _lockedOnPage(c).isNotEmpty, (c, _) {
    c.apply([
      for (final id in _lockedOnPage(c)) UpdateOp(id, {K.locked: null}),
    ], label: 'Unlock all');
  });
  void align(String id, double Function(Rect2 r) pick, {required bool x}) =>
      add(id, hasTwo, (c, _) {
        final roots = topLevelOf(c.document, c.movableSelection);
        final frames = {for (final r in roots) r: c.scene.frameOf(r)};
        Rect2? union;
        for (final f in frames.values) {
          union = union == null ? f : union.union(f);
        }
        if (union == null) return;
        final target = pick(union);
        final ops = <Op>[];
        final moved = <NodeId>[];
        for (final r in roots) {
          final d = target - pick(frames[r]!);
          if (d.abs() < 1e-9) continue;
          final plan = TransformPlan.capture(c.document, c.scene, [
            r,
          ], except: frames.keys.toSet());
          moved.addAll(plan.roots);
          ops.addAll(plan.translate(x ? Vec2(d, 0) : Vec2(0, d)));
        }
        c.applyMove(ops, moved, label: 'Align');
      });
  align('arrange.alignLeft', (r) => r.left, x: true);
  align('arrange.alignCenter', (r) => r.center.x, x: true);
  align('arrange.alignRight', (r) => r.right, x: true);
  align('arrange.alignTop', (r) => r.top, x: false);
  align('arrange.alignMiddle', (r) => r.center.y, x: false);
  align('arrange.alignBottom', (r) => r.bottom, x: false);
  void distribute(String id, {required bool x}) => add(id, hasThree, (c, _) {
    final roots = topLevelOf(c.document, c.movableSelection);
    final frames = {for (final r in roots) r: c.scene.frameOf(r)};
    final sorted = [...roots]
      ..sort(
        (a, b) => x
            ? frames[a]!.center.x.compareTo(frames[b]!.center.x)
            : frames[a]!.center.y.compareTo(frames[b]!.center.y),
      );
    double lo(Rect2 r) => x ? r.left : r.top;
    double hi(Rect2 r) => x ? r.right : r.bottom;
    double size(Rect2 r) => hi(r) - lo(r);
    final first = frames[sorted.first]!;
    final last = frames[sorted.last]!;
    final total = sorted.fold<double>(0, (s, id) => s + size(frames[id]!));
    final gap = (hi(last) - lo(first) - total) / (sorted.length - 1);
    var cursor = hi(first) + gap;
    final ops = <Op>[];
    final moved = <NodeId>[];
    for (final id in sorted.sublist(1, sorted.length - 1)) {
      final f = frames[id]!;
      final d = cursor - lo(f);
      cursor += size(f) + gap;
      if (d.abs() < 1e-9) continue;
      final plan = TransformPlan.capture(c.document, c.scene, [
        id,
      ], except: frames.keys.toSet());
      moved.addAll(plan.roots);
      ops.addAll(plan.translate(x ? Vec2(d, 0) : Vec2(0, d)));
    }
    c.applyMove(ops, moved, label: 'Distribute');
  });
  distribute('arrange.distributeH', x: true);
  distribute('arrange.distributeV', x: false);
  void transform(
    String id,
    String label,
    List<Op> Function(TransformPlan p) f,
  ) => add(id, hasMovable, (c, _) {
    final plan = TransformPlan.capture(c.document, c.scene, c.movableSelection);
    if (plan.isEmpty || plan.frame == null) return;
    c.apply(f(plan), label: label);
  });
  transform(
    'arrange.flipH',
    'Flip',
    (p) => p.mirror(p.frame!.center, horizontal: true),
  );
  transform(
    'arrange.flipV',
    'Flip',
    (p) => p.mirror(p.frame!.center, horizontal: false),
  );
  transform('arrange.rotateCW', 'Rotate', (p) => p.rotate(p.frame!.center, 90));
  transform(
    'arrange.rotateCCW',
    'Rotate',
    (p) => p.rotate(p.frame!.center, -90),
  );

  bool hasText(EditorController c) =>
      c.styleTargets().any((n) => n is ShapeNode || n is ConnectorNode);
  void toggle(String id, String key) => add(
    id,
    hasText,
    (c, _) => c.styleSelection({
      key: c.commonProp(key) == true ? null : true,
    }, label: 'Format'),
    checked: (c) => c.commonProp(key) == true,
  );
  toggle('format.bold', K.bold);
  toggle('format.italic', K.italic);
  toggle('format.underline', K.underline);
  toggle('format.strike', K.strike);
  void step(String id, int dir) => add(id, hasText, (c, _) {
    final ops = <Op>[];
    for (final n in c.styleTargets()) {
      final double size;
      if (n is ShapeNode) {
        size = n.textFitMax == null
            ? n.textStyle.fontSize
            : shownFontSize(c.scene, n);
      } else if (n is ConnectorNode) {
        size = n.textStyle.fontSize;
      } else {
        continue;
      }
      final next = _nextFontSize(size, dir);
      final patch = <String, Object?>{K.fontSize: next, ...chosenSizePatch(n)};
      if (n is ShapeNode) {
        patch.addAll(growPatch(c.scene, n.patched(patch) as ShapeNode));
      }
      ops.add(UpdateOp(n.id, patch));
    }
    c.apply(ops, label: 'Font size');
  });
  step('format.bigger', 1);
  step('format.smaller', -1);
  bool hasShapes(EditorController c) =>
      c.styleTargets().any((n) => n is ShapeNode);
  void halign(String id, HAlign a) => add(
    id,
    hasShapes,
    (c, _) => c.styleSelection({K.tAlign: a.id}, label: 'Align text'),
    checked: (c) {
      final v = c.commonProp(K.tAlign);
      return v == a.id || (v == null && a == HAlign.center && _allShapes(c));
    },
  );
  halign('format.alignLeft', HAlign.left);
  halign('format.alignCenter', HAlign.center);
  halign('format.alignRight', HAlign.right);
  add(
    'format.copyStyle',
    (c) => c.selection.single != null && c.styleTargets().length == 1,
    (c, _) {
      final n = c.styleTargets().single;
      final keys = styleKeysOf(n);
      c.copiedStyle = {
        n.kind: {for (final k in keys) k: n.props[k]},
      };
    },
  );
  add('format.pasteStyle', (c) => c.copiedStyle != null && hasSel(c), (c, _) {
    final copied = c.copiedStyle!;
    final source = copied.values.first;
    final ops = <Op>[];
    for (final n in c.styleTargets()) {
      final same = copied[n.kind];
      final patch = <String, Object?>{
        if (same != null)
          ...same
        else
          for (final e in source.entries)
            if (understands(n, e.key) && styleKeysOf(n).contains(e.key))
              e.key: e.value,
      };
      if (patch.isEmpty) continue;
      if (n is ShapeNode) {
        patch.addAll(growPatch(c.scene, n.patched(patch) as ShapeNode));
      }
      ops.add(UpdateOp(n.id, patch));
    }
    c.apply(ops, label: 'Paste style');
  });

  bool hasConnector(EditorController c) =>
      c.styleTargets().any((n) => n is ConnectorNode);
  void route(String id, RouteKind k) => add(
    id,
    hasConnector,
    (c, _) => c.styleSelection({K.route: k.id}, label: 'Route'),
    checked: (c) =>
        hasConnector(c) &&
        RouteKind.fromId(c.commonProp(K.route)) == k &&
        (c.commonProp(K.route) != null || k == RouteKind.straight),
  );
  route('connector.straight', RouteKind.straight);
  route('connector.elbow', RouteKind.elbow);
  route('connector.curve', RouteKind.curve);
  add('connector.cycleRoute', hasConnector, (c, _) {
    c.apply([
      for (final n in c.styleTargets())
        if (n is ConnectorNode)
          UpdateOp(n.id, {
            K.route: RouteKind
                .values[(n.route.index + 1) % RouteKind.values.length]
                .id,
          }),
    ], label: 'Route');
  });
  add('connector.reverse', hasConnector, (c, _) {
    c.apply([
      for (final n in c.styleTargets())
        if (n is ConnectorNode)
          UpdateOp(n.id, {
            K.from: n.to.toJson(),
            K.to: n.from.toJson(),
            K.startMarker: n.props[K.endMarker] ?? Marker.arrow.id,
            K.endMarker: n.props[K.startMarker] ?? Marker.none.id,
            K.textStart: n.props[K.textEnd],
            K.textEnd: n.props[K.textStart],
            K.points: n.points.isEmpty
                ? null
                : [
                    for (final p in n.points.reversed) [p.x, p.y],
                  ],
          }),
    ], label: 'Reverse');
  });
  add(
    'connector.clearWaypoints',
    (c) =>
        c.styleTargets().any((n) => n is ConnectorNode && n.points.isNotEmpty),
    (c, _) => c.apply([
      for (final n in c.styleTargets())
        if (n is ConnectorNode && n.points.isNotEmpty)
          UpdateOp(n.id, {K.points: null}),
    ], label: 'Clear waypoints'),
  );

  add(
    'view.zoomIn',
    (c) => c.camera.zoom < zoomSteps.last - 1e-9,
    (c, _) => c.zoomTo(_nextZoom(c.camera.zoom, 1)),
  );
  add(
    'view.zoomOut',
    (c) => c.camera.zoom > zoomSteps.first + 1e-9,
    (c, _) => c.zoomTo(_nextZoom(c.camera.zoom, -1)),
  );
  add(
    'view.actualSize',
    always,
    (c, _) => c.zoomTo(1),
    checked: (c) => (c.camera.zoom - 1).abs() < 1e-9,
  );
  add('view.zoomToFit', always, (c, _) => c.zoomToFit());
  add('view.zoomToSelection', hasSel, (c, _) => c.zoomToSelection());
  add(
    'view.lockZoom',
    always,
    (c, _) => c.updateSettings((s) => s.copyWith(zoomLocked: !s.zoomLocked)),
    checked: (c) => c.settings.zoomLocked,
  );
  add(
    'view.toggleGrid',
    always,
    (c, _) => c.updateSettings((s) => s.copyWith(showGrid: !s.showGrid)),
    checked: (c) => c.settings.showGrid,
  );
  add(
    'view.toggleSnap',
    always,
    (c, _) => c.updateSettings((s) => s.copyWith(snapToGrid: !s.snapToGrid)),
    checked: (c) => c.settings.snapToGrid,
  );
  add(
    'view.toggleGuides',
    always,
    (c, _) => c.updateSettings((s) {
      final on = !s.anyGuides;
      return s.copyWith(
        centerGuides: on,
        edgeGuides: on,
        spacingGuides: on,
        sizeGuides: on,
      );
    }),
    checked: (c) => c.settings.anyGuides,
  );
  add(
    'view.toggleConnectorMode',
    always,
    (c, _) =>
        c.updateSettings((s) => s.copyWith(connectorMode: !s.connectorMode)),
    checked: (c) => c.settings.connectorMode,
  );

  for (final t in ['select', 'hand', 'connector', 'text', 'pen', 'eraser']) {
    add(
      'tool.$t',
      always,
      (c, arg) =>
          c.setTool(t, args: arg is Map<String, Object?> ? arg : const {}),
      checked: (c) => c.toolId == t && !(t == 'select' && c.lassoArmed),
    );
  }
  add(
    'tool.lasso',
    always,
    (c, _) => c.setTool('select', args: const {SelectTool.lassoArg: true}),
    checked: (c) => c.lassoArmed,
  );
  add(
    'tool.wire',
    always,
    (c, _) => c.setTool('connector', args: wireToolArgs),
    checked: (c) => c.toolId == 'connector' && isWireTool(c.toolArgs),
  );
  add(
    'tool.shape',
    always,
    (c, arg) => c.setTool(
      'shape',
      args: arg is Map<String, Object?>
          ? arg
          : {'shape': arg is String ? arg : 'basic.rect'},
    ),
    checked: (c) => c.toolId == 'shape',
  );

  registerPageCommands(r);
  add('layer.add', always, (c, _) {
    final id = c.newId();
    final count = c.document.childrenOf(c.pageId).whereType<LayerNode>().length;
    c
      ..apply([
        CreateOp(
          id,
          NodeKind.layer,
          Props(
            LayerNode.createProps(
              parent: c.pageId,
              order: c.document.orderAtEnd(c.pageId),
              name: 'Layer ${count + 1}',
            ),
          ),
        ),
      ], label: 'Add layer')
      ..activeLayerId = id;
  });
}

bool _allLocked(EditorController c) =>
    c.selection.ids.every((id) => c.document.node(id)?.locked ?? false);

bool _allShapes(EditorController c) =>
    c.styleTargets().every((n) => n is ShapeNode);

List<NodeId> _lockedOnPage(EditorController c) => [
  for (final n in c.document.descendantsOf(c.pageId))
    if (n.locked && isContentNode(n)) n.id,
];

List<NodeId> _selectableContent(EditorController c) => [
  for (final l in c.document.childrenOf(c.pageId))
    if (l is LayerNode && !l.hidden && !l.locked)
      for (final n in c.document.childrenOf(l.id))
        if (isContentNode(n) && !n.hidden && !n.locked) n.id,
];

NodeId? _parentGroupOfSelection(EditorController c) {
  final id = c.selection.single;
  if (id == null) return null;
  final p = c.document.node(id)?.parent;
  return p != null && c.document.node(p) is GroupNode ? p : null;
}

Node? _textTarget(EditorController c) {
  final id = c.selection.single;
  if (id == null || c.document.isLocked(id)) return null;
  final n = c.document.node(id);
  if (n is ShapeNode && c.shapes.resolve(n.shape).hasText) return n;
  if (n is ConnectorNode) return n;
  return null;
}

double _nextZoom(double z, int dir) {
  if (dir > 0) {
    for (final s in zoomSteps) {
      if (s > z + 1e-9) return s;
    }
    return zoomSteps.last;
  }
  for (final s in zoomSteps.reversed) {
    if (s < z - 1e-9) return s;
  }
  return zoomSteps.first;
}

double _nextFontSize(double size, int dir) {
  if (dir > 0) {
    for (final s in fontSizeSteps) {
      if (s > size + 1e-9) return s;
    }
    return math.max(size, fontSizeSteps.last);
  }
  for (final s in fontSizeSteps.reversed) {
    if (s < size - 1e-9) return s;
  }
  return math.min(size, fontSizeSteps.first);
}
