library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_l10n.dart';
import '../shell/shell_controller.dart';
import '../storage/library_store.dart';
import 'entry_menu.dart';
import 'entry_picture.dart';
import 'subject_style.dart';

String editedLabel(AppL10n l, DateTime modified, DateTime now) {
  final age = now.difference(modified);
  if (age.inMinutes < 1) return l.editedJustNow;
  if (age.inHours < 1) return l.editedMinutes(age.inMinutes);
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(modified.year, modified.month, modified.day);
  if (!day.isBefore(today)) return l.editedHours(age.inHours);
  if (today.difference(day).inDays == 1) return l.editedYesterday;
  final date = modified.year == now.year
      ? DateFormat.MMMd(l.localeName)
      : DateFormat.yMMMd(l.localeName);
  return l.editedOn(date.format(modified));
}

IconData profileIcon(BoardProfile profile) => switch (profile) {
  BoardProfile.board => LucideIcons.stickyNote,
  BoardProfile.diagram => LucideIcons.workflow,
  BoardProfile.sketch => LucideIcons.penTool,
  BoardProfile.notebook => LucideIcons.notebookPen,
};

class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.shell,
    required this.entry,
    required this.width,
    this.shelf = false,
    this.showSubject = true,
  });

  final ShellController shell;

  final LibraryEntry entry;

  final double width;

  final bool shelf;

  final bool showSubject;

  void _open() => unawaited(shell.openLibraryDocument(entry.id));

  void _menu(BuildContext context, {Offset? at}) => unawaited(
    showEntryMenu(
      context,
      shell,
      entry,
      anchor: at == null ? anchorRectOf(context) : at & Size.zero,
      startAligned: at != null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final library = shell.services.library;
    final title = (entry.title ?? '').trim().isEmpty
        ? l.untitled
        : entry.title!;
    final now = shell.services.env.clock.now();
    final subject = showSubject ? library.subjectOf(entry) : null;
    final picture = EntryPicture(library: library, entry: entry, shelf: shelf);
    final lines = shelf ? 2 : 1;
    final titleText = Text(
      title,
      maxLines: lines,
      overflow: TextOverflow.ellipsis,
      style: (shelf ? type.subhead : type.body).copyWith(
        fontWeight: FontWeight.w600,
        color: t.text,
      ),
    );
    final edited = Text(
      editedLabel(l, entry.modifiedAt, now),
      maxLines: lines,
      overflow: TextOverflow.ellipsis,
      style: type.footnote.copyWith(color: t.textMuted),
    );
    final trailing = [
      if (entry.favorite) Icon(LucideIcons.star, size: 14, color: t.accent),
      Builder(
        builder: (button) => ChromeButton(
          key: ValueKey('entry:menu:${entry.id}'),
          tooltip: l.entryActions,
          icon: LucideIcons.ellipsis,
          onPressed: () => _menu(button),
        ),
      ),
    ];
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [titleText, const SizedBox(height: 1), edited],
    );
    final Widget face;
    if (shelf) {
      face = SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 3 / 4,
              child: _Sticker(subject: subject, child: picture),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 2, top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: words),
                  ...trailing,
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      final radius = BoardRadii.of(context).card;
      face = SizedBox(
        width: width,
        child: DecoratedBox(
          decoration: BoardShape.decoration(radius: radius, color: t.chrome),
          child: ClipRSuperellipse(
            borderRadius: BorderRadius.all(Radius.circular(radius)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(aspectRatio: 4 / 3, child: picture),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    BoardSpace.m,
                    BoardSpace.s,
                    BoardSpace.xs,
                    BoardSpace.s,
                  ),
                  child: Row(
                    children: [
                      _Mark(entry: entry, subject: subject),
                      const SizedBox(width: BoardSpace.s),
                      Expanded(child: words),
                      ...trailing,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Builder(
      builder: (card) => GestureDetector(
        excludeFromSemantics: true,
        onSecondaryTapUp: (d) => _menu(card, at: d.globalPosition),
        child: BoardPressable(
          key: ValueKey('entry:${entry.id}'),
          scale: true,
          effect: shelf ? PressEffect.dim : PressEffect.darken,
          shape: BoardShape.of(shelf ? 6 : BoardRadii.of(context).card),
          semanticLabel: title,
          onPressed: entry.isTrashed ? () => _menu(card) : _open,
          onLongPress: () => _menu(card),
          child: face,
        ),
      ),
    );
  }
}

class _Sticker extends StatelessWidget {
  const _Sticker({required this.subject, required this.child});

  final LibrarySubject? subject;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = subject;
    if (s == null) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        PositionedDirectional(
          end: BoardSpace.s,
          bottom: BoardSpace.s,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
              boxShadow: BoardTheme.of(context).thumbShadow,
            ),
            child: SubjectBadge.of(s, size: 24),
          ),
        ),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.entry, required this.subject});

  final LibraryEntry entry;
  final LibrarySubject? subject;

  @override
  Widget build(BuildContext context) {
    final s = subject;
    if (s != null) return SubjectBadge.of(s, size: 20);
    return Icon(
      profileIcon(entry.profile),
      size: 18,
      color: BoardTheme.of(context).textMuted,
    );
  }
}

class EntryGrid extends StatelessWidget {
  static const double _wideGrid = 1400;

  const EntryGrid({
    super.key,
    required this.shell,
    required this.entries,
    required this.width,
    this.shelf = false,
    this.showSubject = true,
  });

  final ShellController shell;

  final List<LibraryEntry> entries;

  final double width;

  final bool shelf;

  final bool showSubject;

  @override
  Widget build(BuildContext context) {
    final gap = shelf ? BoardSpace.l : BoardSpace.m;
    final min = shelf ? 150.0 : 200.0;
    final columns = ((width + gap) / (min + gap)).floor().clamp(
      shelf ? 2 : 1,
      width > _wideGrid ? 8 : 6,
    );
    final cardWidth = (width - gap * (columns - 1)) / columns;
    return Wrap(
      spacing: gap,
      runSpacing: shelf ? BoardSpace.xl : gap,
      children: [
        for (final e in entries)
          EntryCard(
            key: ValueKey(e.id),
            shell: shell,
            entry: e,
            width: cardWidth,
            shelf: shelf,
            showSubject: showSubject,
          ),
      ],
    );
  }
}
