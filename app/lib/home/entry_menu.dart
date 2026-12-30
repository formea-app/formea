library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../cloud/share_sheet.dart';
import '../l10n/generated/app_l10n.dart';
import '../shell/app_menu.dart';
import '../shell/shell_controller.dart';
import '../storage/library_store.dart';
import 'subject_chips.dart';
import 'subject_style.dart';

Future<void> showEntryMenu(
  BuildContext context,
  ShellController shell,
  LibraryEntry entry, {
  required Rect anchor,
  bool startAligned = false,
}) => showAppMenu(
  context,
  anchor: anchor,
  startAligned: startAligned,
  entries: entryMenuEntries(context, shell, entry),
);

List<AppMenuEntry> entryMenuEntries(
  BuildContext context,
  ShellController shell,
  LibraryEntry entry,
) {
  final l = AppL10n.of(context);
  final library = shell.services.library;
  final id = entry.id;
  AppMenuAction item(
    String key,
    String label,
    IconData icon,
    VoidCallback run, {
    bool danger = false,
    String? detail,
  }) => AppMenuAction(
    key: ValueKey('entry:$key:$id'),
    label: label,
    detail: detail,
    icon: icon,
    danger: danger,
    onSelected: run,
  );
  if (entry.isTrashed) {
    return [
      item('restore', l.entryRestore, LucideIcons.undo2, () {
        unawaited(library.restore(id));
      }),
      item('delete', l.entryDelete, LucideIcons.trash2, danger: true, () {
        unawaited(shell.deleteEntryForever(id));
      }),
    ];
  }
  return [
    item('open', l.entryOpen, LucideIcons.folderOpen, () {
      unawaited(shell.openLibraryDocument(id));
    }),
    item('rename', l.entryRename, LucideIcons.pencil, () {
      unawaited(shell.renameEntry(id));
    }),
    item('duplicate', l.entryDuplicate, LucideIcons.copy, () {
      unawaited(shell.duplicateEntry(id));
    }),
    item(
      'favorite',
      entry.favorite ? l.entryUnfavorite : l.entryFavorite,
      entry.favorite ? LucideIcons.starOff : LucideIcons.star,
      () => unawaited(library.setFavorite(id, !entry.favorite)),
    ),
    _moveToSubject(context, shell, entry),
    if (shell.services.sync case final sync?)
      item('share', l.shareMenu, LucideIcons.userPlus, () {
        if (!context.mounted) return;
        unawaited(showShareSheet(context, sync, id, plan: shell.services.plan));
      }),
    item(
      'sendPdf',
      shell.sendsCopies ? l.sendPdf : l.savePdf,
      LucideIcons.fileText,
      () => unawaited(shell.sendEntryPdf(id)),
    ),
    if (shell.sendsCopies)
      item(
        'send',
        l.sendCopy,
        LucideIcons.send,
        detail: l.sendCopyDetail,
        () => unawaited(shell.sendEntry(id)),
      ),
    const AppMenuGap(),
    item('trash', l.entryTrash, LucideIcons.trash2, danger: true, () {
      unawaited(shell.trashEntry(id));
    }),
  ];
}

AppMenuEntry _moveToSubject(
  BuildContext context,
  ShellController shell,
  LibraryEntry entry,
) {
  final l = AppL10n.of(context);
  final library = shell.services.library;
  final id = entry.id;
  final current = library.subjectOf(entry)?.id;
  return AppSubmenu(
    key: ValueKey('entry:move:$id'),
    label: l.entryMoveToSubject,
    icon: LucideIcons.folderInput,
    entries: [
      for (final s in library.subjects)
        AppMenuAction(
          key: ValueKey('entry:subject:${s.id}:$id'),
          label: s.name,
          icon: subjectIconData(s.icon),
          checked: s.id == current ? true : null,
          onSelected: () => unawaited(library.setEntrySubject(id, s.id)),
        ),
      AppMenuAction(
        key: ValueKey('entry:nosubject:$id'),
        label: l.entryNoSubject,
        icon: LucideIcons.circleOff,
        checked: current == null ? true : null,
        onSelected: () => unawaited(library.setEntrySubject(id, null)),
      ),
      const AppMenuGap(),
      AppMenuAction(
        key: ValueKey('entry:newsubject:$id'),
        label: l.entryNewSubject,
        icon: LucideIcons.plus,
        onSelected: () => unawaited(_newSubjectFor(context, shell, id)),
      ),
    ],
  );
}

Future<void> _newSubjectFor(
  BuildContext context,
  ShellController shell,
  String entryId,
) async {
  if (!context.mounted) return;
  final s = await addSubject(context, shell);
  if (s == null) return;
  final library = shell.services.library;
  if (library.entry(entryId) == null) return;
  await library.setEntrySubject(entryId, s.id);
}
