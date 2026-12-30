library;

import 'package:board_core/board_core.dart';

import 'drawio_aws.dart';
import 'drawio_c4.dart';
import 'drawio_context.dart';
import 'drawio_html.dart';
import 'drawio_labels.dart';
import 'drawio_model.dart';
import 'drawio_shapes.dart';
import 'drawio_style.dart';
import 'drawio_symbols.dart';
import 'drawio_visual.dart';
import 'export/drawio_looks.dart';
import 'import_warning.dart';

bool _textBelow(String id) =>
    id.startsWith('net.') || id == 'uml.actor' || id == 'c4.person';

String? ownShapeOf(PageContext ctx, DrawioStyle s) {
  final id = s[formeaShapeKey];
  return id != null && ctx.shapes.has(id) ? id : null;
}

Map<String, double> ownMeasures(String? raw) => {
  for (final pair in (raw ?? '').split(','))
    if (pair.split(':') case [final key, final value] when key.isNotEmpty)
      if (double.tryParse(value) case final v? when v.isFinite) key: v,
};

({double x, double y, double w, double h})? ownRoom(
  DrawioStyle s,
  CellBox box,
  double degrees, {
  required bool flipH,
  required bool flipV,
}) {
  final raw = s[formeaRoomKey];
  if (raw == null) return null;
  final m = ownMeasures(raw);
  final (cw, ch, w, h) = (m['cw'] ?? 0, m['ch'] ?? 0, m['w'] ?? 0, m['h'] ?? 0);
  if (cw <= 0 || ch <= 0 || w <= 0 || h <= 0) return null;
  final (sx, sy) = (box.w / cw, box.h / ch);
  final r = partOnPage(
    Rect2.fromLTWH(box.x, box.y, box.w, box.h),
    Rect2.fromLTWH((m['x'] ?? 0) * sx, (m['y'] ?? 0) * sy, w * sx, h * sy),
    degrees: degrees,
    flipH: flipH,
    flipV: flipV,
  );
  return (
    x: roundCoord(r.left),
    y: roundCoord(r.top),
    w: roundCoord(r.width),
    h: roundCoord(r.height),
  );
}

final RegExp _rule = RegExp('<hr[^>]*>', caseSensitive: false);

RichText cellText(
  PageContext ctx,
  RawCell c,
  DrawioStyle s, {
  bool sections = false,
}) {
  if (s.flag('noLabel')) return RichText.empty;
  final label = ctx.labelOf(c);
  return labelText(
    ownShapeOf(ctx, s) == null && !sections
        ? label
        : label.replaceAll(_rule, '<div>$sectionSeparator</div>'),
    html: s.flag('html'),
    onDroppedLink: (href) =>
        ctx.warn(ImportWarningKind.droppedLink, detail: href, cellId: c.id),
  );
}

VisualStyle visualOf(PageContext ctx, RawCell c, DrawioStyle s, String name) {
  final painted = name != 'text' && name != 'edgeLabel';
  return readVisualStyle(
    s,
    filled: painted,
    stroked: painted,
    unsupported: (key) =>
        ctx.warn(ImportWarningKind.unsupportedStyle, detail: key, cellId: c.id),
    fontSize: drawioShapeFontSize,
  );
}

Map<String, Object?> shapeProps(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  String name,
  CellBox box,
  NodeId id, {
  required bool hidden,
  StrokeSpec? stroke,
  Fill? fill,
  bool titled = false,
}) {
  final data = ctx.dataOf(c);
  final own = ownShapeOf(ctx, s);
  final ruled =
      own == null &&
      _isRuledBox(s, name) &&
      ctx.labelOf(c).contains(_rule) &&
      ctx.shapes.has('uml.class');
  final mapping = own != null
      ? ShapeMapping(own)
      : ruled
      ? const ShapeMapping('uml.class')
      : mapC4(c, s, name) ??
            mapSymbol(name, s) ??
            mapDrawioShape(name, rounded: s.flag('rounded'));
  var shape = mapping?.id ?? ShapeNode.defaultShape;
  if (mapping == null) {
    ctx.warn(ImportWarningKind.unknownShape, detail: name, cellId: c.id);
  } else if (mapping.approximate) {
    ctx.warn(ImportWarningKind.approximatedShape, detail: name, cellId: c.id);
  }
  if (!ctx.shapes.has(shape)) {
    if (mapping != null) {
      ctx.warn(ImportWarningKind.unknownShape, detail: name, cellId: c.id);
    }
    shape = ShapeNode.defaultShape;
  }
  final mapped = shape == mapping?.id;

  var text = titled ? RichText.empty : cellText(ctx, c, s, sections: ruled);
  if (text.isEmpty && mapping == null) {
    final icon = awsIconOf(name, s);
    if (icon != null) text = RichText.plain(awsWords(icon.name));
  }
  var vis = visualOf(ctx, c, s, name).copyWith(fill: fill, stroke: stroke);
  if (name == 'waypoint') {
    final ink = vis.stroke.color;
    vis = vis.copyWith(fill: ink == null ? null : SolidFill(ink));
    final d = (s.number('size') ?? 6).clamp(1, 100) + vis.stroke.width;
    box = CellBox(box.x + (box.w - d) / 2, box.y + (box.h - d) / 2, d, d);
  }

  final cellRotation = normalizeDegrees(s.number('rotation') ?? 0);
  final turn = own != null
      ? 0
      : (directionAngle(s['direction']) + (mapping?.turn ?? 0)) % 360;
  final art = own == null && mapped ? symbolArt[shape] : null;
  final flipV = s.flag('flipV') != (mapped && (mapping?.upsideDown ?? false));
  final nameless = mapping == null && awsIconOf(name, s) != null;
  if (!text.isEmpty && own == null && !ruled && !nameless) {
    final outside = labelOutside(s);
    final under =
        (outside ? labelUnder(s) : shape == 'c4.person') &&
        (art != null || _textBelow(shape));
    if (outside && !under ||
        !outside && art != null ||
        under && art == null && wordWidth(text, vis.textStyle) > box.w ||
        turn != 0 && mapped ||
        under && flipV ||
        s.number('horizontal') == 0 ||
        name != 'text' && !under && !isAwsFrame(name) && labelPushed(s, vis)) {
      ctx.attach(
        id,
        labelProps(s, vis, text, box, rotation: cellRotation, hidden: hidden),
      );
      text = RichText.empty;
    }
  }
  if (name == 'text' && own == null && cellRotation == 0) {
    final i = labelInsets(s);
    box = roomForText(
      CellBox(
        box.x + i.left - vis.padding,
        box.y + i.top - vis.padding,
        _atLeast0(box.w - i.left - i.right + 2 * vis.padding),
        _atLeast0(box.h - i.top - i.bottom + 2 * vis.padding),
      ),
      text,
      vis,
      wraps: s['whiteSpace'] == 'wrap',
    );
  }

  var rotation = cellRotation;
  var (w, h) = (box.w, box.h);
  if (turn != 0 && mapped) {
    rotation = normalizeDegrees(rotation + turn);
    if (turn % 180 == 90) (w, h) = (h, w);
  }
  var x = box.x + (box.w - w) / 2, y = box.y + (box.h - h) / 2;
  final flipH = s.flag('flipH');
  var terminals = const <Vec2>[];
  if (art != null && w > 0 && h > 0) {
    final scale = w / art.w < h / art.h ? w / art.w : h / art.h;
    var nodeW = art.nodeW * scale;
    final nodeH = art.nodeH * scale;
    if (s['whiteSpace'] != 'wrap') {
      final line = textSize(text, vis.textStyle).w + 2 * vis.padding;
      if (line > nodeW) nodeW = line;
    }
    final side = (nodeW - art.nodeW * scale) / 2;
    final aside = Vec2(
      0,
      ((art.y + art.h / 2) * scale - nodeH / 2) * (flipV ? -1 : 1),
    ).rotatedRadians(rotation * 3.141592653589793 / 180);
    x = x + w / 2 - aside.x - nodeW / 2;
    y = y + h / 2 - aside.y - nodeH / 2;
    (w, h) = (nodeW, nodeH);
    terminals = [
      for (final t in art.terminals) Vec2(t.x * scale + side, t.y * scale),
    ];
  }
  final room = own == null
      ? null
      : ownRoom(s, box, cellRotation, flipH: flipH, flipV: flipV);
  if (room != null) (:x, :y, :w, :h) = room;
  (x, y) = (roundCoord(x), roundCoord(y));
  (w, h) = (roundCoord(w), roundCoord(h));

  ctx.placed[c.id] = Placed(
    node: id,
    drawioToPage: Affine2.forBox(
      x: box.x,
      y: box.y,
      w: box.w,
      h: box.h,
      rotationDegrees: cellRotation,
      flipH: flipH,
      flipV: s.flag('flipV'),
    ),
    drawioW: box.w,
    drawioH: box.h,
    ourToPage: Affine2.forBox(
      x: x,
      y: y,
      w: w,
      h: h,
      rotationDegrees: rotation,
      flipH: flipH,
      flipV: flipV,
    ),
    ourW: w,
    ourH: h,
    bindable: true,
    flipH: flipH,
    flipV: s.flag('flipV'),
    direction: directionAngle(s['direction']),
    anchorsTurn: s.flag('anchorPointDirection', fallback: true),
    terminals: terminals,
    aside: art != null,
    outline: own != null
        ? CellOutline.box
        : switch (s['perimeter']) {
            'ellipsePerimeter' => CellOutline.ellipse,
            'rhombusPerimeter' => CellOutline.rhombus,
            null when s.hasName('ellipse') || s.hasName('doubleEllipse') =>
              CellOutline.ellipse,
            null when s.hasName('rhombus') => CellOutline.rhombus,
            _ => CellOutline.box,
          },
    follows: const {
      'orthogonalPerimeter',
      'lifelinePerimeter',
    }.contains(s['perimeter']),
  );

  return ShapeNode.createProps(
    hidden: hidden,
    locked: s.flag('locked'),
    link: ctx.linkOf(c),
    data: data,
    x: x,
    y: y,
    w: w,
    h: h,
    rotation: rotation,
    flipH: flipH,
    flipV: flipV,
    opacity: vis.opacity,
    shape: shape,
    params: own == null
        ? _measuresOf(s, shape, box)
        : ownMeasures(s[formeaParamsKey]),
    fill: vis.fill,
    stroke: vis.stroke,
    shadow: vis.shadow && vis.fill is SolidFill,
    text: text,
    textStyle: own != null
        ? vis.textStyle
        : vis.textStyle.copyWith(
            fontSize: fittingFontSize(
              shape,
              text,
              vis.textStyle,
              w,
              vis.padding,
            ),
          ),
    textAlign: ruled ? HAlign.left : vis.align,
    textVAlign: ruled || art != null ? VAlign.top : vis.vAlign,
    textPadding: isAwsFrame(name) ? awsFramePadding : vis.padding,
  );
}

double _atLeast0(double v) => v < 0 ? 0 : v;

bool _isRuledBox(DrawioStyle s, String name) =>
    (name == 'rectangle' || name == 'rect') &&
    s['overflow'] == 'fill' &&
    s.flag('html');

Map<String, double>? _measuresOf(DrawioStyle s, String shape, CellBox box) {
  if (shape == 'net.zone') {
    if (!s.flag('rounded')) return const {'r': 0};
    return {'r': roundCoord(_cornerOf(s, box))};
  }
  if (shape != 'basic.roundRect') return null;
  final side = box.w < box.h ? box.w : box.h;
  if (side <= 0) return null;
  final share = (_cornerOf(s, box) / side).clamp(0.0, 0.5);
  return {'r': (share * 1000).roundToDouble() / 1000};
}

double _cornerOf(DrawioStyle s, CellBox box) {
  final size = s.number('arcSize');
  if (s.flag('absoluteArcSize')) return (size ?? drawioEdgeArcSize) / 2;
  final side = box.w < box.h ? box.w : box.h;
  return side * (size ?? 15).clamp(0, 50) / 100;
}

Map<String, Object?> lineProps(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  CellBox box,
  NodeId id, {
  required bool hidden,
}) {
  final vertical = s['direction'] == 'south' || s['direction'] == 'north';
  final center = Vec2(box.x + box.w / 2, box.y + box.h / 2);
  final half = vertical ? Vec2(0, box.h / 2) : Vec2(box.w / 2, 0);
  final turn = (s.number('rotation') ?? 0) * 3.141592653589793 / 180;
  final a = center - half.rotatedRadians(turn);
  final b = center + half.rotatedRadians(turn);
  final vis = visualOf(ctx, c, s, 'line');
  ctx.placed[c.id] = Placed(
    node: id,
    drawioToPage: Affine2.forBox(x: box.x, y: box.y, w: box.w, h: box.h),
    drawioW: box.w,
    drawioH: box.h,
    ourToPage: Affine2.identity,
    ourW: 0,
    ourH: 0,
    bindable: false,
  );
  return ConnectorNode.createProps(
    hidden: hidden,
    locked: s.flag('locked'),
    link: ctx.linkOf(c),
    data: ctx.dataOf(c),
    from: FreeEndpoint(_round(a)),
    to: FreeEndpoint(_round(b)),
    endMarker: Marker.none,
    stroke: vis.stroke,
    text: cellText(ctx, c, s),
    textStyle: vis.textStyle,
    opacity: vis.opacity,
  );
}

Vec2 _round(Vec2 p) => Vec2(roundCoord(p.x), roundCoord(p.y));
