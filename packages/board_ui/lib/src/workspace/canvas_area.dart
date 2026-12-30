library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../context/contextual_bar.dart';
import '../corner/back_to_content.dart';
import '../corner/view_toggles.dart';
import '../corner/zoom_pill.dart';
import '../dock/tool_dock.dart';
import '../editor_builder.dart';
import '../library/shape_tile.dart';
import '../notebook/page_added_feedback.dart';
import '../notebook/page_pill.dart';
import '../notebook/page_scrubber.dart';
import '../pages/page_tabs.dart';
import '../theme/board_theme.dart';
import '../touch/writing_box.dart';
import '../touch/writing_target.dart';
import 'canvas_chrome_parts.dart';
import 'canvas_geometry.dart';
import 'strip_insets_reporter.dart';

@immutable
final class WorkspaceCanvasHooks {
  const WorkspaceCanvasHooks({
    required this.obscuredBottom,
    required this.onQuickInsert,
    this.backdrops,
    this.theme = BoardTheme.canvas,
  });

  final double obscuredBottom;

  final ValueChanged<QuickInsertRequest> onQuickInsert;

  final PageBackdrops? backdrops;

  final BoardViewTheme theme;
}

typedef WorkspaceCanvasBuilder =
    Widget Function(BuildContext context, WorkspaceCanvasHooks hooks);

double canvasCoveredBottom({
  required RenderBox canvas,
  required double windowHeight,
  required double sheet,
  required double keyboard,
  RenderBox? textBar,
}) {
  final canvasBottom = canvas.localToGlobal(Offset(0, canvas.size.height)).dy;
  var covered = sheet <= 0
      ? 0.0
      : sheet - (windowHeight - canvasBottom).clamp(0.0, windowHeight);
  if (textBar != null &&
      textBar.attached &&
      textBar.hasSize &&
      textBar.size.height > 0) {
    final top = textBar.localToGlobal(Offset.zero).dy;
    final byBar = canvasBottom - top - keyboard;
    if (byBar > covered) covered = byBar;
  }
  return covered.clamp(0.0, canvas.size.height);
}

double? coveredBottomOf(
  BuildContext context, {
  required GlobalKey canvasKey,
  required GlobalKey textBarKey,
  required double sheet,
}) {
  final box = canvasKey.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.attached) return null;
  final bar = textBarKey.currentContext?.findRenderObject();
  return canvasCoveredBottom(
    canvas: box,
    windowHeight: MediaQuery.sizeOf(context).height,
    sheet: sheet,
    keyboard: MediaQuery.viewInsetsOf(context).bottom,
    textBar: bar is RenderBox ? bar : null,
  );
}

class WorkspaceCanvasArea extends StatelessWidget {
  const WorkspaceCanvasArea({
    super.key,
    required this.controller,
    required this.canvasKey,
    required this.canvas,
    required this.onDrop,
    required this.compact,
    this.topBar,
    this.sheetOpen,
    this.floatingLibrary,
    this.floatingInspector,
    this.onOpenPages,
    this.covered,
    this.cornerAction,
    this.cornerAbove,
    this.findBar,
    this.finding,
    this.presentBar,
    this.assetImages,
    this.backdrops,
  });

  final EditorController controller;

  final GlobalKey canvasKey;

  final Widget canvas;

  final void Function(DragTargetDetails<ShapeDragData> d) onDrop;

  final bool compact;

  final Widget? topBar;

  final ValueListenable<bool>? sheetOpen;

  final Widget? floatingLibrary;

  final Widget? floatingInspector;

  final ValueChanged<BuildContext>? onOpenPages;

  final ValueListenable<double>? covered;

  final Widget? cornerAction;

  final Widget? cornerAbove;

  final Widget? findBar;

  final ValueNotifier<bool>? finding;

  final Widget? presentBar;

  final AssetImages? assetImages;

  final PageBackdrops? backdrops;

  @override
  Widget build(BuildContext context) => StripInsetsReporter(
    controller: controller,
    canvasKey: canvasKey,
    covered: covered,
    builder: (context, keys) => LayoutBuilder(
      builder: (context, box) => WritingBoxHost(
        controller: controller,
        enabled: compact && presentBar == null,
        builder: (context, writing) =>
            _build(context, keys, box.maxHeight, writing),
      ),
    ),
  );

  Widget _build(
    BuildContext context,
    StripChromeKeys keys,
    double height,
    WritingTarget? writing,
  ) {
    const edge = CanvasChromeGeometry.edge;
    final g = CanvasChromeGeometry.of(
      context,
      compact: compact,
      height: height,
    );
    final safe = g.safe;
    final pagePill = onOpenPages == null
        ? null
        : KeyedSubtree(
            key: keys.pagePill,
            child: PagePill(controller: controller, onOpen: onOpenPages),
          );
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: DragTarget<ShapeDragData>(
              onAcceptWithDetails: onDrop,
              builder: (context, candidates, rejected) =>
                  KeyedSubtree(key: canvasKey, child: canvas),
            ),
          ),
          Positioned.fill(
            child: ExcludeFocus(
              excluding: presentBar != null,
              child: Visibility(
                visible: presentBar == null,
                maintainState: true,
                child: Stack(
                  children: [
                    if (writing != null)
                      Positioned.fill(child: WritingFrame(target: writing)),
                    if (pagePill != null)
                      Positioned.fill(
                        child: PageAddedFeedback(controller: controller),
                      ),
                    Positioned.fill(
                      child: EditorValue<({bool onSheet, bool tabs})>(
                        controller: controller,
                        read: (c) => (
                          onSheet: c.strip != null,
                          tabs: showsPageTabs(c, compact: compact),
                        ),
                        builder: (context, page) => ContextualBarLayer(
                          controller: controller,
                          compact: compact,
                          isTight: g.isTight,
                          sheetOpen: sheetOpen,
                          margin: EdgeInsets.only(
                            top: findBar == null
                                ? g.barTop
                                : math.max(g.barTop, g.findTop + g.row),
                            bottom: math.max(
                              g.barBottom(
                                compact: compact,
                                onSheet: page.onSheet,
                                tabs: page.tabs,
                              ),
                              MediaQuery.viewInsetsOf(context).bottom,
                            ),
                            left: floatingLibrary == null
                                ? 0
                                : edge + safe.left + BoardMetrics.libraryWidth,
                            right: floatingInspector == null
                                ? 0
                                : edge +
                                      safe.right +
                                      BoardMetrics.inspectorWidth,
                          ),
                          corner: compact && cornerAbove != null
                              ? Size(
                                  edge + safe.right + g.row + 2 * BoardSpace.xs,
                                  g.row + 2 * BoardSpace.xs,
                                )
                              : Size.zero,
                        ),
                      ),
                    ),
                    Positioned(
                      left: edge + safe.left,
                      right: edge + safe.right,
                      bottom: 0,
                      child: EditorValue<bool>(
                        controller: controller,
                        read: (c) => showsPageTabs(c, compact: compact),
                        builder: (context, tabs) => Padding(
                          padding: EdgeInsets.only(
                            bottom:
                                BoardSpace.s +
                                g.barBottom(
                                  compact: compact,
                                  onSheet: false,
                                  tabs: tabs && compact,
                                ) +
                                (compact && cornerAbove != null
                                    ? g.row + 2 * BoardSpace.xs
                                    : 0),
                          ),
                          child: Center(
                            heightFactor: 1,
                            child: BackToContent(controller: controller),
                          ),
                        ),
                      ),
                    ),
                    if (pagePill != null)
                      Positioned(
                        top: 0,
                        bottom: 0,
                        right:
                            safe.right +
                            (floatingInspector == null
                                ? 0
                                : edge + BoardMetrics.inspectorWidth),
                        child: PageScrubber(controller: controller),
                      ),
                    if (compact)
                      BottomChrome(
                        left: edge + safe.left,
                        right: edge + safe.right,
                        bottom: g.dockBottom,
                        finding: finding,
                        builder: (context, lift, onRenaming) =>
                            PhoneBottomChrome(
                              controller: controller,
                              keys: keys,
                              lift: lift,
                              pageTabs: PageTabs(
                                controller: controller,
                                compact: true,
                                onRenaming: onRenaming,
                              ),
                              pagePill: pagePill,
                              dockTallest: g.dockTallest,
                              isTight: g.isTight,
                              cornerAction: cornerAction,
                              cornerAbove: cornerAbove,
                              writingBox: writing == null
                                  ? null
                                  : WritingBox(
                                      target: writing,
                                      images: assetImages,
                                      backdrops: backdrops,
                                    ),
                            ),
                      )
                    else ...[
                      if (!g.isTight)
                        Positioned(
                          left: edge + safe.left,
                          right: edge + safe.right,
                          top: g.dockTop,
                          child: Center(
                            child: KeyedSubtree(
                              key: keys.topDock,
                              child: ToolDock(
                                controller: controller,
                                atTop: true,
                              ),
                            ),
                          ),
                        ),
                      BottomChrome(
                        left: edge + safe.left,
                        right: edge + safe.right,
                        bottom: g.cornerBottom,
                        builder: (context, _, onRenaming) => Row(
                          key: keys.bottomBar,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            ZoomPill(controller: controller),
                            const SizedBox(width: BoardSpace.m),
                            Expanded(
                              child: Center(
                                heightFactor: 1,
                                child: PageTabs(
                                  controller: controller,
                                  compact: false,
                                  onRenaming: onRenaming,
                                ),
                              ),
                            ),
                            const SizedBox(width: BoardSpace.m),
                            ViewToggles(controller: controller),
                          ],
                        ),
                      ),
                      if (pagePill != null)
                        Positioned(
                          left: edge + safe.left,
                          right: edge + safe.right,
                          bottom: g.cornerBottom,
                          child: Center(child: pagePill),
                        ),
                    ],
                    if (topBar case final Widget bar)
                      Positioned(
                        left: edge + safe.left,
                        right: edge + safe.right,
                        top: g.controlsTop,
                        height: g.row,
                        child: KeyedSubtree(key: keys.topBar, child: bar),
                      ),
                    if (findBar case final Widget bar)
                      PositionedDirectional(
                        key: const ValueKey('workspace:findBar'),
                        start: compact ? edge + safe.left : null,
                        end:
                            edge +
                            safe.right +
                            (floatingInspector == null
                                ? 0
                                : BoardMetrics.inspectorWidth + BoardSpace.s),
                        width: compact ? null : findBarWidth,
                        top: g.findTop,
                        child: Focus(
                          canRequestFocus: false,
                          skipTraversal: true,
                          onFocusChange: (on) => finding?.value = on,
                          child: KeyedSubtree(key: keys.findBar, child: bar),
                        ),
                      ),
                    if (floatingLibrary case final Widget panel)
                      Positioned(
                        left: edge + safe.left,
                        top: g.panelTop,
                        bottom: g.panelBottom,
                        child: FloatingPanel(
                          key: const ValueKey('workspace:library'),
                          width: BoardMetrics.libraryWidth,
                          child: panel,
                        ),
                      ),
                    if (floatingInspector case final Widget panel)
                      Positioned(
                        right: edge + safe.right,
                        top: g.panelTop,
                        bottom: g.panelBottom,
                        child: FloatingPanel(
                          key: const ValueKey('workspace:inspector'),
                          width: BoardMetrics.inspectorWidth,
                          child: panel,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (presentBar case final Widget bar)
            Positioned(
              left: edge + safe.left,
              right: edge + safe.right,
              bottom: compact ? g.dockBottom : g.cornerBottom,
              child: Center(
                heightFactor: 1,
                child: KeyedSubtree(key: keys.presentBar, child: bar),
              ),
            ),
        ],
      ),
    );
  }
}

const double findBarWidth = 360;

void dropShapeOnCanvas(
  EditorController c,
  GlobalKey canvasKey,
  DragTargetDetails<ShapeDragData> d,
) {
  final box = canvasKey.currentContext?.findRenderObject();
  if (box is! RenderBox) return;
  final local = box.globalToLocal(d.offset + ShapeDragData.pointerOffset);
  c.insertShape(
    d.data.shapeId,
    center: c.camera.toPage(Vec2(local.dx, local.dy)),
  );
}
