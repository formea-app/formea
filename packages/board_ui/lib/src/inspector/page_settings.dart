library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/page_commands.dart';
import '../l10n/generated/board_l10n.dart';
import '../pickers/color_picker.dart';
import '../pickers/number_field.dart';
import '../pickers/swatch.dart';
import '../widgets/segmented.dart';
import 'inspector_parts.dart';

class PageSettings extends StatelessWidget {
  const PageSettings({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final page = c.document.node(c.pageId);
    if (page is! PageNode) return const SizedBox.shrink();
    void run(String id, Object? arg) {
      if (c.canRun(id)) c.run(id, arg);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        InspectorSection(
          title: l.pageBackgroundLabel,
          child: ColorPicker(
            colors: c.profile.style.shapeTints,
            allowNone: true,
            noneLabel: l.pageBackgroundPaper,
            selected: page.background == null
                ? const SwatchNone()
                : SwatchColor(page.background!),
            onSelected: (color) =>
                run(setPageBackgroundCommand, color?.toHex()),
          ),
        ),
        InspectorSection(
          title: l.gridStyleLabel,
          child: BoardSegmented<GridKind>(
            semanticLabel: l.gridStyleLabel,
            selected: page.grid,
            segments: [
              Segment(GridKind.dots, l.gridDots),
              Segment(GridKind.lines, l.gridLines),
              Segment(GridKind.none, l.gridNone),
            ],
            onChanged: (g) => run(setPageGridCommand, g.id),
          ),
        ),
        InspectorSection(
          title: l.gridSizeLabel,
          child: NumberField(
            key: const ValueKey('page:gridSize'),
            label: l.gridSizeLabel,
            icon: LucideIcons.grid3x3,
            value: page.gridSize,
            min: 2,
            max: 400,
            decimals: 0,
            pixelsPerStep: 6,
            onChanged: (v, key) => run(
              setPageGridSizeCommand,
              PageGridSizeArgument(v, mergeKey: key),
            ),
          ),
        ),
        InspectorRows(
          children: [
            InspectorSwitch(
              label: l.showGridLabel,
              value: c.settings.showGrid,
              onChanged: (_) => run('view.toggleGrid', null),
            ),
            InspectorSwitch(
              label: l.snapLabel,
              value: c.settings.snapToGrid,
              onChanged: (_) => run('view.toggleSnap', null),
            ),
          ],
        ),
      ],
    );
  }
}
