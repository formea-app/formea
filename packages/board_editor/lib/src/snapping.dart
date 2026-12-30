library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'overlay.dart';
import 'settings.dart';

final class SnapResult {
  const SnapResult(this.delta, [this.guides = const []]);

  final Vec2 delta;

  final List<GuideLine> guides;
}

final class ResizeSnapResult {
  const ResizeSnapResult(this.rect, [this.guides = const []]);

  final Rect2 rect;

  final List<GuideLine> guides;
}

final class SnapEngine {
  const SnapEngine({
    required this.candidates,
    required this.threshold,
    this.gridSize,
    this.settings = const EditorSettings(),
    this.sheet,
  });

  static const SnapEngine disabled = SnapEngine(candidates: [], threshold: 0);

  final List<Rect2> candidates;

  final double threshold;

  final Rect2? sheet;

  Iterable<Rect2> get _alignTargets sync* {
    yield* candidates;
    if (sheet case final s?) yield s;
  }

  final double? gridSize;

  final EditorSettings settings;

  static List<Rect2> collect(
    SceneGeometry scene,
    NodeId page,
    Rect2 visible,
    Set<NodeId> exclude, {
    required Vec2 near,
    int cap = 200,
  }) {
    final doc = scene.document;
    final frames = <Rect2>[];
    for (final id in scene.nodesInRect(page, visible)) {
      if (exclude.contains(id)) continue;
      if (doc.node(id) is ConnectorNode) continue;
      if (doc.ancestorsOf(id).any((a) => exclude.contains(a.id))) continue;
      frames.add(scene.frameOf(id));
    }
    if (frames.length > cap) {
      frames.sort(
        (a, b) => (a.center - near).lengthSquared.compareTo(
          (b.center - near).lengthSquared,
        ),
      );
      frames.removeRange(cap, frames.length);
    }
    return frames;
  }

  Vec2 snapPoint(Vec2 p) {
    final g = gridSize;
    if (g == null || g <= 0) return p;
    return Vec2(_round(p.x, g), _round(p.y, g));
  }

  static double _round(double v, double g) => (v / g).roundToDouble() * g;

  SnapResult move(Rect2 start, Vec2 delta) {
    final target = start.translate(delta);
    final g = gridSize;
    if (g != null && g > 0) {
      return SnapResult(
        delta +
            Vec2(
              _round(target.left, g) - target.left,
              _round(target.top, g) - target.top,
            ),
      );
    }
    final ox = _bestAxisOffset(target, horizontal: true);
    final oy = _bestAxisOffset(target, horizontal: false);
    final snapped = target.translate(Vec2(ox?.offset ?? 0, oy?.offset ?? 0));
    final guides = <GuideLine>[
      ..._alignmentGuides(snapped, horizontal: true),
      ..._alignmentGuides(snapped, horizontal: false),
      if (ox != null && ox.spacing)
        ..._spacingGuides(snapped, horizontal: true),
      if (oy != null && oy.spacing)
        ..._spacingGuides(snapped, horizontal: false),
    ];
    return SnapResult(delta + Vec2(ox?.offset ?? 0, oy?.offset ?? 0), guides);
  }

  ResizeSnapResult resize(Rect2 rect, {required int ax, required int ay}) {
    var l = rect.left, t = rect.top, r = rect.right, b = rect.bottom;
    final g = gridSize;
    final guides = <GuideLine>[];
    if (g != null && g > 0) {
      if (ax < 0) l = _round(l, g);
      if (ax > 0) r = _round(r, g);
      if (ay < 0) t = _round(t, g);
      if (ay > 0) b = _round(b, g);
      return ResizeSnapResult(Rect2.fromLTRB(l, t, r, b));
    }
    if (ax != 0) {
      final edge = ax < 0 ? l : r;
      final fixed = ax < 0 ? r : l;
      final best = _resizeOffset(edge, fixed, horizontal: true);
      if (best != null) {
        if (ax < 0) {
          l += best.offset;
        } else {
          r += best.offset;
        }
      }
    }
    if (ay != 0) {
      final edge = ay < 0 ? t : b;
      final fixed = ay < 0 ? b : t;
      final best = _resizeOffset(edge, fixed, horizontal: false);
      if (best != null) {
        if (ay < 0) {
          t += best.offset;
        } else {
          b += best.offset;
        }
      }
    }
    final out = Rect2.fromLTRB(l, t, r, b);
    guides
      ..addAll(_alignmentGuides(out, horizontal: true))
      ..addAll(_alignmentGuides(out, horizontal: false))
      ..addAll(_sizeGuides(out, widths: ax != 0, heights: ay != 0));
    return ResizeSnapResult(out, guides);
  }

  static List<(double, bool)> _lines(Rect2 r, {required bool horizontal}) =>
      horizontal
      ? [(r.left, false), (r.center.x, true), (r.right, false)]
      : [(r.top, false), (r.center.y, true), (r.bottom, false)];

  bool _kindOn(bool center) =>
      center ? settings.centerGuides : settings.edgeGuides;

  ({double offset, bool spacing})? _bestAxisOffset(
    Rect2 target, {
    required bool horizontal,
  }) {
    double? best;
    var spacing = false;
    final moving = _lines(target, horizontal: horizontal);
    for (final c in _alignTargets) {
      for (final (cv, cCenter) in _lines(c, horizontal: horizontal)) {
        if (!_kindOn(cCenter)) continue;
        for (final (mv, mCenter) in moving) {
          if (mCenter != cCenter) continue;
          final o = cv - mv;
          if (o.abs() <= threshold && (best == null || o.abs() < best.abs())) {
            best = o;
          }
        }
      }
    }
    if (settings.spacingGuides) {
      final start = horizontal ? target.left : target.top;
      for (final s in _spacingTargets(target, horizontal: horizontal)) {
        final o = s.start - start;
        if (o.abs() <= threshold && (best == null || o.abs() < best.abs())) {
          best = o;
          spacing = true;
        }
      }
    }
    return best == null ? null : (offset: best, spacing: spacing);
  }

  List<GuideLine> _alignmentGuides(Rect2 r, {required bool horizontal}) {
    final out = <GuideLine>[];
    for (final (mv, mCenter) in _lines(r, horizontal: horizontal)) {
      if (!_kindOn(mCenter)) continue;
      double? lo, hi;
      for (final c in _alignTargets) {
        final hit = _lines(
          c,
          horizontal: horizontal,
        ).any((l) => l.$2 == mCenter && (l.$1 - mv).abs() < 1e-6);
        if (!hit) continue;
        final a = horizontal ? c.top : c.left;
        final b = horizontal ? c.bottom : c.right;
        lo = lo == null ? a : math.min(lo, a);
        hi = hi == null ? b : math.max(hi, b);
      }
      if (lo == null || hi == null) continue;
      lo = math.min(lo, horizontal ? r.top : r.left);
      hi = math.max(hi, horizontal ? r.bottom : r.right);
      final kind = mCenter ? GuideKind.center : GuideKind.edge;
      out.add(
        horizontal
            ? GuideLine(Vec2(mv, lo), Vec2(mv, hi), kind)
            : GuideLine(Vec2(lo, mv), Vec2(hi, mv), kind),
      );
    }
    return out;
  }

  List<({double start, List<(double, double)> gaps})> _spacingTargets(
    Rect2 r, {
    required bool horizontal,
  }) {
    double lo(Rect2 x) => horizontal ? x.left : x.top;
    double hi(Rect2 x) => horizontal ? x.right : x.bottom;
    bool sameRow(Rect2 x) => horizontal
        ? x.top < r.bottom && x.bottom > r.top
        : x.left < r.right && x.right > r.left;
    final row = candidates.where(sameRow).toList()
      ..sort((a, b) => lo(a).compareTo(lo(b)));
    final size = hi(r) - lo(r);
    final out = <({double start, List<(double, double)> gaps})>[];
    for (var i = 0; i + 1 < row.length; i++) {
      final a = row[i], b = row[i + 1];
      final gap = lo(b) - hi(a);
      if (gap <= 0) continue;
      final after = hi(b) + gap;
      out.add((start: after, gaps: [(hi(a), lo(b)), (hi(b), after)]));
      final before = lo(a) - gap - size;
      out.add((start: before, gaps: [(before + size, lo(a)), (hi(a), lo(b))]));
      if (gap >= size) {
        final mid = hi(a) + (gap - size) / 2;
        out.add((start: mid, gaps: [(hi(a), mid), (mid + size, lo(b))]));
      }
    }
    return out;
  }

  List<GuideLine> _spacingGuides(Rect2 r, {required bool horizontal}) {
    final start = horizontal ? r.left : r.top;
    for (final s in _spacingTargets(r, horizontal: horizontal)) {
      if ((s.start - start).abs() > 1e-6) continue;
      final across = horizontal ? r.center.y : r.center.x;
      return [
        for (final (a, b) in s.gaps)
          horizontal
              ? GuideLine(Vec2(a, across), Vec2(b, across), GuideKind.spacing)
              : GuideLine(Vec2(across, a), Vec2(across, b), GuideKind.spacing),
      ];
    }
    return const [];
  }

  ({double offset})? _resizeOffset(
    double edge,
    double fixed, {
    required bool horizontal,
  }) {
    double? best;
    void consider(double o) {
      if (o.abs() <= threshold && (best == null || o.abs() < best!.abs())) {
        best = o;
      }
    }

    for (final c in candidates) {
      for (final (cv, center) in _lines(c, horizontal: horizontal)) {
        if (_kindOn(center)) consider(cv - edge);
      }
      if (settings.sizeGuides) {
        final size = horizontal ? c.width : c.height;
        final dir = edge >= fixed ? 1.0 : -1.0;
        consider(fixed + dir * size - edge);
      }
    }
    return best == null ? null : (offset: best!);
  }

  List<GuideLine> _sizeGuides(
    Rect2 r, {
    required bool widths,
    required bool heights,
  }) {
    if (!settings.sizeGuides) return const [];
    final out = <GuideLine>[];
    void mark(Rect2 x, bool horizontal) {
      out.add(
        horizontal
            ? GuideLine(
                Vec2(x.left, x.top - 8),
                Vec2(x.right, x.top - 8),
                GuideKind.size,
              )
            : GuideLine(
                Vec2(x.left - 8, x.top),
                Vec2(x.left - 8, x.bottom),
                GuideKind.size,
              ),
      );
    }

    for (final horizontal in [true, false]) {
      if (horizontal ? !widths : !heights) continue;
      final size = horizontal ? r.width : r.height;
      final same = candidates.where(
        (c) => ((horizontal ? c.width : c.height) - size).abs() < 1e-6,
      );
      if (same.isEmpty) continue;
      mark(r, horizontal);
      for (final c in same) {
        mark(c, horizontal);
      }
    }
    return out;
  }
}
