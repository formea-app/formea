library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'ai_diagram.dart';

({String id, double w, double h}) aiShapeFor(
  AiShape shape,
  BoardProfile profile,
  String label,
) {
  final textW = (label.length * 7.5 + 32).clamp(120.0, 220.0);
  return switch (shape) {
    AiShape.box => (id: 'basic.rect', w: textW, h: 64),
    AiShape.round => (id: 'basic.roundRect', w: textW, h: 64),
    AiShape.diamond => (id: 'basic.diamond', w: textW + 40, h: 100),
    AiShape.circle => (id: 'basic.ellipse', w: textW, h: 80),
    AiShape.cylinder => (
      id: 'basic.cylinder',
      w: textW.clamp(120.0, 180.0),
      h: 90,
    ),
    AiShape.actor => (id: 'uml.actor', w: 60, h: 100),
    AiShape.cloud => (id: 'basic.cloud', w: textW + 30, h: 100),
    AiShape.note =>
      profile == BoardProfile.board
          ? (id: 'note.sticky', w: 160, h: 160)
          : (id: 'uml.note', w: textW, h: 80),
    AiShape.hexagon => (id: 'basic.hexagon', w: textW + 40, h: 72),
    AiShape.parallelogram => (id: 'basic.parallelogram', w: textW + 40, h: 64),
    AiShape.trapezoid => (id: 'basic.trapezoid', w: textW + 40, h: 64),
    AiShape.stadium => (id: 'flow.terminator', w: textW, h: 56),
    AiShape.subroutine => (id: 'flow.predefinedProcess', w: textW + 24, h: 64),
    AiShape.initial => (id: 'uml.initial', w: 28, h: 28),
    AiShape.terminal => (id: 'uml.final', w: 32, h: 32),
    AiShape.choice => (id: 'uml.choice', w: 44, h: 44),
    AiShape.bar => (id: 'uml.fork', w: 120, h: 10),
    AiShape.classifier => (id: 'uml.class', w: 140, h: 40),
    AiShape.interface => (id: 'uml.interface', w: 140, h: 40),
    AiShape.entity => (id: 'er.entity', w: 140, h: 40),
  };
}

const double _maxFittedWidth = 360;

const double _oneLineLabel = 150;

const double _underLabelGap = 4;

typedef FittedShape = ({
  String id,
  double w,
  double h,
  double reach,
  FixedAnchor? under,
});

FittedShape fitShape(
  EditorController c,
  ({String id, double w, double h}) spec,
  String label, {
  double leastW = 0,
  double leastH = 0,
}) {
  spec = (
    id: spec.id,
    w: math.max(spec.w, leastW),
    h: math.max(spec.h, leastH),
  );
  final plain = (id: spec.id, w: spec.w, h: spec.h, reach: spec.h, under: null);
  final def = c.shapes.resolve(spec.id);
  if (label.isEmpty || def.id != spec.id || !def.hasText) return plain;
  final measurer = c.scene.textMeasurer;
  ShapeNode nodeAt(double w) => ShapeNode(
    NodeId.root,
    Props(
      c.shapeProps(
        spec.id,
        Rect2.fromLTWH(0, 0, w, spec.h),
        extra: {K.text: RichText.plain(label).toJson()},
      ),
    ),
  );
  double widthOf(ShapeNode node, String text) => measurer
      .layout(
        TextLayoutRequest(
          text: RichText.plain(text),
          style: node.textStyle,
          maxWidth: double.infinity,
        ),
      )
      .width;

  var w = spec.w;
  var node = nodeAt(w);
  var geometry = def.build(ShapeBuildContext(node.w, node.h));
  final below = geometry.textBox.top >= geometry.outline.bounds.bottom - 1;
  final words = label.split(RegExp(r'\s+')).where((s) => s.isNotEmpty);
  var needed = words.map((s) => widthOf(node, s)).fold<double>(0, math.max);
  if (below) {
    final whole = widthOf(node, label);
    needed = whole <= _oneLineLabel ? whole : math.max(needed, _oneLineLabel);
  }
  for (var i = 0; i < 3; i++) {
    final room = paddedTextBox(geometry.textBox, node.textPadding).width;
    if (room >= needed + 1 || w >= _maxFittedWidth) break;
    final pad = geometry.textBox.width - room;
    final share = geometry.textBox.width / node.w;
    w = math.min(_maxFittedWidth, ((needed + 2 + pad) / share).ceilToDouble());
    node = nodeAt(w);
    geometry = def.build(ShapeBuildContext(node.w, node.h));
  }
  if (!below) return (id: spec.id, w: w, h: node.h, reach: node.h, under: null);
  final text = layoutShapeText(
    node: node,
    def: def,
    geometry: geometry,
    measurer: measurer,
  );
  final bottom = math.max(
    node.h,
    (text?.localContentRect.bottom ?? node.h) + _underLabelGap,
  );
  return (
    id: spec.id,
    w: w,
    h: node.h,
    reach: bottom,
    under: FixedAnchor(0.5, bottom / node.h),
  );
}

const double _maxListWidth = 440;

FittedShape fitList(
  EditorController c,
  ({String id, double w, double h}) spec,
  String label, {
  double leastW = 0,
  double leastH = 0,
}) {
  final text = {K.text: RichText.plain(label).toJson()};
  ShapeNode nodeAt(double w) => ShapeNode(
    NodeId.root,
    Props(c.shapeProps(spec.id, Rect2.fromLTWH(0, 0, w, spec.h), extra: text)),
  );
  var node = nodeAt(spec.w);
  final def = c.shapes.resolve(spec.id);
  final measured = c.scene.textMeasurer.layout(
    TextLayoutRequest(
      text: node.text,
      style: node.textStyle,
      sectionStyles: def.sectionStyles,
    ),
  );
  final box = c.scene.shapeGeometry(node).textBox;
  final pad = node.w - paddedTextBox(box, node.textPadding).width;
  final w = math.max(
    (measured.width + pad + 2).ceilToDouble().clamp(spec.w, _maxListWidth),
    leastW,
  );
  node = nodeAt(w);
  final h = math.max(node.h, leastH);
  return (id: spec.id, w: w, h: h, reach: h, under: null);
}

double labelWidth(EditorController c, String text) =>
    text.isEmpty ? 0 : lineWidth(c, text, TextStyleSpec.connectorFontSize);

double lineWidth(EditorController c, String text, [double size = 14]) => c
    .scene
    .textMeasurer
    .layout(
      TextLayoutRequest(
        text: RichText.plain(text),
        style: TextStyleSpec(fontSize: size),
      ),
    )
    .width;
