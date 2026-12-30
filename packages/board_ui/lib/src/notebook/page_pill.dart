library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/glass.dart';

class PagePill extends StatelessWidget {
  const PagePill({super.key, required this.controller, this.onOpen});

  final EditorController controller;

  final ValueChanged<BuildContext>? onOpen;

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: controller,
    flags: EditorChange.page | EditorChange.document,
    builder: (context, c, _) {
      if (c.strip == null) return const SizedBox.shrink();
      final l = BoardL10n.of(context);
      final index = c.pageIndex + 1;
      final count = c.pageCount;
      final open = onOpen;
      final type = BoardType.of(context);
      return GlassPanel(
        radius: BoardRadii.capsule,
        child: Builder(
          builder: (b) => ChromeButton(
            key: const ValueKey('pagePill'),
            tooltip: l.notebookPageOf(index, count),
            round: true,
            fitContent: true,
            onPressed: open == null ? null : () => open(b),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: BoardSpace.m),
              child: Text(
                l.notebookPageCounter(index, count),
                maxLines: 1,
                style: type.subhead.copyWith(
                  fontWeight: FontWeight.w600,
                  color: BoardTheme.of(context).text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
