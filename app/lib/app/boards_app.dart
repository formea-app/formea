library;

import 'dart:async';

import 'package:board_editor/board_editor.dart' show EditorController;
import 'package:board_shapes/board_shapes.dart' show customShapeLibraryId;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../brand.dart';
import '../l10n/app_languages.dart';
import '../l10n/generated/app_l10n.dart';
import '../packs/library_manager.dart';
import '../packs/my_shapes_sheet.dart';
import '../plan/plan.dart';
import '../plan/plan_store.dart';
import '../plan/plus_sheet.dart';
import '../platform/url_opener_scope.dart';
import '../shell/app_shell.dart';
import '../shell/shell_controller.dart';
import 'app_services.dart';

const List<LocalizationsDelegate<Object?>> appLocalizationsDelegates = [
  AppL10n.delegate,
  BoardL10n.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

class BoardsApp extends StatefulWidget {
  const BoardsApp({super.key, required this.services, this.shell});

  final AppServices services;

  final ShellController? shell;

  @override
  State<BoardsApp> createState() => _BoardsAppState();
}

class _BoardsAppState extends State<BoardsApp> {
  late final ShellController _shell =
      widget.shell ?? ShellController(widget.services);

  late final _MyShapesActions _myShapes = _MyShapesActions(_shell);

  @override
  void dispose() {
    if (widget.shell == null) _shell.dispose();
    super.dispose();
  }

  void _openLibraryManager(BuildContext context) =>
      unawaited(showLibraryManager(context, widget.services));

  Future<String?> _addableLibrary(String id) =>
      widget.services.packs.addableName(id);

  void _addLibrary(BuildContext context, String id) =>
      unawaited(showLibraryManager(context, widget.services, add: id));

  @override
  Widget build(BuildContext context) {
    final store = widget.services.settings;
    final plan = widget.services.plan;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final s = store.value;
        return MaterialApp(
          title: AppBrand.displayName,
          debugShowCheckedModeBanner: false,
          theme: boardThemeData(Brightness.light),
          darkTheme: boardThemeData(Brightness.dark),
          scrollBehavior: const BoardScrollBehavior(),
          themeMode: s.themeMode,
          locale: s.locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: supportedLocalesFor(web: kIsWeb),
          builder: (context, child) => UrlOpenerScope(
            opener: widget.services.links,
            child: ListenableBuilder(
              listenable: plan,
              builder: (context, child) => LibraryManagerScope(
                open: _openLibraryManager,
                missing: MissingLibraries(
                  nameOf: _addableLibrary,
                  add: _addLibrary,
                  locked: plan.librariesLocked,
                ),
                child: child!,
              ),
              child: BoardNoticeHost(
                child: _PlanLocks(
                  plan: plan,
                  child: _MyShapes(
                    shell: _shell,
                    actions: _myShapes,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
          home: AppShell(shell: _shell),
        );
      },
    );
  }
}

class _PlanLocks extends StatelessWidget {
  const _PlanLocks({required this.plan, required this.child});

  final PlanStore plan;
  final Widget child;

  bool _locked(BoardLockKind kind, String id) => switch (kind) {
    BoardLockKind.paper => plan.paperLocked(id),
    BoardLockKind.cover => plan.coverLocked(id),
  };

  Future<bool> _unlock(BuildContext context, BoardLockKind kind, String id) =>
      showPlusSheet(
        context,
        plan,
        reason: switch (kind) {
          BoardLockKind.paper => PlusFeature.allPapers,
          BoardLockKind.cover => PlusFeature.allCovers,
        },
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: plan,
    builder: (context, _) => BoardLocks(
      isLocked: _locked,
      unlock: _unlock,
      revision: plan.revision,
      child: child,
    ),
  );
}

class _MyShapes extends StatelessWidget {
  const _MyShapes({
    required this.shell,
    required this.actions,
    required this.child,
  });

  final ShellController shell;
  final MyShapesActions actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final plan = shell.services.plan;
    return ListenableBuilder(
      listenable: plan,
      builder: (context, _) => MyShapesScope(
        actions: actions,
        libraryId: customShapeLibraryId,
        offersAi: shell.offersAi,
        offersUpload: shell.offersShapeUpload,
        locked: !plan.allows(PlusFeature.customShapes),
        child: child,
      ),
    );
  }
}

final class _MyShapesActions implements MyShapesActions {
  _MyShapesActions(this.shell);

  final ShellController shell;

  @override
  void createWithAi(BuildContext context, EditorController controller) =>
      unawaited(shell.createShapeWithAi(controller));

  @override
  void upload(BuildContext context, EditorController controller) =>
      unawaited(shell.uploadShapes());

  @override
  void manage(BuildContext context, EditorController controller) => unawaited(
    showMyShapesSheet(
      context,
      shell.services.packs.myShapes,
      style: controller.profile.style,
    ),
  );
}
