library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../commands/tool_args.dart';
import '../l10n/generated/board_l10n.dart';
import '../pickers/swatch.dart';
import '../widgets/chrome_button.dart';

class StickyRow extends StatelessWidget {
  const StickyRow({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final props = c.toolArgs[ToolArgs.props];
    final current = props is Map<String, Object?>
        ? ColorValue.fromJson(props[K.fill])
        : null;
    final palette = c.profile.style.stickyPalette;
    final selected = current ?? (palette.isEmpty ? null : palette.first);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final p in palette)
          ChromeButton(
            tooltip: l.colorLabel(p.toHex()),
            round: true,
            selected: p == selected,
            onPressed: () => c.setTool(
              'shape',
              args: {
                ...c.toolArgs,
                ToolArgs.props: {K.fill: p.toHex()},
              },
            ),
            child: SwatchDot(value: SwatchColor(p)),
          ),
      ],
    );
  }
}
