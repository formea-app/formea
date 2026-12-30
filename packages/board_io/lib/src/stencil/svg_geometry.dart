library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'svg_tree.dart';
import 'svg_values.dart';

const double _k = 0.5522847498307936;

PathData? shapePath(SvgElement e, Vec2 viewport) {
  final vw = viewport.x, vh = viewport.y;
  final diag = Vec2(vw, vh).length / 1.4142135623730951;
  double len(String key, double of, [double fallback = 0]) =>
      parseLength(e[key], percentOf: of) ?? fallback;
  switch (e.name) {
    case 'path':
      final d = e['d'];
      if (d == null) return null;
      final p = PathData.parseSvg(d);
      return p.isEmpty ? null : p;
    case 'rect':
      final x = len('x', vw), y = len('y', vh);
      final w = len('width', vw), h = len('height', vh);
      if (!(w > 0) || !(h > 0)) return null;
      var rx = parseLength(e['rx'], percentOf: vw);
      var ry = parseLength(e['ry'], percentOf: vh);
      rx ??= ry;
      ry ??= rx;
      return roundedRectPath(x, y, w, h, rx ?? 0, ry ?? 0);
    case 'circle':
      final r = len('r', diag);
      if (!(r > 0)) return null;
      final cx = len('cx', vw), cy = len('cy', vh);
      return PathData.ellipse(Rect2.fromLTRB(cx - r, cy - r, cx + r, cy + r));
    case 'ellipse':
      var rx = parseLength(e['rx'], percentOf: vw);
      var ry = parseLength(e['ry'], percentOf: vh);
      rx ??= ry;
      ry ??= rx;
      if (rx == null || ry == null || !(rx > 0) || !(ry > 0)) return null;
      final cx = len('cx', vw), cy = len('cy', vh);
      return PathData.ellipse(
        Rect2.fromLTRB(cx - rx, cy - ry, cx + rx, cy + ry),
      );
    case 'line':
      final x1 = len('x1', vw), y1 = len('y1', vh);
      final x2 = len('x2', vw), y2 = len('y2', vh);
      return PathData.build((b) {
        b.moveTo(x1, y1);
        b.lineTo(x2, y2);
      });
    case 'polyline' || 'polygon':
      final pts = parsePoints(e['points']);
      if (pts.length < 2) return null;
      return PathData.polygon(pts, closed: e.name == 'polygon');
    default:
      return null;
  }
}

PathData roundedRectPath(
  double x,
  double y,
  double w,
  double h,
  double rx,
  double ry,
) {
  final r = Rect2.fromLTWH(x, y, w, h);
  if (!(rx > 0) || !(ry > 0)) return PathData.rect(r);
  final ax = rx > w / 2 ? w / 2 : rx;
  final ay = ry > h / 2 ? h / 2 : ry;
  final kx = ax * _k, ky = ay * _k;
  final right = x + w, bottom = y + h;
  return PathData.build((b) {
    b.moveTo(x + ax, y);
    b.lineTo(right - ax, y);
    b.cubicTo(right - ax + kx, y, right, y + ay - ky, right, y + ay);
    b.lineTo(right, bottom - ay);
    b.cubicTo(
      right,
      bottom - ay + ky,
      right - ax + kx,
      bottom,
      right - ax,
      bottom,
    );
    b.lineTo(x + ax, bottom);
    b.cubicTo(x + ax - kx, bottom, x, bottom - ay + ky, x, bottom - ay);
    b.lineTo(x, y + ay);
    b.cubicTo(x, y + ay - ky, x + ax - kx, y, x + ax, y);
    b.close();
  });
}

PathData clipPathToRect(PathData path, Rect2 clip, double tolerance) {
  final polys = path.flatten(tolerance: tolerance);
  return PathData.build((b) {
    for (final poly in polys) {
      var pts = poly.points;
      pts = _clipEdge(
        pts,
        (p) => p.x >= clip.left,
        (a, c) => _atX(a, c, clip.left),
      );
      pts = _clipEdge(
        pts,
        (p) => p.x <= clip.right,
        (a, c) => _atX(a, c, clip.right),
      );
      pts = _clipEdge(
        pts,
        (p) => p.y >= clip.top,
        (a, c) => _atY(a, c, clip.top),
      );
      pts = _clipEdge(
        pts,
        (p) => p.y <= clip.bottom,
        (a, c) => _atY(a, c, clip.bottom),
      );
      if (pts.length < 3) continue;
      b.moveTo(pts.first.x, pts.first.y);
      for (var i = 1; i < pts.length; i++) {
        b.lineTo(pts[i].x, pts[i].y);
      }
      b.close();
    }
  });
}

List<Vec2> _clipEdge(
  List<Vec2> pts,
  bool Function(Vec2 p) inside,
  Vec2 Function(Vec2 a, Vec2 b) cross,
) {
  if (pts.isEmpty) return pts;
  final out = <Vec2>[];
  var prev = pts.last;
  var prevIn = inside(prev);
  for (final p in pts) {
    final pIn = inside(p);
    if (pIn) {
      if (!prevIn) out.add(cross(prev, p));
      out.add(p);
    } else if (prevIn) {
      out.add(cross(prev, p));
    }
    prev = p;
    prevIn = pIn;
  }
  return out;
}

Vec2 _atX(Vec2 a, Vec2 b, double x) {
  final t = (x - a.x) / (b.x - a.x);
  return Vec2(x, a.y + (b.y - a.y) * t);
}

Vec2 _atY(Vec2 a, Vec2 b, double y) {
  final t = (y - a.y) / (b.y - a.y);
  return Vec2(a.x + (b.x - a.x) * t, y);
}

Rect2? rootViewBox(SvgElement root) {
  final vb = parseNumberList(root['viewBox'] ?? '');
  if (vb.length == 4 && vb[2] > 0 && vb[3] > 0 && vb.every((v) => v.isFinite)) {
    return Rect2.fromLTWH(vb[0], vb[1], vb[2], vb[3]);
  }
  final w = parseLength(root['width']);
  final h = parseLength(root['height']);
  if (w != null && h != null && w > 0 && h > 0) {
    return Rect2.fromLTWH(0, 0, w, h);
  }
  return null;
}

Affine2 viewBoxFit(List<double> vb, double w, double h) {
  final s = math.min(w / vb[2], h / vb[3]);
  return Affine2.translation(-vb[0], -vb[1])
      .then(Affine2.scale(s, s))
      .then(Affine2.translation((w - vb[2] * s) / 2, (h - vb[3] * s) / 2));
}
