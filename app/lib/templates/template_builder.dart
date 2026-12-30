library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

final class TemplateBuilder {
  TemplateBuilder(this.controller);

  final EditorController controller;

  NodeId shape(
    String shapeId,
    double x,
    double y, {
    double? w,
    double? h,
    String? text,
    Map<String, Object?> props = const {},
  }) {
    final def = controller.shapes.resolve(shapeId);
    final ww = w ?? def.defaultWidth;
    final hh = h ?? def.defaultHeight;
    return controller.insertShape(
      shapeId,
      center: Vec2(x + ww / 2, y + hh / 2),
      w: ww,
      h: hh,
      props: {
        ...props,
        if (text != null && text.isNotEmpty)
          K.text: RichText.plain(text).toJson(),
      },
      select: false,
    );
  }

  NodeId sticky(
    double x,
    double y, {
    String? text,
    String? fill,
    double size = 160,
  }) => shape(
    'note.sticky',
    x,
    y,
    w: size,
    h: size,
    text: text,
    props: {K.fill: ?fill},
  );

  NodeId symbol(
    String shapeId,
    double x,
    double y, {
    required String lead,
    String? text,
    double scale = 1,
  }) {
    final def = controller.shapes.resolve(shapeId);
    final id = shape(
      shapeId,
      x,
      y,
      w: def.defaultWidth * scale,
      h: def.defaultHeight * scale,
      text: text,
      props: {K.fontSize: 11 * scale},
    );
    final node = controller.document.node(id)! as ShapeNode;
    final port = _terminal(node, lead);
    final at = controller.scene.anchorPosition(id, port.u, port.v);
    controller.apply([
      UpdateOp(id, {
        K.x: jsonNum(node.x + x - at.x),
        K.y: jsonNum(node.y + y - at.y),
      }),
    ], label: 'Place');
    return id;
  }

  NodeId wire(NodeId from, String a, NodeId to, String b) {
    BoundEndpoint end(NodeId id, String terminal) {
      final node = controller.document.node(id)! as ShapeNode;
      final port = _terminal(node, terminal);
      return BoundEndpoint(id, anchor: FixedAnchor(port.u, port.v));
    }

    return controller.insertConnector(end(from, a), end(to, b), select: false);
  }

  ShapePort _terminal(ShapeNode node, String id) =>
      terminalsOf(controller, node).firstWhere((p) => p.id == id);

  NodeId link(
    NodeId from,
    NodeId to, {
    String? text,
    Map<String, Object?> props = const {},
  }) => controller.insertConnector(
    BoundEndpoint(from),
    BoundEndpoint(to),
    props: {
      ...props,
      if (text != null && text.isNotEmpty)
        K.text: RichText.plain(text).toJson(),
    },
    select: false,
  );

  NodeId message(
    NodeId from,
    NodeId to,
    double y, {
    String? text,
    bool answer = false,
  }) {
    final a = controller.document.node(from)! as ShapeNode;
    final b = controller.document.node(to)! as ShapeNode;
    final scene = controller.scene;
    return controller.insertConnector(
      messageEnd(scene, a, y, towards: b.box.center.x),
      messageEnd(scene, b, y, towards: a.box.center.x),
      props: {
        if (answer) ...{K.dash: Dash.dashed.id, K.endMarker: 'arrowOpen'},
        if (text != null && text.isNotEmpty)
          K.text: RichText.plain(text).toJson(),
      },
      select: false,
    );
  }

  NodeId line(Vec2 from, Vec2 to, {Map<String, Object?> props = const {}}) =>
      controller.insertConnector(
        FreeEndpoint(from),
        FreeEndpoint(to),
        props: props,
        select: false,
      );

  NodeId ink(List<Vec2> points, {double size = 3, String? color}) {
    final r = Rect2.fromPoints(points);
    final w = r.width < 1 ? 1.0 : r.width;
    final h = r.height < 1 ? 1.0 : r.height;
    final ops = <Op>[];
    final layer = controller.ensureLayer(ops);
    final id = controller.newId();
    ops.add(
      CreateOp(
        id,
        NodeKind.ink,
        Props(
          InkNode.createProps(
            parent: layer,
            order: controller.document.orderAtEnd(layer),
            x: r.left,
            y: r.top,
            w: w,
            h: h,
            size: size,
            color:
                (color == null ? null : ColorValue.fromJson(color)) ??
                ColorValue.ink,
            samples: [
              for (final p in points) InkSample(p.x - r.left, p.y - r.top),
            ],
          ),
        ),
      ),
    );
    controller.apply(ops, label: 'Draw');
    return id;
  }

  void finish() {
    controller.clearSelection();
    controller.history.clear();
  }
}
