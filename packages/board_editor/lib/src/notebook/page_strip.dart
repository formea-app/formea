library;

import 'package:board_core/board_core.dart';

final class StripEntry {
  const StripEntry({
    required this.pageId,
    required this.index,
    required this.frame,
  });

  final NodeId pageId;

  final int index;

  final Rect2 frame;

  Vec2 get origin => frame.topLeft;

  @override
  bool operator ==(Object other) =>
      other is StripEntry &&
      other.pageId == pageId &&
      other.index == index &&
      other.frame == frame;

  @override
  int get hashCode => Object.hash(pageId, index, frame);

  @override
  String toString() => 'StripEntry($pageId, #$index, $frame)';
}

final class PageStrip {
  PageStrip._(this.entries)
    : _byId = {for (final e in entries) e.pageId: e},
      bounds = _boundsOf(entries),
      addZone = _addZoneOf(entries);

  factory PageStrip.layout(Iterable<(NodeId, Vec2)> sizes) {
    final out = <StripEntry>[];
    var y = 0.0;
    for (final (id, size) in sizes) {
      if (!(size.x.isFinite && size.y.isFinite && size.x > 0 && size.y > 0)) {
        continue;
      }
      out.add(
        StripEntry(
          pageId: id,
          index: out.length,
          frame: Rect2.fromLTWH(-size.x / 2, y, size.x, size.y),
        ),
      );
      y += size.y + gap;
    }
    return PageStrip._(List.unmodifiable(out));
  }

  factory PageStrip.of(Document document) => PageStrip.layout([
    for (final p in document.pages)
      if (p.paperSize case final s?) (p.id, s),
  ]);

  static const double gap = 24;

  static const double addZoneHeight = 96;

  final List<StripEntry> entries;

  final Map<NodeId, StripEntry> _byId;

  final Rect2 bounds;

  final Rect2 addZone;

  Rect2 get extent => isEmpty ? Rect2.zero : bounds.union(addZone);

  bool get isEmpty => entries.isEmpty;

  int get length => entries.length;

  StripEntry? entryOf(NodeId pageId) => _byId[pageId];

  bool contains(NodeId pageId) => _byId.containsKey(pageId);

  StripEntry? entryAt(Vec2 p) {
    final e = _rowAt(p.y);
    return e != null && e.frame.contains(p) ? e : null;
  }

  StripEntry? nearest(Vec2 p) {
    if (isEmpty) return null;
    StripEntry? best;
    var bestD = double.infinity;
    final i = _indexAtOrBefore(p.y);
    for (var k = i - 1; k <= i + 1; k++) {
      if (k < 0 || k >= entries.length) continue;
      final f = entries[k].frame;
      final dx = p.x < f.left
          ? f.left - p.x
          : (p.x > f.right ? p.x - f.right : 0.0);
      final dy = p.y < f.top
          ? f.top - p.y
          : (p.y > f.bottom ? p.y - f.bottom : 0.0);
      final d = dx * dx + dy * dy;
      if (d < bestD) {
        bestD = d;
        best = entries[k];
      }
    }
    return best;
  }

  bool inAddZone(Vec2 p) => !isEmpty && addZone.contains(p);

  Vec2? offsetBetween(NodeId from, NodeId to) {
    final a = _byId[from];
    final b = _byId[to];
    if (a == null || b == null) return null;
    return b.origin - a.origin;
  }

  Iterable<StripEntry> entriesIn(Rect2 r) sync* {
    if (isEmpty) return;
    for (var i = _indexAtOrBefore(r.top); i < entries.length; i++) {
      final e = entries[i];
      if (e.frame.top > r.bottom) break;
      if (e.frame.overlaps(r)) yield e;
    }
  }

  StripEntry? _rowAt(double y) {
    if (isEmpty || y < entries.first.frame.top) return null;
    return entries[_indexAtOrBefore(y)];
  }

  int _indexAtOrBefore(double y) {
    var lo = 0, hi = entries.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (entries[mid].frame.top <= y) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  static Rect2 _boundsOf(List<StripEntry> entries) {
    if (entries.isEmpty) return Rect2.zero;
    var r = entries.first.frame;
    for (final e in entries.skip(1)) {
      r = r.union(e.frame);
    }
    return r;
  }

  static Rect2 _addZoneOf(List<StripEntry> entries) {
    if (entries.isEmpty) return Rect2.zero;
    final last = entries.last.frame;
    return Rect2.fromLTWH(
      last.left,
      last.bottom + gap,
      last.width,
      addZoneHeight,
    );
  }
}
