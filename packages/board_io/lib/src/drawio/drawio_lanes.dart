library;

import 'package:board_core/board_core.dart';

import 'drawio_context.dart';
import 'drawio_labels.dart';
import 'drawio_model.dart';
import 'drawio_style.dart';
import 'drawio_vertices.dart';

const double _titleSize = 40;

const double _minBand = 20, _maxBand = 80;

Map<String, Object?> laneProps(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  String name,
  CellBox box,
  NodeId id, {
  required bool hidden,
  required bool inLane,
}) {
  final vis = visualOf(ctx, c, s, name);
  final body = parseDrawioColor(s['swimlaneFillColor']);
  final fill = body.kind == ColorKind.value
      ? SolidFill(body.color!)
      : Fill.none;
  final beside = s['horizontal'] == '0';
  final thick = _bandOf(s, name, beside ? box.w : box.h);
  final ours = inLane ? 'bpmn.lane' : 'bpmn.pool';
  if (beside &&
      name == 'swimlane' &&
      _sameLook(vis.fill, fill) &&
      !s.flag('rounded') &&
      s['swimlaneLine'] != '0' &&
      thick >= _minBand &&
      thick <= _maxBand &&
      ctx.shapes.has(ours)) {
    final props = shapeProps(
      ctx,
      c,
      s,
      name,
      box,
      id,
      hidden: hidden,
      fill: fill,
      titled: true,
    );
    return {
      ...props,
      ...ShapeNode.createProps(
        x: box.x,
        y: box.y,
        w: box.w,
        h: box.h,
        rotation: normalizeDegrees(s.number('rotation') ?? 0),
        shape: ours,
        params: {'band': thick},
        fill: fill,
        stroke: vis.stroke,
        text: cellText(ctx, c, s),
        textStyle: vis.textStyle,
        textPadding: vis.padding,
      ),
    };
  }
  final title = titleProps(ctx, c, s, name, box, hidden: hidden);
  if (title != null) ctx.attach(id, title);
  return shapeProps(
    ctx,
    c,
    s,
    name,
    box,
    id,
    hidden: hidden,
    fill: fill,
    titled: true,
  );
}

Map<String, Object?>? titleProps(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  String name,
  CellBox box, {
  required bool hidden,
}) {
  final beside = s['horizontal'] == '0';
  final thick = _bandOf(s, name, beside ? box.w : box.h);
  final text = cellText(ctx, c, s);
  final vis = visualOf(ctx, c, s, name);
  if (thick <= 0 || text.isEmpty && vis.fill is! SolidFill) return null;
  final strip = beside
      ? CellBox(box.x, box.y, thick, box.h)
      : CellBox(
          box.x,
          box.y,
          box.w > 0 ? box.w : textSize(text, vis.textStyle).w + 2 * vis.padding,
          thick,
        );
  final (w, h) = beside ? (strip.h, strip.w) : (strip.w, strip.h);
  final degrees = normalizeDegrees(s.number('rotation') ?? 0);
  final middle = Vec2(box.x + box.w / 2, box.y + box.h / 2);
  final at =
      middle +
      (Vec2(strip.x + strip.w / 2, strip.y + strip.h / 2) - middle)
          .rotatedRadians(degrees * 3.141592653589793 / 180);
  final line = s['swimlaneLine'] != '0';
  return ShapeNode.createProps(
    hidden: hidden,
    x: roundCoord(at.x - w / 2),
    y: roundCoord(at.y - h / 2),
    w: roundCoord(w),
    h: roundCoord(h),
    rotation: normalizeDegrees(degrees + (beside ? 270 : 0)),
    opacity: vis.opacity,
    shape: s.flag('rounded') ? 'basic.roundRect' : ShapeNode.defaultShape,
    fill: vis.fill,
    stroke: line ? vis.stroke : StrokeSpec.none,
    text: text,
    textStyle: vis.textStyle,
    textAlign: vis.align,
    textVAlign: vis.vAlign,
    textPadding: vis.padding,
  );
}

double _bandOf(DrawioStyle s, String name, double side) {
  final size = s.number('startSize') ?? (name == 'swimlane' ? _titleSize : 0.0);
  return size < 0
      ? 0
      : side > 0 && size > side
      ? side
      : size;
}

bool _sameLook(Fill title, Fill body) {
  bool plain(Fill f) =>
      f is! SolidFill || f.color == ColorValue.white || f.color.alpha == 0;
  return title == body || plain(title) && plain(body);
}
