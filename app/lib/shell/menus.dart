library;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import 'app_menu.dart';
import 'command_ids.dart';
import 'shell_controller.dart';
import 'shortcuts.dart';

sealed class MenuNode {
  const MenuNode();
}

final class CommandEntry extends MenuNode {
  const CommandEntry(this.id, {this.argument, this.label, this.chord});

  final String id;

  final Object? argument;

  final String? label;

  final String? chord;
}

final class SubmenuEntry extends MenuNode {
  const SubmenuEntry(this.label, this.children);

  final String label;

  final List<MenuNode> children;
}

final class MenuSeparator extends MenuNode {
  const MenuSeparator();
}

final class InfoEntry extends MenuNode {
  const InfoEntry(this.label);

  final String label;
}

String? chordFor(String id, {Object? argument}) {
  for (final e in appShortcutTable.bindings.entries) {
    final b = e.value;
    if (b.commandId != id) continue;
    if (argument != null && b.argument != argument) continue;
    return e.key;
  }
  return null;
}

bool _isApple(TargetPlatform p) =>
    p == TargetPlatform.macOS || p == TargetPlatform.iOS;

List<SubmenuEntry> shellMenus(
  BuildContext context,
  ShellController shell, {
  required TargetPlatform platform,
}) {
  final l = AppL10n.of(context);
  final board = BoardL10n.of(context);
  final apple = _isApple(platform);
  final settings = shell.services.settings.value;
  final recent = settings.recentFiles;
  final sessions = shell.sessions;
  final defaultProfile = settings.defaultProfile.id;
  return [
    SubmenuEntry(l.menuFile, [
      SubmenuEntry(l.cmdNew, [
        for (final (id, label) in [
          ('board', board.profileBoard),
          ('diagram', board.profileDiagram),
          ('sketch', board.profileSketch),
          ('notebook', board.profileNotebook),
        ])
          CommandEntry(
            ShellCommand.newDocument,
            argument: id,
            label: label,
            chord: id == defaultProfile
                ? chordFor(ShellCommand.newDocument)
                : null,
          ),
      ]),
      const CommandEntry(ShellCommand.open),
      SubmenuEntry(l.menuOpenRecent, [
        if (recent.isEmpty) InfoEntry(l.menuNoRecent),
        for (final path in recent)
          CommandEntry(
            ShellCommand.openRecent,
            argument: path,
            label: p.basename(path),
          ),
      ]),
      const CommandEntry(ShellCommand.importDrawio),
      const CommandEntry(ShellCommand.importPdf),
      const MenuSeparator(),
      const CommandEntry(ShellCommand.save),
      const CommandEntry(ShellCommand.saveAs),
      const CommandEntry(ShellCommand.versions),
      SubmenuEntry(l.menuExport, [
        const CommandEntry(ShellCommand.exportPng),
        const CommandEntry(ShellCommand.exportSvg),
        const CommandEntry(ShellCommand.exportPdf),
        const CommandEntry(ShellCommand.exportDrawio),
        if (shell.offersVideo) const CommandEntry(ShellCommand.exportVideo),
      ]),
      const MenuSeparator(),
      const CommandEntry(ShellCommand.close),
      if (!apple) ...const [
        MenuSeparator(),
        CommandEntry(ShellCommand.settings),
      ],
    ]),
    SubmenuEntry(l.menuEdit, const [
      CommandEntry('edit.undo'),
      CommandEntry('edit.redo'),
      MenuSeparator(),
      CommandEntry('edit.cut'),
      CommandEntry('edit.copy'),
      CommandEntry('edit.paste'),
      CommandEntry('edit.duplicate'),
      CommandEntry('edit.delete'),
      MenuSeparator(),
      CommandEntry('edit.selectAll'),
      MenuSeparator(),
      CommandEntry(ShellCommand.find),
    ]),
    SubmenuEntry(l.menuInsert, [
      const CommandEntry('insert.sticky'),
      const CommandEntry('insert.text'),
      const MenuSeparator(),
      const CommandEntry(ShellCommand.insertImage),
      const CommandEntry(ShellCommand.insertMermaid),
      const MenuSeparator(),
      const CommandEntry(ShellCommand.insertPdfPages),
      const CommandEntry(ShellCommand.insertPicturePages),
      if (shell.offersAi) ...const [
        MenuSeparator(),
        CommandEntry(ShellCommand.aiCreate),
        CommandEntry(ShellCommand.aiOrganize),
        CommandEntry(ShellCommand.aiComplete),
        CommandEntry(ShellCommand.aiShape),
      ],
    ]),
    SubmenuEntry(l.menuArrange, const [
      CommandEntry('arrange.bringToFront'),
      CommandEntry('arrange.bringForward'),
      CommandEntry('arrange.sendBackward'),
      CommandEntry('arrange.sendToBack'),
      MenuSeparator(),
      CommandEntry('arrange.group'),
      CommandEntry('arrange.ungroup'),
      MenuSeparator(),
      CommandEntry('arrange.lock'),
      CommandEntry('arrange.unlockAll'),
    ]),
    SubmenuEntry(l.menuView, const [
      CommandEntry(ShellCommand.present),
      MenuSeparator(),
      CommandEntry('view.zoomIn'),
      CommandEntry('view.zoomOut'),
      CommandEntry('view.actualSize'),
      CommandEntry('view.zoomToFit'),
      CommandEntry('view.zoomToSelection'),
      CommandEntry('view.lockZoom'),
      MenuSeparator(),
      CommandEntry('view.toggleGrid'),
      CommandEntry('view.toggleSnap'),
    ]),
    SubmenuEntry(l.menuWindow, [
      const CommandEntry(ShellCommand.home),
      if (sessions.isNotEmpty) const MenuSeparator(),
      for (var i = 0; i < sessions.length; i++)
        CommandEntry(
          ShellCommand.showDocument,
          argument: i,
          label: shell.displayTitle(sessions[i]),
        ),
    ]),
    if (!apple)
      SubmenuEntry(l.menuHelp, const [CommandEntry(ShellCommand.about)]),
  ];
}

bool _checked(ShellController shell, CommandEntry entry) {
  if (entry.id == ShellCommand.showDocument) {
    final i = entry.argument;
    return i is int && shell.active == shell.sessions.elementAtOrNull(i);
  }
  if (entry.id == ShellCommand.home) return shell.active == null;
  return shell.isChecked(entry.id) ?? false;
}

String _label(BuildContext context, CommandEntry e) =>
    e.label ?? commandLabel(context, e.id, argument: e.argument);

String menuSignature(ShellController shell, List<MenuNode> menus) {
  final b = StringBuffer();
  void walk(List<MenuNode> nodes) {
    for (final n in nodes) {
      switch (n) {
        case CommandEntry():
          b
            ..write(shell.canRun(n.id) ? '1' : '0')
            ..write(_checked(shell, n) ? '1' : '0');
        case SubmenuEntry(:final children):
          b.write('[');
          walk(children);
          b.write(']');
        case MenuSeparator():
        case InfoEntry():
      }
    }
  }

  walk(menus);
  return b.toString();
}

List<PlatformMenuItem> platformMenus(
  BuildContext context,
  ShellController shell, {
  required bool withEditChords,
}) {
  final menus = shellMenus(context, shell, platform: TargetPlatform.macOS);

  PlatformMenuItem item(CommandEntry e) {
    final chord = e.chord ?? (e.argument == null ? chordFor(e.id) : null);
    final isShellChord = chord != null && shellChords.containsKey(chord);
    final showChord = chord != null && (withEditChords || isShellChord);
    return PlatformMenuItem(
      label: _label(context, e),
      shortcut: showChord
          ? activatorForChord(chord, platform: TargetPlatform.macOS)
          : null,
      onSelected: shell.canRun(e.id) ? () => shell.run(e.id, e.argument) : null,
    );
  }

  List<PlatformMenuItem> build(List<MenuNode> nodes) {
    final groups = <List<PlatformMenuItem>>[[]];
    for (final n in nodes) {
      switch (n) {
        case MenuSeparator():
          groups.add([]);
        case CommandEntry():
          groups.last.add(item(n));
        case SubmenuEntry(:final label, :final children):
          groups.last.add(PlatformMenu(label: label, menus: build(children)));
        case InfoEntry(:final label):
          groups.last.add(PlatformMenuItem(label: label));
      }
    }
    final nonEmpty = groups.where((g) => g.isNotEmpty).toList();
    if (nonEmpty.length == 1) return nonEmpty.single;
    return [for (final g in nonEmpty) PlatformMenuItemGroup(members: g)];
  }

  PlatformMenuItem? provided(PlatformProvidedMenuItemType type) =>
      PlatformProvidedMenuItem.hasMenu(type)
      ? PlatformProvidedMenuItem(type: type)
      : null;

  return [
    PlatformMenu(
      label: AppBrand.displayName,
      menus: [
        PlatformMenuItemGroup(
          members: [item(const CommandEntry(ShellCommand.about))],
        ),
        PlatformMenuItemGroup(
          members: [item(const CommandEntry(ShellCommand.settings))],
        ),
        PlatformMenuItemGroup(
          members: [
            ?provided(PlatformProvidedMenuItemType.hide),
            ?provided(PlatformProvidedMenuItemType.hideOtherApplications),
            ?provided(PlatformProvidedMenuItemType.showAllApplications),
          ],
        ),
        PlatformMenuItemGroup(
          members: [?provided(PlatformProvidedMenuItemType.quit)],
        ),
      ],
    ),
    for (final m in menus)
      PlatformMenu(label: m.label, menus: build(m.children)),
  ];
}

List<AppMenuEntry> appMenuEntries(
  BuildContext context,
  ShellController shell,
  List<MenuNode> nodes, {
  required TargetPlatform platform,
  bool shortcuts = true,
}) {
  final board = BoardL10n.of(context);
  final out = <AppMenuEntry>[];
  for (final n in nodes) {
    switch (n) {
      case MenuSeparator():
        out.add(const AppMenuGap());
      case InfoEntry(:final label):
        out.add(AppMenuAction(label: label, onSelected: null));
      case SubmenuEntry(:final label, :final children):
        out.add(
          AppSubmenu(
            label: label,
            entries: appMenuEntries(
              context,
              shell,
              children,
              platform: platform,
              shortcuts: shortcuts,
            ),
          ),
        );
      case CommandEntry():
        final chord = !shortcuts
            ? null
            : n.chord ?? (n.argument == null ? chordFor(n.id) : null);
        out.add(
          AppMenuAction(
            key: ValueKey('menu:${n.id}:${n.argument ?? ''}'),
            label: _label(context, n),
            icon: commandIcon(n.id),
            checked: _checked(shell, n) ? true : null,
            shortcut: chord == null
                ? null
                : CommandUi.formatChord(chord, board, platform: platform),
            onSelected: shell.canRun(n.id)
                ? () => shell.run(n.id, n.argument)
                : null,
          ),
        );
    }
  }
  return out;
}

bool usesPlatformMenus(TargetPlatform platform) =>
    !kIsWeb && platform == TargetPlatform.macOS;
