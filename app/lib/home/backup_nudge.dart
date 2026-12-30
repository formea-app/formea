library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_services.dart';
import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../plan/plan.dart';
import '../plan/plus_sheet.dart';
import '../shell/backup_section.dart' show saveBackup;
import '../shell/shell_controller.dart';
import '../storage/library_entry.dart';
import '../sync/cloud_sync.dart';

const bool kBackupNudgeEnabled = true;

const int backupNudgeMinDocuments = 3;

int deviceOnlyCount(Iterable<LibraryEntry> documents, CloudSync? sync) {
  if (sync == null) return documents.length;
  return documents.where((e) => sync.linkOf(e.id) == null).length;
}

int? backupNudgeCount(
  AppServices services, {
  bool enabled = kBackupNudgeEnabled,
}) {
  final plan = services.plan;
  if (!enabled || !plan.sells || plan.isPlus || !plan.includesCloud) {
    return null;
  }
  if (services.welcome.shownThisRun) return null;
  if (services.settings.value.backupNudgeDismissed) return null;
  final count = deviceOnlyCount(services.library.documents, services.sync);
  return count >= backupNudgeMinDocuments ? count : null;
}

class BackupNudge extends StatefulWidget {
  const BackupNudge({super.key, required this.shell, required this.count});

  final ShellController shell;

  final int count;

  @override
  State<BackupNudge> createState() => _BackupNudgeState();
}

class _BackupNudgeState extends State<BackupNudge> {
  static const double _indentMinWidth = 300;

  bool _saving = false;

  Future<void> _dismiss() => widget.shell.services.settings.update(
    (s) => s.copyWith(backupNudgeDismissed: true),
  );

  Future<void> _save() async {
    setState(() => _saving = true);
    final saved = await saveBackup(context, widget.shell);
    if (mounted) setState(() => _saving = false);
    if (saved) await _dismiss();
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final l = AppL10n.of(context);
    const badge = 36.0;
    return Semantics(
      container: true,
      child: DecoratedBox(
        key: const ValueKey('home:backupNudge'),
        decoration: BoardShape.decoration(
          radius: BoardRadii.of(context).card,
          color: t.chrome,
        ),
        child: Padding(
          padding: const EdgeInsets.all(BoardSpace.l),
          child: LayoutBuilder(
            builder: (context, box) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      decoration: BoardShape.decoration(
                        radius: BoardRadii.of(context).field,
                        color: t.selected,
                      ),
                      child: SizedBox.square(
                        dimension: badge,
                        child: Icon(
                          LucideIcons.archive,
                          size: 18,
                          color: t.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: BoardSpace.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.backupNudgeTitle(widget.count),
                            key: const ValueKey('home:backupNudge:title'),
                            style: type.callout.copyWith(
                              color: t.text,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l.backupNudgeBody,
                            style: type.footnote.copyWith(color: t.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: BoardSpace.s),
                    _DismissButton(
                      label: l.backupNudgeDismiss,
                      onPressed: () => unawaited(_dismiss()),
                    ),
                  ],
                ),
                const SizedBox(height: BoardSpace.m),
                Padding(
                  padding: EdgeInsets.only(
                    left: box.maxWidth >= _indentMinWidth
                        ? badge + BoardSpace.m
                        : 0,
                  ),
                  child: Wrap(
                    spacing: BoardSpace.s,
                    children: [
                      BoardButton(
                        key: const ValueKey('home:backupNudge:save'),
                        label: l.backupAll,
                        size: BoardButtonSize.small,
                        busy: _saving,
                        onPressed: () => unawaited(_save()),
                      ),
                      BoardButton(
                        key: const ValueKey('home:backupNudge:cloud'),
                        label: l.backupNudgeCloud(AppBrand.plusName),
                        size: BoardButtonSize.small,
                        style: BoardButtonStyle.plain,
                        onPressed: () => unawaited(
                          showPlusSheet(
                            context,
                            widget.shell.services.plan,
                            reason: PlusFeature.cloud,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DismissButton extends StatelessWidget {
  const _DismissButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final side = BoardType.of(context).isTouch ? 30.0 : 22.0;
    return HitTarget(
      key: const ValueKey('home:backupNudge:dismiss'),
      minSize: Size.square(BoardDensity.of(context).minTarget),
      child: BoardPressable(
        onPressed: onPressed,
        tooltip: label,
        semanticLabel: label,
        shape: BoardShape.of(BoardRadii.capsule),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoardShape.decoration(
              radius: BoardRadii.capsule,
              color: t.fill,
            ),
            child: SizedBox.square(
              dimension: side,
              child: Icon(LucideIcons.x, size: side * 0.55, color: t.textMuted),
            ),
          ),
        ),
      ),
    );
  }
}
