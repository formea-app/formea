library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/locks.dart';
import '../widgets/segmented.dart';
import 'notebook_setup.dart';
import 'notebook_tiles.dart';
import 'paper_names.dart';

List<PaperTemplate> paperTemplatesIn(String group) => [
  for (final t in PaperTemplates.all)
    if (t.group == group) t,
];

List<CoverDesign> coverDesignsIn(String group) => [
  for (final d in CoverDesigns.all)
    if (d.group == group) d,
];

List<NotebookSwatch> paperSwatches(BoardL10n l) => [
  for (final p in PaperColors.all)
    (color: p.color, label: paperColorName(l, p.id)),
];

List<Widget> paperTemplateSlivers({
  required BoardL10n l,
  required double width,
  required double height,
  required ColorValue color,
  required String? selected,
  required ValueChanged<String> onPick,
  String keyPrefix = 'notebook:paper',
}) {
  final delegate = NotebookTileGridDelegate(
    previewRatio: sheetPreviewRatio(width, height),
  );
  return [
    for (final group in PaperTemplates.groups) ...[
      notebookHeading(paperGroupName(l, group)),
      notebookGrid(
        delegate: delegate,
        count: paperTemplatesIn(group).length,
        builder: (context, i) {
          final t = paperTemplatesIn(group)[i];
          return NotebookTile(
            key: ValueKey('$keyPrefix:${t.id}'),
            label: paperTemplateName(l, t.id),
            selected: t.id == selected,
            keepInView: true,
            locked: BoardLocks.lockedIn(context, BoardLockKind.paper, t.id),
            onTap: () => BoardLocks.guard(
              context,
              BoardLockKind.paper,
              t.id,
              () => onPick(t.id),
            ),
            preview: PaperPreview(
              template: t.id,
              paperWidth: width,
              paperHeight: height,
              color: color,
            ),
          );
        },
      ),
    ],
  ];
}

class NoCoverView extends StatelessWidget {
  const NoCoverView({super.key, this.showLabel = false});

  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Container(
        decoration: BoardShape.decoration(
          radius: 6,
          color: t.fill,
          side: BoardShape.hairlineSide(context, t.border),
        ),
        padding: const EdgeInsets.all(BoardSpace.xs),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.ban, size: 20, color: t.textFaint),
            if (showLabel) ...[
              const SizedBox(height: BoardSpace.xs),
              Text(
                BoardL10n.of(context).notebookNoCover,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: BoardType.of(
                  context,
                ).caption.copyWith(color: t.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

typedef NotebookSetupUpdate =
    void Function(NotebookSetup Function(NotebookSetup setup) change);

List<Widget> coverTabSlivers(
  BoardL10n l,
  NotebookSetup setup,
  NotebookSetupUpdate update,
) => [
  notebookHeading(l.notebookColorLabel),
  notebookBox(
    NotebookSwatchRow(
      keyPrefix: 'notebook:coverColor',
      swatches: [
        for (final c in CoverDesigns.palette)
          (color: c, label: l.colorLabel(c.toHex())),
      ],
      selected: setup.coverColor,
      enabled: setup.cover != null,
      onChanged: (c) => update((s) => s.copyWith(coverColor: c)),
    ),
  ),
  for (final (g, group) in CoverDesigns.groups.indexed) ...[
    notebookHeading(coverGroupName(l, group)),
    notebookGrid(
      count: coverDesignsIn(group).length + (g == 0 ? 1 : 0),
      builder: (context, i) {
        if (g == 0 && i == 0) {
          return NotebookTile(
            key: const ValueKey('notebook:noCover'),
            label: l.notebookNoCover,
            selected: setup.cover == null,
            keepInView: true,
            onTap: () => update((s) => s.copyWith(noCover: true)),
            preview: const NoCoverView(),
          );
        }
        final d = coverDesignsIn(group)[g == 0 ? i - 1 : i];
        return NotebookTile(
          key: ValueKey('notebook:cover:${d.id}'),
          label: coverName(l, d.id),
          selected: setup.cover == d.id,
          keepInView: true,
          locked: BoardLocks.lockedIn(context, BoardLockKind.cover, d.id),
          onTap: () => BoardLocks.guard(
            context,
            BoardLockKind.cover,
            d.id,
            () => update((s) => s.copyWith(cover: d.id)),
          ),
          preview: CoverView(design: d.id, color: setup.coverColor),
        );
      },
    ),
  ],
];

List<Widget> paperTabSlivers(
  BoardL10n l,
  NotebookSetup setup,
  NotebookSetupUpdate update,
) {
  final size = setup.paperSize;
  return [
    notebookHeading(l.notebookPaperColorLabel),
    notebookBox(
      NotebookSwatchRow(
        keyPrefix: 'notebook:paperColor',
        swatches: paperSwatches(l),
        selected: setup.paperColor,
        onChanged: (c) => update((s) => s.copyWith(paperColor: c)),
      ),
    ),
    ...paperTemplateSlivers(
      l: l,
      width: size.x,
      height: size.y,
      color: setup.paperColor,
      selected: setup.template,
      onPick: (id) => update((s) => s.copyWith(template: id)),
    ),
    notebookHeading(l.notebookSizeLabel),
    notebookBox(
      BoardSegmented<String>(
        semanticLabel: l.notebookSizeLabel,
        segments: [
          for (final s in PaperSize.all) Segment(s.id, paperSizeName(l, s.id)),
        ],
        selected: setup.size.id,
        onChanged: (id) => update(
          (s) => s.copyWith(size: PaperSize.all.firstWhere((p) => p.id == id)),
        ),
      ),
    ),
    notebookHeading(l.notebookOrientationLabel),
    notebookBox(
      BoardSegmented<bool>(
        semanticLabel: l.notebookOrientationLabel,
        segments: [
          Segment(false, l.notebookPortrait),
          Segment(true, l.notebookLandscape),
        ],
        selected: setup.landscape,
        onChanged: (v) => update((s) => s.copyWith(landscape: v)),
      ),
    ),
  ];
}
