library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_l10n.dart';
import '../platform/primary_input.dart';
import '../shell/app_menu.dart';
import '../shell/shell_controller.dart';
import '../storage/library_store.dart';
import 'subject_sheet.dart';
import 'subject_style.dart';

Future<LibrarySubject?> addSubject(
  BuildContext context,
  ShellController shell,
) async {
  final library = shell.services.library;
  final draft = await showSubjectSheet(
    context,
    color: library.nextSubjectColor(),
    focusName: !BoardDensity.of(context).isTouch,
  );
  if (draft == null) return null;
  return library.createSubject(
    draft.name,
    color: draft.color,
    icon: draft.icon,
  );
}

Future<void> editSubject(
  BuildContext context,
  ShellController shell,
  LibrarySubject subject, {
  bool focusName = false,
}) async {
  final draft = await showSubjectSheet(
    context,
    editing: subject,
    focusName: focusName,
  );
  if (draft == null) return;
  final library = shell.services.library;
  if (library.subject(subject.id) == null) return;
  await library.updateSubject(
    subject.id,
    name: draft.name,
    color: draft.color,
    icon: draft.icon,
  );
}

Future<void> deleteSubject(
  BuildContext context,
  ShellController shell,
  LibrarySubject subject,
) async {
  if (!await confirmDeleteSubject(context, subject.name)) return;
  final library = shell.services.library;
  if (library.subject(subject.id) == null) return;
  if (shell.homeSubject.value == subject.id) shell.homeSubject.value = null;
  await library.deleteSubject(subject.id);
}

class SubjectChips extends StatelessWidget {
  const SubjectChips({super.key, required this.shell, required this.selected});

  final ShellController shell;

  final String? selected;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final subjects = shell.services.library.subjects;
    final chips = <Widget>[
      FilterCapsule(
        key: const ValueKey('subject:all'),
        label: l.homeAllDocuments,
        selected: selected == null,
        onPressed: () => shell.homeSubject.value = null,
      ),
      for (final s in subjects) _SubjectChip(shell: shell, subject: s),
      FilterCapsule(
        key: const ValueKey('subject:add'),
        label: l.subjectAdd,
        icon: LucideIcons.plus,
        selected: false,
        onPressed: () => unawaited(_add(context)),
      ),
    ];
    if (!touchIsPrimaryInput) {
      return Wrap(
        spacing: BoardSpace.s,
        runSpacing: BoardSpace.xs,
        children: chips,
      );
    }
    return SingleChildScrollView(
      key: const ValueKey('subject:row'),
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(width: BoardSpace.s),
            chips[i],
          ],
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final s = await addSubject(context, shell);
    if (s != null) shell.homeSubject.value = s.id;
  }
}

class _SubjectChip extends StatelessWidget {
  const _SubjectChip({required this.shell, required this.subject});

  final ShellController shell;
  final LibrarySubject subject;

  List<AppMenuEntry> _menu(BuildContext context) {
    final l = AppL10n.of(context);
    final id = subject.id;
    AppMenuAction item(
      String key,
      String label,
      IconData icon,
      VoidCallback run, {
      bool danger = false,
    }) => AppMenuAction(
      key: ValueKey('subject:$key:$id'),
      label: label,
      icon: icon,
      danger: danger,
      onSelected: run,
    );
    return [
      item('rename', l.subjectRename, LucideIcons.pencil, () {
        unawaited(editSubject(context, shell, subject, focusName: true));
      }),
      item('recolor', l.subjectRecolor, LucideIcons.palette, () {
        unawaited(editSubject(context, shell, subject));
      }),
      item('seticon', l.subjectChangeIcon, LucideIcons.shapes, () {
        unawaited(editSubject(context, shell, subject));
      }),
      const AppMenuGap(),
      item('delete', l.subjectDelete, LucideIcons.trash2, danger: true, () {
        unawaited(deleteSubject(context, shell, subject));
      }),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final id = subject.id;
    final selected = shell.homeSubject.value == id;
    final t = BoardTheme.of(context);
    final raw = subjectColor(subject.color);
    final color = blendsWithChrome(raw, t) ? t.text : raw;
    void menu() => unawaited(
      showAppMenu(
        context,
        anchor: anchorRectOf(context),
        entries: _menu(context),
        startAligned: true,
      ),
    );
    return GestureDetector(
      excludeFromSemantics: true,
      onSecondaryTap: menu,
      child: GestureDetector(
        onLongPress: menu,
        child: FilterCapsule(
          key: ValueKey('subject:chip:$id'),
          label: subject.name,
          icon: subjectIconData(subject.icon),
          color: color,
          selected: selected,
          onPressed: () => shell.homeSubject.value = selected ? null : id,
        ),
      ),
    );
  }
}
