library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/page_commands.dart';
import '../commands/touch_commands.dart';
import '../commands/undo_notice.dart';
import '../inspector/inspector_panel.dart';
import '../l10n/generated/board_l10n.dart';
import '../library/library_panel.dart';
import '../theme/board_theme.dart';
import '../theme/canvas_theme.dart';
import '../theme/density.dart';
import '../theme/layout.dart';
import '../touch/chrome_scope.dart';
import '../touch/text_edit_bar.dart';
import '../widgets/notice.dart';
import '../widgets/popover.dart';
import '../widgets/sheet.dart';
import 'canvas_area.dart';
import 'canvas_chrome_parts.dart';
import 'top_bar.dart';
import 'workspace_services.dart';

export 'canvas_area.dart' show WorkspaceCanvasBuilder, WorkspaceCanvasHooks;

class BoardWorkspace extends StatefulWidget {
  const BoardWorkspace({
    super.key,
    required this.controller,
    this.canvas,
    this.canvasBuilder,
    this.leading,
    this.title,
    this.titleText,
    this.actions = const [],
    this.extraActionsWidth = 0,
    this.phoneCornerAction,
    this.phoneCornerAbove,
    this.handleContextMenus = true,
    this.initialDensity = BoardDensity.mouse,
    this.onInsertPicture,
    this.clipboardHasContent,
    this.assetImages,
    this.backdrops,
    this.findBar,
    this.presentBar,
  }) : assert(
         (canvas == null) != (canvasBuilder == null),
         'give either canvas or canvasBuilder',
       );

  final EditorController controller;

  final Widget? canvas;

  final WorkspaceCanvasBuilder? canvasBuilder;

  final Widget? leading;

  final Widget? title;

  final String Function()? titleText;

  final List<Widget> actions;

  final double extraActionsWidth;

  final Widget? phoneCornerAction;

  final Widget? phoneCornerAbove;

  final bool handleContextMenus;

  final BoardDensity initialDensity;

  final InsertPictureCallback? onInsertPicture;

  final bool Function()? clipboardHasContent;

  final AssetImages? assetImages;

  final PageBackdrops? backdrops;

  final Widget? findBar;

  final Widget? presentBar;

  @override
  State<BoardWorkspace> createState() => _BoardWorkspaceState();
}

class _BoardWorkspaceState extends State<BoardWorkspace> {
  final GlobalKey _canvasKey = GlobalKey(debugLabel: 'board canvas slot');
  final GlobalKey _textBarKey = GlobalKey(debugLabel: 'text controls');

  bool? _library;
  bool? _inspector;
  BoardProfile? _profile;
  void Function()? _unlistenRequests;
  void Function()? _unlistenChanges;
  BoardLayout _layout = BoardLayout.wide;

  double _sheet = 0;

  final ValueNotifier<double> _obscured = ValueNotifier(0);
  final ValueNotifier<bool> _sheetOpen = ValueNotifier(false);

  final ValueNotifier<bool> _finding = ValueNotifier(false);

  late final WorkspaceServices _services = WorkspaceServices(
    canvasKey: _canvasKey,
    controller: () => widget.controller,
    clipboardHasContent: () => widget.clipboardHasContent,
    assetImages: () => widget.assetImages,
    backdrops: () => widget.backdrops,
  );

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(BoardWorkspace old) {
    super.didUpdateWidget(old);
    if (old.findBar != null && widget.findBar == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.findBar == null) _finding.value = false;
      });
    }
    if (old.controller != widget.controller) {
      _detach();
      _library = null;
      _inspector = null;
      _attach();
    }
  }

  @override
  void dispose() {
    _detach();
    _obscured.dispose();
    _sheetOpen.dispose();
    _finding.dispose();
    super.dispose();
  }

  void _attach() {
    final c = widget.controller;
    ensurePageCommands(c);
    ensureTouchCommands(c);
    if (widget.initialDensity.isTouch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.controller == c) {
          c.assumePointerKind(PointerKind.touch);
        }
      });
    }
    _profile = c.profile.id;
    _unlistenRequests = c.requests.listen(_onRequest);
    _unlistenChanges = c.changes.listen((change) {
      if (change.has(EditorChange.textEdit)) _scheduleObscured();
      if (!change.has(EditorChange.settings)) return;
      final now = widget.controller.profile.id;
      if (now == _profile) return;
      _profile = now;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _library = null;
          _inspector = null;
        });
      });
    });
  }

  void _detach() {
    _unlistenRequests?.call();
    _unlistenChanges?.call();
    _unlistenRequests = null;
    _unlistenChanges = null;
  }

  void _onRequest(EditorRequest request) {
    switch (request) {
      case ContextMenuRequest()
          when widget.handleContextMenus && widget.presentBar == null:
        _services.showContextMenu(request);
      case QuickInsertRequest() when widget.canvasBuilder == null:
        scheduleMicrotask(() => _services.answerQuickInsert(request));
      case ContentsDeletedRequest(:final count):
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showUndoNotice(
            context.findAncestorStateOfType<BoardNoticeHostState>(),
            controller: widget.controller,
            step: deleteWithContentsLabel,
            message: BoardL10n.of(context).elementsDeletedNotice(count),
            icon: LucideIcons.trash2,
          );
        });
        WidgetsBinding.instance.scheduleFrame();
      default:
        break;
    }
  }

  void _openLibraries() {
    if (_layout == BoardLayout.compact) {
      _openLibrarySheet();
    } else {
      setState(() => _library = true);
    }
  }

  void _openLibrarySheet() {
    final c = widget.controller;
    unawaited(
      _openSheet(
        (close) => LibraryPanel(controller: c, onClose: close, onUsed: close),
        startFull: true,
      ),
    );
  }

  Future<void> _openSheet(
    Widget Function(VoidCallback close) build, {
    bool startFull = false,
  }) => showBoardSheet<void>(
    context: _canvasKey.currentContext ?? context,
    startFull: startFull,
    onHeight: _setSheetHeight,
    builder: (sheetContext) => build(() => closeRouteOf(sheetContext)),
  );

  void _setSheetHeight(double height) {
    _sheet = height;
    _sheetOpen.value = height > 0;
    _scheduleObscured();
  }

  void _scheduleObscured() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final covered = coveredBottomOf(
        context,
        canvasKey: _canvasKey,
        textBarKey: _textBarKey,
        sheet: _sheet,
      );
      if (covered == null || (covered - _obscured.value).abs() < 0.5) return;
      _obscured.value = covered;
    });
  }

  Widget _unlessPresenting(Widget panel) => Visibility(
    key: panel.key == null ? null : ValueKey(('unlessPresenting', panel.key)),
    visible: widget.presentBar == null,
    maintainState: true,
    child: panel,
  );

  bool _libraryOpen(BoardLayout layout) =>
      _library ??
      (layout == BoardLayout.wide &&
          widget.controller.profile.showLibraryPanel);

  bool _inspectorOpen(BoardLayout layout) =>
      _inspector ??
      (layout == BoardLayout.wide && widget.controller.profile.showInspector);

  Widget _canvas() {
    final build = widget.canvasBuilder;
    if (build == null) return widget.canvas!;
    return ValueListenableBuilder<double>(
      valueListenable: _obscured,
      builder: (context, obscured, _) => build(
        context,
        WorkspaceCanvasHooks(
          obscuredBottom: obscured,
          onQuickInsert: _services.answerQuickInsert,
          backdrops: widget.backdrops,
          theme: boardCanvasThemeOf(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BoardDensityScope(
    initial: widget.initialDensity,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final layout = BoardLayout.of(constraints.maxWidth);
        _layout = layout;
        final c = widget.controller;
        final compact = layout == BoardLayout.compact;
        final library = !compact && _libraryOpen(layout);
        final inspector = !compact && _inspectorOpen(layout);
        void toggleLibrary() {
          if (compact) {
            _openLibrarySheet();
          } else {
            setState(() => _library = !library);
          }
        }

        void toggleInspector() {
          if (compact) {
            unawaited(
              _openSheet(
                (close) => InspectorPanel(controller: c, onClose: close),
              ),
            );
          } else {
            setState(() => _inspector = !inspector);
          }
        }

        final libraryPanel = LibraryPanel(
          controller: c,
          onClose: () => setState(() => _library = false),
        );
        final inspectorPanel = InspectorPanel(
          controller: c,
          onClose: () => setState(() => _inspector = false),
        );
        final topBar = WorkspaceTopBar(
          controller: c,
          compact: compact,
          medium: layout == BoardLayout.medium,
          leading: widget.leading,
          title: widget.title,
          titleText: widget.titleText,
          actions: widget.actions,
          extraActionsWidth: widget.extraActionsWidth,
          libraryOpen: library,
          inspectorOpen: inspector,
          onToggleLibrary: toggleLibrary,
          onToggleInspector: toggleInspector,
          onInsert: _services.openInsert,
          onPageSettings: _services.openPageSettings,
          onAddPage: _services.openAddPage,
          onPages: _services.openPages,
        );
        final area = WorkspaceCanvasArea(
          controller: c,
          canvasKey: _canvasKey,
          canvas: _canvas(),
          onDrop: (d) => dropShapeOnCanvas(c, _canvasKey, d),
          compact: compact,
          topBar: topBar,
          sheetOpen: _sheetOpen,
          floatingLibrary: layout == BoardLayout.medium && library
              ? libraryPanel
              : null,
          floatingInspector: layout == BoardLayout.medium && inspector
              ? inspectorPanel
              : null,
          onOpenPages: _services.openPages,
          covered: _obscured,
          cornerAction: compact ? widget.phoneCornerAction : null,
          cornerAbove: compact ? widget.phoneCornerAbove : null,
          findBar: widget.findBar,
          finding: widget.findBar == null ? null : _finding,
          presentBar: widget.presentBar,
          assetImages: widget.assetImages,
          backdrops: widget.backdrops,
        );
        final t = BoardTheme.of(context);
        final media = MediaQuery.of(context);
        final touch = BoardDensity.of(context).isTouch;
        final row = Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (layout == BoardLayout.wide && library)
              _unlessPresenting(
                SidePanel(
                  key: const ValueKey('workspace:library'),
                  width: BoardMetrics.dockedLibraryWidth(constraints.maxWidth),
                  start: true,
                  child: libraryPanel,
                ),
              ),
            Expanded(child: area),
            if (layout == BoardLayout.wide && inspector)
              _unlessPresenting(
                SidePanel(
                  key: const ValueKey('workspace:inspector'),
                  width: BoardMetrics.dockedInspectorWidth(
                    constraints.maxWidth,
                  ),
                  start: false,
                  child: inspectorPanel,
                ),
              ),
          ],
        );
        return BoardChromeScope(
          layout: layout,
          onSheetHeight: _setSheetHeight,
          onInsertPicture: widget.onInsertPicture,
          onOpenLibraries: _openLibraries,
          onChooseShape: _services.chooseShape,
          child: Material(
            color: t.chromeAlt,
            child: Stack(
              children: [
                Positioned.fill(child: row),
                if (touch && compact)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: media.viewInsets.bottom,
                    child: KeyedSubtree(
                      key: _textBarKey,
                      child: TextEditBar(
                        controller: c,
                        bottomInset: media.viewInsets.bottom > 0
                            ? 0
                            : media.padding.bottom,
                        trailing: widget.phoneCornerAbove,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
