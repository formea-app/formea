library;

import 'dart:async';
import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/cupertino.dart' show CupertinoTextField;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_ui.dart';
import '../commands/undo_notice.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/menu_parts.dart';
import '../menu/menu_row.dart';
import '../notebook/page_menu.dart' show goToPage, movePage, runOnPage;
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/chrome_button.dart';
import '../widgets/double_click.dart';
import '../widgets/glass.dart';
import '../widgets/hit_target.dart';
import '../widgets/notice.dart';
import '../widgets/popover.dart';
import '../widgets/pressable.dart';

bool showsPageTabs(EditorController c, {required bool compact}) =>
    c.strip == null &&
    (c.document.pages.length > 1 ||
        (!compact && c.profile.id == BoardProfile.diagram));

final RegExp _bornName = RegExp(r'^Page (\d+)$');

String pageTabName(BoardL10n l, PageNode page, int index) =>
    pageNameOf(l, page.name, index);

String pageNameOf(BoardL10n l, String? pageName, int index) {
  final name = pageName?.trim() ?? '';
  if (name.isEmpty) return l.notebookPageNumber(index + 1);
  final number = int.tryParse(_bornName.firstMatch(name)?.group(1) ?? '');
  return number == null ? name : l.notebookPageNumber(number);
}

const double tabMin = 48, tabMax = 180, tabShort = 60;

List<double> tabWidths(List<double> natural, int current, double room) {
  final want = [for (final w in natural) w.clamp(tabMin, tabMax)];
  double sum(Iterable<double> xs) => xs.fold(0, (a, b) => a + b);
  if (want.isEmpty || sum(want) <= room) return want;
  final least = [for (final w in want) math.min(w, tabShort)];
  if (sum(least) > room) return want;
  final own = math.min(
    want[current],
    math.min(
      math.max(tabShort, room * 0.4),
      room - sum(least) + least[current],
    ),
  );
  final order = [
    for (var i = 0; i < want.length; i++)
      if (i != current) i,
  ]..sort((a, b) => want[a].compareTo(want[b]));
  final out = List.filled(want.length, own);
  var left = room - own;
  for (final (k, i) in order.indexed) {
    out[i] = math.min(want[i], left / (order.length - k));
    left -= out[i];
  }
  return out;
}

class PageTabs extends StatefulWidget {
  const PageTabs({
    super.key,
    required this.controller,
    required this.compact,
    this.onRenaming,
  });

  final EditorController controller;

  final bool compact;

  final ValueChanged<bool>? onRenaming;

  @override
  State<PageTabs> createState() => _PageTabsState();
}

class _PageTabsState extends State<PageTabs> {
  final ScrollController _scroll = ScrollController();
  final Map<NodeId, Camera> _cameras = {};
  final DoubleClick _clicks = DoubleClick();
  NodeId? _clicked;
  NodeId? _renaming;
  NodeId? _seen;

  bool _addInMenu = false;

  EditorController get _c => widget.controller;

  @override
  void didUpdateWidget(PageTabs old) {
    super.didUpdateWidget(old);
    if (!identical(old.controller, widget.controller)) {
      _cameras.clear();
      _renaming = null;
      _seen = null;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _show(NodeId id) {
    final c = _c;
    if (id == c.pageId) return;
    _cameras[c.pageId] = c.camera;
    goToPage(c, id);
    if (c.pageId != id || c.strip != null) return;
    if (_cameras[id] case final camera?) {
      c.camera = camera;
      return;
    }
    final drawn = c.scene.boundsOfAll([
      for (final layer in c.document.childrenOf(id))
        for (final n in c.document.childrenOf(layer.id)) n.id,
    ]);
    if (drawn == null || c.viewportSize == Vec2.zero) return;
    if (!c.camera.visibleRect(c.viewportSize).containsRect(drawn)) {
      c.zoomToFit();
    }
  }

  void _press(NodeId id, {required bool touch, required BuildContext tab}) {
    final again = _clicked == id && _clicks.isDouble();
    if (_clicked != id) {
      _clicks.isDouble();
      _clicked = id;
    }
    if (id != _c.pageId) {
      _show(id);
    } else if (touch) {
      _menu(tab, id);
    } else if (again) {
      _rename(id);
    }
  }

  void _rename(NodeId id) {
    _show(id);
    setState(() => _renaming = id);
    widget.onRenaming?.call(true);
  }

  void _renamed(NodeId id, String? name) {
    if (_renaming != id) return;
    setState(() => _renaming = null);
    widget.onRenaming?.call(false);
    if (name != null && _c.pageId == id) _c.run('page.rename', name);
  }

  void _add() {
    _cameras[_c.pageId] = _c.camera;
    _c.run('page.add');
  }

  void _delete(NodeId id) {
    final host = context.findAncestorStateOfType<BoardNoticeHostState>();
    final message = BoardL10n.of(context).pageDeletedNotice;
    runOnPage(_c, id, 'page.delete');
    showUndoNotice(
      host,
      controller: _c,
      step: pageDeleteLabel,
      message: message,
      icon: LucideIcons.fileX2,
    );
  }

  void _menu(BuildContext tab, NodeId id) {
    _show(id);
    final l = BoardL10n.of(context);
    final pages = _c.document.pages;
    final i = pages.indexWhere((p) => p.id == id);
    if (i < 0) return;
    unawaited(
      showBoardPopover<void>(
        context: tab,
        anchor: anchorRectOf(tab),
        preferAbove: true,
        builder: (menu) {
          VoidCallback then(VoidCallback action) => () {
            closeRouteOf(menu);
            action();
          };
          MenuRow row(
            String key,
            String label,
            IconData? icon,
            VoidCallback? action, {
            bool danger = false,
          }) => MenuRow(
            key: ValueKey('pageTab:$key'),
            label: label,
            icon: icon,
            danger: danger,
            onTap: action == null ? null : then(action),
          );
          return SizedBox(
            width: BoardType.of(menu).isTouch ? 250 : 220,
            child: BoardMenuPanel(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: menuRowsWithSeparators([
                  row(
                    'rename',
                    CommandUi.label(l, 'page.rename'),
                    CommandUi.icon('page.rename'),
                    () => _rename(id),
                  ),
                  if (_addInMenu)
                    row(
                      'add',
                      CommandUi.label(l, 'page.add'),
                      CommandUi.icon('page.add'),
                      _add,
                    ),
                  null,
                  row(
                    'earlier',
                    l.notebookMoveEarlier,
                    LucideIcons.arrowLeft,
                    i > 0 ? () => movePage(_c, id, i - 1) : null,
                  ),
                  row(
                    'later',
                    l.notebookMoveLater,
                    LucideIcons.arrowRight,
                    i < pages.length - 1 ? () => movePage(_c, id, i + 1) : null,
                  ),
                  null,
                  row(
                    'delete',
                    CommandUi.label(l, 'page.delete'),
                    CommandUi.icon('page.delete'),
                    pages.length > 1 ? () => _delete(id) : null,
                    danger: true,
                  ),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }

  void _reveal(int index, List<double> widths, double room) {
    final id = _c.pageId;
    if (_seen == id) return;
    final jump = _seen == null;
    _seen = id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final start = widths.take(index).fold<double>(0, (a, b) => a + b);
      final end = start + widths[index];
      final at = _scroll.offset;
      const peek = tabShort / 2;
      final to =
          (start - peek < at
                  ? start - peek
                  : end + peek > at + room
                  ? end + peek - room
                  : at)
              .clamp(0.0, _scroll.position.maxScrollExtent);
      if (to == at) return;
      if (jump) {
        _scroll.jumpTo(to);
      } else {
        unawaited(
          _scroll.animateTo(
            to,
            duration: BoardMotion.pressOut,
            curve: BoardMotion.settleCurve,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => EditorValue<String>(
    controller: _c,
    read: _signature,
    builder: (context, signature) {
      if (signature.isEmpty) return const SizedBox.shrink();
      final c = _c;
      final l = BoardL10n.of(context);
      final pages = c.document.pages;
      final current = c.pageIndex;
      final touch = BoardDensity.of(context).isTouch;
      final target = BoardDensity.of(context).minTarget;
      final type = BoardType.of(context);
      final style = touch ? type.footnote : type.subhead;
      final names = [for (final (i, p) in pages.indexed) pageTabName(l, p, i)];
      final scaler = MediaQuery.textScalerOf(context);
      final natural = [
        for (final name in names)
          _widthOf(name, style, scaler) + 2 * _tabPadding + 1,
      ];
      final all = natural.fold<double>(0, (a, b) => a + b);
      const arrow = _chevron + BoardSpace.xs;
      return LayoutBuilder(
        builder: (context, constraints) {
          final whole = constraints.maxWidth - 2 * _capsulePadding;
          _addInMenu = touch && all + arrow > whole - target;
          final room = _addInMenu ? whole : whole - target;
          final hasArrow = !touch || all + arrow <= room;
          if (hasArrow) natural[current] += arrow;
          final widths = tabWidths(natural, current, room);
          if (hasArrow) natural[current] -= arrow;
          if (_renaming != null) {
            widths[current] = touch
                ? math.min(room, tabMax * 1.5)
                : math.min(room, math.max(widths[current], _fieldWidth));
          }
          final total = widths.fold<double>(0, (a, b) => a + b);
          _reveal(current, widths, room);
          return GlassPanel(
            radius: BoardRadii.capsule,
            padding: const EdgeInsets.symmetric(horizontal: _capsulePadding),
            child: SizedBox(
              height: target,
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                label: l.notebookPagesTitle,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: math.min(total, room),
                      child: Listener(
                        onPointerSignal: _wheel,
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(
                            context,
                          ).copyWith(scrollbars: false),
                          child: ReorderableListView.builder(
                            key: const ValueKey('pageTabs'),
                            scrollController: _scroll,
                            scrollDirection: Axis.horizontal,
                            buildDefaultDragHandles: false,
                            physics: total > room
                                ? null
                                : const NeverScrollableScrollPhysics(),
                            itemCount: pages.length,
                            scrollCacheExtent: ScrollCacheExtent.pixels(total),
                            onReorderItem: (from, to) =>
                                movePage(c, pages[from].id, to),
                            proxyDecorator: _lifted,
                            itemBuilder: (context, i) => SizedBox(
                              key: ValueKey('pageTab:${pages[i].id.value}'),
                              width: widths[i],
                              child: _tab(
                                context,
                                pages[i].id,
                                i,
                                names[i],
                                style,
                                on: i == current,
                                arrow: hasArrow,
                                touch: touch,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!_addInMenu)
                      ChromeButton(
                        key: const ValueKey('pageTabs:add'),
                        tooltip: CommandUi.label(l, 'page.add'),
                        icon: LucideIcons.plus,
                        round: true,
                        onPressed: _add,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );

  void _wheel(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || e.scrollDelta.dx != 0) return;
    if (!_scroll.hasClients || _scroll.position.maxScrollExtent <= 0) return;
    GestureBinding.instance.pointerSignalResolver.register(
      e,
      (_) => _scroll.position.pointerScroll(e.scrollDelta.dy),
    );
  }

  String _signature(EditorController c) =>
      showsPageTabs(c, compact: widget.compact)
      ? [
          c.pageId.value,
          for (final p in c.document.pages) '${p.id.value} ${p.name}',
        ].join('\n')
      : '';

  Widget _tab(
    BuildContext context,
    NodeId id,
    int index,
    String name,
    TextStyle style, {
    required bool on,
    required bool arrow,
    required bool touch,
  }) {
    final t = BoardTheme.of(context);
    if (_renaming == id) {
      return Center(
        child: _NameField(
          name: name,
          style: style.copyWith(color: t.text),
          onDone: (value) => _renamed(id, value == name ? null : value),
        ),
      );
    }
    final shape = BoardShape.of(BoardRadii.capsule);
    final color = on ? t.accent : t.textMuted;
    final side = BoardMetrics.of(context).bar;
    final face = Builder(
      builder: (tab) => GestureDetector(
        excludeFromSemantics: true,
        onSecondaryTap: () => _menu(tab, id),
        child: HitTarget(
          minSize: Size(0, BoardDensity.of(context).minTarget),
          child: BoardPressable(
            onPressed: () => _press(id, touch: touch, tab: tab),
            onKeyboardActivate: () => on ? _menu(tab, id) : _show(id),
            tooltip: name,
            semanticLabel: name,
            selected: on,
            hover: true,
            shape: shape,
            child: Container(
              height: side - 2 * _capsulePadding,
              decoration: on
                  ? ShapeDecoration(color: t.selected, shape: shape)
                  : null,
              padding: const EdgeInsetsDirectional.only(start: _tabPadding),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      textAlign: on && arrow
                          ? TextAlign.start
                          : TextAlign.center,
                      style: style.copyWith(
                        color: color,
                        fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (on && arrow)
                    GestureDetector(
                      key: const ValueKey('pageTabs:menu'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _menu(tab, id),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: BoardSpace.xs,
                          end: _tabPadding,
                        ),
                        child: Center(
                          child: Icon(
                            LucideIcons.chevronUp,
                            size: _chevron,
                            color: color,
                            semanticLabel: BoardL10n.of(
                              context,
                            ).notebookPageMenuLabel,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: _tabPadding),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return touch
        ? ReorderableDelayedDragStartListener(index: index, child: face)
        : ReorderableDragStartListener(index: index, child: face);
  }

  Widget _lifted(Widget child, int index, Animation<double> animation) {
    final t = BoardTheme.of(context);
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoardShape.decoration(
          radius: BoardRadii.capsule,
          color: t.raised,
          shadows: t.floatingShadow,
        ),
        child: child,
      ),
    );
  }

  static double _widthOf(String text, TextStyle style, TextScaler scaler) {
    final p = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final w = p.width;
    p.dispose();
    return w;
  }
}

const double _tabPadding = 9, _capsulePadding = 4, _chevron = 14;
const double _fieldWidth = 140;

class _NameField extends StatefulWidget {
  const _NameField({
    required this.name,
    required this.style,
    required this.onDone,
  });

  final String name;
  final TextStyle style;

  final ValueChanged<String?> onDone;

  @override
  State<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<_NameField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.name,
  )..selection = TextSelection(baseOffset: 0, extentOffset: widget.name.length);
  final FocusNode _focus = FocusNode();
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _finish(_text.text);
    });
  }

  @override
  void dispose() {
    _done = true;
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _finish(String? name) {
    if (_done) return;
    _done = true;
    widget.onDone(name);
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () => _finish(null),
        },
        child: DecoratedBox(
          decoration: BoardShape.decoration(
            radius: BoardRadii.capsule,
            color: t.fill,
          ),
          child: CupertinoTextField(
            key: const ValueKey('pageTabs:name'),
            controller: _text,
            focusNode: _focus,
            autofocus: true,
            maxLines: 1,
            style: widget.style,
            cursorColor: t.accent,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            inputFormatters: [LengthLimitingTextInputFormatter(pageNameLength)],
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: null,
            onTapOutside: (_) => _focus.unfocus(),
            onSubmitted: _finish,
          ),
        ),
      ),
    );
  }
}
