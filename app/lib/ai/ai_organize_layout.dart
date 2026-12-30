library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';

typedef PaperRuling = ({double origin, double pitch});

PaperRuling? paperRuling(PageNode page) {
  final paper = page.paperRect;
  if (paper == null || page.paperAsset != null) return null;
  final template = PaperTemplates.resolve(page.paper);
  if (template == null) return null;
  final ys = <double>{};
  for (final detail in template.build(
    PaperContext(paper.width, paper.height),
  )) {
    Vec2? at;
    for (final cmd in detail.path.commands) {
      switch (cmd) {
        case MoveTo(:final p):
          at = p;
        case LineTo(:final p):
          if (at != null &&
              (p.y - at.y).abs() < 0.01 &&
              (p.x - at.x).abs() >= paper.width * 0.5) {
            ys.add((p.y * 100).roundToDouble() / 100);
          }
          at = p;
        default:
          at = null;
      }
    }
  }
  if (ys.length < 4) return null;
  final sorted = ys.toList()..sort();
  final counts = <double, int>{};
  for (var i = 1; i < sorted.length; i++) {
    final d = ((sorted[i] - sorted[i - 1]) * 10).roundToDouble() / 10;
    if (d > 0) counts[d] = (counts[d] ?? 0) + 1;
  }
  if (counts.isEmpty) return null;
  final best = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
  if (best.key < 12 || best.value < 3) return null;
  return (origin: paper.top + sorted.first, pitch: best.key);
}

final class FlowItem {
  const FlowItem({
    required this.width,
    required this.height,
    this.title = false,
    this.section = false,
    this.phase,
  });

  final double width, height;

  final bool title;

  final bool section;

  final double? phase;
}

typedef FlowPlace = ({int sheet, Vec2 topLeft});

const double flowGap = 12, flowSectionGap = 26, flowUnderTitle = 6;

final class _Row {
  _Row(this.gapBefore);
  final double gapBefore;
  final List<int> items = [];
  double width = 0;
  bool title = false;
}

List<FlowPlace> flowLayout(
  List<FlowItem> items,
  Rect2 area, {
  PaperRuling? ruling,
  bool paged = true,
}) {
  final rows = <_Row>[];
  for (var i = 0; i < items.length; i++) {
    final it = items[i];
    final last = rows.isEmpty ? null : rows.last;
    final fits =
        last != null &&
        !last.title &&
        !it.title &&
        !it.section &&
        last.width + flowGap + it.width <= area.width + 0.01;
    if (fits) {
      last.items.add(i);
      last.width += flowGap + it.width;
      continue;
    }
    final row = _Row(
      last == null
          ? 0
          : it.section
          ? (ruling == null ? flowSectionGap : ruling.pitch / 2)
          : last.title
          ? (ruling == null ? flowUnderTitle : 0)
          : (ruling == null ? flowGap : 2),
    )..title = it.title;
    row.items.add(i);
    row.width = it.width;
    rows.add(row);
  }

  double onRule(double y) {
    if (ruling == null) return y;
    final k = ((y - ruling.origin) / ruling.pitch - 1e-6).ceil();
    return ruling.origin + k * ruling.pitch;
  }

  (List<double>, double) stack(_Row row, double y) {
    final top = onRule(y);
    final tops = <double>[];
    var bottom = top;
    for (final i in row.items) {
      final it = items[i];
      final t =
          top +
          (ruling == null
              ? 0
              : it.title
              ? (-it.height) % ruling.pitch
              : it.phase ?? 0);
      tops.add(t);
      bottom = math.max(bottom, t + it.height);
    }
    return (tops, bottom);
  }

  final out = List<FlowPlace?>.filled(items.length, null);
  var sheet = 0;
  var y = area.top;
  var fresh = true;
  for (var r = 0; r < rows.length; r++) {
    final row = rows[r];
    var (tops, bottom) = stack(row, fresh ? y : y + row.gapBefore);
    if (paged && !fresh) {
      var need = bottom;
      if (row.title && r + 1 < rows.length) {
        need = stack(rows[r + 1], bottom + rows[r + 1].gapBefore).$2;
      }
      if (need > area.bottom) {
        sheet++;
        y = area.top;
        (tops, bottom) = stack(row, y);
      }
    }
    var x = area.left;
    for (var k = 0; k < row.items.length; k++) {
      final it = items[row.items[k]];
      final left = it.width > area.width
          ? area.left - (it.width - area.width) / 2
          : x;
      out[row.items[k]] = (sheet: sheet, topLeft: Vec2(left, tops[k]));
      x += it.width + flowGap;
    }
    y = bottom;
    fresh = false;
  }
  return [for (final p in out) p!];
}
