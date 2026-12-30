library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../commands/command_ui.dart';
import '../l10n/generated/board_l10n.dart';
import 'menu_parts.dart';
import 'menu_row.dart';

const Set<String> destructiveCommands = {'edit.delete', 'page.delete'};

class CommandMenu extends StatelessWidget {
  const CommandMenu({
    super.key,
    required this.controller,
    required this.ids,
    this.onDone,
    this.width = 248,
    this.arguments = const {},
    this.showShortcuts = true,
  });

  final EditorController controller;

  final List<String?> ids;

  final VoidCallback? onDone;

  final double width;

  final Map<String, Object?> arguments;

  final bool showShortcuts;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget?>[];
    var firstFocusable = true;
    for (final id in _tidy()) {
      if (id == null) {
        rows.add(null);
        continue;
      }
      final enabled = controller.canRun(id);
      rows.add(
        CommandMenuItem(
          controller: controller,
          id: id,
          argument: arguments[id],
          showShortcut: showShortcuts,
          autofocus: enabled && firstFocusable,
          onDone: onDone,
        ),
      );
      if (enabled) firstFocusable = false;
    }
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
      },
      child: FocusTraversalGroup(
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: menuRowsWithSeparators(rows),
          ),
        ),
      ),
    );
  }

  List<String?> _tidy() {
    final out = <String?>[];
    for (final id in ids) {
      if (id == null) {
        if (out.isNotEmpty && out.last != null) out.add(null);
      } else if (controller.commands[id] != null) {
        out.add(id);
      }
    }
    while (out.isNotEmpty && out.last == null) {
      out.removeLast();
    }
    return out;
  }
}

class CommandMenuItem extends StatelessWidget {
  const CommandMenuItem({
    super.key,
    required this.controller,
    required this.id,
    this.onDone,
    this.autofocus = false,
    this.argument,
    this.showShortcut = true,
  });

  final EditorController controller;

  final String id;

  final Object? argument;

  final bool showShortcut;

  final VoidCallback? onDone;

  final bool autofocus;

  void _run() {
    onDone?.call();
    controller.run(id, argument);
  }

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final enabled = c.canRun(id);
    return MenuRow(
      label: CommandUi.label(l, id),
      icon: CommandUi.icon(id),
      checked: c.commands[id]?.isChecked?.call(c),
      shortcut: showShortcut ? CommandUi.shortcut(c, id, l) : null,
      danger: destructiveCommands.contains(id),
      autofocus: autofocus,
      onTap: enabled ? _run : null,
    );
  }
}
