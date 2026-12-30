library;

import 'dart:async';

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/menu_parts.dart';
import '../menu/menu_row.dart';
import '../notebook/clear_page.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/chrome_button.dart';
import '../widgets/popover.dart';
import '../widgets/surfaces.dart';
import 'pen_popovers.dart';
import 'pen_row.dart';

class EraserRow extends StatelessWidget {
  const EraserRow({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => EditorBuilder(
        controller: controller,
        flags:
            EditorChange.settings | EditorChange.document | EditorChange.page,
        builder: (context, c, _) => _row(context, c, box.maxWidth),
      ),
    );
  }

  Widget _row(BuildContext context, EditorController c, double width) {
    final l = BoardL10n.of(context);
    final how = c.settings.eraser;
    final target = BoardDensity.of(context).minTarget;
    final sizes = EraserSize.values.length * target + 2 * BarDivider.extent;
    double label(String s) => _Labelled.widthOf(context, s);
    final clear = label(l.cmd_page_clear);
    final wide =
        sizes +
            label(l.eraserWholeLabel) +
            label(l.eraserHighlighterLabel) +
            clear <=
        width;
    final clearLabelled = wide || sizes + target + clear <= width;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final s in EraserSize.values)
          ChromeButton(
            key: ValueKey('eraser:size:${s.id}'),
            tooltip: eraserSizeLabel(l, s),
            selected: s == how.size,
            onPressed: () => _choose(c, (e) => e.copyWith(size: s)),
            child: _SizeGlyph(size: s),
          ),
        const BarDivider(),
        if (wide) ...[
          ChromeButton(
            key: const ValueKey('eraser:whole'),
            tooltip: l.eraserWholeLabel,
            fitContent: true,
            isToggle: true,
            selected: how.wholeStrokes,
            onPressed: () => _toggleWhole(c),
            child: _Labelled(_wholeIcon, l.eraserWholeLabel),
          ),
          ChromeButton(
            key: const ValueKey('eraser:highlighter'),
            tooltip: l.eraserHighlighterLabel,
            fitContent: true,
            isToggle: true,
            selected: how.highlighterOnly,
            onPressed: () => _toggleHighlighter(c),
            child: _Labelled(_highlighterIcon, l.eraserHighlighterLabel),
          ),
        ] else
          Builder(
            builder: (b) => ChromeButton(
              key: const ValueKey('eraser:mode'),
              tooltip: l.eraserModeLabel,
              selected: how.wholeStrokes || how.highlighterOnly,
              onPressed: () => showDockPopover(
                b,
                (_) => BoardMenuPanel(child: _EraserMenu(controller: c)),
              ),
              child: OpensChoices(
                child: Icon(switch (how) {
                  EraserChoice(highlighterOnly: true) => _highlighterIcon,
                  EraserChoice(wholeStrokes: true) => _wholeIcon,
                  _ => LucideIcons.eraser,
                }),
              ),
            ),
          ),
        const BarDivider(),
        ChromeButton(
          key: const ValueKey('eraser:clearPage'),
          tooltip: l.cmd_page_clear,
          fitContent: clearLabelled,
          onPressed: c.canRun('page.clear')
              ? () => unawaited(clearPageWithConfirm(context, controller))
              : null,
          child: clearLabelled
              ? _Labelled(LucideIcons.brushCleaning, l.cmd_page_clear)
              : const Icon(LucideIcons.brushCleaning),
        ),
      ],
    );
  }
}

const IconData _wholeIcon = LucideIcons.lineSquiggle;
const IconData _highlighterIcon = LucideIcons.highlighter;

void _choose(EditorController c, EraserChoice Function(EraserChoice e) f) =>
    c.updateSettings((s) => s.copyWith(eraser: f(s.eraser)));

void _toggleWhole(EditorController c) =>
    _choose(c, (e) => e.copyWith(wholeStrokes: !e.wholeStrokes));

void _toggleHighlighter(EditorController c) =>
    _choose(c, (e) => e.copyWith(highlighterOnly: !e.highlighterOnly));

String eraserSizeLabel(BoardL10n l, EraserSize s) => switch (s) {
  EraserSize.small => l.eraserSmallLabel,
  EraserSize.medium => l.eraserMediumLabel,
  EraserSize.large => l.eraserLargeLabel,
};

class _EraserMenu extends StatelessWidget {
  const _EraserMenu({required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    return SizedBox(
      width: 248,
      child: EditorBuilder(
        controller: controller,
        flags: EditorChange.settings,
        builder: (context, c, _) {
          final how = c.settings.eraser;
          MenuRow mode(String id, String label, IconData icon, bool whole) =>
              MenuRow(
                key: ValueKey('eraser:$id'),
                label: label,
                icon: icon,
                checked: how.wholeStrokes == whole,
                onTap: () {
                  closeRouteOf(context);
                  _choose(c, (e) => e.copyWith(wholeStrokes: whole));
                },
              );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...menuRowsWithSeparators([
                mode('part', l.eraserPartLabel, LucideIcons.eraser, false),
                mode('whole', l.eraserWholeLabel, _wholeIcon, true),
              ]),
              const MenuGroupGap(),
              MenuRow(
                key: const ValueKey('eraser:highlighter'),
                label: l.eraserHighlighterLabel,
                icon: _highlighterIcon,
                checked: how.highlighterOnly,
                onTap: () => _toggleHighlighter(c),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Labelled extends StatelessWidget {
  const _Labelled(this.icon, this.label);

  final IconData icon;
  final String label;

  static double widthOf(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: BoardType.of(context).body),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final text = painter.width;
    painter.dispose();
    return text.ceilToDouble() +
        BoardMetrics.of(context).glyph +
        BoardSpace.xs +
        2 * BoardSpace.s;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon),
        const SizedBox(width: BoardSpace.xs),
        Text(label, maxLines: 1),
      ],
    ),
  );
}

class _SizeGlyph extends StatelessWidget {
  const _SizeGlyph({required this.size});

  final EraserSize size;

  @override
  Widget build(BuildContext context) {
    final side = switch (size) {
      EraserSize.small => 6.0,
      EraserSize.medium => 12.0,
      EraserSize.large => 20.0,
    };
    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: IconTheme.of(context).color ?? BoardTheme.of(context).text,
          width: 1.5,
        ),
      ),
    );
  }
}
