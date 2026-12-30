library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';

import 'document_find.dart';

class FindMarks extends StatelessWidget {
  const FindMarks({super.key, required this.controller, required this.find});

  final EditorController controller;

  final DocumentFind find;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: find,
    builder: (context, _) => find.isOpen && find.hasQuery
        ? IgnorePointer(
            child: EditorBuilder(
              controller: controller,
              flags:
                  EditorChange.camera |
                  EditorChange.page |
                  EditorChange.document,
              builder: (context, c, _) => CustomPaint(
                size: Size.infinite,
                painter: _MarksPainter(
                  marksInSight(c, find),
                  BoardTheme.canvas.accent,
                ),
              ),
            ),
          )
        : const SizedBox.shrink(),
  );
}

List<FindMark> marksInSight(EditorController c, DocumentFind find) {
  final camera = c.camera;
  final view = c.visibleRect;
  final strip = c.strip;
  return [
    for (final (page, offset) in [
      if (strip == null)
        (c.pageId, Vec2.zero)
      else
        for (final e in strip.entries)
          if (c.stripOffsetOf(e.pageId) case final offset?
              when Rect2.fromLTWH(
                offset.x,
                offset.y,
                e.frame.width,
                e.frame.height,
              ).overlaps(view))
            (e.pageId, offset),
    ])
      for (final m in find.marksOf(page))
        (
          isCurrent: m.isCurrent,
          quads: [
            for (final q in m.quads)
              [for (final p in q) camera.toScreen(p + offset)],
          ],
        ),
  ];
}

class _MarksPainter extends CustomPainter {
  _MarksPainter(this.marks, this.color);

  final List<FindMark> marks;
  final Color color;

  static const double _pad = 2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final others = Paint()..color = color.withValues(alpha: 0.2);
    final shown = Paint()..color = color.withValues(alpha: 0.36);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    for (final m in marks) {
      for (final q in m.quads) {
        final path = _padded(q);
        canvas.drawPath(path, m.isCurrent ? shown : others);
        if (m.isCurrent) canvas.drawPath(path, outline);
      }
    }
  }

  static Path _padded(List<Vec2> q) {
    final along = (q[1] - q[0]).normalized() * _pad;
    final down = (q[3] - q[0]).normalized() * _pad;
    final corners = [
      q[0] - along - down,
      q[1] + along - down,
      q[2] + along + down,
      q[3] - along + down,
    ];
    return Path()
      ..addPolygon([for (final p in corners) Offset(p.x, p.y)], true);
  }

  @override
  bool shouldRepaint(_MarksPainter old) => true;
}
