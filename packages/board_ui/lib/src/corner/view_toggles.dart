library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../commands/command_ui.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../widgets/chrome_button.dart';
import '../widgets/glass.dart';

const List<String> viewToggleIds = [
  'view.toggleConnectorMode',
  'view.toggleGrid',
  'view.toggleSnap',
];

class ViewToggles extends StatelessWidget {
  const ViewToggles({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: controller,
    flags: EditorChange.settings,
    builder: (context, c, _) {
      final l = BoardL10n.of(context);
      return FocusTraversalGroup(
        child: GlassCapsule(
          children: [
            for (final id in viewToggleIds)
              if (c.commands[id] case final Command command)
                ChromeButton(
                  tooltip: CommandUi.tooltip(c, id, l),
                  icon: CommandUi.icon(id),
                  round: true,
                  isToggle: true,
                  selected: command.isChecked?.call(c) ?? false,
                  onPressed: () => c.run(id),
                ),
          ],
        ),
      );
    },
  );
}
