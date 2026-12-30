library;

import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:board_ai/board_ai.dart' show MermaidDiagram;
import 'package:board_editor/board_editor.dart' show StyleTheme;
import 'package:board_io/board_io.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../ai/ai_client.dart';
import '../ai/ai_shape.dart' show AiShapeOutcome;
import '../ai/ai_shape_sheet.dart';
import '../ai/ai_sheet.dart';
import '../ai/mermaid_sheet.dart';
import '../cloud/account_sheet.dart';
import '../home/home_page.dart';
import '../l10n/generated/app_l10n.dart';
import '../packs/library_manager.dart';
import '../plan/plan.dart';
import '../plan/plus_sheet.dart';
import '../platform/page_session.dart';
import '../platform/primary_input.dart';
import '../platform/tab_guard.dart';
import '../session/document_session.dart';
import '../video/video_export_sheet.dart';
import '../welcome/welcome_host.dart';
import 'dialogs.dart' as dialogs;
import 'file_arrival.dart';
import 'link_arrival.dart';
import 'menu_bar.dart';
import 'menus.dart';
import 'notices.dart';
import 'screen_slide.dart';
import 'shell_bar.dart';
import 'shell_controller.dart';
import 'shortcuts.dart';
import 'store_rating.dart';
import 'system_back.dart';
import 'versions_sheet.dart';
import 'web_arrival.dart';
import 'workspace_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.shell});

  final ShellController shell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    implements
        ShellPrompts,
        NotebookPrompts,
        AiPrompts,
        ShapePrompts,
        VideoPrompts,
        LibraryPrompts,
        PlusTries {
  late final AppLifecycleListener _life;

  final GlobalKey _body = GlobalKey();
  static const Key _homeKey = ValueKey('shell:home');
  late final StreamSubscription<ShellNotice> _notices;
  StreamSubscription<Uri>? _invites;
  late final void Function() _stopOpenedFiles;
  StoreRating? _rating;
  void Function()? _unlistenEditor;
  DocumentSession? _listened;
  String _menuSignature = '';
  bool _textFocused = false;

  ShellController get _shell => widget.shell;

  @override
  void initState() {
    super.initState();
    _shell
      ..prompts = this
      ..offerPlus = _offerPlus
      ..aiPrompts = this
      ..askMermaid = _askMermaid
      ..askKeepPresented = _askKeepPresented
      ..showVersions = _showVersions
      ..shapePrompts = this
      ..disposeLater = _disposeAfterFrame
      ..afterLayout = _afterLayout
      ..addListener(_onShell);
    _shell.services.plan
      ..tries = this
      ..aiActionsLeft = _shell.services.ai?.actionsLeft;
    _notices = _shell.notices.listen(_showNotice);
    _life = AppLifecycleListener(
      onShow: () => _foreground(true),
      onResume: () => _foreground(true),
      onHide: _flush,
      onPause: _flush,
      onDetach: _flush,
      onExitRequested: () async {
        await _shell.flushAll();
        return AppExitResponse.exit;
      },
    );
    FocusManager.instance.addListener(_onFocus);
    _listenEditor();
    platformTabGuard()?.beforeYield = _shell.flushAll;
    if (platformPageSession() case final page?) {
      unawaited(
        runWebArrival(
          services: _shell.services,
          page: page,
          open: _shell.openLibraryDocument,
          ui: () => mounted ? _ui : null,
        ),
      );
    }
    _invites = listenToInvites(
      services: _shell.services,
      open: _shell.openLibraryDocument,
      ui: () => mounted ? _ui : null,
    );
    _stopOpenedFiles = listenToOpenedFiles(_shell);
    if (_shell.services.review case final review?) {
      _rating = StoreRating(shell: _shell, review: review, inSight: _inSight);
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocus);
    _life.dispose();
    _rating?.dispose();
    unawaited(_notices.cancel());
    unawaited(_invites?.cancel());
    _stopOpenedFiles();
    _unlistenEditor?.call();
    _shell.removeListener(_onShell);
    if (identical(_shell.prompts, this)) {
      _shell
        ..prompts = null
        ..offerPlus = null
        ..aiPrompts = null
        ..askMermaid = null
        ..askKeepPresented = null
        ..showVersions = null
        ..shapePrompts = null;
    }
    if (identical(_shell.services.plan.tries, this)) {
      _shell.services.plan
        ..tries = null
        ..aiActionsLeft = null;
    }
    super.dispose();
  }

  void _flush() {
    _foreground(false);
    if (platformTabGuard()?.lost ?? false) return;
    unawaited(_shell.flushAll());
  }

  void _foreground(bool value) {
    _shell.services.sync?.foreground = value;
    final now = _shell.services.env.clock.now();
    if (!value) {
      _hiddenAt ??= now;
      return;
    }
    final since = _hiddenAt;
    _hiddenAt = null;
    if (since != null && now.difference(since) >= presentingSurvives) {
      _shell.stopPresenting();
    }
  }

  bool _inSight() =>
      mounted &&
      _hiddenAt == null &&
      (ModalRoute.of(context)?.isCurrent ?? true);

  DateTime? _hiddenAt;

  void _afterLayout(void Function() action) {
    final binding = WidgetsBinding.instance;
    binding
      ..addPostFrameCallback((_) {
        binding
          ..addPostFrameCallback((_) {
            if (mounted) action();
          })
          ..scheduleFrame();
      })
      ..scheduleFrame();
  }

  void _disposeAfterFrame(DocumentSession s) {
    WidgetsBinding.instance.addPostFrameCallback((_) => s.dispose());
    WidgetsBinding.instance.scheduleFrame();
  }

  void _onShell() {
    _listenEditor();
    if (!_shell.isPresenting && _held.isNotEmpty) {
      final held = [..._held];
      _held.clear();
      held.forEach(_showNotice);
    }
    if (mounted) setState(() {});
  }

  void _listenEditor() {
    final active = _shell.active;
    if (identical(active, _listened)) return;
    _unlistenEditor?.call();
    _unlistenEditor = null;
    _listened = active;
    if (active != null) {
      _unlistenEditor = active.controller.changes.listen((_) => _onEditor());
    }
  }

  void _onEditor() {
    if (!mounted) return;
    final sig = _signature();
    if (sig != _menuSignature) setState(() {});
  }

  String _signature() {
    final menus = shellMenus(
      context,
      _shell,
      platform: Theme.of(context).platform,
    );
    return [
      menuSignature(_shell, menus),
      for (final s in _shell.sessions) _shell.displayTitle(s),
    ].join('|');
  }

  void _onFocus() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    final inText =
        ctx != null && ctx.findAncestorStateOfType<EditableTextState>() != null;
    if (inText != _textFocused && mounted) {
      setState(() => _textFocused = inText);
    }
  }

  BuildContext get _ui => _body.currentContext ?? context;

  final List<ShellNotice> _held = [];

  void _showNotice(ShellNotice notice) {
    if (!mounted) return;
    if (_shell.isPresenting && notice is CloudCopyNotice) {
      _held.add(notice);
      return;
    }
    if (notice is RestHandNotice) {
      unawaited(_offerRestHand());
      return;
    }
    unawaited(
      showBoardNotice(
        _ui,
        message: describeNotice(AppL10n.of(context), notice),
      ),
    );
  }

  Future<void> _offerRestHand() async {
    final l = AppL10n.of(context);
    final how = BoardL10n.of(_ui).restHandDetail;
    final outcome = await showBoardNotice(
      _ui,
      message: describeNotice(l, const RestHandNotice()),
      icon: LucideIcons.hand,
      actionLabel: l.noticeRestHandAction,
      duration: const Duration(seconds: 8),
    );
    if (outcome != NoticeOutcome.action || !mounted) return;
    await _shell.services.settings.update((x) => x.copyWith(restHand: true));
    if (mounted) unawaited(showBoardNotice(_ui, message: how));
  }

  bool _canStay(Key key) =>
      key == _homeKey || _shell.sessions.any((s) => ObjectKey(s) == key);

  @override
  AppL10n get strings => AppL10n.of(context);

  Future<bool> _offerPlus(PlusFeature feature) async =>
      !_shell.isPresenting &&
      await showPlusSheet(_ui, _shell.services.plan, reason: feature);

  @override
  bool canTry(PlusBenefitRoute route) => _shell.canTryPlus(route);

  @override
  void tryIt(PlusBenefitRoute route) => unawaited(_shell.tryPlus(route));

  @override
  Future<void> showLibraries() => showLibraryManager(_ui, _shell.services);

  @override
  Future<bool> offerAccount() async {
    final account = _shell.services.cloud;
    if (account == null || _shell.isPresenting) return false;
    return showAccountSheet(_ui, account);
  }

  @override
  Future<AiOutcome?> runAi(AiRequest request) => showAiSheet(_ui, request);

  Future<MermaidDiagram?> _askMermaid() => showMermaidSheet(_ui);

  Future<bool?> _askKeepPresented({required bool versions}) {
    final l = AppL10n.of(_ui);
    return showBoardAlert<bool>(
      context: _ui,
      title: l.presentKeepTitle,
      message: versions ? l.presentKeepVersions : l.presentKeepUndo,
      actions: [
        BoardAlertAction(label: l.presentDiscard, value: false),
        BoardAlertAction(label: l.presentKeep, value: true, isDefault: true),
      ],
    );
  }

  Future<void> _showVersions(DocumentSession session) =>
      showVersionsSheet(_ui, _shell, session);

  @override
  Future<AiShapeOutcome?> runAiShape(
    AiRequest request, {
    required StyleTheme style,
    required bool canInsert,
  }) => showAiShapeSheet(_ui, request, style: style, canInsert: canInsert);

  @override
  Future<String?> askTitle(String current) =>
      dialogs.showRenameDialog(_ui, current);

  @override
  Future<bool> confirmImport(String fileName) =>
      dialogs.showImportDialog(_ui, fileName);

  @override
  Future<bool> confirmDeleteForever(String title) =>
      dialogs.showDeleteForeverDialog(_ui, title);

  @override
  Future<void> showImportWarnings(List<ImportWarning> warnings) =>
      _tellImport(warnings);

  @override
  Future<void> showImportSummary(ImportSummary summary) =>
      _tellImport(summary.warnings, summary: summary);

  Future<void> _tellImport(
    List<ImportWarning> warnings, {
    ImportSummary? summary,
  }) async {
    final services = _shell.services;
    final add = await dialogs.showImportWarningsDialog(
      _ui,
      warnings,
      summary: summary,
      libraryName: services.packs.addableName,
      locked: services.plan.librariesLocked,
    );
    if (add != null && mounted) {
      await showLibraryManager(_ui, services, add: add);
    }
  }

  @override
  Future<void> showSettings() => dialogs.showSettingsDialog(
    _ui,
    _shell.services.settings,
    plan: _shell.services.plan,
    account: _shell.services.cloud,
    sync: _shell.services.sync,
    links: _shell.services.links,
    onJoined: (id) => unawaited(_shell.openLibraryDocument(id)),
    shell: _shell,
  );

  @override
  void showAbout() => unawaited(dialogs.showAbout(_ui));

  @override
  Future<NotebookSetup?> askNotebookSetup(NotebookSetup initial) =>
      showNewNotebookSheet(_ui, initial: initial);

  @override
  Future<void> showVideoExport(DocumentSession session) async {
    final setup = _shell.videoSetup(session);
    if (setup != null) await showVideoExportSheet(_ui, setup);
  }

  @override
  bool insertAtCaret(String text) {
    final ctx = FocusManager.instance.primaryFocus?.context;
    final field = ctx?.findAncestorStateOfType<EditableTextState>();
    if (field == null) return false;
    final v = field.textEditingValue;
    final at = v.selection.isValid
        ? v.selection
        : TextSelection.collapsed(offset: v.text.length);
    field.userUpdateTextEditingValue(
      v.replaced(at, text),
      SelectionChangedCause.keyboard,
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    _menuSignature = _signature();
    final platform = Theme.of(context).platform;
    final systemMenus = usesPlatformMenus(platform);
    final active = _shell.active;
    final width = MediaQuery.sizeOf(context).width;
    final touch = touchIsPrimaryInput;
    final wide = BoardLayout.of(width) != BoardLayout.compact;
    final strip =
        wide && !_shell.isPresenting && (!touch || _shell.sessions.isNotEmpty);
    final page = active == null
        ? SafeArea(top: false, bottom: false, child: HomePage(shell: _shell))
        : SafeArea(
            child: WorkspacePage(
              key: ObjectKey(active),
              shell: _shell,
              session: active,
            ),
          );
    Widget body = Column(
      children: [
        if (strip)
          SafeArea(
            bottom: false,
            child: ShellBar(
              shell: _shell,
              menus: !touch && !systemMenus
                  ? ShellMenuBar(shell: _shell)
                  : null,
            ),
          ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: strip,
            child: ScreenSlide(
              pageKey: active == null ? _homeKey : ObjectKey(active),
              isHome: active == null,
              canStay: _canStay,
              animate: touch,
              child: page,
            ),
          ),
        ),
      ],
    );
    final bindings = <ShortcutActivator, VoidCallback>{};
    for (final e in shellChords.entries) {
      final a = activatorForChord(e.key, platform: platform);
      if (a != null) {
        bindings[a] = () => _shell.run(e.value.commandId, e.value.argument);
      }
    }
    body = BoardDensityScope(
      initial: primaryInputDensity,
      child: WelcomeHost(
        services: _shell.services,
        child: KeyedSubtree(
          key: _body,
          child: CallbackShortcuts(
            bindings: bindings,
            child: Focus(autofocus: true, child: body),
          ),
        ),
      ),
    );
    if (systemMenus) {
      body = PlatformMenuBar(
        menus: platformMenus(context, _shell, withEditChords: !_textFocused),
        child: body,
      );
    }
    return PopScope(
      canPop: active == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) handleSystemBack(_shell);
      },
      child: Scaffold(resizeToAvoidBottomInset: false, body: body),
    );
  }
}
