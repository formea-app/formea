library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_ui.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/buttons.dart';
import '../widgets/chrome_button.dart';
import '../widgets/popover.dart';
import '../widgets/segmented.dart';
import '../widgets/sheet.dart';
import 'add_page_sheet.dart';
import 'notebook_surface.dart';
import 'notebook_tiles.dart';
import 'page_contents.dart';
import 'page_menu.dart';
import 'page_navigator_parts.dart';
import 'page_thumbnails.dart';
import 'page_title_sheet.dart';
import 'paper_names.dart';

const Size pageNavigatorPanelSize = Size(460, 640);

Future<void> showPageNavigator(
  BuildContext context,
  EditorController controller, {
  Rect? anchor,
  AssetImages? images,
  PageBackdrops? backdrops,
}) => showNotebookSurface<void>(
  context: context,
  anchor: anchor,
  startFull: true,
  panelSize: pageNavigatorPanelSize,
  builder: (c, inSheet) => PageNavigator(
    controller: controller,
    asList: inSheet,
    images: images,
    backdrops: backdrops,
    onClose: () => closeRouteOf(c),
    onAddPage: inSheet
        ? (_) {
            closeRouteOf(c);
            if (context.mounted) showAddPageSheet(context, controller);
          }
        : null,
  ),
);

class PageNavigator extends StatefulWidget {
  const PageNavigator({
    super.key,
    required this.controller,
    this.asList = false,
    this.images,
    this.backdrops,
    this.onClose,
    this.onAddPage,
  });

  final EditorController controller;

  final bool asList;

  final AssetImages? images;

  final PageBackdrops? backdrops;

  final VoidCallback? onClose;

  final ValueChanged<BuildContext>? onAddPage;

  @override
  State<PageNavigator> createState() => _PageNavigatorState();
}

class _PageNavigatorState extends State<PageNavigator> {
  late final PageThumbnails _thumbs = PageThumbnails(
    controller: widget.controller,
    images: widget.images,
    backdrops: widget.backdrops,
  );

  bool _contents = false;

  ScrollController? _scroll;

  ScrollController _scrollAt(double offset) =>
      _scroll ??= ScrollController(initialScrollOffset: math.max(0, offset));

  @override
  void dispose() {
    _scroll?.dispose();
    _thumbs.dispose();
    super.dispose();
  }

  EditorController get _c => widget.controller;

  void _open(NodeId id) {
    goToPage(_c, id);
    if (widget.asList) widget.onClose?.call();
  }

  void _addPage(BuildContext entry) {
    final add = widget.onAddPage;
    if (add != null) {
      add(entry);
    } else {
      showAddPageSheet(entry, _c, anchor: anchorRectOf(entry));
    }
  }

  void _menu(BuildContext button, NodeId id) => showPageMenu(
    button,
    _c,
    id,
    onTitle: () {
      if (mounted) showPageTitleSheet(context, _c, id);
    },
    onChangePaper: () {
      if (!mounted) return;
      showAddPageSheet(
        context,
        _c,
        mode: AddPageMode.changePaper,
        anchor: anchorRectOf(context),
      );
    },
  );

  String _paperName(BoardL10n l, PageNode page) =>
      page.paperSize == null ? '' : paperTemplateName(l, page.paper ?? 'blank');

  @override
  Widget build(BuildContext context) => EditorBuilder(
    controller: _c,
    flags: EditorChange.page | EditorChange.document,
    builder: (context, c, _) {
      final l = BoardL10n.of(context);
      final lines = documentOutline(c.document);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoardSheetHeader(
            title: l.notebookPagesTitle,
            trailing: widget.onClose == null
                ? null
                : BoardButton(
                    key: const ValueKey('pages:done'),
                    label: l.doneLabel,
                    style: BoardButtonStyle.plain,
                    size: BoardButtonSize.medium,
                    onPressed: widget.onClose,
                  ),
          ),
          if (lines.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                notebookPadding,
                0,
                notebookPadding,
                BoardSpace.m,
              ),
              child: BoardSegmented<bool>(
                key: const ValueKey('pages:tabs'),
                segments: [
                  Segment(false, l.notebookPagesTitle),
                  Segment(true, l.notebookContentsTab),
                ],
                selected: _contents,
                onChanged: (v) => setState(() => _contents = v),
              ),
            ),
          Expanded(
            child: _contents && lines.isNotEmpty
                ? PageContents(controller: c, lines: lines, onOpen: _open)
                : widget.asList
                ? _list(context, l)
                : _grid(context, l),
          ),
        ],
      );
    },
  );

  Widget _list(BuildContext context, BoardL10n l) {
    final pages = _c.document.pages;
    final current = _c.pageIndex;
    final t = BoardTheme.of(context);
    final target = BoardDensity.of(context).minTarget;
    return ReorderableListView.builder(
      key: const ValueKey('pages:list'),
      scrollController: _scrollAt((current - 1) * pageRowExtent),
      buildDefaultDragHandles: false,
      itemExtent: pageRowExtent,
      padding: const EdgeInsets.only(bottom: BoardSpace.l),
      itemCount: pages.length,
      onReorderItem: (from, to) => movePage(_c, pages[from].id, to),
      proxyDecorator: _lifted,
      footer: Builder(
        builder: (entry) => AddPageRow(
          label: CommandUi.label(l, 'page.add'),
          onTap: () => _addPage(entry),
        ),
      ),
      itemBuilder: (context, i) {
        final page = pages[i];
        final on = i == current;
        final number = l.notebookPageNumber(i + 1);
        final title = page.title;
        final about = on ? l.notebookCurrentPage : _paperName(l, page);
        return ReorderableDelayedDragStartListener(
          key: ValueKey('pages:row:${page.id.value}'),
          index: i,
          child: Semantics(
            button: true,
            selected: on,
            label: title == null ? number : '$number, $title',
            value: about,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _open(page.id),
              child: PageRow(
                thumbnail: PageThumbnail(thumbnails: _thumbs, page: page),
                title: title ?? number,
                detail: [
                  if (title != null) number,
                  if (about.isNotEmpty && (title == null || !on)) about,
                ].join(' · '),
                detailKey: ValueKey('pages:detail:${page.id.value}'),
                current: on,
                last: i == pages.length - 1,
                trailing: [
                  Builder(
                    builder: (b) => ChromeButton(
                      key: ValueKey('pages:menu:${page.id.value}'),
                      tooltip: l.notebookPageMenuLabel,
                      icon: LucideIcons.ellipsis,
                      round: true,
                      onPressed: () => _menu(b, page.id),
                    ),
                  ),
                  ReorderableDragStartListener(
                    index: i,
                    child: Tooltip(
                      message: l.notebookReorderHint,
                      child: SizedBox.square(
                        dimension: target,
                        child: Icon(
                          LucideIcons.gripVertical,
                          size: BoardMetrics.of(context).glyph,
                          color: t.textFaint,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _lifted(Widget child, int index, Animation<double> animation) =>
      AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          final t = BoardTheme.of(context);
          final lift = Curves.easeOut.transform(animation.value);
          return Transform.scale(
            scale: 1 + 0.03 * lift,
            child: DecoratedBox(
              decoration: BoardShape.decoration(
                radius: BoardRadii.of(context).card,
                color: t.raised,
                shadows: lift > 0 ? t.floatingShadow : null,
              ),
              child: child,
            ),
          );
        },
      );

  Widget _grid(BuildContext context, BoardL10n l) {
    final pages = _c.document.pages;
    final current = _c.pageIndex;
    final first = pages.isEmpty ? null : pages.first.paperSize;
    final delegate = NotebookTileGridDelegate(
      maxExtent: 136,
      previewRatio: first == null ? 4 / 3 : sheetPreviewRatio(first.x, first.y),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth - 2 * notebookPadding;
        final tile = delegate.tileWidth(width);
        final count = math.max(
          1,
          ((width + delegate.spacing) / (delegate.maxExtent + delegate.spacing))
              .ceil(),
        );
        final rowExtent =
            tile * delegate.previewRatio +
            delegate.labelExtent +
            delegate.runSpacing;
        final row = current ~/ count;
        return CustomScrollView(
          key: const ValueKey('pages:grid'),
          controller: _scrollAt((row - 0.5) * rowExtent),
          slivers: [
            notebookGrid(
              delegate: delegate,
              count: pages.length + 1,
              builder: (context, i) {
                if (i == pages.length) {
                  return Builder(
                    builder: (entry) => NotebookTile(
                      key: const ValueKey('pages:add'),
                      label: CommandUi.label(l, 'page.add'),
                      onTap: () => _addPage(entry),
                      preview: const AddPagePreview(),
                    ),
                  );
                }
                final page = pages[i];
                return Stack(
                  key: ValueKey('pages:tile:${page.id.value}'),
                  children: [
                    Positioned.fill(
                      child: NotebookTile(
                        label: page.title == null
                            ? l.notebookPageNumber(i + 1)
                            : '${i + 1} · ${page.title}',
                        semanticLabel: [
                          l.notebookPageNumber(i + 1),
                          ?page.title,
                        ].join(', '),
                        selected: i == current,
                        onTap: () => _open(page.id),
                        preview: PageThumbnail(thumbnails: _thumbs, page: page),
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Builder(
                        builder: (b) => PageMenuBadge(
                          key: ValueKey('pages:menu:${page.id.value}'),
                          tooltip: l.notebookPageMenuLabel,
                          onPressed: () => _menu(b, page.id),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: BoardSpace.l)),
          ],
        );
      },
    );
  }
}
