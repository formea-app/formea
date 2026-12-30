library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/board_l10n.dart';
import '../widgets/chrome_button.dart';
import 'command_ui.dart';

class CommandButton extends StatelessWidget {
  const CommandButton({
    super.key,
    required this.controller,
    required this.id,
    this.argument,
    this.round = false,
    this.onRun,
  });

  final EditorController controller;

  final String id;

  final Object? argument;

  final bool round;

  final VoidCallback? onRun;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final command = c.commands[id];
    final checked = command?.isChecked;
    return ChromeButton(
      key: ValueKey('cmd:$id'),
      tooltip: CommandUi.tooltip(c, id, l, argument: argument),
      icon: CommandUi.icon(id),
      round: round,
      isToggle: checked != null,
      selected: checked?.call(c) ?? false,
      onPressed: command != null && c.canRun(id)
          ? () {
              c.run(id, argument);
              onRun?.call();
            }
          : null,
    );
  }
}
