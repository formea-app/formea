library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../../svg/svg_markup.dart';
import '../drawio_way.dart';
import 'drawio_aws_looks.dart';

const String formeaShapeKey = 'formea';

const String formeaParamsKey = 'formeaParams';

const String formeaLabelKey = 'formeaLabel';

const String formeaInkKey = 'formeaInk';

const String formeaInkSizeKey = 'formeaInkSize';

const String formeaKeptKey = 'formeaKept';

const Map<String, String> drawioLooks = {
  'basic.rect': 'rounded=0',
  'basic.roundRect': 'rounded=1',
  'basic.ellipse': 'ellipse',
  'basic.triangle': 'triangle;direction=north;anchorPointDirection=0',
  'basic.diamond': 'rhombus',
  'basic.parallelogram': 'shape=parallelogram;perimeter=parallelogramPerimeter',
  'basic.trapezoid': 'shape=trapezoid;perimeter=trapezoidPerimeter',
  'basic.hexagon': 'shape=hexagon;perimeter=hexagonPerimeter2',
  'basic.chevron': 'shape=step;perimeter=stepPerimeter;fixedSize=1',
  'basic.cylinder': 'shape=cylinder3;boundedLbl=1',
  'basic.cloud': 'ellipse;shape=cloud',
  'basic.text': 'text',
  'note.sticky': 'rounded=0',
  'flow.process': 'rounded=0',
  'flow.decision': 'rhombus',
  'flow.terminator': 'rounded=1;arcSize=50',
  'flow.data': 'shape=parallelogram;perimeter=parallelogramPerimeter',
  'flow.document': 'shape=document;boundedLbl=1',
  'flow.predefinedProcess': 'shape=process',
  'flow.database': 'shape=cylinder3;boundedLbl=1',
  'flow.connector': 'ellipse',
  'flow.internalStorage': 'shape=internalStorage;dx=16;dy=16',
  'flow.delay': 'shape=delay',
  'flow.display': 'shape=display;size=0.16',
  'flow.card': 'shape=card',
  'flow.manualInput': 'shape=manualInput',
  'flow.storedData': 'shape=dataStorage;fixedSize=0;size=0.15',
  'flow.preparation': 'shape=hexagon;perimeter=hexagonPerimeter2',
  'flow.or': 'shape=orEllipse;perimeter=ellipsePerimeter',
  'flow.summing': 'shape=sumEllipse;perimeter=ellipsePerimeter',
  'uml.class': 'rounded=0',
  'uml.interface': 'rounded=0',
  'uml.object': 'rounded=0',
  'uml.useCase': 'ellipse',
  'uml.state': 'rounded=1',
  'uml.note': 'shape=note;size=14',
  'uml.lifeline': 'shape=umlLifeline;perimeter=lifelinePerimeter;size=40',
  'uml.frame': 'shape=umlFrame;width=95;height=26',
  'er.entity': 'rounded=0',
  'er.attribute': 'ellipse',
  'er.keyAttribute': 'ellipse',
  'er.derivedAttribute': 'ellipse',
  'er.multivaluedAttribute': 'ellipse;shape=doubleEllipse;margin=4',
  'er.relationship': 'rhombus',
  'er.weakEntity': 'shape=ext;double=1;margin=4;rounded=0',
  'er.weakRelationship': 'rhombus;double=1',
  'er.associativeEntity':
      'shape=associativeEntity;perimeter=rectanglePerimeter',
  'net.zone': 'rounded=1;absoluteArcSize=1;arcSize=20',
  'c4.system': 'rounded=1;absoluteArcSize=1;arcSize=16',
  'c4.externalSystem': 'rounded=1;absoluteArcSize=1;arcSize=16',
  'c4.container': 'rounded=1;absoluteArcSize=1;arcSize=16',
  'c4.component': 'rounded=1;absoluteArcSize=1;arcSize=16',
  'c4.database': 'shape=cylinder3;boundedLbl=1',
  'c4.boundary': 'rounded=1;absoluteArcSize=1;arcSize=16',
  'bpmn.task': 'rounded=1',
  'bpmn.pool': 'swimlane;fontStyle=0;horizontal=0;startSize=30;collapsible=0',
  'bpmn.lane': 'swimlane;fontStyle=0;horizontal=0;startSize=30;collapsible=0',
};

const Set<String> drawioTextAnywhere = {
  'basic.chevron',
  'flow.internalStorage',
};

String? drawioLookOver(String shape) =>
    shape == 'uml.actor' ? 'shape=umlActor;outlineConnect=0' : awsLook(shape);

const String formeaRoomKey = 'formeaRoom';

Map<String, String> roomStyle(ShapeNode n, Rect2 art, Rect2 text) => {
  'verticalLabelPosition': 'bottom',
  'verticalAlign': 'top',
  'labelWidth': drawioNumber(n.w),
  if (text.top - art.bottom >= 0.5)
    'spacingTop': drawioNumber(text.top - art.bottom),
  formeaRoomKey: [
    for (final (key, v) in [
      ('x', -art.left),
      ('y', -art.top),
      ('w', n.w),
      ('h', n.h),
      ('cw', art.width),
      ('ch', art.height),
    ])
      '$key:${drawioNumber(v)}',
  ].join(','),
};

Rect2 partOnPage(
  Rect2 box,
  Rect2 inner, {
  required double degrees,
  required bool flipH,
  required bool flipV,
}) {
  final aside = inner.center - Vec2(box.width / 2, box.height / 2);
  final middle =
      box.center +
      Vec2(
        flipH ? -aside.x : aside.x,
        flipV ? -aside.y : aside.y,
      ).rotatedRadians(degrees * 3.141592653589793 / 180);
  return Rect2.fromLTWH(
    middle.x - inner.width / 2,
    middle.y - inner.height / 2,
    inner.width,
    inner.height,
  );
}

Map<String, String> measureStyle(ShapeNode n) {
  final params = n.params, side = math.min(n.w, n.h);
  return switch (n.shape) {
    'basic.roundRect' => {'arcSize': drawioNumber((params['r'] ?? 0.1) * 100)},
    'net.zone' => {'arcSize': drawioNumber((params['r'] ?? 10) * 2)},
    'bpmn.pool' ||
    'bpmn.lane' => {'startSize': drawioNumber(params['band'] ?? 30)},
    'basic.chevron' => {'size': drawioNumber(math.min(n.h / 2, n.w * 0.4))},
    'flow.card' => {'size': drawioNumber(math.min(side / 4, 24))},
    'flow.manualInput' => {'size': drawioNumber(n.h / 4)},
    _ => const {},
  };
}

Map<String, String> strokeStyle(StrokeSpec s, double opacity) => {
  'strokeColor': s.isVisible ? _rgb(s.color!) : 'none',
  if (s.isVisible && s.color!.alpha != 255)
    'strokeOpacity': _percent(s.color!.opacity),
  'strokeWidth': drawioNumber(s.width),
  if (s.dash != Dash.solid) 'dashed': '1',
  ...switch (s.dash) {
    Dash.solid => const {},
    Dash.dashed => const {'dashPattern': '6 4'},
    Dash.dotted => const {'dashPattern': '1 2'},
    Dash.dashDot => const {'dashPattern': '6 3 1 3'},
  },
  if (opacity != 1) 'opacity': _percent(opacity),
};

Map<String, String> fillStyle(Fill fill) => switch (fill) {
  NoFill() => const {'fillColor': 'none'},
  SolidFill(:final color) => {
    'fillColor': _rgb(color),
    if (color.alpha != 255) 'fillOpacity': _percent(color.opacity),
  },
};

Map<String, String> fontStyle(TextStyleSpec t) {
  final bits =
      (t.bold ? 1 : 0) |
      (t.italic ? 2 : 0) |
      (t.underline ? 4 : 0) |
      (t.strike ? 8 : 0);
  return {
    'fontSize': drawioNumber(t.fontSize),
    'fontColor': _rgb(t.color),
    if (t.color.alpha != 255) 'textOpacity': _percent(t.color.opacity),
    if (bits != 0) 'fontStyle': '$bits',
    if (t.font != TextStyleSpec.defaultFont)
      'fontFamily': t.font.replaceAll(RegExp('[;=]'), ' '),
  };
}

Map<String, String> arrowStyle(Marker marker, {required bool start}) {
  final (name, filled) = switch (marker) {
    Marker.none => ('none', true),
    Marker.arrow => ('classic', true),
    Marker.arrowOpen => ('open', true),
    Marker.triangle => ('block', true),
    Marker.triangleOpen => ('block', false),
    Marker.diamond => ('diamond', true),
    Marker.diamondOpen => ('diamond', false),
    Marker.circle => ('oval', true),
    Marker.circleOpen => ('oval', false),
    Marker.bar => ('ERone', true),
    Marker.crowOne => ('ERmandOne', true),
    Marker.crowMany => ('ERmany', true),
    Marker.crowOneOrMany => ('ERoneToMany', true),
    Marker.crowZeroOrOne => ('ERzeroToOne', true),
    Marker.crowZeroOrMany => ('ERzeroToMany', true),
    Marker.slash => ('dash', true),
  };
  final end = start ? 'start' : 'end';
  return {'${end}Arrow': name, if (!filled) '${end}Fill': '0'};
}

Map<String, String> routeStyle(ConnectorNode c) => {
  ...switch (c.route) {
    RouteKind.straight => const {},
    RouteKind.elbow => const {'edgeStyle': 'orthogonalEdgeStyle'},
    RouteKind.curve => const {'curved': '1'},
  },
  if (c.corner > 0) ...{
    'rounded': '1',
    'arcSize': drawioNumber(c.corner * 2),
  } else
    'rounded': '0',
};

String labelHtml(RichText text) => [
  for (final line in _linesOf(text)) line.map(_runHtml).join(),
].join('<br>').replaceAll('<br>$sectionSeparator<br>', '<hr size="1">');

String sectionsHtml(
  ShapeNode n,
  ShapeTextLayout layout,
  List<SectionStyle> sections,
) {
  final out = StringBuffer();
  final parts = <List<List<TextRun>>>[[]];
  for (final line in _linesOf(n.text)) {
    if (line.map((r) => r.text).join().trim() == sectionSeparator) {
      parts.add([]);
    } else {
      parts.last.add(line);
    }
  }
  final box = layout.box, laid = layout.result;
  final stops = [-layout.origin.y, ...laid.ruleOffsets, n.h - layout.origin.y];
  final color = _rgb(n.stroke.color ?? n.textStyle.color);
  for (final (i, part) in parts.indexed) {
    final from = stops[i], to = stops[i + 1];
    final lines = laid.lines.where((l) => l.top >= from && l.top < to);
    final style = i < sections.length ? sections[i] : null;
    if (i > 0) {
      out.write(
        '<hr size="1" style="margin:0;border:0;'
        'border-top:${drawioNumber(n.stroke.width)}px solid $color">',
      );
    }
    final css = [
      'box-sizing:border-box',
      'height:${drawioNumber(to - from - (i > 0 ? n.stroke.width : 0))}px',
      if (lines.isNotEmpty) ...[
        'padding:${drawioNumber(lines.first.top - from)}px '
            '${drawioNumber(n.w - box.right)}px 0 ${drawioNumber(box.left)}px',
        'line-height:${drawioNumber(lines.first.height)}px',
      ],
      'text-align:${(style?.align ?? n.textAlign).id}',
      if (style?.bold ?? false) 'font-weight:bold',
      if (style?.italic ?? false) 'font-style:italic',
    ];
    out
      ..write('<div style="${css.join(';')}">')
      ..write([for (final line in part) line.map(_runHtml).join()].join('<br>'))
      ..write('</div>');
  }
  return '$out';
}

List<List<TextRun>> _linesOf(RichText text) {
  final lines = <List<TextRun>>[[]];
  for (final run in text.runs) {
    final pieces = run.text.split('\n');
    for (var i = 0; i < pieces.length; i++) {
      if (i > 0) lines.add([]);
      if (pieces[i].isNotEmpty) lines.last.add(run.withText(pieces[i]));
    }
  }
  return lines;
}

String _runHtml(TextRun r) {
  var out = xmlText(r.text).replaceAll('  ', ' &nbsp;');
  void tag(String name, [String attributes = '']) =>
      out = '<$name$attributes>$out</$name>';
  if (r.code ?? false) tag('code');
  if (r.bold ?? false) tag('b');
  if (r.italic ?? false) tag('i');
  if (r.underline ?? false) tag('u');
  if (r.strike ?? false) tag('s');
  final css = [
    if (r.color case final ColorValue c) 'color:${_rgb(c)}',
    if (r.size case final double v) 'font-size:${drawioNumber(v)}px',
  ];
  if (css.isNotEmpty) tag('span', ' style="${css.join(';')}"');
  if (r.link case final String link) tag('a', ' href="${xmlAttr(link)}"');
  return out;
}

String _rgb(ColorValue c) =>
    '#${(c.argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

String _percent(double v) => drawioNumber(v * 100);
