library;

import 'dart:async';
import 'dart:math' as math;

import 'package:board_core/board_core.dart' show foldForSearch, searchQuery;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../cloud/cloud_status.dart';
import '../feedback/feedback_button.dart';
import '../l10n/generated/app_l10n.dart';
import '../plan/my_account.dart';
import '../plan/plus_pill.dart';
import '../platform/primary_input.dart';
import '../shell/app_menu.dart';
import '../shell/shell_controller.dart';
import '../storage/library_store.dart';
import '../sync/cloud_sync.dart';
import 'backup_nudge.dart';
import 'entry_card.dart';
import 'home_parts.dart';
import 'inside_results.dart';
import 'subject_chips.dart';
import 'tool_cards.dart';

const double homeColumnWidth = 1120;

const double homeMaxWidth = 2000;

double homeContentWidth(double room) =>
    math.min(room, (room * 0.8).clamp(homeColumnWidth, homeMaxWidth));

const double homeSearchMaxWidth = 720;

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.shell});

  final ShellController shell;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final TextEditingController _search = TextEditingController(
    text: widget.shell.homeSearch.value,
  );
  bool _trash = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearch);
  }

  void _onSearch() {
    if (_search.text == widget.shell.homeSearch.value) return;
    setState(() => widget.shell.homeSearch.value = _search.text);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _showTrash() => setState(() => _trash = true);

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final t = BoardTheme.of(context);
    return ColoredBox(
      color: t.chromeAlt,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          shell.services.library,
          shell.homeSubject,
          shell.services.plan,
          shell.services.settings,
          shell.services.sync,
          shell.services.cloud,
        ]),
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) {
            final margin = BoardMetrics.screenMargin(box.maxWidth);
            final width = homeContentWidth(
              math.max(0.0, box.maxWidth - 2 * margin),
            );
            final frame = math.min(box.maxWidth, width + 2 * margin);
            return Center(
              child: SizedBox(
                width: frame,
                child: _trash
                    ? _trashScreen(context, width, margin)
                    : _mainScreen(context, width, margin),
              ),
            );
          },
        ),
      ),
    );
  }

  ({bool feedback, bool pill}) _headerRoom(BuildContext context, double width) {
    final services = widget.shell.services;
    final button = math.max(
      BoardMetrics.of(context).bar,
      BoardDensity.of(context).minTarget,
    );
    final pill = PlusPill.shows(services.plan) ? PlusPill.extent(context) : 0.0;
    final sync = services.sync;
    final cloudCopy = sync != null && sync.state != CloudSyncState.signedOut;
    final fixed = 2 + (services.cloud == null ? 0 : 1) + (cloudCopy ? 1 : 0);
    final left = width - BoardSpace.m - fixed * button - pill;
    return (feedback: left >= button, pill: left >= 0);
  }

  Widget _mainScreen(BuildContext context, double width, double margin) {
    final l = AppL10n.of(context);
    final shell = widget.shell;
    final t = BoardTheme.of(context);
    final library = shell.services.library;
    final room = _headerRoom(context, width);
    return BoardRootScreen(
      key: const ValueKey('home:scroll'),
      title: l.homeTitle,
      actions: [
        PlusPill(
          plan: shell.services.plan,
          style: room.pill ? PlusPillStyle.regular : PlusPillStyle.glyph,
        ),
        if (shell.services.sync case final sync?)
          CloudStatusButton(
            sync: sync,
            onOpen: () => unawaited(shell.prompts?.showSettings()),
          ),
        AppMenuButton(
          key: const ValueKey('home:new'),
          tooltip: l.homeNewTooltip,
          icon: LucideIcons.plus,
          foreground: t.accent,
          entries: (c) => homeNewEntries(c, shell),
        ),
        if (shell.services.cloud case final cloud? when room.feedback)
          FeedbackButton(cloud: cloud, id: 'home:feedbackQuick'),
        AppMenuButton(
          key: const ValueKey('home:more'),
          tooltip: l.homeMore,
          icon: LucideIcons.ellipsis,
          entries: (c) => homeMoreEntries(
            c,
            shell,
            trashCount: library.trash.length,
            onTrash: _showTrash,
          ),
        ),
        if (shell.services.cloud case final cloud?)
          AccountButton(
            account: cloud,
            plan: shell.services.plan,
            onSettings: () => unawaited(shell.prompts?.showSettings()),
          ),
      ],
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(margin, BoardSpace.xs, margin, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _content(context, width),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _content(BuildContext context, double width) {
    final l = AppL10n.of(context);
    final shell = widget.shell;
    final library = shell.services.library;
    final touch = touchIsPrimaryInput;
    final search = [
      if (library.documents.isNotEmpty) ...[
        Align(
          key: const ValueKey('home:searchRow'),
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: width > homeColumnWidth
                  ? homeSearchMaxWidth
                  : double.infinity,
            ),
            child: BoardSearchField(
              key: const ValueKey('home:search'),
              controller: _search,
              placeholder: l.homeSearch,
              onCancel: _search.clear,
            ),
          ),
        ),
        const SizedBox(height: BoardSpace.l),
      ],
    ];
    if (_search.text.trim().isNotEmpty) {
      return [...search, ..._results(context, width, touch)];
    }
    final phoneCompact =
        library.documents.isNotEmpty && width < ToolCards.rowMinWidth;
    return [
      ToolCards(shell: shell, width: width, compact: phoneCompact),
      const SizedBox(height: BoardSpace.xl),
      if (backupNudgeCount(shell.services) case final count?) ...[
        BackupNudge(shell: shell, count: count),
        const SizedBox(height: BoardSpace.l),
      ],
      ...search,
      ..._library(context, width, touch),
      if (!phoneCompact) ...[
        const SizedBox(height: BoardSpace.xl + 4),
        SectionTitle(l.homeTemplates),
        HomeTemplates(shell: shell),
      ],
    ];
  }

  List<Widget> _results(BuildContext context, double width, bool touch) {
    final l = AppL10n.of(context);
    final shell = widget.shell;
    final library = shell.services.library;
    final subject = library.subject(shell.homeSubject.value);
    final query = searchQuery(_search.text);
    final all = library.documentsIn(subject?.id);
    final docs = [
      for (final e in all)
        if (foldForSearch(e.title ?? l.untitled).contains(query)) e,
    ];
    return [
      if (docs.isNotEmpty) ...[
        EntryGrid(
          shell: shell,
          entries: docs,
          width: width,
          shelf: touch,
          showSubject: subject == null,
        ),
        const SizedBox(height: BoardSpace.xl),
      ],
      ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: width > homeColumnWidth
              ? homeSearchMaxWidth
              : double.infinity,
        ),
        child: InsideResults(
          shell: shell,
          typed: _search.text.trim(),
          entries: all,
          foundTitles: docs.isNotEmpty,
        ),
      ),
    ];
  }

  List<Widget> _library(BuildContext context, double width, bool touch) {
    final l = AppL10n.of(context);
    final shell = widget.shell;
    final library = shell.services.library;
    final subject = library.subject(shell.homeSubject.value);
    bool inSubject(LibraryEntry e) =>
        subject == null || e.subject == subject.id;
    final docs = library.documentsIn(subject?.id);
    final favorites = library.favorites.where(inSubject).toList();
    final trashCount = library.trash.length;
    Widget grid(List<LibraryEntry> entries) => EntryGrid(
      shell: shell,
      entries: entries,
      width: width,
      shelf: touch,
      showSubject: subject == null,
    );
    final String? empty;
    if (library.documents.isEmpty) {
      empty = l.homeEmpty;
    } else if (subject != null && docs.isEmpty) {
      empty = l.homeSubjectEmpty(subject.name);
    } else {
      empty = null;
    }
    return [
      if (library.documents.isNotEmpty || library.subjects.isNotEmpty) ...[
        SubjectChips(shell: shell, selected: subject?.id),
        const SizedBox(height: BoardSpace.l),
      ],
      if (favorites.isNotEmpty) ...[
        SectionTitle(l.homeFavorites),
        grid(favorites),
        const SizedBox(height: BoardSpace.xl),
      ],
      SectionTitle(subject?.name ?? l.homeRecent),
      if (empty != null) MutedLine(empty) else grid(docs),
      if (trashCount > 0) ...[
        const SizedBox(height: BoardSpace.xl),
        GroupedSection(
          children: [
            GroupedRow(
              key: const ValueKey('home:trash'),
              title: l.homeTrash,
              icon: LucideIcons.trash2,
              iconColor: BoardTheme.of(context).textMuted,
              value: '$trashCount',
              chevron: true,
              onTap: _showTrash,
            ),
          ],
        ),
      ],
    ];
  }

  Widget _trashScreen(BuildContext context, double width, double margin) {
    final l = AppL10n.of(context);
    final library = widget.shell.services.library;
    final trash = library.trash;
    return BoardPushedScreen(
      key: const ValueKey('home:trashScreen'),
      title: l.homeTrash,
      onBack: () => setState(() => _trash = false),
      body: Builder(
        builder: (context) {
          final media = MediaQuery.of(context);
          return ListView(
            padding: EdgeInsets.fromLTRB(
              margin,
              media.padding.top + BoardSpace.s,
              margin,
              media.padding.bottom + BoardSpace.l,
            ),
            children: [
              MutedLine(l.homeTrashNote(trashRetention.inDays)),
              const SizedBox(height: BoardSpace.l),
              if (trash.isEmpty)
                MutedLine(l.homeTrashEmpty)
              else
                EntryGrid(
                  shell: widget.shell,
                  entries: trash,
                  width: width,
                  shelf: touchIsPrimaryInput,
                ),
            ],
          );
        },
      ),
    );
  }
}
