library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/widgets.dart';

import '../l10n/generated/app_l10n.dart';
import '../search/handwriting_index.dart';
import '../search/library_search.dart';
import '../shell/shell_controller.dart';
import '../storage/library_store.dart';
import 'entry_card.dart' show profileIcon;
import 'home_parts.dart';

class InsideResults extends StatefulWidget {
  const InsideResults({
    super.key,
    required this.shell,
    required this.typed,
    required this.entries,
    required this.foundTitles,
  });

  final ShellController shell;

  final String typed;

  final List<LibraryEntry> entries;

  final bool foundTitles;

  static const Duration rest = Duration(milliseconds: 250);

  @override
  State<InsideResults> createState() => _InsideResultsState();
}

class _InsideResultsState extends State<InsideResults> {
  List<DocumentMatch> _shown = const [];

  List<DocumentMatch> _found = const [];

  bool _missedHandwriting = false;

  bool _waitsForHandwriting = false;

  HandwritingIndex? get _handwriting => widget.shell.services.handwriting;

  bool _searching = true;
  Timer? _rest;
  StreamSubscription<DocumentMatch>? _reading;

  @override
  void initState() {
    super.initState();
    _handwriting
      ?..searchBegan()
      ..addListener(_begin);
    _begin();
  }

  @override
  void didUpdateWidget(InsideResults old) {
    super.didUpdateWidget(old);
    if (searchQuery(old.typed) != searchQuery(widget.typed) ||
        !_same(old.entries, widget.entries)) {
      _begin();
    }
  }

  static bool _same(List<LibraryEntry> a, List<LibraryEntry> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].modifiedAt != b[i].modifiedAt) {
        return false;
      }
    }
    return true;
  }

  void _begin() {
    _stop();
    _searching = true;
    _rest = Timer(InsideResults.rest, () => unawaited(_search()));
  }

  void _stop() {
    _rest?.cancel();
    _rest = null;
    unawaited(_reading?.cancel());
    _reading = null;
  }

  Future<void> _search() async {
    final typed = widget.typed;
    await widget.shell.flushAll();
    if (!mounted || typed != widget.typed || _reading != null) return;
    _found = [];
    final search = widget.shell.services.search;
    final entries = widget.entries;
    late final StreamSubscription<DocumentMatch> reading;
    reading = _reading = search
        .find(typed, entries)
        .listen(
          (m) => setState(() => _shown = _found = [..._found, m]),
          onDone: () async {
            final missed =
                _found.isEmpty && await search.handwritingIn(entries);
            final waits = await search.handwritingWaitsIn(entries);
            if (!mounted || !identical(_reading, reading)) return;
            setState(() {
              _shown = _found;
              _missedHandwriting = missed;
              _waitsForHandwriting = waits;
              _searching = false;
            });
          },
        );
  }

  @override
  void dispose() {
    _stop();
    _handwriting
      ?..removeListener(_begin)
      ..searchEnded();
    super.dispose();
  }

  Future<void> _open(DocumentMatch match, PageMatch at) async {
    final typed = widget.typed;
    final session = await widget.shell.openLibraryDocument(match.entry.id);
    session?.find.openAt(typed, at.page);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    if (_shown.isEmpty) {
      if (_waitsForHandwriting) return _Reading(l.homeInsideHandwriting);
      if (_searching) return _Reading(l.homeInsideReading);
      if (widget.foundTitles) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MutedLine(l.homeNoMatch(widget.typed)),
          if (_missedHandwriting) ...[
            const SizedBox(height: BoardSpace.xs),
            MutedLine(
              _handwriting?.isAvailable ?? false
                  ? BoardL10n.of(context).findMayMissHandwriting
                  : BoardL10n.of(context).findSkipsHandwriting,
              key: const ValueKey('inside:handwriting'),
            ),
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l.homeInside),
        for (final m in _shown) ...[
          _DocumentGroup(
            key: ValueKey('inside:${m.entry.id}'),
            match: m,
            onOpen: (page) => unawaited(_open(m, page)),
          ),
          const SizedBox(height: BoardSpace.m),
        ],
        if (_waitsForHandwriting)
          _Reading(l.homeInsideHandwriting)
        else if (_searching)
          _Reading(l.homeInsideReading),
      ],
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    key: const ValueKey('inside:reading'),
    children: [
      const CupertinoActivityIndicator(radius: 8),
      const SizedBox(width: BoardSpace.s),
      Expanded(child: MutedLine(text)),
    ],
  );
}

class _DocumentGroup extends StatelessWidget {
  const _DocumentGroup({super.key, required this.match, required this.onOpen});

  final DocumentMatch match;
  final ValueChanged<PageMatch> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final entry = match.entry;
    final title = GroupedRow(
      title: entry.title ?? l.untitled,
      icon: profileIcon(entry.profile),
      iconColor: profileTint(entry.profile, t),
      onTap: () => onOpen(match.pages.first),
    );
    final indent = title.textIndent(context);
    final more = match.pageCount - match.pages.length;
    return GroupedSection(
      children: [
        title,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final p in match.pages)
              _PageRow(page: p, indent: indent, onTap: () => onOpen(p)),
            if (more > 0)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  indent,
                  BoardSpace.xs,
                  GroupedRow.padding(context),
                  BoardSpace.m,
                ),
                child: Text(
                  l.homeInsideMore(more),
                  style: type.footnote.copyWith(color: t.textMuted),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PageRow extends StatelessWidget {
  const _PageRow({
    required this.page,
    required this.indent,
    required this.onTap,
  });

  final PageMatch page;
  final double indent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final l = BoardL10n.of(context);
    final label = page.isSheet
        ? [l.notebookPageNumber(page.index + 1), ?page.title].join(' · ')
        : pageNameOf(l, page.name, page.index);
    final e = page.excerpt;
    return BoardPressable(
      key: ValueKey('inside:page:${page.page}'),
      onPressed: onTap,
      effect: PressEffect.fill,
      hover: true,
      shape: BoardShape.of(0),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: BoardMetrics.of(context).row),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            indent,
            BoardSpace.s - 1,
            GroupedRow.padding(context),
            BoardSpace.s - 1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.footnote.copyWith(color: t.textMuted),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: e.before),
                    TextSpan(
                      text: e.match,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: e.after),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: type.subhead.copyWith(color: t.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
