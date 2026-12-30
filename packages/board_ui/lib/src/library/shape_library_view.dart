library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/capsule.dart';
import '../widgets/chrome_button.dart';
import 'my_shapes.dart';
import 'search_field.dart';
import 'shape_search.dart';
import 'shape_tile.dart';

class ShapeLibraryView extends StatefulWidget {
  const ShapeLibraryView({
    super.key,
    required this.controller,
    this.onUsed,
    this.onPicked,
    this.autofocusSearch = false,
    this.expandAll = false,
  });

  final EditorController controller;

  final VoidCallback? onUsed;

  final ValueChanged<ShapeDef>? onPicked;

  final bool autofocusSearch;

  final bool expandAll;

  @override
  State<ShapeLibraryView> createState() => _ShapeLibraryViewState();
}

class _ShapeLibraryViewState extends State<ShapeLibraryView> {
  final TextEditingController _query = TextEditingController();
  final Set<String> _toggled = {};

  String? _only;
  void Function()? _unlistenRegistry;
  ShapeSearchIndex? _index;
  List<ShapeLibrary>? _indexedLibraries;
  BoardL10n? _indexedL10n;
  ProfileSpec? _indexedProfile;

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
    _listenRegistry();
  }

  @override
  void didUpdateWidget(ShapeLibraryView old) {
    super.didUpdateWidget(old);
    if (!identical(old.controller, widget.controller)) {
      _unlistenRegistry?.call();
      _listenRegistry();
    }
  }

  void _listenRegistry() {
    final shapes = widget.controller.shapes;
    if (shapes is MapShapeRegistry) {
      _unlistenRegistry = shapes.changed.listen((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _unlistenRegistry?.call();
    _query.dispose();
    super.dispose();
  }

  List<ShapeLibrary> _ordered(EditorController c, String? mine) {
    final all = [
      for (final l in c.shapes.libraries)
        if (l.shapes.isNotEmpty || l.id == mine) l,
    ];
    final first = c.profile.libraries;
    return [
      for (final id in first) ...all.where((l) => l.id == id),
      for (final l in all)
        if (l.id == mine && !first.contains(l.id)) l,
      for (final l in all)
        if (!first.contains(l.id) && l.id != mine) l,
    ];
  }

  ShapeSearchIndex _indexFor(List<ShapeLibrary> libraries, BoardL10n l) {
    final all = widget.controller.shapes.libraries;
    final profile = widget.controller.profile;
    if (_index == null ||
        !identical(_indexedLibraries, all) ||
        !identical(_indexedL10n, l) ||
        !identical(_indexedProfile, profile)) {
      _index = ShapeSearchIndex(libraries, l);
      _indexedLibraries = all;
      _indexedL10n = l;
      _indexedProfile = profile;
    }
    return _index!;
  }

  bool _expanded(EditorController c, ShapeLibrary lib, String? mine) {
    final byDefault =
        widget.expandAll ||
        lib.id == mine ||
        c.profile.libraries.contains(lib.id);
    return _toggled.contains(lib.id) ? !byDefault : byDefault;
  }

  void _toggle(String id) => setState(() {
    if (!_toggled.remove(id)) _toggled.add(id);
  });

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: widget.controller,
    flags: EditorChange.tool | EditorChange.settings,
    builder: (context, c, _) {
      final l = BoardL10n.of(context);
      final scope = widget.onPicked == null
          ? MyShapesScope.maybeOf(context)
          : null;
      final mine = scope?.libraryId;
      final libraries = _ordered(c, mine);
      final query = _query.text.trim();
      final slivers = <Widget>[];
      final only = libraries.any((lib) => lib.id == _only) ? _only : null;
      if (query.isNotEmpty) {
        final hits = _indexFor(libraries, l).search(query);
        if (hits.isEmpty) {
          slivers.add(
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(BoardSpace.l),
                child: Text(
                  l.noShapesFound(query),
                  style: BoardType.of(
                    context,
                  ).subhead.copyWith(color: BoardTheme.of(context).textMuted),
                ),
              ),
            ),
          );
        } else {
          slivers.add(_grid(c, [for (final h in hits) h.def]));
        }
      } else {
        final shown = only == null
            ? libraries
            : libraries.where((lib) => lib.id == only).toList();
        for (final lib in shown) {
          final open = only != null || _expanded(c, lib, mine);
          if (only == null) {
            slivers.add(
              SliverToBoxAdapter(
                child: _SectionHeader(
                  title: libraryLabel(l, lib),
                  count: lib.shapes.length,
                  expanded: open,
                  onToggle: () => _toggle(lib.id),
                ),
              ),
            );
          }
          if (open && scope != null && lib.id == mine) {
            slivers.add(
              SliverToBoxAdapter(
                child: MyShapesActionsRow(
                  scope: scope,
                  controller: c,
                  count: lib.shapes.length,
                ),
              ),
            );
          }
          if (open) slivers.addAll(_categorised(c, lib.shapes));
        }
      }
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BoardSpace.m,
              BoardSpace.s,
              BoardSpace.m,
              BoardSpace.xs,
            ),
            child: SearchField(
              controller: _query,
              hint: l.searchShapesHint,
              clearTooltip: l.clearSearch,
              autofocus: widget.autofocusSearch,
            ),
          ),
          if (libraries.length > 1 && query.isEmpty)
            _LibraryFilter(
              libraries: libraries,
              only: only,
              onChanged: (id) => setState(() => _only = id),
            ),
          Expanded(
            child: Scrollbar(
              child: CustomScrollView(
                slivers: [
                  ...slivers,
                  const SliverToBoxAdapter(
                    child: SizedBox(height: BoardSpace.s),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );

  List<Widget> _categorised(EditorController c, List<ShapeDef> defs) {
    if (!defs.any((d) => d.category != null)) return [_grid(c, defs)];
    final out = <Widget>[];
    var start = 0;
    for (var i = 1; i <= defs.length; i++) {
      if (i < defs.length && defs[i].category == defs[start].category) {
        continue;
      }
      final category = defs[start].category;
      if (category != null) {
        out.add(SliverToBoxAdapter(child: _CategoryHeading(category)));
      }
      out.add(_grid(c, defs.sublist(start, i)));
      start = i;
    }
    return out;
  }

  Widget _grid(EditorController c, List<ShapeDef> defs) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
    sliver: SliverLayoutBuilder(
      builder: (context, box) {
        final named =
            BoardDensity.of(context).isTouch &&
            box.crossAxisExtent >= _roomForNames;
        return SliverGrid(
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: named ? _namedTile : BoardMetrics.thumbnail,
            mainAxisExtent: named ? ShapeTile.namedHeight(context) : null,
            mainAxisSpacing: named ? BoardSpace.s : 2,
            crossAxisSpacing: named ? BoardSpace.xs : 2,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => Center(
              child: ShapeTile(
                key: ValueKey(defs[i].id),
                controller: c,
                def: defs[i],
                onUsed: widget.onUsed,
                onPicked: widget.onPicked,
                showName: named,
              ),
            ),
            childCount: defs.length,
          ),
        );
      },
    ),
  );

  static const double _roomForNames = 280;

  static const double _namedTile = 92;
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.count,
    required this.expanded,
    required this.onToggle,
  });

  final String title;
  final int count;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final l = BoardL10n.of(context);
    final type = BoardType.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: BoardSpace.xs,
        vertical: 2,
      ),
      child: ChromeButton(
        tooltip: expanded
            ? l.librarySectionHide(title)
            : l.librarySectionShow(title),
        semanticLabel: title,
        width: double.infinity,
        onPressed: onToggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: BoardSpace.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.headline.copyWith(color: t.text),
                ),
              ),
              Text(
                NumberFormat.decimalPattern(
                  Localizations.localeOf(context).toLanguageTag(),
                ).format(count),
                style: type.subhead.copyWith(color: t.textMuted),
              ),
              const SizedBox(width: BoardSpace.xs),
              Icon(
                expanded ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                size: type.subhead.fontSize,
                color: t.textFaint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryHeading extends StatelessWidget {
  const _CategoryHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      BoardSpace.m,
      BoardSpace.s,
      BoardSpace.s,
      2,
    ),
    child: Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: BoardType.of(
        context,
      ).footnote.copyWith(color: BoardTheme.of(context).textMuted),
    ),
  );
}

class _LibraryFilter extends StatelessWidget {
  const _LibraryFilter({
    required this.libraries,
    required this.only,
    required this.onChanged,
  });

  final List<ShapeLibrary> libraries;
  final String? only;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    Widget capsule(String key, String label, String? id) => Padding(
      padding: const EdgeInsetsDirectional.only(end: BoardSpace.s),
      child: FilterCapsule(
        key: ValueKey('library:filter:$key'),
        label: label,
        selected: only == id,
        onPressed: () => onChanged(id),
      ),
    );
    return Semantics(
      container: true,
      label: l.librariesToggle,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: BoardSpace.m),
        child: Row(
          children: [
            capsule('all', l.libraryFilterAll, null),
            for (final lib in libraries)
              capsule(lib.id, libraryLabel(l, lib), lib.id),
          ],
        ),
      ),
    );
  }
}
