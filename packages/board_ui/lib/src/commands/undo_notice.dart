library;

import 'dart:async';

import 'package:board_editor/board_editor.dart';
import 'package:flutter/widgets.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/notice.dart';

void showUndoNotice(
  BoardNoticeHostState? host, {
  required EditorController controller,
  required String step,
  required String message,
  IconData? icon,
}) {
  if (host == null || !host.mounted) return;
  unawaited(
    host
        .show(
          message: message,
          icon: icon,
          actionLabel: BoardL10n.of(host.context).cmd_edit_undo,
          duration: BoardMotion.notice,
        )
        .then((outcome) {
          if (outcome == NoticeOutcome.action &&
              controller.history.undoLabel == step) {
            controller.undo();
          }
        }),
  );
}
