library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';

const EditorSettings quietSettings = EditorSettings(
  showGrid: false,
  centerGuides: false,
  edgeGuides: false,
  spacingGuides: false,
  sizeGuides: false,
  connectorMode: false,
);

final class TestRig {
  TestRig({
    BoardProfile profile = BoardProfile.board,
    EditorSettings settings = quietSettings,
    ShapeRegistry? shapes,
    Document? document,
  }) : doc =
           document ??
           Document.blank(profile: profile, ids: SequentialIdGenerator()) {
    c = EditorController(
      document: doc,
      shapes: shapes ?? StandardShapes.registry(),
      textMeasurer: const FakeTextMeasurer(),
      ids: SequentialIdGenerator(prefix: 'e'),
      settings: settings,
    );
    c.viewportSize = const Vec2(1000, 800);
    c.changes.listen(changes.add);
    c.requests.listen(requests.add);
  }

  final Document doc;

  late final EditorController c;

  final List<EditorChange> changes = [];

  final List<EditorRequest> requests = [];

  int _time = 1000;
  final int _pointer = 1;

  int get time => _time;

  int get pointerId => _pointer;

  PointerInput _event(
    PointerPhase phase,
    Vec2 p, {
    PointerKind kind = PointerKind.mouse,
    int buttons = kPrimaryButton,
    Modifiers modifiers = Modifiers.none,
    int clickCount = 1,
    double pressure = 0.5,
    bool hasPressure = false,
    int? pointer,
  }) {
    _time += 16;
    return PointerInput(
      pointer: pointer ?? _pointer,
      phase: phase,
      position: p,
      kind: kind,
      buttons: buttons,
      modifiers: modifiers,
      clickCount: clickCount,
      pressure: pressure,
      hasPressure: hasPressure,
      timeMs: _time,
    );
  }

  void down(
    Vec2 p, {
    PointerKind kind = PointerKind.mouse,
    int buttons = kPrimaryButton,
    Modifiers modifiers = Modifiers.none,
    int clickCount = 1,
    double pressure = 0.5,
    bool hasPressure = false,
    int? pointer,
  }) => c.pointer(
    _event(
      PointerPhase.down,
      p,
      kind: kind,
      buttons: buttons,
      modifiers: modifiers,
      clickCount: clickCount,
      pressure: pressure,
      hasPressure: hasPressure,
      pointer: pointer,
    ),
  );

  void move(
    Vec2 p, {
    PointerKind kind = PointerKind.mouse,
    int buttons = kPrimaryButton,
    Modifiers modifiers = Modifiers.none,
    double pressure = 0.5,
    bool hasPressure = false,
    int? pointer,
  }) => c.pointer(
    _event(
      PointerPhase.move,
      p,
      kind: kind,
      buttons: buttons,
      modifiers: modifiers,
      pressure: pressure,
      hasPressure: hasPressure,
      pointer: pointer,
    ),
  );

  void up(
    Vec2 p, {
    PointerKind kind = PointerKind.mouse,
    Modifiers modifiers = Modifiers.none,
    int? pointer,
  }) => c.pointer(
    _event(
      PointerPhase.up,
      p,
      kind: kind,
      buttons: 0,
      modifiers: modifiers,
      pointer: pointer,
    ),
  );

  void cancel(Vec2 p, {PointerKind kind = PointerKind.mouse, int? pointer}) =>
      c.pointer(
        _event(
          PointerPhase.cancel,
          p,
          kind: kind,
          buttons: 0,
          pointer: pointer,
        ),
      );

  void hover(Vec2 p, {PointerKind kind = PointerKind.mouse}) =>
      c.pointer(_event(PointerPhase.hover, p, kind: kind, buttons: 0));

  void click(
    Vec2 p, {
    Modifiers modifiers = Modifiers.none,
    PointerKind kind = PointerKind.mouse,
  }) {
    down(p, modifiers: modifiers, kind: kind);
    up(p, modifiers: modifiers, kind: kind);
  }

  void doubleClick(Vec2 p, {Modifiers modifiers = Modifiers.none}) {
    click(p, modifiers: modifiers);
    down(p, modifiers: modifiers, clickCount: 2);
    up(p, modifiers: modifiers);
  }

  void drag(
    Vec2 from,
    Vec2 to, {
    int steps = 6,
    Modifiers modifiers = Modifiers.none,
    PointerKind kind = PointerKind.mouse,
    double pressure = 0.5,
    bool hasPressure = false,
    bool release = true,
  }) {
    down(
      from,
      modifiers: modifiers,
      kind: kind,
      pressure: pressure,
      hasPressure: hasPressure,
    );
    for (var i = 1; i <= steps; i++) {
      move(
        from + (to - from) * (i / steps),
        modifiers: modifiers,
        kind: kind,
        pressure: pressure,
        hasPressure: hasPressure,
      );
    }
    if (release) up(to, modifiers: modifiers, kind: kind);
  }

  bool key(String k, {Modifiers modifiers = Modifiers.none}) {
    final consumed = c.key(KeyInput(k, modifiers: modifiers));
    c.key(KeyInput(k, isDown: false, modifiers: modifiers));
    return consumed;
  }

  void type(String text) {
    for (final ch in text.split('')) {
      key(ch);
    }
  }

  ShapeNode shape(NodeId id) => doc.node(id)! as ShapeNode;

  ConnectorNode connector(NodeId id) => doc.node(id)! as ConnectorNode;

  NodeId addShape(
    Vec2 center, {
    String shapeId = 'basic.rect',
    double w = 100,
    double h = 60,
    Map<String, Object?> props = const {},
  }) => c.insertShape(
    shapeId,
    center: center,
    w: w,
    h: h,
    props: props,
    select: false,
  );

  List<NodeId> get content => [
    for (final n in doc.allNodes)
      if (n is! DocNode && n is! PageNode && n is! LayerNode) n.id,
  ]..sort((a, b) => a.value.compareTo(b.value));

  Handle handle(HandleKind kind, {Object? data}) => c.overlay.handles
      .firstWhere((h) => h.kind == kind && (data == null || h.data == data));

  List<Json> snapshot() => [for (final n in doc.toNodeList()) n.toJson()];
}

const Modifiers shift = Modifiers(shift: true);

const Modifiers alt = Modifiers(alt: true);

const Modifiers primary = Modifiers(primary: true);
