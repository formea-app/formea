library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import '../dock/tool_dock.dart' show stickyShapeId;

final class SelectionStyle {
  factory SelectionStyle.of(EditorController c) {
    final targets = c.styleTargets();
    if (targets.isEmpty) return const SelectionStyle._(targets: []);
    bool all(bool Function(Node n) test) => targets.every(test);
    bool hasText(Node n) =>
        (n is ShapeNode && c.shapes.resolve(n.shape).hasText) ||
        n is ConnectorNode;
    return SelectionStyle._(
      targets: targets,
      sticky: all((n) => n is ShapeNode && n.shape == stickyShapeId),
      fill: all((n) => n is ShapeNode),
      stroke: all((n) => n is ShapeNode || n is ConnectorNode),
      text: all(hasText),
      connector: all((n) => n is ConnectorNode),
      ink: all((n) => n is InkNode),
      opacity: all(
        (n) =>
            n is ShapeNode ||
            n is ConnectorNode ||
            n is InkNode ||
            n is ImageNode,
      ),
      shadow: all((n) => n is ShapeNode),
      box: targets.length == 1 && targets.single is BoxedNode,
    );
  }

  const SelectionStyle._({
    required this.targets,
    this.sticky = false,
    this.fill = false,
    this.stroke = false,
    this.text = false,
    this.connector = false,
    this.ink = false,
    this.opacity = false,
    this.shadow = false,
    this.box = false,
  });

  final List<Node> targets;

  final bool sticky;

  final bool fill;

  final bool stroke;

  final bool text;

  final bool connector;

  final bool ink;

  final bool opacity;

  final bool shadow;

  final bool box;

  bool get isEmpty => targets.isEmpty;
}

T? sharedValue<T>(EditorController c, T? Function(Node n) read) {
  T? value;
  var first = true;
  for (final n in c.styleTargets()) {
    final v = read(n);
    if (v == null) continue;
    if (first) {
      value = v;
      first = false;
    } else if (v != value) {
      return null;
    }
  }
  return value;
}

String? sharedStrokeColor(EditorController c) => sharedValue(
  c,
  (n) => switch (n) {
    ShapeNode(:final stroke) ||
    ConnectorNode(:final stroke) => stroke.color?.toHex() ?? 'none',
    _ => null,
  },
);

double? sharedStrokeWidth(EditorController c) => sharedValue(
  c,
  (n) => switch (n) {
    ShapeNode(:final stroke) || ConnectorNode(:final stroke) => stroke.width,
    _ => null,
  },
);

String? sharedDash(EditorController c) => sharedValue(
  c,
  (n) => switch (n) {
    ShapeNode(:final stroke) || ConnectorNode(:final stroke) => stroke.dash.id,
    _ => null,
  },
);

String? sharedFill(EditorController c) => sharedValue(
  c,
  (n) => n is ShapeNode
      ? switch (n.fill) {
          SolidFill(:final color) => color.toHex(),
          NoFill() => 'none',
        }
      : null,
);

T? sharedTextStyle<T>(EditorController c, T Function(TextStyleSpec s) pick) =>
    sharedValue(
      c,
      (n) => switch (n) {
        ShapeNode(:final textStyle) ||
        ConnectorNode(:final textStyle) => pick(textStyle),
        _ => null,
      },
    );

double? sharedFontSize(EditorController c) => sharedValue(
  c,
  (n) => switch (n) {
    ShapeNode(textFitMax: _?) => shownFontSize(c.scene, n),
    ShapeNode(:final textStyle) ||
    ConnectorNode(:final textStyle) => textStyle.fontSize,
    _ => null,
  },
);

double? sharedOpacity(EditorController c) => sharedValue(
  c,
  (n) => switch (n) {
    final BoxedNode b => b.opacity,
    ConnectorNode(:final opacity) => opacity,
    _ => null,
  },
);
