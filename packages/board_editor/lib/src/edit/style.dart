library;

import 'package:board_core/board_core.dart';

import '../handles.dart';

const Set<String> commonKeys = {K.name, K.locked, K.hidden, K.link, K.data};

const Set<String> boxKeys = {
  K.x,
  K.y,
  K.w,
  K.h,
  K.rot,
  K.flipH,
  K.flipV,
  K.opacity,
};

const Set<String> textStyleKeys = {
  K.font,
  K.fontSize,
  K.tColor,
  K.bold,
  K.italic,
  K.underline,
  K.strike,
};

const Set<String> shapeStyleKeys = {
  K.fill,
  K.stroke,
  K.strokeW,
  K.dash,
  K.shadow,
  K.opacity,
  ...textStyleKeys,
  K.tAlign,
  K.tVAlign,
  K.tPad,
  K.tFitMax,
};

const Set<String> connectorStyleKeys = {
  K.stroke,
  K.strokeW,
  K.dash,
  K.opacity,
  K.route,
  K.startMarker,
  K.endMarker,
  K.corner,
  ...textStyleKeys,
};

const Set<String> inkStyleKeys = {K.brush, K.color, K.size, K.opacity};

const Set<String> imageStyleKeys = {K.opacity, K.corner};

Set<String> styleKeysOf(Node n) => switch (n) {
  ShapeNode() => shapeStyleKeys,
  ConnectorNode() => connectorStyleKeys,
  InkNode() => inkStyleKeys,
  ImageNode() => imageStyleKeys,
  _ => const {},
};

bool understands(Node n, String key) {
  if (commonKeys.contains(key)) return true;
  return switch (n) {
    ShapeNode() =>
      boxKeys.contains(key) ||
          shapeStyleKeys.contains(key) ||
          key == K.tFit ||
          key == K.tFitMax ||
          key == K.text ||
          key == K.params ||
          key == K.shape,
    ConnectorNode() =>
      connectorStyleKeys.contains(key) ||
          key == K.text ||
          key == K.textStart ||
          key == K.textEnd ||
          key == K.points,
    InkNode() => boxKeys.contains(key) || inkStyleKeys.contains(key),
    ImageNode() =>
      boxKeys.contains(key) ||
          imageStyleKeys.contains(key) ||
          key == K.alt ||
          key == K.crop,
    _ => false,
  };
}

const Set<String> textLayoutKeys = {
  K.text,
  K.font,
  K.fontSize,
  K.bold,
  K.italic,
  K.underline,
  K.strike,
  K.tPad,
  K.tFit,
  K.w,
  K.shape,
  K.params,
};

Map<String, Object?> growPatch(SceneGeometry scene, ShapeNode after) {
  if (after.textFit != TextFit.grow) return const {};
  final h = scene.sizeForText(after).h;
  if (!h.isFinite || (h - after.h).abs() < 1e-9) return const {};
  final frame = SelectionFrame.ofBox(after);
  final topCenter = frame.toPage(Vec2(0, -after.h / 2));
  final c = topCenter + frame.axisY * (h / 2);
  return {K.x: c.x - after.w / 2, K.y: c.y - h / 2, K.h: h};
}

double shownFontSize(SceneGeometry scene, ShapeNode n) =>
    scene.textLayout(n)?.request.style.fontSize ??
    n.textFitMax ??
    n.textStyle.fontSize;

Map<String, Object?> chosenSizePatch(Node n) =>
    n is ShapeNode && n.props[K.tFitMax] != null
    ? const {K.tFitMax: null}
    : const {};
