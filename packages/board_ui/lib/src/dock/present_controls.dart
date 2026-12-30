library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/menu_parts.dart';
import '../menu/menu_row.dart';
import '../pages/page_tabs.dart' show pageTabName;
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/popover.dart';
import 'pen_popovers.dart' show showDockPopover;
import 'pen_row.dart' show dockMinSlot;

enum PresentFit {
  all,

  noRedo,

  noPointer,

  noShowAll,

  noPrevious;

  static PresentFit of(
    double width, {
    required int fixed,
    required bool pages,
  }) {
    final room = width ~/ dockMinSlot;
    final last = pages ? noPrevious : noPointer;
    return values.firstWhere(
      (f) => f == last || f.count(fixed, pages: pages) <= room,
    );
  }

  bool get hasRedo => index < noRedo.index;

  bool get hasPointer => index < noPointer.index;

  bool get hasShowAll => index < noShowAll.index;

  bool get hasPrevious => index < noPrevious.index;

  int count(int fixed, {required bool pages}) =>
      fixed + 3 - index.clamp(0, 3) + (pages ? (hasPrevious ? 3 : 2) : 0);
}

void presentPage(EditorController c, int index, {double clearBottom = 0}) {
  final pages = c.document.pages;
  if (index < 0 || index >= pages.length || index == c.pageIndex) return;
  c.run('page.goTo', index);
  if (c.strip != null || c.viewportSize == Vec2.zero) return;
  final drawn = c.scene.boundsOfAll([
    for (final layer in c.document.childrenOf(c.pageId))
      for (final n in c.document.childrenOf(layer.id)) n.id,
  ]);
  if (drawn == null) return;
  if (!c.camera.visibleRect(c.viewportSize).containsRect(drawn)) {
    c.zoomToFit(clearBottom: clearBottom);
  }
}

List<Widget> presentPageButtons(
  BoardL10n l,
  EditorController c, {
  required PresentFit fit,
  required double slot,
  required double clearBottom,
}) {
  final at = c.pageIndex, count = c.document.pages.length;
  void go(int i) => presentPage(c, i, clearBottom: clearBottom);
  return [
    if (fit.hasPrevious)
      ChromeButton(
        key: const ValueKey('present:previous'),
        tooltip: l.cmd_page_previous,
        icon: LucideIcons.chevronLeft,
        slotWidth: slot,
        onPressed: at > 0 ? () => go(at - 1) : null,
      ),
    Builder(
      builder: (b) => ChromeButton(
        key: const ValueKey('present:page'),
        tooltip: l.cmd_page_goTo,
        semanticLabel: l.notebookPageOf(at + 1, count),
        slotWidth: slot,
        onPressed: () => _showPages(b, c, fit: fit, clearBottom: clearBottom),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l.notebookPageCounter(at + 1, count),
            maxLines: 1,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    ),
    ChromeButton(
      key: const ValueKey('present:next'),
      tooltip: l.cmd_page_next,
      icon: LucideIcons.chevronRight,
      slotWidth: slot,
      onPressed: at < count - 1 ? () => go(at + 1) : null,
    ),
  ];
}

ChromeButton presentShowAll(
  BoardL10n l,
  EditorController c, {
  required double slot,
  required double clearBottom,
}) => ChromeButton(
  key: const ValueKey('present:showAll'),
  tooltip: l.presentShowAll,
  icon: LucideIcons.maximize,
  slotWidth: slot,
  onPressed: () => c.zoomToFit(clearBottom: clearBottom),
);

ChromeButton presentPointer(
  BoardL10n l,
  EditorController c, {
  double? slot,
  VoidCallback? onChosen,
}) {
  final on = c.toolId == PointerTool.toolId;
  return ChromeButton(
    key: const ValueKey('present:pointer'),
    tooltip: l.presentPointerLabel,
    icon: presentPointerIcon,
    slotWidth: slot,
    isToggle: true,
    selected: on,
    onPressed: () {
      onChosen?.call();
      c.setTool(on ? 'hand' : PointerTool.toolId);
    },
  );
}

const IconData presentPointerIcon = LucideIcons.flashlight;

ChromeButton presentRedo(BoardL10n l, EditorController c, {double? slot}) =>
    ChromeButton(
      key: const ValueKey('present:redo'),
      tooltip: l.cmd_edit_redo,
      icon: LucideIcons.redo2,
      slotWidth: slot,
      onPressed: c.canRedo ? () => c.run('edit.redo') : null,
    );

List<Widget> presentPenExtras(
  BuildContext context,
  EditorController c,
  PresentFit fit,
) {
  final l = BoardL10n.of(context);
  return [
    if (!fit.hasPointer)
      presentPointer(l, c, onChosen: () => closeRouteOf(context)),
    if (!fit.hasRedo)
      EditorBuilder(
        controller: c,
        flags: EditorChange.document,
        builder: (context, c, _) => presentRedo(l, c),
      ),
  ];
}

void _showPages(
  BuildContext anchor,
  EditorController c, {
  required PresentFit fit,
  required double clearBottom,
}) => unawaited(
  showDockPopover(anchor, (context) {
    final l = BoardL10n.of(context);
    VoidCallback then(VoidCallback action) => () {
      closeRouteOf(context);
      action();
    };
    return SizedBox(
      width: BoardType.of(context).isTouch ? 250 : 220,
      child: BoardMenuPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: menuRowsWithSeparators([
            if (!fit.hasPrevious)
              MenuRow(
                key: const ValueKey('present:previous'),
                label: l.cmd_page_previous,
                icon: LucideIcons.chevronLeft,
                onTap: c.pageIndex > 0
                    ? then(
                        () => presentPage(
                          c,
                          c.pageIndex - 1,
                          clearBottom: clearBottom,
                        ),
                      )
                    : null,
              ),
            if (!fit.hasShowAll)
              MenuRow(
                key: const ValueKey('present:showAll'),
                label: l.presentShowAll,
                icon: LucideIcons.maximize,
                onTap: then(() => c.zoomToFit(clearBottom: clearBottom)),
              ),
            null,
            for (final (i, page) in c.document.pages.indexed)
              _InSight(
                when: i == c.pageIndex,
                child: MenuRow(
                  key: ValueKey('present:page:$i'),
                  label: pageTabName(l, page, i),
                  checked: i == c.pageIndex,
                  onTap: then(
                    () => presentPage(c, i, clearBottom: clearBottom),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }),
);

class _InSight extends StatefulWidget {
  const _InSight({required this.when, required this.child});

  final bool when;
  final Widget child;

  @override
  State<_InSight> createState() => _InSightState();
}

class _InSightState extends State<_InSight> {
  @override
  void initState() {
    super.initState();
    if (!widget.when) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || Scrollable.maybeOf(context) == null) return;
      unawaited(Scrollable.ensureVisible(context, alignment: 0.5));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
