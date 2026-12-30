library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'plan_builder.dart';
import 'plan_layout.dart';

const String textBoxShape = 'basic.text';

const String _ink = '#1F2328';

Map<String, Object?> textRoleProps(BoardProfile profile) => {
  K.fill: 'none',
  K.stroke: 'none',
  K.tColor: _ink,
  if (profile != BoardProfile.diagram) K.fontSize: 18,
};

PlanPiece textPiece(String text, PlanBuilder builder) {
  final options = builder.options;
  final def = builder.shapes.resolve(textBoxShape);
  final rich = RichText.plain(text);
  final props = <String, Object?>{
    ...ShapeNode.createProps(
      w: def.defaultWidth,
      h: def.defaultHeight,
      text: rich,
    ),
    K.shape: textBoxShape,
    ...options.textProps ?? textRoleProps(options.profile),
    ...def.initialProps,
    K.tFit: TextFit.grow.id,
  }..removeWhere((_, v) => v == null);
  final id = builder.newId();
  final measurer = options.measurer ?? const FakeTextMeasurer();
  final probe = ShapeNode(NodeId(id), Props(props));
  final widest = measurer
      .layout(
        TextLayoutRequest(
          text: rich,
          style: probe.textStyle,
          sectionStyles: def.sectionStyles,
        ),
      )
      .width;
  final insets = _insets(def, probe);
  final cap = effectiveMaxTextWidth(options);
  var width = widest.isFinite ? widest.ceilToDouble() + insets : cap;
  width = math.max(math.min(width, cap), math.min(def.minWidth, cap));
  props[K.w] = jsonNum(width);
  final sized = ShapeNode(NodeId(id), Props(props));
  final height = measureSizeForText(
    node: sized,
    def: def,
    measurer: measurer,
    width: width,
    geometryAt: (w, h) => def.build(
      ShapeBuildContext(
        math.max(0, w),
        math.max(0, h),
        def.resolveParams(sized.params),
      ),
    ),
  ).h;
  final measured = options.measurer != null && height.isFinite && height > 0;
  if (measured) props[K.h] = jsonNum(height);
  return PlanPiece(
    nodes: [
      {K.id: id, K.kind: NodeKind.shape, ...props},
    ],
    size: PieceSize(
      width,
      measured ? height : math.max(height, def.defaultHeight),
    ),
    text: text,
  );
}

double _insets(ShapeDef def, ShapeNode node) {
  const probeSide = 1000.0;
  final box = def
      .build(
        ShapeBuildContext(probeSide, probeSide, def.resolveParams(node.params)),
      )
      .textBox;
  final outside = probeSide - box.width;
  final inset = outside.isFinite && outside > 0 ? outside : 0.0;
  return inset + 2 * node.textPadding;
}
