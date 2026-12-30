library;

import 'package:board_core/board_core.dart';

import 'drawio_aws.dart';
import 'drawio_compartments.dart';
import 'drawio_context.dart';
import 'drawio_model.dart';
import 'drawio_style.dart';
import 'drawio_vertices.dart';
import 'export/drawio_looks.dart' show formeaShapeKey;
import 'import_warning.dart';

Map<String, Object?> vertexProps(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  String name,
  CellBox box,
  NodeId id, {
  required bool hidden,
}) {
  final icon = awsIconOf(name, s);
  final own = s[formeaShapeKey];
  final shape = icon == null
      ? null
      : ctx.state.aws.has(own)
      ? own
      : ctx.state.aws.find(icon.name);
  if (shape != null) {
    return _iconProps(
      ctx,
      c,
      s,
      box,
      id,
      shape,
      labelInside: icon!.labelInside,
      hidden: hidden,
    );
  }
  return shapeProps(
    ctx,
    c,
    s,
    name,
    box,
    id,
    hidden: hidden,
    stroke: name == 'partialRectangle' ? cellStroke(ctx, c, s) : null,
  );
}

Map<String, Object?> _iconProps(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  CellBox box,
  NodeId id,
  String shape, {
  required bool labelInside,
  required bool hidden,
}) {
  if (!ctx.shapes.has(shape)) {
    ctx.warn(ImportWarningKind.missingIcons, detail: awsLibrary, cellId: c.id);
  }
  final text = cellText(ctx, c, s);
  final vis = visualOf(ctx, c, s, 'icon');
  if (!text.isEmpty &&
      (const {'left', 'right'}.contains(s['labelPosition']) ||
          s['verticalLabelPosition'] == 'top')) {
    ctx.warn(
      ImportWarningKind.unsupportedStyle,
      detail: 'labelPosition',
      cellId: c.id,
    );
  }
  final degrees = normalizeDegrees(s.number('rotation') ?? 0);
  final flipH = s.flag('flipH'), flipV = s.flag('flipV');
  final room = ownRoom(s, box, degrees, flipH: flipH, flipV: flipV);
  final our =
      room ??
      _iconBox(
        box.x,
        box.y,
        box.w,
        box.h,
        degrees: degrees,
        labelInside: labelInside,
        labelWidth: labelInside || s['whiteSpace'] == 'wrap'
            ? 0
            : _lineWidth(text, vis.textStyle.fontSize),
      );
  ctx.placed[c.id] = Placed(
    node: id,
    drawioToPage: Affine2.forBox(
      x: box.x,
      y: box.y,
      w: box.w,
      h: box.h,
      rotationDegrees: degrees,
      flipH: flipH,
      flipV: flipV,
    ),
    drawioW: box.w,
    drawioH: box.h,
    ourToPage: Affine2.forBox(
      x: our.x,
      y: our.y,
      w: our.w,
      h: our.h,
      rotationDegrees: degrees,
      flipH: flipH,
      flipV: flipV,
    ),
    ourW: our.w,
    ourH: our.h,
    bindable: true,
  );
  return ShapeNode.createProps(
    hidden: hidden,
    locked: s.flag('locked'),
    link: ctx.linkOf(c),
    data: ctx.dataOf(c),
    x: our.x,
    y: our.y,
    w: our.w,
    h: our.h,
    rotation: degrees,
    flipH: flipH,
    flipV: flipV,
    opacity: vis.opacity,
    shape: shape,
    text: text,
    textStyle: vis.textStyle,
    textAlign: vis.align,
    textVAlign: VAlign.top,
    textPadding: vis.padding,
  );
}

Map<String, Object?>? frameCornerProps(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  String name,
  CellBox box, {
  required bool hidden,
}) {
  final icon = isAwsFrame(name) ? awsFrameIcon(s) : null;
  final shape = icon == null ? null : ctx.state.aws.find(icon);
  if (shape == null) return null;
  if (!ctx.shapes.has(shape)) {
    ctx.warn(ImportWarningKind.missingIcons, detail: awsLibrary, cellId: c.id);
  }
  final our = _iconBox(
    box.x + box.w - _cornerIcon,
    box.y,
    _cornerIcon,
    _cornerIcon,
    degrees: 0,
    labelInside: false,
    labelWidth: 0,
  );
  return ShapeNode.createProps(
    hidden: hidden,
    x: our.x,
    y: our.y,
    w: our.w,
    h: our.h,
    shape: shape,
  );
}

const double _cornerIcon = 25;

double _lineWidth(RichText text, double fontSize) => text.isEmpty
    ? 0
    : const FakeTextMeasurer()
          .layout(
            TextLayoutRequest(
              text: text,
              style: TextStyleSpec(fontSize: fontSize),
              maxWidth: double.infinity,
            ),
          )
          .width;

({double x, double y, double w, double h}) _iconBox(
  double x,
  double y,
  double w,
  double h, {
  required double degrees,
  required bool labelInside,
  required double labelWidth,
}) {
  final width = labelWidth > w ? labelWidth : w;
  final height = labelInside ? h : h * (1 + _bandShare);
  final drop = Vec2(
    0,
    (height - h) / 2,
  ).rotatedRadians(degrees * 3.141592653589793 / 180);
  return (
    x: roundCoord(x + w / 2 + drop.x - width / 2),
    y: roundCoord(y + h / 2 + drop.y - height / 2),
    w: roundCoord(width),
    h: roundCoord(height),
  );
}

const double _bandShare = awsBandShare / (1 - awsBandShare);
