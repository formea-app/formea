library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart'
    show Camera, OpenLinkRequest, NotebookEditing, StylusAction;
import 'package:board_io/board_io.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../audio/audio_button.dart';
import '../brand.dart';
import '../cloud/share_sheet.dart';
import '../feedback/feedback_button.dart';
import '../l10n/generated/app_l10n.dart';
import '../plan/plus_pill.dart';
import '../platform/outside_drop_region.dart';
import '../platform/pencil_channel.dart';
import '../platform/primary_input.dart';
import '../platform/screen_awake.dart';
import '../platform/url_opener.dart' show isWebAddress;
import '../platform/url_opener_scope.dart';
import '../recognition/page_text_sheet.dart';
import '../search/document_find.dart';
import '../search/find_marks.dart';
import '../session/document_session.dart';
import '../storage/document_source.dart' show LibrarySource;
import 'app_menu.dart';
import 'command_ids.dart';
import 'dialogs.dart';
import 'shell_controller.dart';
import 'workspace_ai.dart';

class WorkspacePage extends StatefulWidget {
  const WorkspacePage({super.key, required this.shell, required this.session});

  final ShellController shell;

  final DocumentSession session;

  @override
  State<WorkspacePage> createState() => WorkspacePageState();
}

class WorkspacePageState extends State<WorkspacePage> {
  final GlobalKey<OutsideDropRegionState> dropRegion = GlobalKey();

  final FocusNode _canvasFocus = FocusNode(debugLabel: 'canvas');

  DocumentFind get _find => widget.session.find;

  late final StreamSubscription<StylusAction> _pencil;
  late final void Function() _stopWatching;
  final ScreenAwake _awake = ScreenAwake();

  bool _finding = false;

  int _findFocusBefore = 0;

  @override
  void initState() {
    super.initState();
    widget.shell.services.plan.addListener(_onPlan);
    _finding = _find.isOpen;
    _findFocusBefore = _find.focusRequests;
    _find.addListener(_onFind);
    _pencil = pencilActions.listen(_onPencil);
    final c = widget.session.controller;
    _stopWatching = c.changes.listen((_) => _keepAwake());
    _keepAwake();
    widget.shell.addListener(_onShell);
    FocusManager.instance.addEarlyKeyEventHandler(_onKeyWhilePresenting);
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      if (!mounted) return;
      binding
        ..addPostFrameCallback((_) {
          if (!mounted) return;
          final c = widget.session.controller;
          if (c.camera == const Camera()) c.zoomToFit();
          _find.canvasIsReady();
        })
        ..scheduleFrame();
    });
  }

  @override
  void dispose() {
    widget.shell.services.plan.removeListener(_onPlan);
    _find.removeListener(_onFind);
    widget.shell.removeListener(_onShell);
    FocusManager.instance.removeEarlyKeyEventHandler(_onKeyWhilePresenting);
    unawaited(_pencil.cancel());
    _stopWatching();
    _awake.release();
    _canvasFocus.dispose();
    super.dispose();
  }

  bool get _presenting =>
      widget.shell.isPresenting && widget.shell.active == widget.session;

  void _onShell() {
    if (!mounted) return;
    _keepAwake();
    setState(() {});
    if (!_canvasFocus.hasFocus) _canvasFocus.requestFocus();
  }

  KeyEventResult _onKeyWhilePresenting(KeyEvent event) {
    if (!mounted || !_presenting || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    if (ModalRoute.of(context)?.isCurrent == false) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.escape:
        unawaited(widget.shell.leavePresenting());
      case LogicalKeyboardKey.pageDown:
        _turnPage(1);
      case LogicalKeyboardKey.pageUp:
        _turnPage(-1);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _turnPage(int by) {
    final c = widget.session.controller;
    presentPage(
      c,
      c.pageIndex + by,
      clearBottom:
          PresentBar.heightOf(context) + MediaQuery.paddingOf(context).bottom,
    );
  }

  void _keepAwake() {
    if (_presenting) {
      _awake.hold();
      return;
    }
    if (!touchIsPrimaryInput) {
      _awake.release();
      return;
    }
    final tool = widget.session.controller.toolId;
    tool == 'pen' || tool == 'eraser' ? _awake.touch() : _awake.release();
  }

  void _onPlan() {
    if (mounted) setState(() {});
  }

  void _onPencil(StylusAction action) {
    if (!mounted) return;
    final c = widget.session.controller;
    final inFront = ModalRoute.of(context)?.isCurrent ?? true;
    if (inFront || action == StylusAction.palette && c.toolId == 'pen') {
      c.stylusAction(action);
    }
  }

  void _onFind() {
    if (mounted && _finding != _find.isOpen) {
      setState(() => _finding = _find.isOpen);
    }
  }

  void _closeFind() {
    _find.close();
    _canvasFocus.requestFocus();
  }

  Widget _findBar() => ListenableBuilder(
    listenable: _find,
    builder: (context, _) => BoardFindBar(
      text: _find.typed,
      onChanged: (v) => _find.typed = v,
      onNext: _find.next,
      onPrevious: _find.previous,
      onClose: _closeFind,
      focusRequests: _find.focusRequests - _findFocusBefore,
      current: _find.current,
      count: _find.hits.length,
      hasQuery: _find.hasQuery,
      isReading: _find.isReading,
      skipsHandwriting: _find.missesHandwriting,
      mayMissHandwriting: _find.mayMissHandwriting,
      titleOfPage: _find.titleOfPage,
    ),
  );

  void _onDrop(Offset local, OutsideContent content) {
    if (_presenting) return;
    final c = widget.session.controller;
    final at = c.camera.toPage(Vec2(local.dx, local.dy));
    widget.shell.drop(widget.session, content, at);
  }

  Future<void> _openLink(OpenLinkRequest request) async {
    final url = Uri.tryParse(request.url);
    if (url == null || !isWebAddress(url)) return;
    if (!await showOpenLinkDialog(context, url) || !mounted) return;
    await openWebPage(context, '$url');
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final session = widget.session;
    final compact =
        BoardLayout.of(MediaQuery.sizeOf(context).width) == BoardLayout.compact;
    final workspace = BoardWorkspace(
      controller: session.controller,
      backdrops: session.backdrops,
      leading: compact
          ? ChromeButton(
              key: const ValueKey('workspace:back'),
              tooltip: AppL10n.of(context).cmdHome,
              icon: LucideIcons.chevronLeft,
              onPressed: () => shell.activate(null),
            )
          : null,
      title: _Title(shell: shell, session: session, compact: compact),
      titleText: () => shell.displayTitle(session),
      extraActionsWidth: compact
          ? 0
          : (PlusPill.shows(shell.services.plan)
                    ? PlusPill.extent(context) + BoardSpace.xs
                    : 0) +
                (canShareDocument(shell, session) ? kShareButtonExtent : 0) +
                (shell.services.cloud != null
                    ? FeedbackButton.extent(context)
                    : 0),
      actions: [
        if (session.controller.profile.id == BoardProfile.notebook)
          AudioBarButton(
            deck: shell.services.audio,
            session: session,
            compact: compact,
          ),
        if (!compact) PlusPill(plan: shell.services.plan, id: 'workspace:plus'),
        if (shell.offersAi && !compact)
          WorkspaceAiButton(shell: shell, session: session),
        if (shell.services.cloud case final cloud? when !compact)
          FeedbackButton(cloud: cloud, id: 'workspace:feedback'),
        if (!compact && canShareDocument(shell, session))
          Builder(
            builder: (context) => ChromeButton(
              key: const ValueKey('workspace:share'),
              tooltip: AppL10n.of(context).shareTitle,
              icon: LucideIcons.userPlus,
              onPressed: () =>
                  unawaited(shareDocument(context, shell, session)),
            ),
          ),
        ListenableBuilder(
          listenable: shell.services.audio,
          builder: (context, _) =>
              compact && shell.services.audio.isRecordingIn(session)
              ? const SizedBox.shrink()
              : _DocumentActions(shell: shell, session: session),
        ),
      ],
      phoneCornerAction: WorkspacePhoneCorner(shell: shell, session: session),
      phoneCornerAbove: switch (shell.services.cloud) {
        final cloud? => FeedbackButton(cloud: cloud, id: 'workspace:feedback'),
        null => null,
      },
      initialDensity: primaryInputDensity,
      clipboardHasContent: () => true,
      presentBar: _presenting
          ? PresentBar(
              controller: session.controller,
              onLeave: () => unawaited(shell.leavePresenting()),
              trailing: switch (shell.services.cloud) {
                final cloud? => FeedbackButton(
                  cloud: cloud,
                  id: 'present:feedback',
                ),
                null => null,
              },
            )
          : null,
      findBar: _finding ? _findBar() : null,
      canvasBuilder: (context, hooks) => OutsideDropRegion(
        key: dropRegion,
        bridge: shell.services.dropBridge,
        onDrop: _onDrop,
        child: ValueListenableBuilder<int>(
          valueListenable: session.shapesRevision,
          builder: (context, revision, _) => Stack(
            fit: StackFit.expand,
            children: [
              BoardView(
                key: ValueKey(revision),
                controller: session.controller,
                focusNode: _canvasFocus,
                autofocus: true,
                theme: BoardTheme.canvas,
                assetImages: session.images,
                backdrops: session.backdrops,
                obscuredBottom: hooks.obscuredBottom,
                onQuickInsert: (request, _) => hooks.onQuickInsert(request),
                onOpenLink: _openLink,
              ),
              if (!_presenting)
                FindMarks(controller: session.controller, find: _find),
            ],
          ),
        ),
      ),
    );
    return Column(
      children: [
        ListenableBuilder(
          listenable: session,
          builder: (context, _) => session.saveError == null
              ? const SizedBox.shrink()
              : _SaveFailedBanner(shell: shell, session: session),
        ),
        Expanded(child: workspace),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({
    required this.shell,
    required this.session,
    required this.compact,
  });

  final ShellController shell;
  final DocumentSession session;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: BoardPressable(
              key: const ValueKey('workspace:title'),
              tooltip: l.renameTitle,
              semanticLabel: shell.displayTitle(session),
              shape: BoardShape.of(BoardRadii.of(context).field),
              onPressed: () => shell.rename(session),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: BoardSpace.xs,
                  vertical: BoardSpace.xs,
                ),
                child: Text(
                  shell.displayTitle(session),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          if (session.isSaving && !compact)
            Padding(
              padding: const EdgeInsets.only(left: BoardSpace.xs),
              child: Text(
                l.statusSaving,
                maxLines: 1,
                style: type.footnote.copyWith(
                  fontWeight: FontWeight.w400,
                  color: t.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

const double kShareButtonExtent = 48;

bool canShareDocument(ShellController shell, DocumentSession session) =>
    shell.services.sync != null && session.source is LibrarySource;

bool linkNeedsPlus(ShellController shell) {
  final plan = shell.services.plan;
  return plan.sells && !plan.isPlus && shell.services.sync?.serverPlus != true;
}

Future<void> shareDocument(
  BuildContext context,
  ShellController shell,
  DocumentSession session,
) async {
  final sync = shell.services.sync;
  final source = session.source;
  if (sync == null || source is! LibrarySource) return;
  if (!await shell.save(session, evenUntouched: true)) return;
  if (!context.mounted) return;
  await showShareSheet(context, sync, source.id, plan: shell.services.plan);
}

List<AppMenuEntry> documentActionEntries(
  BuildContext context,
  ShellController shell,
  DocumentSession session,
) {
  final l = AppL10n.of(context);
  AppMenuAction command(String id, {VoidCallback? run, String? label}) =>
      AppMenuAction(
        key: ValueKey('document:$id'),
        label: label ?? commandLabel(context, id),
        icon: commandIcon(id),
        onSelected: run ?? () => session.controller.run(id),
      );
  final deck = shell.services.audio;
  final recordings =
      BoardLayout.of(MediaQuery.sizeOf(context).width) == BoardLayout.compact &&
      session.controller.profile.id == BoardProfile.notebook &&
      hasAudioPanel(deck, session);
  return [
    AppMenuAction(
      key: const ValueKey('document:sendPdf'),
      label: shell.sendsCopies ? l.sendPdf : l.savePdf,
      icon: commandIcon(ShellCommand.exportPdf),
      onSelected: () => session.controller.run(ShellCommand.exportPdf),
    ),
    if (canShareDocument(shell, session)) ...[
      AppMenuAction(
        key: const ValueKey('document:share'),
        label: l.shareMenu,
        icon: LucideIcons.userPlus,
        detail: linkNeedsPlus(shell) ? AppBrand.plusName : null,
        locked: linkNeedsPlus(shell),
        onSelected: () {
          if (!context.mounted) return;
          unawaited(shareDocument(context, shell, session));
        },
      ),
    ],
    AppMenuAction(
      key: const ValueKey('document:present'),
      label: l.cmdPresent,
      icon: commandIcon(ShellCommand.present),
      onSelected: () => shell.present(session),
    ),
    const AppMenuGap(),
    if (recordings) ...[
      AppMenuAction(
        key: const ValueKey('document:recordings'),
        label: l.audioTitle,
        icon: LucideIcons.mic,
        onSelected: deck.isRecording
            ? null
            : () {
                if (context.mounted) showAudioPanel(context, deck, session);
              },
      ),
      const AppMenuGap(),
    ],
    command(ShellCommand.save, run: () => unawaited(shell.save(session))),
    if (shell.sendsCopies)
      AppMenuAction(
        key: const ValueKey('document:${ShellCommand.saveAs}'),
        label: l.sendCopy,
        detail: l.sendCopyDetail,
        icon: LucideIcons.send,
        onSelected: () => unawaited(shell.saveAs(session)),
      )
    else
      command(ShellCommand.saveAs, run: () => unawaited(shell.saveAs(session))),
    if (shell.keepsVersions(session)) command(ShellCommand.versions),
    AppSubmenu(
      key: const ValueKey('workspace:export'),
      label: l.menuExport,
      icon: LucideIcons.share,
      entries: [
        for (final id in [
          ShellCommand.exportPng,
          ShellCommand.exportSvg,
          ShellCommand.exportPdf,
          ShellCommand.exportDrawio,
          if (shell.offersVideo) ShellCommand.exportVideo,
        ])
          AppMenuAction(
            key: ValueKey('export:$id'),
            label: commandLabel(context, id),
            detail: id == ShellCommand.exportDrawio
                ? l.exportDrawioDetail
                : null,
            icon: commandIcon(id),
            onSelected: () => session.controller.run(id),
          ),
        AppMenuAction(
          key: const ValueKey('export:editable'),
          label: l.exportEditable,
          detail: l.exportEditableDetail,
          checked: shell.services.settings.value.editablePictures,
          onSelected: () => unawaited(
            shell.services.settings.update(
              (s) => s.copyWith(editablePictures: !s.editablePictures),
            ),
          ),
        ),
      ],
    ),
    command(ShellCommand.find),
    if (shell.services.recognizer.isAvailable)
      AppMenuAction(
        key: const ValueKey('document:pageText'),
        label: l.pageTextTitle,
        icon: LucideIcons.scanText,
        onSelected: () {
          if (!context.mounted) return;
          unawaited(
            showPageTextSheet(
              context,
              session: session,
              renderer: shell.services.env.renderer,
              recognizer: shell.services.recognizer,
            ),
          );
        },
      ),
    if (shell.canInsertMermaid(session)) ...[
      const AppMenuGap(),
      command(
        ShellCommand.insertMermaid,
        run: () => unawaited(shell.insertMermaid(session)),
      ),
    ],
    if (shell.offersAi) ...[
      if (!shell.canInsertMermaid(session)) const AppMenuGap(),
      for (final (id, applies, run) in [
        (
          ShellCommand.aiCreate,
          shell.canCreateWithAi(session),
          shell.createWithAi,
        ),
        (
          ShellCommand.aiOrganize,
          shell.canOrganizeWithAi(session),
          shell.organizeWithAi,
        ),
      ])
        if (applies) command(id, run: () => unawaited(run(session))),
      AppMenuAction(
        key: const ValueKey('document:${ShellCommand.aiComplete}'),
        label: commandLabel(context, ShellCommand.aiComplete),
        icon: commandIcon(ShellCommand.aiComplete),
        onSelected: shell.canCompleteWithAi(session)
            ? () => unawaited(shell.completeWithAi(session))
            : null,
      ),
      command(
        ShellCommand.aiShape,
        run: () => unawaited(shell.createShapeWithAi(session.controller)),
      ),
    ],
    const AppMenuGap(),
    AppMenuAction(
      key: const ValueKey('document:rename'),
      label: l.entryRename,
      icon: LucideIcons.pencil,
      onSelected: () => unawaited(shell.rename(session)),
    ),
    const AppMenuGap(),
    command(ShellCommand.close, run: () => unawaited(shell.close(session))),
  ];
}

class _DocumentActions extends StatelessWidget {
  const _DocumentActions({required this.shell, required this.session});

  final ShellController shell;
  final DocumentSession session;

  @override
  Widget build(BuildContext context) => AppMenuButton(
    key: const ValueKey('workspace:actions'),
    tooltip: AppL10n.of(context).docActions,
    icon: LucideIcons.share,
    entries: (c) => documentActionEntries(c, shell, session),
  );
}

class _SaveFailedBanner extends StatelessWidget {
  const _SaveFailedBanner({required this.shell, required this.session});

  final ShellController shell;
  final DocumentSession session;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    return Padding(
      key: const ValueKey('workspace:saveFailed'),
      padding: const EdgeInsets.fromLTRB(
        BoardSpace.s,
        BoardSpace.s,
        BoardSpace.s,
        BoardSpace.xs,
      ),
      child: GlassPanel(
        radius: BoardRadii.of(context).card,
        padding: const EdgeInsets.fromLTRB(
          BoardSpace.m,
          BoardSpace.s,
          BoardSpace.s,
          BoardSpace.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(LucideIcons.triangleAlert, size: 18, color: t.danger),
                const SizedBox(width: BoardSpace.s),
                Expanded(
                  child: Text(
                    l.bannerSaveFailed(shell.displayTitle(session)),
                    style: type.subhead.copyWith(color: t.text),
                  ),
                ),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                BoardButton(
                  key: const ValueKey('banner:saveCopy'),
                  label: l.bannerSaveCopy,
                  style: BoardButtonStyle.plain,
                  size: BoardButtonSize.small,
                  onPressed: () => shell.saveAs(session),
                ),
                BoardButton(
                  key: const ValueKey('banner:retry'),
                  label: l.bannerRetry,
                  style: BoardButtonStyle.tinted,
                  size: BoardButtonSize.small,
                  onPressed: () => shell.save(session),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
