library;

import 'package:board_core/board_core.dart';

import 'drawio_context.dart';
import 'drawio_style.dart';
import 'drawio_visual.dart';

typedef LabelInsets = ({double left, double top, double right, double bottom});

LabelInsets labelInsets(DrawioStyle s) {
  final all = s.number('spacing') ?? drawioSpacing;
  double side(String name) => all + (s.number('spacing$name') ?? 0);
  return (
    left: side('Left'),
    top: side('Top'),
    right: side('Right'),
    bottom: side('Bottom'),
  );
}

bool labelOutside(DrawioStyle s) =>
    const {'left', 'right'}.contains(s['labelPosition']) ||
    const {'top', 'bottom'}.contains(s['verticalLabelPosition']);

bool labelUnder(DrawioStyle s) =>
    s['verticalLabelPosition'] == 'bottom' &&
    !const {'left', 'right'}.contains(s['labelPosition']);

const double _farInset = 12;

bool labelPushed(DrawioStyle s, VisualStyle vis) {
  final i = labelInsets(s);
  final across = switch (vis.align) {
    HAlign.left => i.left - vis.padding,
    HAlign.right => i.right - vis.padding,
    _ => (i.left - i.right).abs() / 2,
  };
  final down = switch (vis.vAlign) {
    VAlign.top => i.top - vis.padding,
    VAlign.bottom => i.bottom - vis.padding,
    VAlign.middle => (i.top - i.bottom).abs() / 2,
  };
  return across.abs() > _farInset || down.abs() > _farInset;
}

({double w, double h}) textSize(
  RichText text,
  TextStyleSpec style, {
  double maxWidth = double.infinity,
}) {
  if (text.isEmpty) return (w: 0, h: 0);
  final r = const FakeTextMeasurer().layout(
    TextLayoutRequest(text: text, style: style, maxWidth: maxWidth),
  );
  return (w: r.width, h: r.height);
}

CellBox roomForText(
  CellBox box,
  RichText text,
  VisualStyle vis, {
  required bool wraps,
}) {
  final line = wraps && box.w > 0
      ? _max(box.w, wordWidth(text, vis.textStyle) + 2 * vis.padding)
      : double.infinity;
  final need = textSize(text, vis.textStyle, maxWidth: line);
  final w = line.isFinite
      ? line
      : _max(box.w, _max(need.w, wordWidth(text, vis.textStyle)));
  final h = need.h <= box.h ? box.h : need.h;
  final x = switch (vis.align) {
    HAlign.right => box.x + box.w - w,
    HAlign.center => box.x + (box.w - w) / 2,
    _ => box.x,
  };
  final y = switch (vis.vAlign) {
    VAlign.top => box.y,
    VAlign.bottom => box.y + box.h - h,
    VAlign.middle => box.y + (box.h - h) / 2,
  };
  return CellBox(roundCoord(x), roundCoord(y), roundCoord(w), roundCoord(h));
}

Map<String, Object?> labelProps(
  DrawioStyle s,
  VisualStyle vis,
  RichText text,
  CellBox box, {
  double rotation = 0,
  bool hidden = false,
}) {
  final i = labelInsets(s);
  final dx = switch (s['labelPosition']) {
    'left' => -box.w,
    'right' => box.w,
    _ => 0.0,
  };
  final dy = switch (s['verticalLabelPosition']) {
    'top' => -box.h,
    'bottom' => box.h,
    _ => 0.0,
  };
  final up = s['horizontal'] == '0';
  final centre = Vec2(box.x + dx + box.w / 2, box.y + dy + box.h / 2);
  final (w, h) = up ? (box.h, box.w) : (box.w, box.h);
  final (left, top, right, bottom) = up
      ? (i.bottom, i.left, i.top, i.right)
      : (i.left, i.top, i.right, i.bottom);
  final wide = w - left - right, tall = h - top - bottom;
  var room = roomForText(
    CellBox(
      centre.x - w / 2 + left,
      centre.y - h / 2 + top,
      wide > 0 ? wide : 0,
      tall > 0 ? tall : 0,
    ),
    text,
    vis,
    wraps: s['whiteSpace'] == 'wrap',
  );
  final turn = normalizeDegrees(rotation + (up ? 270 : 0));
  if (turn != 0) {
    Vec2 about(Vec2 p, Vec2 pivot, double degrees) =>
        pivot + (p - pivot).rotatedRadians(degrees * 3.141592653589793 / 180);
    var middle = Vec2(room.x + room.w / 2, room.y + room.h / 2);
    if (up) middle = about(middle, centre, 270);
    middle = about(
      middle,
      Vec2(box.x + box.w / 2, box.y + box.h / 2),
      rotation,
    );
    room = CellBox(
      roundCoord(middle.x - room.w / 2),
      roundCoord(middle.y - room.h / 2),
      room.w,
      room.h,
    );
  }
  final behind = parseDrawioColor(s['labelBackgroundColor']);
  return ShapeNode.createProps(
    hidden: hidden,
    x: room.x,
    y: room.y,
    w: room.w,
    h: room.h,
    rotation: turn,
    opacity: vis.opacity,
    shape: 'basic.text',
    fill: behind.kind == ColorKind.value ? SolidFill(behind.color!) : Fill.none,
    stroke: StrokeSpec.none,
    text: text,
    textStyle: vis.textStyle,
    textAlign: vis.align,
    textVAlign: vis.vAlign,
    textPadding: 0,
  );
}

double _max(double a, double b) => a > b ? a : b;

int _longestWord(RichText text) {
  var longest = 0;
  for (final word in text.plainText.split(RegExp(r'\s+'))) {
    if (word.length > longest) longest = word.length;
  }
  return longest;
}

double wordWidth(RichText text, TextStyleSpec style) {
  final longest = _longestWord(text);
  return longest > _longWord || longest == 0
      ? 0
      : longest * _wideLetter * style.fontSize;
}

const Map<String, double> _textShare = {
  'basic.diamond': 0.5,
  'flow.decision': 0.5,
  'basic.ellipse': 0.7,
  'basic.triangle': 0.5,
};

double fittingFontSize(
  String shape,
  RichText text,
  TextStyleSpec style,
  double w,
  double padding,
) {
  final share = _textShare[shape];
  if (share == null || text.isEmpty) return style.fontSize;
  final room = w * share - 2 * padding;
  final need = _longestWord(text) * _letterWidth * style.fontSize;
  if (need <= room || room <= 0) return style.fontSize;
  final size = (style.fontSize * room / need * 2).floorToDouble() / 2;
  final least = style.fontSize * _smallest;
  return size < least ? least : size;
}

const double _letterWidth = 0.58, _smallest = 0.6;

const double _wideLetter = 0.68;

const int _longWord = 30;
