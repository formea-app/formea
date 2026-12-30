library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/pressable.dart';

class PageContents extends StatefulWidget {
  const PageContents({
    super.key,
    required this.controller,
    required this.lines,
    required this.onOpen,
  });

  final EditorController controller;

  final List<OutlineLine> lines;

  final ValueChanged<NodeId> onOpen;

  @override
  State<PageContents> createState() => _PageContentsState();
}

class _PageContentsState extends State<PageContents> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.lines;
    final number = {
      for (final (i, p) in widget.controller.document.pages.indexed) p.id: i,
    };
    final here = widget.controller.pageIndex;
    var current = lines.indexWhere((e) => number[e.page] == here);
    if (current < 0) {
      current = lines.lastIndexWhere((e) => (number[e.page] ?? here) < here);
    }
    final extent = BoardDensity.of(context).minTarget + BoardSpace.s;
    return ListView.builder(
      key: const ValueKey('pages:contents'),
      controller: _scroll ??= ScrollController(
        initialScrollOffset: math.max(0, (current - 2) * extent),
      ),
      itemExtent: extent,
      padding: const EdgeInsets.only(bottom: BoardSpace.l),
      itemCount: lines.length,
      itemBuilder: (context, i) => _ContentsRow(
        key: ValueKey('pages:entry:$i'),
        line: lines[i],
        page: (number[lines[i].page] ?? 0) + 1,
        current: i == current,
        onTap: () => widget.onOpen(lines[i].page),
      ),
    );
  }
}

class _ContentsRow extends StatelessWidget {
  const _ContentsRow({
    super.key,
    required this.line,
    required this.page,
    required this.current,
    required this.onTap,
  });

  final OutlineLine line;
  final int page;
  final bool current;
  final VoidCallback onTap;

  static const int _indents = 4;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final color = current ? t.accent : t.text;
    return BoardPressable(
      onPressed: onTap,
      effect: PressEffect.fill,
      hover: true,
      selected: current,
      semanticLabel: [line.title, l.notebookPageNumber(page)].join(', '),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: BoardSpace.l + BoardSpace.l * math.min(line.depth, _indents),
          end: BoardSpace.l,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                line.title,
                maxLines: MediaQuery.textScalerOf(context).scale(1) > 1.2
                    ? 1
                    : 2,
                overflow: TextOverflow.ellipsis,
                style: (type.isTouch ? type.subhead : type.body).copyWith(
                  height: 1.2,
                  color: color,
                  fontWeight: line.depth == 0
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(width: BoardSpace.m),
            Text(
              page.toString(),
              style: type.subhead.copyWith(
                color: current ? t.accent : t.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
