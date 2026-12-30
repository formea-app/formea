library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/locks.dart';

abstract interface class MyShapesActions {
  void createWithAi(BuildContext context, EditorController controller);

  void upload(BuildContext context, EditorController controller);

  void manage(BuildContext context, EditorController controller);
}

class MyShapesScope extends InheritedWidget {
  const MyShapesScope({
    super.key,
    required this.actions,
    required this.libraryId,
    this.offersAi = true,
    this.offersUpload = true,
    this.locked = false,
    required super.child,
  });

  final MyShapesActions actions;

  final String libraryId;

  final bool offersAi;

  final bool offersUpload;

  final bool locked;

  static MyShapesScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MyShapesScope>();

  @override
  bool updateShouldNotify(MyShapesScope oldWidget) =>
      oldWidget.actions != actions ||
      oldWidget.libraryId != libraryId ||
      oldWidget.offersAi != offersAi ||
      oldWidget.offersUpload != offersUpload ||
      oldWidget.locked != locked;
}

class MyShapesActionsRow extends StatelessWidget {
  const MyShapesActionsRow({
    super.key,
    required this.scope,
    required this.controller,
    required this.count,
  });

  final MyShapesScope scope;

  final EditorController controller;

  final int count;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final a = scope.actions;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: BoardSpace.xs,
        vertical: 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (count == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BoardSpace.s,
                0,
                BoardSpace.s,
                BoardSpace.xs,
              ),
              child: Text(
                l.myShapesEmpty,
                style: BoardType.of(
                  context,
                ).footnote.copyWith(color: BoardTheme.of(context).textMuted),
              ),
            ),
          if (scope.offersAi)
            _ActionRow(
              key: const ValueKey('myShapes:ai'),
              icon: LucideIcons.sparkles,
              label: l.myShapesCreateWithAi,
              locked: scope.locked,
              onPressed: () => a.createWithAi(context, controller),
            ),
          if (scope.offersUpload)
            _ActionRow(
              key: const ValueKey('myShapes:upload'),
              icon: LucideIcons.upload,
              label: l.myShapesUpload,
              locked: scope.locked,
              onPressed: () => a.upload(context, controller),
            ),
          if (count > 0)
            _ActionRow(
              key: const ValueKey('myShapes:manage'),
              icon: LucideIcons.pencil,
              label: l.myShapesManage,
              muted: true,
              onPressed: () => a.manage(context, controller),
            ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.locked = false,
    this.muted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool locked;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final color = muted ? t.textMuted : t.accent;
    return ChromeButton(
      tooltip: label,
      semanticLabel: label,
      width: double.infinity,
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
        child: Row(
          children: [
            Icon(icon, size: BoardMetrics.of(context).glyph, color: color),
            const SizedBox(width: BoardSpace.s),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BoardType.of(context).body.copyWith(color: color),
              ),
            ),
            if (locked) const BoardLockBadge(),
          ],
        ),
      ),
    );
  }
}
