library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../commands/command_ui.dart';
import '../l10n/generated/board_l10n.dart';
import '../library/shape_search.dart';
import '../library/shape_tile.dart';
import '../menu/menu_parts.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/buttons.dart';
import '../widgets/capsule.dart';
import '../widgets/popover.dart';
import '../widgets/surfaces.dart';
import 'shape_browser.dart';

Future<void> showShapesPopover(
  BuildContext context,
  EditorController controller,
  Rect anchor,
) => showBoardPopover<void>(
  context: context,
  anchor: anchor,
  preferAbove: true,
  builder: (_) => ShapesPopover(controller: controller),
);

final Expando<String> _lastLibrary = Expando();

class ShapesPopover extends StatefulWidget {
  const ShapesPopover({super.key, required this.controller});

  final EditorController controller;

  static const int maxTabs = 4;

  @override
  State<ShapesPopover> createState() => _ShapesPopoverState();
}

class _ShapesPopoverState extends State<ShapesPopover> {
  List<ShapeLibrary> _libraries() {
    final c = widget.controller;
    final all = c.shapes.libraries;
    final ids = c.profile.libraries.take(ShapesPopover.maxTabs);
    final out = [for (final id in ids) ...all.where((l) => l.id == id)];
    return out.isEmpty ? all.take(1).toList() : out;
  }

  void _close() {
    if (mounted) closeRouteOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final libraries = _libraries();
    final last = _lastLibrary[widget.controller];
    final tab = math.max(0, libraries.indexWhere((l) => l.id == last));
    final shapes = libraries.isEmpty
        ? const <ShapeDef>[]
        : libraries[tab].shapes;
    return PopoverSurface(
      child: SizedBox(
        width: 6 * (BoardMetrics.thumbnail + 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LibraryTabs(
              libraries: libraries,
              selected: tab,
              onSelected: (i) => setState(
                () => _lastLibrary[widget.controller] = libraries[i].id,
              ),
            ),
            const SizedBox(height: BoardSpace.s),
            Flexible(
              child: _ShapeGrid(
                key: ValueKey(libraries[tab].id),
                controller: widget.controller,
                shapes: shapes,
                onUsed: _close,
              ),
            ),
            const SizedBox(height: BoardSpace.xs),
            const MenuHairline(),
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: BoardButton(
                      key: const ValueKey('shapes:all'),
                      label: l.allShapes,
                      style: BoardButtonStyle.plain,
                      size: BoardButtonSize.medium,
                      onPressed: () {
                        final navigator = Navigator.of(context);
                        final browserContext = navigator.context;
                        navigator.pop();
                        showShapeBrowser(browserContext, widget.controller);
                      },
                    ),
                  ),
                ),
                if (shapes.any((s) => s.isWired))
                  BoardButton(
                    key: const ValueKey('shapes:wire'),
                    label: CommandUi.label(l, 'tool.wire'),
                    icon: CommandUi.icon('tool.wire'),
                    style: BoardButtonStyle.plain,
                    size: BoardButtonSize.medium,
                    onPressed: () {
                      widget.controller.run('tool.wire');
                      _close();
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryTabs extends StatefulWidget {
  const _LibraryTabs({
    required this.libraries,
    required this.selected,
    required this.onSelected,
  });

  final List<ShapeLibrary> libraries;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  State<_LibraryTabs> createState() => _LibraryTabsState();
}

class _LibraryTabsState extends State<_LibraryTabs> {
  final GlobalKey _open = GlobalKey();

  @override
  void initState() {
    super.initState();
    _reveal(Duration.zero);
  }

  @override
  void didUpdateWidget(_LibraryTabs old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _reveal(BoardMotion.settle);
  }

  void _reveal(Duration duration) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final tab = _open.currentContext;
        if (tab == null || Scrollable.maybeOf(tab) == null) return;
        Scrollable.ensureVisible(tab, alignment: 0.5, duration: duration);
      });

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final tabs = [
      for (final (i, library) in widget.libraries.indexed)
        KeyedSubtree(
          key: i == widget.selected ? _open : null,
          child: FilterCapsule(
            key: ValueKey('shapes:tab:${library.id}'),
            label: libraryLabel(l, library),
            selected: i == widget.selected,
            onPressed: () => widget.onSelected(i),
          ),
        ),
    ];
    if (!BoardDensity.of(context).isTouch) {
      return Wrap(spacing: BoardSpace.s, children: tabs);
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(spacing: BoardSpace.s, children: tabs),
    );
  }
}

class _ShapeGrid extends StatefulWidget {
  const _ShapeGrid({
    super.key,
    required this.controller,
    required this.shapes,
    required this.onUsed,
  });

  final EditorController controller;
  final List<ShapeDef> shapes;
  final VoidCallback onUsed;

  @override
  State<_ShapeGrid> createState() => _ShapeGridState();
}

class _ShapeGridState extends State<_ShapeGrid> {
  static const int _rows = 4;
  static const double _gap = 4;

  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final named = BoardDensity.of(context).isTouch;
    final row = named
        ? ShapeTile.namedHeight(context)
        : BoardMetrics.thumbnail + 2;
    return LayoutBuilder(
      builder: (context, box) {
        final fit = ((box.maxHeight + _gap) / (row + _gap)).floor();
        final height = fit < 1
            ? box.maxHeight
            : math.min(fit, _rows) * (row + _gap) - _gap;
        return SizedBox(
          height: height,
          child: Scrollbar(
            controller: _scroll,
            thumbVisibility: true,
            child: GridView.builder(
              controller: _scroll,
              padding: const EdgeInsetsDirectional.only(end: BoardSpace.s),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: named ? 92 : BoardMetrics.thumbnail + 6,
                mainAxisExtent: row,
                mainAxisSpacing: _gap,
                crossAxisSpacing: _gap,
              ),
              itemCount: widget.shapes.length,
              itemBuilder: (context, i) => Center(
                child: ShapeTile(
                  key: ValueKey(widget.shapes[i].id),
                  controller: widget.controller,
                  def: widget.shapes[i],
                  onUsed: widget.onUsed,
                  showName: named,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
