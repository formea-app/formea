library;

import 'dart:async';

import 'package:board_io/board_io.dart'
    show BoardFormatError, BoardFormatException;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../platform/file_dialogs.dart';
import '../storage/library_backup.dart';
import 'shell_controller.dart';

Future<bool> saveBackup(BuildContext context, ShellController shell) async {
  final services = shell.services;
  try {
    await shell.flushAll();
    final backup = LibraryBackupWriter(services.library);
    final day = DateFormat('yyyy-MM-dd', 'en').format(services.env.clock.now());
    final saved = await saveInPieces(
      services.dialogs,
      '${AppBrand.displayName} $day',
      backup.bytes(),
      FileKind.zip,
    );
    if (!saved) return false;
    if (context.mounted) {
      final l = AppL10n.of(context);
      await _say(context, l.backupDone, [
        l.backupCount(backup.written),
        if (backup.unreadable > 0) l.backupLeftOut(backup.unreadable),
      ]);
    }
    return true;
  } on Object {
    if (context.mounted) {
      await _say(context, AppL10n.of(context).backupFailed);
    }
    return false;
  }
}

Future<void> _say(
  BuildContext context,
  String title, [
  List<String> lines = const [],
]) => showBoardAlert<void>(
  context: context,
  title: title,
  message: lines.isEmpty ? null : lines.join('\n'),
  actions: [
    BoardAlertAction(
      label: AppL10n.of(context).dialogOk,
      value: null,
      isDefault: true,
      isCancel: true,
    ),
  ],
);

class BackupSection extends StatefulWidget {
  const BackupSection({super.key, required this.shell});

  final ShellController shell;

  @override
  State<BackupSection> createState() => _BackupSectionState();
}

enum _Running { saving, restoring }

class _BackupSectionState extends State<BackupSection> {
  _Running? _running;

  Future<void> _run(_Running what, Future<void> Function() body) async {
    if (_running != null) return;
    setState(() => _running = what);
    try {
      await body();
    } on Object {
      if (mounted) await _say(context, AppL10n.of(context).backupFailed);
    } finally {
      if (mounted) setState(() => _running = null);
    }
  }

  Future<void> _restore() async {
    final services = widget.shell.services;
    final file = (await services.dialogs.openZips()).firstOrNull;
    if (file == null) return;
    final LibraryBackup backup;
    try {
      backup = LibraryBackup.read(file.bytes);
    } on BoardFormatException catch (e) {
      if (!mounted) return;
      final l = AppL10n.of(context);
      await _say(
        context,
        e.error == BoardFormatError.notABoardFile
            ? l.restoreNotABackup(file.name)
            : l.noticeCorruptFile(file.name),
      );
      return;
    }
    final r = await backup.restoreInto(services.library);
    if (!mounted) return;
    final l = AppL10n.of(context);
    await _say(context, l.restoreDone, [
      l.restoreAdded(r.added),
      if (r.already > 0) l.restoreAlready(r.already),
      if (r.failed > 0) l.restoreLeftOut(r.failed),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return ListenableBuilder(
      listenable: widget.shell.services.library,
      builder: (context, _) => GroupedSection(
        header: l.backupSection,
        footer: l.backupHint,
        children: [
          GroupedRow(
            key: const ValueKey('settings:backup'),
            title: l.backupAll,
            icon: LucideIcons.archive,
            value: _running == _Running.saving ? l.backupBusy : null,
            chevron: false,
            onTap:
                widget.shell.services.library.documents.isEmpty &&
                    !widget.shell.sessions.any((s) => s.isDirty)
                ? null
                : () => unawaited(
                    _run(
                      _Running.saving,
                      () => saveBackup(context, widget.shell),
                    ),
                  ),
          ),
          GroupedRow(
            key: const ValueKey('settings:restore'),
            title: l.backupRestore,
            icon: LucideIcons.archiveRestore,
            value: _running == _Running.restoring ? l.backupBusy : null,
            chevron: false,
            onTap: () => unawaited(_run(_Running.restoring, _restore)),
          ),
        ],
      ),
    );
  }
}
