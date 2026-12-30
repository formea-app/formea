library;

import 'dart:math' as math;

import '../geometry/affine2.dart';
import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../model/node.dart';
import '../shape/shape_def.dart';
import '../text/text_measurer.dart';
import '../values/rich_text.dart';
import '../values/text.dart';

final class ShapeTextLayout {
  ShapeTextLayout({
    required this.request,
    required this.result,
    required this.localBox,
    required this.origin,
    int turns = 0,
    this.mirrorX = false,
    this.mirrorY = false,
  }) : turns = turns % 4,
       box = textFrameBox(localBox, turns);

  final TextLayoutRequest request;

  final TextLayoutResult result;

  final int turns;

  final bool mirrorX;

  final bool mirrorY;

  final Rect2 localBox;

  final Rect2 box;

  final Vec2 origin;

  Affine2 get frame {
    final c = localBox.center;
    final turned = switch (turns) {
      1 => Affine2(0, 1, -1, 0, c.x + c.y, c.y - c.x),
      2 => Affine2(-1, 0, 0, -1, 2 * c.x, 2 * c.y),
      3 => Affine2(0, -1, 1, 0, c.x - c.y, c.y + c.x),
      _ => Affine2.identity,
    };
    if (!mirrorX && !mirrorY) return turned;
    final sx = mirrorX ? -1.0 : 1.0;
    final sy = mirrorY ? -1.0 : 1.0;
    return turned.then(Affine2(sx, 0, 0, sy, c.x - sx * c.x, c.y - sy * c.y));
  }

  bool get isPlainFrame => turns == 0 && !mirrorX && !mirrorY;

  Rect2 get contentRect {
    final lines = result.lines;
    if (lines.isEmpty) {
      return Rect2.fromLTWH(origin.x, origin.y, 0, result.height);
    }
    var l = double.infinity;
    var r = double.negativeInfinity;
    for (final line in lines) {
      if (line.x < l) l = line.x;
      if (line.x + line.width > r) r = line.x + line.width;
    }
    return Rect2.fromLTRB(
      origin.x + l,
      origin.y,
      origin.x + r,
      origin.y + result.height,
    );
  }

  Rect2 get localContentRect =>
      isPlainFrame ? contentRect : frame.applyToRect(contentRect);
}

Rect2 textFrameBox(Rect2 localBox, int turns) {
  if (turns.isEven) return localBox;
  final c = localBox.center;
  return Rect2.fromLTWH(
    c.x - localBox.height / 2,
    c.y - localBox.width / 2,
    localBox.height,
    localBox.width,
  );
}

const double shrinkFloorFontSize = 8;

Rect2 paddedTextBox(Rect2 textBox, double padding) {
  final pad = padding.isFinite && padding > 0 ? padding : 0.0;
  final c = textBox.center;
  final w = math.max(0.0, textBox.width - 2 * pad);
  final h = math.max(0.0, textBox.height - 2 * pad);
  final l = w > 0 ? textBox.left + pad : c.x;
  final t = h > 0 ? textBox.top + pad : c.y;
  return Rect2.fromLTWH(l, t, w, h);
}

ShapeTextLayout? layoutShapeText({
  required ShapeNode node,
  required ShapeDef def,
  required ShapeGeometry geometry,
  required TextMeasurer measurer,
}) {
  if (!def.hasText || node.text.isEmpty) return null;
  final localBox = paddedTextBox(geometry.textBox, node.textPadding);
  final turns = geometry.textTurns % 4;
  final box = textFrameBox(localBox, turns);
  final base = node.textStyle;

  TextLayoutRequest requestAt(double fontSize, [double? width]) =>
      _requestFor(node, def, fontSize, width ?? box.width);

  var request = requestAt(base.fontSize);
  var result = measurer.layout(request);
  if (node.textFit == TextFit.shrink && !_fits(result, box)) {
    var size = base.fontSize - 1;
    var fitted = false;
    while (size > shrinkFloorFontSize) {
      request = requestAt(size);
      result = measurer.layout(request);
      if (_fits(result, box)) {
        fitted = true;
        break;
      }
      size -= 1;
    }
    if (!fitted && base.fontSize > shrinkFloorFontSize) {
      request = requestAt(shrinkFloorFontSize);
      result = measurer.layout(request);
    }
  } else if (node.textFitMax case final max?) {
    var low = base.fontSize.floor();
    var high = math.min(max, _wholeWordSize(request, measurer)).floor();
    while (low < high) {
      final size = (low + high + 1) ~/ 2;
      final larger = requestAt(size.toDouble());
      final laidOut = measurer.layout(larger);
      if (_fits(laidOut, box)) {
        low = size;
        request = larger;
        result = laidOut;
      } else {
        high = size - 1;
      }
    }
  }
  var placed = localBox;
  if (result.cutsWord) {
    final whole = _keepWordsWhole(
      node: node,
      def: def,
      box: localBox,
      room: turns.isEven ? _wordRoom(node.w, geometry.textBox) : null,
      width: box.width,
      measurer: measurer,
    );
    if (whole != null) {
      (box: placed, :request, :result) = whole;
      final frame = textFrameBox(placed, turns);
      var size = request.style.fontSize - 1;
      while (node.textFit == TextFit.shrink &&
          size >= shrinkFloorFontSize &&
          !_fits(result, frame)) {
        request = requestAt(size, frame.width);
        result = measurer.layout(request);
        size -= 1;
      }
    }
  }
  return ShapeTextLayout(
    request: request,
    result: result,
    localBox: placed,
    turns: turns,
    mirrorX: node.flipH,
    mirrorY: node.flipV,
    origin: Vec2(
      textFrameBox(placed, turns).left,
      _top(node.textVAlign, box, result.height),
    ),
  );
}

TextLayoutRequest _requestFor(
  ShapeNode node,
  ShapeDef def,
  double fontSize,
  double width,
) => TextLayoutRequest(
  text: node.text,
  style: fontSize == node.textStyle.fontSize
      ? node.textStyle
      : node.textStyle.copyWith(fontSize: fontSize),
  align: node.textAlign,
  maxWidth: math.max(width, 1),
  sectionStyles: def.sectionStyles,
);

const double wholeWordShrink = 0.75;

const double _wordMargin = 2;

const double _wordSlack = 0.25;

({double left, double right}) _wordRoom(double w, Rect2 textBox) => (
  left: math.min(0, textBox.left) + _wordMargin,
  right: math.max(w, textBox.right) - _wordMargin,
);

({Rect2 box, TextLayoutRequest request, TextLayoutResult result})?
_keepWordsWhole({
  required ShapeNode node,
  required ShapeDef def,
  required Rect2 box,
  required ({double left, double right})? room,
  required double width,
  required TextMeasurer measurer,
}) {
  final base = node.textStyle.fontSize;
  final widest = room == null ? width : math.max(width, room.right - room.left);
  bool isWhole(double size, double width) =>
      !measurer.layout(_requestFor(node, def, size, width)).cutsWord;

  var size = base;
  if (!isWhole(base, widest)) {
    var low = 0;
    var high = ((base - _leastWholeWordSize(base)) * 2).floor();
    if (high < 1 || !isWhole(base - high / 2, widest)) return null;
    while (high - low > 1) {
      final middle = (low + high) ~/ 2;
      isWhole(base - middle / 2, widest) ? high = middle : low = middle;
    }
    size = base - high / 2;
  }
  final word = _widestWord(_requestFor(node, def, size, widest), measurer);
  var need = math.min(math.max(width, word + _wordSlack), widest);
  if (!isWhole(size, need)) need = widest;
  final request = _requestFor(node, def, size, need);
  final result = measurer.layout(request);
  if (room == null || need == width) {
    return (box: box, request: request, result: result);
  }
  final left = switch (node.textAlign) {
    HAlign.left || HAlign.justify => box.left,
    HAlign.center => box.center.x - need / 2,
    HAlign.right => box.right - need,
  }.clamp(room.left, math.max(room.left, room.right - need)).toDouble();
  return (
    box: Rect2.fromLTWH(left, box.top, need, box.height),
    request: request,
    result: result,
  );
}

double _leastWholeWordSize(double base) =>
    math.max(base * wholeWordShrink, math.min(base, shrinkFloorFontSize));

double _wholeWordSize(TextLayoutRequest request, TextMeasurer measurer) {
  final widest = _widestWord(request, measurer);
  if (widest <= 0) return double.infinity;
  return request.style.fontSize * request.maxWidth / widest;
}

double _widestWord(TextLayoutRequest request, TextMeasurer measurer) {
  final style = request.style;
  final words = measurer.layout(
    TextLayoutRequest(
      text: RichText.plain(
        request.text.plainText.replaceAllMapped(
          _wordEnd,
          (m) => '${m[0]!.trim()}\n',
        ),
      ),
      style: request.text.runs.any((r) => r.bold ?? false)
          ? style.copyWith(bold: true)
          : style,
      align: HAlign.left,
      maxWidth: _wideOpen,
    ),
  );
  return words.width;
}

final RegExp _wordEnd = RegExp(
  r'\s+|[\u2E80-\u9FFF\uAC00-\uD7AF\uF900-\uFFEF]',
);

const double _wideOpen = 1e6;

({double w, double h}) measureSizeForText({
  required ShapeNode node,
  required ShapeDef def,
  required TextMeasurer measurer,
  required ShapeGeometry Function(double w, double h) geometryAt,
  double? width,
}) {
  final w = (width != null && width.isFinite) ? math.max(0.0, width) : node.w;
  if (!def.hasText) return (w: w, h: node.h);
  if (geometryAt(w, node.h).textTurns.isOdd) return (w: w, h: node.h);

  double gap(double h) {
    final textBox = geometryAt(w, h).textBox;
    final box = paddedTextBox(textBox, node.textPadding);
    final request = _requestFor(node, def, node.textStyle.fontSize, box.width);
    final result = measurer.layout(request);
    final whole = result.cutsWord
        ? _keepWordsWhole(
            node: node,
            def: def,
            box: box,
            room: _wordRoom(w, textBox),
            width: box.width,
            measurer: measurer,
          )
        : null;
    return box.height - (whole?.result ?? result).height;
  }

  const tolerance = 1e-6;
  var h0 = math.max(0.0, node.h);
  var g0 = gap(h0);
  var best = h0;
  if (g0.abs() > tolerance) {
    var h1 = math.max(0.0, h0 - g0);
    var g1 = gap(h1);
    best = h1;
    for (var i = 0; i < 8 && g1.abs() > tolerance; i++) {
      final slope = (g1 - g0) / (h1 - h0);
      if (!slope.isFinite || slope.abs() < 1e-9) break;
      final h2 = math.max(0.0, h1 - g1 / slope);
      h0 = h1;
      g0 = g1;
      h1 = h2;
      g1 = gap(h1);
      best = h1;
    }
  }
  return (w: w, h: math.max(best, def.minHeight));
}

bool _fits(TextLayoutResult result, Rect2 box) {
  const eps = 1e-6;
  if (result.height > box.height + eps) return false;
  for (final line in result.lines) {
    if (line.width > box.width + eps) return false;
  }
  return true;
}

double _top(VAlign align, Rect2 box, double height) => switch (align) {
  VAlign.top => box.top,
  VAlign.middle => box.top + (box.height - height) / 2,
  VAlign.bottom => box.bottom - height,
};
