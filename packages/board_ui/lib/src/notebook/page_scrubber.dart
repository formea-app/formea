library;

import 'dart:async';
import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/glass.dart';

final class StripScrollPosition {
  const StripScrollPosition({required this.fraction, required this.visible});

  final double fraction;

  final double visible;

  static StripScrollPosition? of(EditorController c) {
    final strip = c.strip;
    final cur = strip?.entryOf(c.pageId);
    if (strip == null || cur == null || strip.isEmpty) return null;
    final extent = strip.extent;
    final zoom = c.camera.zoom;
    final insets = c.stripInsets;
    final room = c.viewportSize.y - insets.top - insets.bottom;
    if (room <= 0 || zoom <= 0) return null;
    final shown = room / zoom;
    final top = c.camera.origin.y + cur.origin.y + insets.top / zoom;
    final travel = extent.height - shown;
    return StripScrollPosition(
      fraction: travel <= 0
          ? 0
          : ((top - extent.top) / travel).clamp(0.0, 1.0).toDouble(),
      visible: (shown / extent.height).clamp(0.0, 1.0).toDouble(),
    );
  }

  static void moveTo(EditorController c, double fraction) {
    final strip = c.strip;
    final cur = strip?.entryOf(c.pageId);
    if (strip == null || cur == null || strip.isEmpty) return;
    final extent = strip.extent;
    final cam = c.camera;
    final insets = c.stripInsets;
    final room = c.viewportSize.y - insets.top - insets.bottom;
    if (room <= 0 || cam.zoom <= 0) return;
    final shown = room / cam.zoom;
    final travel = math.max(0.0, extent.height - shown);
    final top = extent.top + fraction.clamp(0.0, 1.0) * travel;
    c.camera = Camera(
      origin: Vec2(cam.origin.x, top - cur.origin.y - insets.top / cam.zoom),
      zoom: cam.zoom,
    );
  }
}

class PageScrubber extends StatefulWidget {
  const PageScrubber({super.key, required this.controller});

  final EditorController controller;

  static const double hitWidth = 36;

  @override
  State<PageScrubber> createState() => _PageScrubberState();
}

class _PageScrubberState extends State<PageScrubber> {
  double? _grab;

  bool _awake = false;
  Timer? _sleep;

  @override
  void dispose() {
    _sleep?.cancel();
    super.dispose();
  }

  void _wake() {
    _sleep?.cancel();
    if (!_awake) setState(() => _awake = true);
    _sleep = Timer(const Duration(milliseconds: 1400), () {
      if (mounted && _grab == null) setState(() => _awake = false);
    });
  }

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: widget.controller,
    flags: EditorChange.camera | EditorChange.page | EditorChange.document,
    builder: (context, c, _) {
      final pos = StripScrollPosition.of(c);
      if (pos == null || pos.visible >= 0.97) return const SizedBox.shrink();
      final insets = c.stripInsets;
      return Padding(
        padding: EdgeInsets.only(top: insets.top, bottom: insets.bottom),
        child: LayoutBuilder(
          builder: (context, box) => _track(context, c, pos, box.maxHeight),
        ),
      );
    },
  );

  Widget _track(
    BuildContext context,
    EditorController c,
    StripScrollPosition pos,
    double height,
  ) {
    final theme = BoardTheme.of(context);
    final l = BoardL10n.of(context);
    final dragging = _grab != null;
    final thumb = math.max(44.0, math.min(height * pos.visible, height / 3));
    final travel = math.max(1.0, height - thumb);
    final y = pos.fraction * travel;

    void follow(double pointerY) {
      final g = _grab ?? thumb / 2;
      StripScrollPosition.moveTo(c, (pointerY - g) / travel);
      _wake();
    }

    final count = c.pageCount;
    final index = c.pageIndex + 1;
    final label = l.notebookPageOf(index, count);
    return Semantics(
      slider: true,
      value: label,
      increasedValue: l.notebookPageOf(math.min(index + 1, count), count),
      decreasedValue: l.notebookPageOf(math.max(index - 1, 1), count),
      onIncrease: () => StripScrollPosition.moveTo(
        c,
        pos.fraction + 1 / math.max(1, c.pageCount),
      ),
      onDecrease: () => StripScrollPosition.moveTo(
        c,
        pos.fraction - 1 / math.max(1, c.pageCount),
      ),
      child: GestureDetector(
        key: const ValueKey('pageScrubber'),
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (d) {
          final local = d.localPosition.dy;
          final onThumb = local >= y - 8 && local <= y + thumb + 8;
          setState(() => _grab = onThumb ? local - y : thumb / 2);
          follow(local);
        },
        onVerticalDragUpdate: (d) => follow(d.localPosition.dy),
        onVerticalDragEnd: (_) {
          setState(() => _grab = null);
          _wake();
        },
        onVerticalDragCancel: () {
          setState(() => _grab = null);
          _wake();
        },
        onTapUp: (d) {
          _grab = null;
          follow(d.localPosition.dy);
        },
        child: SizedBox(
          width: PageScrubber.hitWidth,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: y,
                right: 6,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOut,
                  width: dragging ? 10 : 6,
                  height: thumb,
                  decoration: BoxDecoration(
                    color: (dragging ? theme.accent : theme.text).withValues(
                      alpha: dragging ? 1 : (_awake ? 0.55 : 0.32),
                    ),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              if (dragging)
                Positioned(
                  top: y + thumb / 2 - 18,
                  right: PageScrubber.hitWidth,
                  child: IgnorePointer(
                    child: GlassPanel(
                      radius: 18,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Text(
                          label,
                          maxLines: 1,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: theme.text,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
