import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'hershey_script.dart';

typedef _Glyph = ({int left, int right, List<List<Vec2>> strokes});

final List<_Glyph> _glyphs = () {
  final out = <_Glyph>[];
  for (final line in hersheyScriptSimplex.split('\n')) {
    if (line.trim().isEmpty) continue;
    final d = line.substring(8);
    int v(int i) => d.codeUnitAt(i) - 82;
    final strokes = <List<Vec2>>[[]];
    for (var i = 2; i + 1 < d.length; i += 2) {
      if (d[i] == ' ' && d[i + 1] == 'R') {
        strokes.add([]);
        continue;
      }
      strokes.last.add(Vec2(v(i).toDouble(), v(i + 1).toDouble()));
    }
    out.add((
      left: v(0),
      right: v(1),
      strokes: [
        for (final s in strokes)
          if (s.isNotEmpty) s,
      ],
    ));
  }
  return out;
}();

const Map<String, (String, String)> _accents = {
  'á': ('a', 'acute'),
  'é': ('e', 'acute'),
  'í': ('i', 'acute'),
  'ó': ('o', 'acute'),
  'ú': ('u', 'acute'),
  'ñ': ('n', 'tilde'),
  'Á': ('A', 'acute'),
  'É': ('E', 'acute'),
  'à': ('a', 'grave'),
  'è': ('e', 'grave'),
  'ì': ('i', 'grave'),
  'ò': ('o', 'grave'),
  'ù': ('u', 'grave'),
  'À': ('A', 'grave'),
  'È': ('E', 'grave'),
  'â': ('a', 'circumflex'),
  'ê': ('e', 'circumflex'),
  'î': ('i', 'circumflex'),
  'ô': ('o', 'circumflex'),
  'û': ('u', 'circumflex'),
  'ä': ('a', 'dots'),
  'ë': ('e', 'dots'),
  'ï': ('i', 'dots'),
  'ö': ('o', 'dots'),
  'ü': ('u', 'dots'),
  'Ä': ('A', 'dots'),
  'Ö': ('O', 'dots'),
  'Ü': ('U', 'dots'),
  'ã': ('a', 'tilde'),
  'õ': ('o', 'tilde'),
  'ç': ('c', 'cedilla'),
  '’': ("'", ''),
};

typedef HandStroke = ({List<Vec2> points, List<double> pressure});

final class Handwriting {
  Handwriting({int seed = 7}) : _r = math.Random(seed);

  final math.Random _r;

  double _wobble(double amplitude) => (_r.nextDouble() * 2 - 1) * amplitude;

  static bool canWrite(String text) => text
      .split('')
      .every((ch) => (_accents[ch]?.$1 ?? ch).codeUnitAt(0) < 128);

  static double widthOf(String text, double unit) {
    var w = 0.0;
    for (final ch in text.split('')) {
      final base = _accents[ch]?.$1 ?? ch;
      final code = base.codeUnitAt(0);
      if (code < 32 || code > 127) continue;
      final g = _glyphs[code - 32];
      w += (g.right - g.left) * unit;
    }
    return w;
  }

  ({List<HandStroke> strokes, double end}) line(
    String text, {
    required double x,
    required double baseline,
    double unit = 0.8,
  }) {
    final strokes = <List<Vec2>>[];
    var penX = x;
    final phase = _r.nextDouble() * math.pi * 2;
    final drift = 0.6 + _r.nextDouble() * 0.6;
    double baseAt(double px) =>
        baseline + drift * unit * math.sin(phase + (px - x) / 90);
    var joinable = false;
    for (final ch in text.split('')) {
      if (ch == ' ') {
        penX += (10 + _wobble(1.5)) * unit;
        joinable = false;
        continue;
      }
      final accent = _accents[ch];
      final base = accent?.$1 ?? ch;
      final code = base.codeUnitAt(0);
      if (code < 32 || code > 127) continue;
      final g = _glyphs[code - 32];
      final scale = unit * (1 + _wobble(0.04));
      final dy = _wobble(0.35) * unit;
      final ox = penX - g.left * scale;
      final b = baseAt(penX) + dy;
      Vec2 place(Vec2 p) => Vec2(ox + p.x * scale, b + (p.y - 9) * scale);
      for (var i = 0; i < g.strokes.length; i++) {
        final pts = [for (final p in g.strokes[i]) place(p)];
        final box = Rect2.fromPoints(g.strokes[i]);
        if (box.width <= 2.5 && box.height <= 2.5) {
          final c = place(box.center);
          strokes.add([c, c + Vec2(0.5 * scale, 0.3 * scale)]);
          continue;
        }
        final last = strokes.isEmpty ? null : strokes.last.last;
        final gap = last == null ? double.infinity : (pts.first - last).length;
        if ((i == 0 && joinable && gap < 3.2 * unit) ||
            (i > 0 && gap < 0.5 * unit)) {
          strokes.last.addAll(pts.skip(1));
        } else {
          strokes.add(pts);
        }
      }
      if (accent != null && accent.$2.isNotEmpty) {
        final cx = ox + ((g.left + g.right) / 2 + 1) * scale;
        final top = b - 11 * scale;
        if (accent.$2 == 'dots') {
          strokes.add([Vec2(cx + 2.4 * scale, top - 1.8 * scale)]);
        }
        strokes.add(switch (accent.$2) {
          'dots' => [Vec2(cx - 1.4 * scale, top - 1.6 * scale)],
          'grave' => [
            Vec2(cx - 1.6 * scale, top - 4 * scale),
            Vec2(cx + 1.6 * scale, top),
          ],
          'circumflex' => [
            Vec2(cx - 2 * scale, top),
            Vec2(cx + 0.8 * scale, top - 3.4 * scale),
            Vec2(cx + 3 * scale, top),
          ],
          'cedilla' => [
            Vec2(cx, b + 0.4 * scale),
            Vec2(cx + 1.6 * scale, b + 2.4 * scale),
            Vec2(cx - 1.2 * scale, b + 4.4 * scale),
          ],
          'acute' => [
            Vec2(cx - 1.2 * scale, top),
            Vec2(cx + 2.6 * scale, top - 4 * scale),
          ],
          _ => [
            for (var k = 0; k <= 6; k++)
              Vec2(
                cx + (k - 3) * 1.2 * scale,
                top - 1.5 * scale - 1.3 * scale * math.sin(k / 6 * 2 * math.pi),
              ),
          ],
        });
      }
      penX += (g.right - g.left) * scale + _wobble(0.6) * unit;
      joinable = RegExp(r'[a-zA-Z]').hasMatch(base);
    }
    return (
      strokes: [for (final s in strokes) _naturalize(s, unit)],
      end: penX,
    );
  }

  HandStroke freehand(List<Vec2> points, {double wobble = 0.6}) =>
      _naturalize(points, wobble);

  HandStroke _naturalize(List<Vec2> pts, double unit) {
    if (pts.length == 1) {
      return (
        points: [pts.first, pts.first + Vec2(unit * 0.6, unit * 0.4)],
        pressure: const [0.7, 0.7],
      );
    }
    bool cusp(int i) {
      if (i <= 0 || i >= pts.length - 1) return false;
      final a = pts[i] - pts[i - 1], b = pts[i + 1] - pts[i];
      final la = a.length, lb = b.length;
      if (la < 1e-6 || lb < 1e-6) return true;
      return (a.x * b.x + a.y * b.y) / (la * lb) < 0.2;
    }

    final dense = <Vec2>[];
    for (var i = 0; i < pts.length - 1; i++) {
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p0 = i == 0 || cusp(i) ? p1 : pts[i - 1];
      final p3 = i + 2 >= pts.length || cusp(i + 1) ? p2 : pts[i + 2];
      final n = math.max(2, ((p2 - p1).length / (1.2 * unit)).ceil());
      for (var k = 0; k < n; k++) {
        final t = k / n;
        final t2 = t * t, t3 = t2 * t;
        dense.add(
          (p1 * 2 +
                  (p2 - p0) * t +
                  (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 +
                  (p1 * 3 - p0 - p2 * 3 + p3) * t3) *
              0.5,
        );
      }
    }
    dense.add(pts.last);
    final fx = _r.nextDouble() * 6, fy = _r.nextDouble() * 6;
    final amp = 0.18 * unit;
    final points = <Vec2>[];
    final pressure = <double>[];
    for (var i = 0; i < dense.length; i++) {
      final t = dense.length == 1 ? 0.0 : i / (dense.length - 1);
      points.add(
        dense[i] +
            Vec2(amp * math.sin(fx + i * 0.31), amp * math.sin(fy + i * 0.27)),
      );
      final down = i == 0
          ? 0.0
          : (dense[i].y - dense[i - 1].y) /
                math.max(1e-6, (dense[i] - dense[i - 1]).length);
      final ends = math.min(1.0, math.min(t, 1 - t) * 6 + 0.35);
      pressure.add(((0.62 + 0.25 * down) * ends).clamp(0.25, 1.0));
    }
    return (points: points, pressure: pressure);
  }
}

void addInk(
  EditorController c,
  List<HandStroke> strokes, {
  double size = 2.2,
  ColorValue color = ColorValue.ink,
  InkBrush brush = InkBrush.pen,
  double opacity = 1,
}) {
  final ops = <Op>[];
  final layer = c.ensureLayer(ops);
  var order = c.document.orderAtEnd(layer);
  final taken = <NodeId>{};
  for (final s in strokes) {
    final r = Rect2.fromPoints(s.points).inflate(math.max(size / 2, 2.5));
    final id = c.newId(exclude: taken);
    taken.add(id);
    ops.add(
      CreateOp(
        id,
        NodeKind.ink,
        Props(
          InkNode.createProps(
            parent: layer,
            order: order,
            x: r.left,
            y: r.top,
            w: r.width,
            h: r.height,
            brush: brush,
            size: size,
            color: color,
            opacity: opacity,
            samples: [
              for (var i = 0; i < s.points.length; i++)
                InkSample(
                  s.points[i].x - r.left,
                  s.points[i].y - r.top,
                  pressure: s.pressure[i],
                ),
            ],
          ),
        ),
      ),
    );
    order = FractionalIndex.between(order, null);
  }
  c.apply(ops, label: 'Draw');
}
