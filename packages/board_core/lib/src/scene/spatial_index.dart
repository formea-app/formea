library;

import 'dart:math' as math;

import '../geometry/rect2.dart';
import '../util/ids.dart';

final class SpatialIndex {
  SpatialIndex({this.cellSize = 512, this.maxCellsPerEntry = 64})
    : assert(cellSize > 0),
      assert(maxCellsPerEntry > 0);

  final double cellSize;

  final int maxCellsPerEntry;

  final Map<NodeId, _Item> _items = {};
  final Map<NodeId, _PageGrid> _pages = {};
  int _stamp = 0;

  static const int _cellLimit = 1 << 25;
  static const int _rowStride = 1 << 26;

  int get length => _items.length;

  bool contains(NodeId id) => _items.containsKey(id);

  NodeId? pageOf(NodeId id) => _items[id]?.page;

  Rect2? boundsOf(NodeId id) => _items[id]?.bounds;

  Iterable<NodeId> idsOn(NodeId page) =>
      _pages[page]?.all.map((e) => e.id) ?? const <NodeId>[];

  void insert(NodeId id, NodeId page, Rect2 bounds) {
    final range = _rangeOf(bounds);
    final existing = _items[id];
    if (existing != null) {
      if (existing.page == page && existing.sameRange(range)) {
        existing.bounds = bounds;
        return;
      }
      _unlink(existing);
    }
    final item = _Item(id, page, bounds, range);
    _items[id] = item;
    _link(item);
  }

  bool remove(NodeId id) {
    final item = _items.remove(id);
    if (item == null) return false;
    _unlink(item);
    return true;
  }

  void removePage(NodeId page) {
    final grid = _pages.remove(page);
    if (grid == null) return;
    for (final item in grid.all) {
      _items.remove(item.id);
    }
  }

  void clear() {
    _items.clear();
    _pages.clear();
  }

  List<NodeId> query(NodeId page, Rect2 rect, {bool fullyContained = false}) {
    final grid = _pages[page];
    if (grid == null) return <NodeId>[];
    final out = <NodeId>[];
    bool accept(_Item item) => fullyContained
        ? rect.containsRect(item.bounds)
        : rect.overlaps(item.bounds);

    for (final item in grid.overflow) {
      if (accept(item)) out.add(item.id);
    }
    final range = _cellRange(rect);
    if (range == null) {
      for (final item in grid.all) {
        if (!item.overflow && accept(item)) out.add(item.id);
      }
      return out;
    }
    final (x0, y0, x1, y1) = range;
    final cellCount = (x1 - x0 + 1).toDouble() * (y1 - y0 + 1).toDouble();
    if (cellCount > grid.cells.length) {
      for (final item in grid.all) {
        if (!item.overflow && accept(item)) out.add(item.id);
      }
      return out;
    }
    final stamp = ++_stamp;
    for (var cy = y0; cy <= y1; cy++) {
      for (var cx = x0; cx <= x1; cx++) {
        final cell = grid.cells[_key(cx, cy)];
        if (cell == null) continue;
        for (final item in cell) {
          if (item.stamp == stamp) continue;
          item.stamp = stamp;
          if (accept(item)) out.add(item.id);
        }
      }
    }
    return out;
  }

  (int, int, int, int)? _rangeOf(Rect2 bounds) {
    final range = _cellRange(bounds);
    if (range == null) return null;
    final (x0, y0, x1, y1) = range;
    final count = (x1 - x0 + 1) * (y1 - y0 + 1);
    return count > maxCellsPerEntry ? null : range;
  }

  (int, int, int, int)? _cellRange(Rect2 r) {
    final l = math.min(r.left, r.right);
    final rr = math.max(r.left, r.right);
    final t = math.min(r.top, r.bottom);
    final b = math.max(r.top, r.bottom);
    if (!l.isFinite || !rr.isFinite || !t.isFinite || !b.isFinite) {
      return null;
    }
    final fx0 = (l / cellSize).floorToDouble();
    final fx1 = (rr / cellSize).floorToDouble();
    final fy0 = (t / cellSize).floorToDouble();
    final fy1 = (b / cellSize).floorToDouble();
    const lim = _cellLimit;
    if (fx0 < -lim || fy0 < -lim || fx1 >= lim || fy1 >= lim) return null;
    return (fx0.toInt(), fy0.toInt(), fx1.toInt(), fy1.toInt());
  }

  static int _key(int cx, int cy) =>
      (cx + _cellLimit) * _rowStride + (cy + _cellLimit);

  void _link(_Item item) {
    final grid = _pages[item.page] ??= _PageGrid();
    grid.all.add(item);
    final range = item.range;
    if (range == null) {
      grid.overflow.add(item);
      return;
    }
    final (x0, y0, x1, y1) = range;
    for (var cy = y0; cy <= y1; cy++) {
      for (var cx = x0; cx <= x1; cx++) {
        (grid.cells[_key(cx, cy)] ??= Set<_Item>.identity()).add(item);
      }
    }
  }

  void _unlink(_Item item) {
    final grid = _pages[item.page];
    if (grid == null) return;
    grid.all.remove(item);
    final range = item.range;
    if (range == null) {
      grid.overflow.remove(item);
    } else {
      final (x0, y0, x1, y1) = range;
      for (var cy = y0; cy <= y1; cy++) {
        for (var cx = x0; cx <= x1; cx++) {
          final key = _key(cx, cy);
          final cell = grid.cells[key];
          if (cell == null) continue;
          cell.remove(item);
          if (cell.isEmpty) grid.cells.remove(key);
        }
      }
    }
    if (grid.all.isEmpty) _pages.remove(item.page);
  }
}

final class _Item {
  _Item(this.id, this.page, this.bounds, this.range);

  final NodeId id;
  final NodeId page;
  Rect2 bounds;

  final (int, int, int, int)? range;

  int stamp = 0;

  bool get overflow => range == null;

  bool sameRange((int, int, int, int)? other) => range == other;
}

final class _PageGrid {
  final Map<int, Set<_Item>> cells = {};
  final Set<_Item> overflow = Set<_Item>.identity();
  final Set<_Item> all = Set<_Item>.identity();
}
