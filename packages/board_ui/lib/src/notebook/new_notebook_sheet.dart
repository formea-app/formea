library;

import 'dart:math' as math;

import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/buttons.dart';
import '../widgets/popover.dart';
import '../widgets/segmented.dart';
import '../widgets/sheet.dart';
import '../widgets/text_field.dart';
import 'notebook_pickers.dart';
import 'notebook_setup.dart';
import 'notebook_surface.dart';
import 'notebook_tiles.dart';

enum NewNotebookTab { paper, cover }

const Size newNotebookPanelSize = Size(760, 660);

Future<NotebookSetup?> showNewNotebookSheet(
  BuildContext context, {
  NotebookSetup initial = const NotebookSetup(),
}) => showNotebookSurface<NotebookSetup>(
  context: context,
  startFull: true,
  panelSize: newNotebookPanelSize,
  builder: (c, inSheet) => NewNotebookSheet(initial: initial, wide: !inSheet),
);

class NewNotebookSheet extends StatefulWidget {
  const NewNotebookSheet({
    super.key,
    this.initial = const NotebookSetup(),
    this.wide = false,
    this.initialTab = NewNotebookTab.paper,
    this.onCreate,
    this.onClose,
  });

  final NotebookSetup initial;

  final bool wide;

  final NewNotebookTab initialTab;

  final ValueChanged<NotebookSetup>? onCreate;

  final VoidCallback? onClose;

  @override
  State<NewNotebookSheet> createState() => _NewNotebookSheetState();
}

class _NewNotebookSheetState extends State<NewNotebookSheet> {
  late NotebookSetup _setup = widget.initial;
  late NewNotebookTab _tab = widget.initialTab;
  final ScrollController _scroll = ScrollController();
  late final TextEditingController _name =
      TextEditingController(text: widget.initial.title)
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.initial.title.length,
        );

  @override
  void initState() {
    super.initState();
    _name.addListener(_onName);
  }

  @override
  void dispose() {
    _name
      ..removeListener(_onName)
      ..dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onName() {
    if (_name.text != _setup.title) {
      setState(() => _setup = _setup.copyWith(title: _name.text));
    }
  }

  void _update(NotebookSetup Function(NotebookSetup) change) =>
      setState(() => _setup = change(_setup));

  void _create() {
    final done = widget.onCreate;
    if (done != null) {
      done(_setup);
    } else {
      Navigator.of(context).pop(_setup);
    }
  }

  void _close() {
    final close = widget.onClose;
    if (close != null) {
      close();
    } else {
      closeRouteOf(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final t = BoardTheme.of(context);
    final tabs = BoardSegmented<NewNotebookTab>(
      key: const ValueKey('notebook:tabs'),
      segments: [
        Segment(NewNotebookTab.paper, l.notebookPaperTab),
        Segment(NewNotebookTab.cover, l.notebookCoverTab),
      ],
      selected: _tab,
      onChanged: (v) {
        setState(() => _tab = v);
        if (_scroll.hasClients) _scroll.jumpTo(0);
      },
    );
    final content = switch (_tab) {
      NewNotebookTab.cover => coverTabSlivers(l, _setup, _update),
      NewNotebookTab.paper => paperTabSlivers(l, _setup, _update),
    };
    final pinnedTabs = SliverPersistentHeader(
      pinned: true,
      delegate: _PinnedBar(
        height: BoardMetrics.of(context).segmented + 2 * BoardSpace.s,
        color: t.raised,
        child: tabs,
      ),
    );
    final createBar = Padding(
      padding: const EdgeInsets.fromLTRB(
        notebookPadding,
        BoardSpace.s,
        notebookPadding,
        BoardSpace.m,
      ),
      child: widget.wide
          ? Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SizedBox(width: 220, child: _createButton(l)),
            )
          : _createButton(l),
    );
    final header = BoardSheetHeader(title: l.notebookNewTitle, onClose: _close);
    if (!widget.wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final short = box.maxHeight < _roomForPreview;
                return CustomScrollView(
                  key: const ValueKey('notebook:scroll'),
                  controller: _scroll,
                  slivers: [
                    notebookBox(
                      Padding(
                        padding: const EdgeInsets.only(top: BoardSpace.xs),
                        child: _nameField(l),
                      ),
                    ),
                    if (!short)
                      notebookBox(
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: BoardSpace.l,
                          ),
                          child: _Preview(setup: _setup, height: 128),
                        ),
                      ),
                    pinnedTabs,
                    ...content,
                    const SliverToBoxAdapter(
                      child: SizedBox(height: BoardSpace.l),
                    ),
                  ],
                );
              },
            ),
          ),
          createBar,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 280,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(notebookPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _nameField(l),
                      const SizedBox(height: BoardSpace.xl),
                      _Preview(setup: _setup, height: 164),
                    ],
                  ),
                ),
              ),
              Container(width: BoardShape.hairline(context), color: t.border),
              Expanded(
                child: CustomScrollView(
                  key: const ValueKey('notebook:scroll'),
                  controller: _scroll,
                  slivers: [
                    pinnedTabs,
                    ...content,
                    const SliverToBoxAdapter(
                      child: SizedBox(height: BoardSpace.l),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(height: BoardShape.hairline(context), color: t.border),
        createBar,
      ],
    );
  }

  Widget _createButton(BoardL10n l) => BoardButton(
    key: const ValueKey('notebook:create'),
    label: l.notebookCreate,
    expand: true,
    onPressed: _create,
  );

  Widget _nameField(BoardL10n l) => BoardTextField(
    key: const ValueKey('notebook:name'),
    controller: _name,
    placeholder: l.notebookNameLabel,
    autofocus: !BoardDensity.of(context).isTouch,
    textInputAction: TextInputAction.done,
    textCapitalization: TextCapitalization.sentences,
    onSubmitted: (_) => FocusScope.of(context).unfocus(),
  );
}

const double _roomForPreview = 560;

class _Preview extends StatelessWidget {
  const _Preview({required this.setup, required this.height});

  final NotebookSetup setup;
  final double height;

  @override
  Widget build(BuildContext context) {
    final size = setup.paperSize;
    final cover = setup.cover;
    return Semantics(
      label: BoardL10n.of(context).notebookPreviewLabel,
      container: true,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          const gap = BoardSpace.l;
          final coverW = height * 3 / 4;
          final sheetW = height * size.x / size.y;
          final room = box.maxWidth - gap;
          final scale = math.min(1.0, room / (coverW + sheetW));
          final h = height * scale;
          return SizedBox(
            height: height,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  key: const ValueKey('notebook:preview:cover'),
                  width: coverW * scale,
                  height: h,
                  child: cover == null
                      ? const NoCoverView(showLabel: true)
                      : CoverView(
                          design: cover,
                          color: setup.coverColor,
                          title: setup.title,
                        ),
                ),
                const SizedBox(width: gap),
                SizedBox(
                  key: const ValueKey('notebook:preview:sheet'),
                  width: sheetW * scale,
                  height: h,
                  child: PaperPreview(
                    template: setup.template,
                    paperWidth: size.x,
                    paperHeight: size.y,
                    color: setup.paperColor,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PinnedBar extends SliverPersistentHeaderDelegate {
  _PinnedBar({required this.height, required this.color, required this.child});

  final double height;
  final Color color;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      ColoredBox(
        color: color,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: notebookPadding,
            vertical: BoardSpace.s,
          ),
          child: child,
        ),
      );

  @override
  bool shouldRebuild(_PinnedBar old) =>
      old.height != height || old.color != color || old.child != child;
}
