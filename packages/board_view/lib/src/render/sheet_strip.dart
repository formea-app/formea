library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';

@immutable
final class SheetPlacement {
  const SheetPlacement(this.pageId, this.paper);

  final NodeId pageId;

  final Rect2 paper;

  Vec2 get offset => paper.topLeft;

  @override
  bool operator ==(Object other) =>
      other is SheetPlacement && other.pageId == pageId && other.paper == paper;

  @override
  int get hashCode => Object.hash(pageId, paper);
}

@immutable
final class SheetStrip {
  SheetStrip({
    required this.current,
    required List<SheetPlacement> sheets,
    required this.addZone,
  }) : sheets = List.unmodifiable(sheets);

  static SheetStrip? of(EditorController c) {
    final strip = c.strip;
    if (strip == null) return null;
    final origin = strip.entryOf(c.pageId)!.origin;
    return SheetStrip(
      current: c.pageId,
      sheets: [
        for (final e in strip.entries)
          SheetPlacement(e.pageId, e.frame.translate(-origin)),
      ],
      addZone: strip.addZone.translate(-origin),
    );
  }

  final NodeId current;

  final List<SheetPlacement> sheets;

  final Rect2 addZone;

  Rect2 get currentPaper {
    for (final s in sheets) {
      if (s.pageId == current) return s.paper;
    }
    return Rect2.zero;
  }

  Iterable<SheetPlacement> visibleIn(Rect2 r) sync* {
    var lo = 0, hi = sheets.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (sheets[mid].paper.top <= r.top) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    for (var i = lo; i < sheets.length; i++) {
      final s = sheets[i];
      if (s.paper.top > r.bottom) break;
      if (s.paper.overlaps(r)) yield s;
    }
  }
}
