library;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../cursor.dart';
import '../edit/messages.dart';
import '../input.dart';
import '../overlay.dart';
import '../touch.dart';
import 'attach.dart';
import 'tool.dart';
import 'wire.dart';

final class NewConnectorDrag {
  NewConnectorDrag(
    this._from, {
    this.props = const {},
    this.startScreen,
    this.wire = false,
  });

  Endpoint get from => _from;
  Endpoint _from;

  final Map<String, Object?> props;

  final Vec2? startScreen;

  final bool wire;

  AttachTarget? _to;

  AttachTarget? get target => _to;

  void update(EditorController c, PointerInput e, Vec2 page) {
    final exclude = <NodeId>{if (from case BoundEndpoint(:final node)) node};
    var t = attachAt(
      c,
      page,
      exclude: exclude,
      invertPorts: e.modifiers.alt,
      wire: wire || startsWire(c, from),
      other: from,
      level: !e.modifiers.primary,
    );
    if (t.node == null && !e.modifiers.primary) {
      final snap = c.snapEngine(exclude: const {}, near: page);
      t = AttachTarget(FreeEndpoint(snap.snapPoint(page)));
    }
    _to = t;
    _from = facing(c.document, c.scene, from, endpointHint(c, t.endpoint).x);
    PortHint? active;
    for (final p in t.ports) {
      if (p.active) active = p;
    }
    c.snapFeedback(active == null ? null : (active.node, active.portId));
    final style = c.connectorProps(from, t.endpoint, extra: props);
    c.setToolOverlay(
      ToolOverlay(
        ports: t.ports,
        connectorPreview: previewRoute(c, from, t.endpoint, style),
        hideHandles: true,
      ),
    );
  }

  bool endsFree(PointerInput e) {
    final t = _to;
    if (t == null || t.node != null) return false;
    final s = startScreen;
    return s == null ||
        (e.position - s).length >= DragTracker.thresholdFor(e.kind);
  }

  NodeId? finish(EditorController c, PointerInput e) {
    c.setToolOverlay(ToolOverlay.none);
    c.snapFeedback(null);
    final t = _to;
    if (t == null) return null;
    final s = startScreen;
    if (t.node == null &&
        s != null &&
        (e.position - s).length < DragTracker.thresholdFor(e.kind)) {
      return null;
    }
    return c.insertConnector(from, t.endpoint, props: props);
  }

  void askQuickInsert(EditorController c, PointerInput e, Vec2 page) {
    c
      ..setToolOverlay(ToolOverlay.none)
      ..snapFeedback(null);
    final t = _to;
    final at = t?.endpoint is FreeEndpoint
        ? (t!.endpoint as FreeEndpoint).point
        : page;
    c.requestQuickInsert(
      screenPosition: e.position,
      pagePosition: at,
      from: from,
      props: props,
    );
  }

  void cancel(EditorController c) => c.setToolOverlay(ToolOverlay.none);
}

final class ConnectorTool extends Tool {
  ConnectorTool();

  Map<String, Object?> _props = const {};
  bool _sticky = false;
  bool _wire = false;
  DragTracker? _press;
  NewConnectorDrag? _drag;

  @override
  String get id => 'connector';

  @override
  bool get isBusy => _press != null;

  @override
  bool get autoPans => _press?.dragging ?? false;

  @override
  CursorKind cursorFor(EditorController c, Vec2 pagePoint) =>
      CursorKind.crosshair;

  @override
  void activate(EditorController c, Map<String, Object?> args) {
    _wire = isWireTool(args);
    _props = _wire
        ? wireProps
        : {
            if (args['route'] case final String r) K.route: r,
            if (args['startMarker'] case final String m) K.startMarker: m,
            if (args['endMarker'] case final String m) K.endMarker: m,
          };
    _sticky = args['sticky'] == true;
  }

  @override
  void deactivate(EditorController c) => c.setToolOverlay(ToolOverlay.none);

  @override
  void pointer(EditorController c, PointerInput e, Vec2 page) {
    switch (e.phase) {
      case PointerPhase.hover:
        final t = _startAt(c, e, page);
        c.setToolOverlay(ToolOverlay(ports: t.ports));
      case PointerPhase.down:
        _press = DragTracker(e, page);
        final start = _startAt(c, e, page);
        var from = start.endpoint;
        if (start.node == null && !e.modifiers.primary) {
          final snap = c.snapEngine(exclude: const {}, near: page);
          from = FreeEndpoint(snap.snapPoint(page));
        }
        _drag = NewConnectorDrag(
          from,
          props: _props,
          startScreen: e.position,
          wire: _wire,
        );
      case PointerPhase.move:
        final p = _press;
        if (p == null || !p.update(e)) return;
        _drag?.update(c, e, page);
      case PointerPhase.up:
        final p = _press;
        final d = _drag;
        _press = null;
        _drag = null;
        if (p == null || d == null) return;
        if (!p.dragging) {
          c.setToolOverlay(ToolOverlay.none);
          return;
        }
        d.update(c, e, page);
        if (isTouchKind(e.kind) && d.endsFree(e)) {
          if (!_sticky) c.setTool('select');
          d.askQuickInsert(c, e, page);
          return;
        }
        final id = d.finish(c, e);
        if (id != null && !_sticky) c.setTool('select');
      case PointerPhase.cancel:
        cancel(c);
    }
  }

  static AttachTarget _startAt(EditorController c, PointerInput e, Vec2 page) =>
      attachAt(c, page, invertPorts: e.modifiers.alt, wire: true);

  @override
  void cancel(EditorController c) {
    _drag?.cancel(c);
    _drag = null;
    _press = null;
  }
}
