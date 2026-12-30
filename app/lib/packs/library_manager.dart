library;

import 'dart:async';

import 'package:board_io/board_io.dart' show StencilRecipeBundle;
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/widgets.dart';

import '../app/app_services.dart';
import '../l10n/generated/app_l10n.dart';
import '../plan/plan.dart';
import '../plan/plan_store.dart';
import '../plan/plus_sheet.dart';
import 'manager_parts.dart';
import 'pack_import_view.dart';
import 'pack_store.dart';

Future<void> showLibraryManager(
  BuildContext context,
  AppServices services, {
  String? add,
}) {
  final density = BoardDensity.of(context);
  return showBoardSheet<void>(
    context: context,
    startFull: true,
    builder: (c) => BoardDensityScope(
      initial: density,
      child: LibraryManagerDialog(
        services: services,
        add: add,
        onClose: () => closeRouteOf(c),
      ),
    ),
  );
}

class LibraryManagerDialog extends StatefulWidget {
  const LibraryManagerDialog({
    super.key,
    required this.services,
    this.add,
    required this.onClose,
  });

  final AppServices services;

  final String? add;

  final VoidCallback onClose;

  @override
  State<LibraryManagerDialog> createState() => _LibraryManagerDialogState();
}

class _LibraryManagerDialogState extends State<LibraryManagerDialog> {
  final GlobalKey<NavigatorState> _pages = GlobalKey();

  @override
  void initState() {
    super.initState();
    unawaited(widget.services.packs.load());
  }

  void _add(String id) => unawaited(
    _pages.currentState?.push(CupertinoPageRoute(builder: (_) => _addPage(id))),
  );

  Widget _addPage(String id, {bool alone = false}) => PackImportView(
    key: ValueKey('pack:$id'),
    services: widget.services,
    id: id,
    onClose: widget.onClose,
    onDone: alone ? widget.onClose : null,
    mayImport: _mayImport,
  );

  Route<void> _still(RouteSettings settings, Widget page) =>
      PageRouteBuilder<void>(
        settings: settings,
        transitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => page,
      );

  Future<bool> _mayImport() async {
    final plan = widget.services.plan;
    if (!plan.librariesLocked) return true;
    if (!mounted) return false;
    return showPlusSheet(context, plan, reason: PlusFeature.externalLibraries);
  }

  Future<bool> _confirmRemove(StencilPack pack) {
    final l = AppL10n.of(context);
    return showBoardConfirm(
      context: context,
      title: l.libManagerRemoveTitle(pack.name),
      message: l.libManagerRemoveBody,
      confirmLabel: l.libManagerRemove,
      destructive: true,
    );
  }

  @override
  Widget build(BuildContext context) => MediaQuery.removePadding(
    context: context,
    removeTop: true,
    removeBottom: true,
    child: Navigator(
      key: _pages,
      onGenerateInitialRoutes: (_, name) => [
        _still(
          RouteSettings(name: name),
          LibraryList(
            packs: widget.services.packs,
            plan: widget.services.plan,
            onAdd: _add,
            onClose: widget.onClose,
            confirmRemove: _confirmRemove,
          ),
        ),
        if (widget.add case final id?)
          _still(RouteSettings(name: 'add:$id'), _addPage(id, alone: true)),
      ],
    ),
  );
}

const List<String> _groupOrder = [
  'General',
  'Software',
  'Business',
  'Engineering',
  'Design',
  'Network',
  'Cloud',
];

class LibraryList extends StatefulWidget {
  const LibraryList({
    super.key,
    required this.packs,
    required this.plan,
    required this.onAdd,
    required this.onClose,
    required this.confirmRemove,
  });

  final PackStore packs;

  final PlanStore plan;

  final ValueChanged<String> onAdd;

  final VoidCallback onClose;

  final Future<bool> Function(StencilPack pack) confirmRemove;

  @override
  State<LibraryList> createState() => _LibraryListState();
}

class _LibraryListState extends State<LibraryList> {
  String? _removeFailed;

  Future<void> _remove(StencilPack pack) async {
    if (!await widget.confirmRemove(pack)) return;
    final ok = await widget.packs.remove(pack.id);
    if (ok) ShapeThumbnailCache.shared.clear();
    if (mounted) setState(() => _removeFailed = ok ? null : pack.name);
  }

  @override
  Widget build(BuildContext context) => BoardPushedScreen(
    title: AppL10n.of(context).libManagerTitle,
    background: BoardTheme.of(context).raised,
    actions: [ManagerCloseButton(onClose: widget.onClose)],
    body: ListenableBuilder(
      listenable: Listenable.merge([widget.packs, widget.plan]),
      builder: (context, _) => _list(context),
    ),
  );

  Widget _list(BuildContext context) {
    final l = AppL10n.of(context);
    final board = BoardL10n.of(context);
    final t = BoardTheme.of(context);
    final packs = widget.packs;
    final rows = <String, List<Widget>>{};
    for (final lib in StandardShapes.libraries) {
      (rows[lib.group] ??= []).add(
        GroupedRow(
          key: ValueKey('libraries:row:${lib.id}'),
          title: libraryLabel(board, lib),
          value: l.libManagerShapes(lib.shapes.length),
        ),
      );
    }
    for (final pack in packs.packs) {
      final imported = packs.isImported(pack.id);
      final release = pack.source.release;
      (rows[pack.group] ??= []).add(
        LibraryRow(
          key: ValueKey('libraries:row:${pack.id}'),
          name: pack.name,
          detail: [
            l.libManagerIcons(pack.library.shapes.length),
            if (release != null) l.libManagerRelease(release),
          ].join(' · '),
          notice: pack.notice,
          actions: [
            if (imported) ...[
              BoardButton(
                key: ValueKey('libraries:update:${pack.id}'),
                label: l.libManagerUpdate,
                style: BoardButtonStyle.tinted,
                size: BoardButtonSize.small,
                onPressed: () => widget.onAdd(pack.id),
              ),
              BoardButton(
                key: ValueKey('libraries:remove:${pack.id}'),
                label: l.libManagerRemove,
                style: BoardButtonStyle.tinted,
                size: BoardButtonSize.small,
                destructive: true,
                onPressed: () => unawaited(_remove(pack)),
              ),
            ],
          ],
        ),
      );
    }
    final groups = [
      ..._groupOrder.where(rows.containsKey),
      ...rows.keys.where((g) => !_groupOrder.contains(g)),
    ];
    final addable = [
      for (final id in packs.importableIds)
        if (!packs.isImported(id)) id,
    ];
    final failed = _removeFailed;
    return ListView(
      padding: managerListPadding(context),
      children: [
        if (failed != null)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: GroupedRow.padding(context),
              vertical: BoardSpace.s,
            ),
            child: Text(
              l.libManagerRemoveFailed(failed),
              style: managerMutedStyle(context).copyWith(color: t.danger),
            ),
          ),
        for (final g in groups)
          GroupedSection(
            header: libraryGroupLabel(board, g),
            children: rows[g]!,
          ),
        if (addable.isNotEmpty)
          GroupedSection(
            header: l.libManagerAddHeading,
            footer: l.libManagerAddIntro,
            children: [
              for (final id in addable)
                _AddableRow(
                  packs: packs,
                  id: id,
                  locked: widget.plan.librariesLocked,
                  onAdd: widget.onAdd,
                ),
            ],
          ),
      ],
    );
  }
}

class _AddableRow extends StatefulWidget {
  const _AddableRow({
    required this.packs,
    required this.id,
    required this.locked,
    required this.onAdd,
  });

  final PackStore packs;
  final String id;
  final bool locked;
  final ValueChanged<String> onAdd;

  @override
  State<_AddableRow> createState() => _AddableRowState();
}

class _AddableRowState extends State<_AddableRow> {
  late final Future<StencilRecipeBundle?> _recipe = widget.packs.recipe(
    widget.id,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return FutureBuilder(
      future: _recipe,
      builder: (context, snap) {
        final recipe = snap.data?.recipe;
        return LibraryRow(
          key: ValueKey('libraries:row:${widget.id}'),
          name: recipe?.name ?? '',
          notice: recipe?.notice,
          actions: [
            BoardButton(
              key: ValueKey('libraries:add:${widget.id}'),
              label: l.libManagerAdd,
              locked: widget.locked,
              style: BoardButtonStyle.tinted,
              size: BoardButtonSize.small,
              onPressed: recipe == null ? null : () => widget.onAdd(widget.id),
            ),
          ],
        );
      },
    );
  }
}
