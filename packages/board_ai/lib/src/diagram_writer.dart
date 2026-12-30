library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

final class DiagramWriter {
  DiagramWriter(this.c) {
    layer = c.ensureLayer(ops);
  }

  final EditorController c;

  final List<Op> ops = [];

  late final NodeId layer;

  final Set<NodeId> _taken = {};
  final Map<NodeId, String> _orders = {};

  NodeId _fresh() {
    final id = c.newId(exclude: _taken);
    _taken.add(id);
    return id;
  }

  String _next(NodeId parent) => _orders[parent] = switch (_orders[parent]) {
    null => c.document.orderAtEnd(parent),
    final last => FractionalIndex.between(last, null),
  };

  ShapeNode shape(
    String shapeId,
    Rect2 box, {
    NodeId? parent,
    String text = '',
    Map<String, Object?> extra = const {},
  }) {
    final home = parent ?? layer;
    final props = c.shapeProps(
      shapeId,
      box,
      parent: home,
      order: _next(home),
      extra: {
        ...extra,
        if (text.isNotEmpty) K.text: RichText.plain(text).toJson(),
      },
    );
    final id = _fresh();
    if (ShapeNode(id, Props(props)).h < box.height) props[K.h] = box.height;
    ops.add(CreateOp(id, NodeKind.shape, Props(props)));
    return ShapeNode(id, Props(props));
  }

  NodeId connector(
    Endpoint from,
    Endpoint to, {
    NodeId? parent,
    String text = '',
    Map<String, Object?> extra = const {},
  }) {
    final home = parent ?? layer;
    final id = _fresh();
    ops.add(
      CreateOp(
        id,
        NodeKind.connector,
        Props({
          ...c.connectorProps(
            from,
            to,
            parent: home,
            extra: {
              if (text.isNotEmpty) K.text: RichText.plain(text).toJson(),
              ...extra,
            },
          ),
          K.order: _next(home),
        }),
      ),
    );
    return id;
  }

  NodeId title(String text, Vec2 at, double width) {
    final size = titleSize(c, text, width);
    final box = Rect2.fromLTWH(
      at.x + (width - size.width) / 2,
      at.y,
      size.width,
      size.height,
    );
    return shape('basic.text', box, text: text, extra: _titleStyle).id;
  }
}

final Map<String, Object?> _titleStyle = Map.unmodifiable({
  K.fontSize: 18,
  K.bold: true,
  K.tAlign: HAlign.center.id,
});

const double _leastTitleWidth = 280;

({double width, double height}) titleSize(
  EditorController c,
  String text,
  double width,
) => textSize(
  c,
  text,
  width < _leastTitleWidth ? _leastTitleWidth : width,
  _titleStyle,
);

({double width, double height}) textSize(
  EditorController c,
  String text,
  double maxWidth, [
  Map<String, Object?> style = const {},
]) {
  ShapeNode nodeAt(double w) => ShapeNode(
    NodeId.root,
    Props(
      c.shapeProps(
        'basic.text',
        Rect2.fromLTWH(0, 0, w, 1),
        extra: {...style, K.text: RichText.plain(text).toJson()},
      ),
    ),
  );
  final wide = nodeAt(maxWidth);
  final line = c.scene.textMeasurer.layout(
    TextLayoutRequest(text: wide.text, style: wide.textStyle),
  );
  final width = (line.width + 2 * wide.textPadding + 2).ceilToDouble();
  if (width >= maxWidth) return (width: maxWidth, height: wide.h);
  return (width: width, height: nodeAt(width).h);
}
