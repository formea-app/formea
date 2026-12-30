library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

const double barGap = 12;

const double barClearance = 4;

const double barMargin = 8;

const double _abovePreference = 16;

const double _step = 8;

List<Rect> barObstacles(EditorController c) {
  final scene = c.scene;
  final document = c.document;
  final view = c.camera.visibleRect(c.viewportSize);
  final selected = c.scene.boundsOfAll(c.selection.ids);
  final out = <Rect>[];
  void add(Rect2 r) {
    final a = c.camera.toScreen(Vec2(r.left, r.top));
    final b = c.camera.toScreen(Vec2(r.right, r.bottom));
    out.add(Rect.fromPoints(Offset(a.x, a.y), Offset(b.x, b.y)));
  }

  for (final id in scene.nodesInRect(c.pageId, view)) {
    final node = document.node(id);
    if (node is ConnectorNode) {
      for (final label in scene.labelsOf(id)) {
        add(label.plate);
      }
      continue;
    }
    final bounds = scene.boundsOf(id);
    final ground =
        (node is ShapeNode && scene.shapes.resolve(node.shape).isContainer) ||
        (selected != null &&
            !c.selection.contains(id) &&
            _holds(bounds, selected));
    if (!ground) {
      add(bounds);
    } else if (node is ShapeNode && node.text.plainText.trim().isNotEmpty) {
      final text = scene.textLayout(node)?.localContentRect;
      final box = scene.boxOf(id);
      if (text != null && box != null) add(box.toPage.applyToRect(text));
    }
  }
  return out;
}

bool _holds(Rect2 outer, Rect2 inner) =>
    outer.left <= inner.left &&
    outer.top <= inner.top &&
    outer.right >= inner.right &&
    outer.bottom >= inner.bottom;

Offset placeBar({
  required Size area,
  required Size bar,
  required Rect anchor,
  List<Rect> nodes = const [],
  List<Rect> chrome = const [],
  Offset? finger,
}) {
  final maxX = math.max(barMargin, area.width - barMargin - bar.width);
  final maxY = math.max(barMargin, area.height - barMargin - bar.height);
  final x = (anchor.center.dx - bar.width / 2).clamp(barMargin, maxX);
  final above = anchor.top - barGap - bar.height;
  final below = anchor.bottom + barGap;

  double cost(double top, double left) {
    final r = Offset(left, top) & bar;
    final apart = math.max(
      math.max(anchor.top - barGap - r.bottom, r.top - anchor.bottom - barGap),
      0.0,
    );
    final aside = math.max(
      math.max(anchor.left - barGap - r.right, r.left - anchor.right - barGap),
      0.0,
    );
    final side = r.bottom <= anchor.top ? 0.0 : _abovePreference;
    return apart + aside + (left - x).abs() / 2 + side;
  }

  final tops = <double>{
    above.clamp(barMargin, maxY),
    below.clamp(barMargin, maxY),
    (anchor.center.dy - bar.height / 2).clamp(barMargin, maxY),
    for (var y = barMargin; y < maxY; y += _step) y,
    maxY,
  }.toList()..sort((a, b) => cost(a, x).compareTo(cost(b, x)));

  final seen = _merged([
    for (final n in nodes)
      if (n.overlaps(Offset.zero & area)) n.inflate(barClearance),
  ], area);
  final hard = [
    ...chrome,
    if (finger != null) Rect.fromCircle(center: finger, radius: barGap),
  ];

  Offset? nearestFree(List<Rect> obstacles) {
    Offset? best;
    var bestCost = double.infinity;
    for (final y in tops) {
      if (cost(y, x) >= bestCost) break;
      final left = _freeLeft(
        obstacles,
        y,
        bar,
        wanted: x,
        min: barMargin,
        max: maxX,
      );
      if (left == null) continue;
      final at = cost(y, left);
      if (at < bestCost) {
        bestCost = at;
        best = Offset(left, y);
      }
    }
    return best;
  }

  final free =
      nearestFree([...hard, ...seen, anchor.inflate(barGap - 0.01)]) ??
      nearestFree([...hard, ...seen]);
  if (free != null) return free;

  var best = Offset(x, tops.first);
  var bestCover = double.infinity;
  for (final y in tops) {
    for (final left in {x, barMargin, maxX}) {
      final r = Offset(left, y) & bar;
      var cover = 0.0;
      for (final h in hard) {
        cover += 100 * _overlap(r, h);
      }
      for (final n in seen) {
        cover += _overlap(r, n);
        if (cover >= bestCover) break;
      }
      if (cover < bestCover) {
        bestCover = cover;
        best = r.topLeft;
      }
    }
  }
  return best;
}

List<Rect> _merged(List<Rect> rects, Size area) {
  if (rects.length <= 200) return rects;
  const w = 2 * _step;
  const h = _step;
  final columns = (area.width / w).ceil();
  final rows = (area.height / h).ceil();
  final taken = Uint8List(columns * rows);
  for (final r in rects) {
    final left = (r.left / w).floor().clamp(0, columns);
    final right = (r.right / w).ceil().clamp(0, columns);
    final bottom = (r.bottom / h).ceil().clamp(0, rows);
    for (var y = (r.top / h).floor().clamp(0, rows); y < bottom; y++) {
      if (right > left) {
        taken.fillRange(y * columns + left, y * columns + right, 1);
      }
    }
  }
  final out = <Rect>[];
  for (var y = 0; y < rows; y++) {
    for (var x = 0; x < columns; x++) {
      if (taken[y * columns + x] == 0) continue;
      final start = x;
      while (x < columns && taken[y * columns + x] == 1) {
        x++;
      }
      out.add(Rect.fromLTRB(start * w, y * h, x * w, (y + 1) * h));
    }
  }
  return out;
}

double _overlap(Rect a, Rect b) {
  final i = a.intersect(b);
  return i.width <= 0 || i.height <= 0 ? 0 : i.width * i.height;
}

double? _freeLeft(
  List<Rect> obstacles,
  double y,
  Size bar, {
  required double wanted,
  required double min,
  required double max,
}) {
  final taken = <(double, double)>[
    for (final o in obstacles)
      if (o.top < y + bar.height && o.bottom > y) (o.left - bar.width, o.right),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  bool inside(double x) => x >= min && x <= max;
  double? best;
  void offer(double x) {
    if (!inside(x)) return;
    if (best == null || (x - wanted).abs() < (best! - wanted).abs()) best = x;
  }

  var from = double.negativeInfinity;
  for (final (start, end) in taken) {
    if (start >= from) {
      if (wanted >= from && wanted <= start) offer(wanted);
      offer(from);
      offer(start);
    }
    from = math.max(from, end);
  }
  if (wanted >= from) offer(wanted);
  offer(from);
  return best;
}

class BarPlaceDelegate extends SingleChildLayoutDelegate {
  const BarPlaceDelegate({
    required this.anchor,
    this.nodes = const [],
    this.corner = Size.zero,
    this.finger,
  });

  final Rect anchor;

  final List<Rect> nodes;

  final Size corner;

  final Offset? finger;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        Size(
          math.max(0, constraints.maxWidth - 2 * barMargin),
          math.max(0, constraints.maxHeight - 2 * barMargin),
        ),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) => placeBar(
    area: size,
    bar: childSize,
    anchor: anchor,
    nodes: nodes,
    chrome: [
      if (!corner.isEmpty)
        Offset(size.width - corner.width, size.height - corner.height) & corner,
    ],
    finger: finger,
  );

  @override
  bool shouldRelayout(BarPlaceDelegate old) =>
      old.anchor != anchor ||
      old.corner != corner ||
      old.finger != finger ||
      !_same(old.nodes, nodes);

  static bool _same(List<Rect> a, List<Rect> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
