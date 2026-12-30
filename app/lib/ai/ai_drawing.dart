library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'ai_fill.dart';

typedef AiStroke = ({
  List<Polyline> lines,
  ColorValue color,
  double size,
  ColorValue? fill,
});

const Map<String, ColorValue> aiStrokeColors = {
  'black': ColorValue.ink,
  'gray': ColorValue(0xFF6E6E73),
  'red': ColorValue(0xFFE5484D),
  'orange': ColorValue(0xFFF76B15),
  'yellow': ColorValue(0xFFE2B100),
  'green': ColorValue(0xFF30A46C),
  'blue': ColorValue(0xFF2F6BFF),
  'purple': ColorValue(0xFF8E4EC6),
  'pink': ColorValue(0xFFE93D82),
  'brown': ColorValue(0xFF8D5A3B),
};

const Map<String, ColorValue> aiFillColors = {
  'black': ColorValue(0xFF2B2B2E),
  'gray': ColorValue(0xFFA4A4AA),
  'white': ColorValue.white,
  'red': ColorValue(0xFFF0656A),
  'orange': ColorValue(0xFFFF9250),
  'yellow': ColorValue(0xFFFFD84D),
  'green': ColorValue(0xFF5CC48C),
  'blue': ColorValue(0xFF6E9BFF),
  'purple': ColorValue(0xFFB07FDC),
  'pink': ColorValue(0xFFF479AC),
  'brown': ColorValue(0xFFB07B57),
};

const Map<String, double> _widths = {'thin': 2.2, 'medium': 3.6, 'thick': 5.6};

const double _fillPen = 6;

const int maxAiStrokes = 60;

const int maxAiPathChars = 6000;

const int _maxPoints = 2000;

const double aiDrawingSide = 480;

List<AiStroke> parseAiStrokes(Object? data) {
  if (data is! Map<String, Object?>) return const [];
  final list = data['drawing'];
  if (list is! List<Object?>) return const [];
  final out = <AiStroke>[];
  for (final e in list) {
    if (out.length >= maxAiStrokes) break;
    if (e is! Map<String, Object?>) continue;
    final d = e['d'];
    if (d is! String || d.trim().isEmpty || d.length > maxAiPathChars) continue;
    final List<Polyline> lines;
    try {
      lines = [
        for (final p in PathData.parseSvg(d).flatten(tolerance: 1))
          if (p.points.length >= 2) _bounded(p),
      ];
    } on Object {
      continue;
    }
    if (lines.isEmpty) continue;
    out.add((
      lines: lines,
      color: aiStrokeColors[e['color']] ?? ColorValue.ink,
      size: _widths[e['width']] ?? _widths['medium']!,
      fill: aiFillColors[e['fill']],
    ));
  }
  return out;
}

Polyline _bounded(Polyline p) {
  final pts = [
    for (final v in p.points)
      Vec2(v.x.clamp(-100, 1100).toDouble(), v.y.clamp(-100, 1100).toDouble()),
    if (p.closed && p.points.isNotEmpty) p.points.first,
  ];
  if (pts.length <= _maxPoints) return Polyline(pts);
  final step = pts.length / _maxPoints;
  return Polyline([
    for (var i = 0; i < _maxPoints; i++) pts[(i * step).floor()],
    pts.last,
  ]);
}

List<NodeId> insertAiDrawing(EditorController c, List<AiStroke> strokes) {
  if (c.textEdit != null) c.commitTextEdit();
  var left = double.infinity, top = double.infinity;
  var right = -double.infinity, bottom = -double.infinity;
  for (final s in strokes) {
    for (final l in s.lines) {
      for (final v in l.points) {
        left = math.min(left, v.x);
        top = math.min(top, v.y);
        right = math.max(right, v.x);
        bottom = math.max(bottom, v.y);
      }
    }
  }
  final span = math.max(math.max(right - left, bottom - top), 1.0);
  final scale = aiDrawingSide / span;
  final w = (right - left) * scale, h = (bottom - top) * scale;
  final center = insertionSpot(c, w, h);
  final origin = Vec2(center.x - w / 2, center.y - h / 2);
  Vec2 place(Vec2 v) =>
      Vec2(origin.x + (v.x - left) * scale, origin.y + (v.y - top) * scale);

  final ops = <Op>[];
  final layer = c.ensureLayer(ops);
  final taken = <NodeId>{};
  var order = c.document.orderAtEnd(layer);
  final ids = <NodeId>[];
  void ink(List<Vec2> line, ColorValue color, double size) {
    final pts = anchorCorners(line);
    final r = Rect2.fromPoints(pts);
    final bw = math.max(r.width, 1.0), bh = math.max(r.height, 1.0);
    final x = r.center.x - bw / 2, y = r.center.y - bh / 2;
    final id = c.newId(exclude: taken);
    taken.add(id);
    ids.add(id);
    ops.add(
      CreateOp(
        id,
        NodeKind.ink,
        Props(
          InkNode.createProps(
            parent: layer,
            order: order,
            x: x,
            y: y,
            w: bw,
            h: bh,
            brush: InkBrush.marker,
            color: color,
            size: size,
            samples: [for (final p in pts) InkSample(p.x - x, p.y - y)],
          ),
        ),
      ),
    );
    order = FractionalIndex.between(order, null);
  }

  for (final s in strokes) {
    final lines = [
      for (final l in s.lines) [for (final v in l.points) place(v)],
    ];
    if (s.fill case final fill?) {
      for (final pass in fillStrokes(lines, width: _fillPen)) {
        ink(pass, fill, _fillPen);
      }
    }
    for (final pts in lines) {
      ink(pts, s.color, s.size);
    }
  }
  c.apply(ops, label: 'Create with AI');
  c.select(ids);
  return ids;
}

List<Vec2> anchorCorners(List<Vec2> line) {
  if (line.length < 2) return line;
  final out = <Vec2>[line.first];
  for (var i = 1; i < line.length; i++) {
    final a = line[i - 1], b = line[i];
    final d = b - a;
    final len = d.length;
    final steps = <double>[];
    for (var t = 1.0; t < len / 2; t *= 2) {
      steps.add(t);
    }
    for (final t in steps) {
      out.add(a + d * (t / len));
    }
    for (final t in steps.reversed) {
      out.add(b - d * (t / len));
    }
    out.add(b);
  }
  return out;
}
