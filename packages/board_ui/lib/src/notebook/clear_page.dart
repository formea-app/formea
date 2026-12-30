library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/undo_notice.dart';
import '../l10n/generated/board_l10n.dart';
import '../widgets/alert.dart';
import '../widgets/notice.dart';

Future<void> clearPageWithConfirm(
  BuildContext context,
  EditorController controller,
) async {
  final c = controller;
  if (!c.canRun('page.clear')) return;
  final l = BoardL10n.of(context);
  final host = context.findAncestorStateOfType<BoardNoticeHostState>();
  final ok = await showBoardConfirm(
    context: context,
    title: l.clearPageConfirmTitle,
    message: l.clearPageConfirmMessage,
    confirmLabel: l.cmd_page_clear,
    destructive: true,
  );
  if (!ok || !c.canRun('page.clear')) return;
  c.run('page.clear');
  showUndoNotice(
    host,
    controller: c,
    step: pageClearLabel,
    message: l.pageClearedNotice,
    icon: LucideIcons.brushCleaning,
  );
}
