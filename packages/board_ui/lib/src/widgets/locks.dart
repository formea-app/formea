library;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/board_theme.dart';

enum BoardLockKind { paper, cover }

class BoardLocks extends InheritedWidget {
  const BoardLocks({
    super.key,
    required this.isLocked,
    required this.unlock,
    required this.revision,
    required super.child,
  });

  final bool Function(BoardLockKind kind, String id) isLocked;

  final Future<bool> Function(
    BuildContext context,
    BoardLockKind kind,
    String id,
  )
  unlock;

  final int revision;

  static bool lockedIn(BuildContext context, BoardLockKind kind, String id) =>
      context.dependOnInheritedWidgetOfExactType<BoardLocks>()?.isLocked(
        kind,
        id,
      ) ??
      false;

  static Future<void> guard(
    BuildContext context,
    BoardLockKind kind,
    String id,
    VoidCallback pick,
  ) async {
    final locks = context.getInheritedWidgetOfExactType<BoardLocks>();
    if (locks == null || !locks.isLocked(kind, id)) return pick();
    if (await locks.unlock(context, kind, id)) pick();
  }

  @override
  bool updateShouldNotify(BoardLocks oldWidget) =>
      revision != oldWidget.revision;
}

class BoardLockBadge extends StatelessWidget {
  const BoardLockBadge({super.key});

  static const double size = 20;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: t.raised,
          shape: CircleBorder(side: BorderSide(color: t.border)),
        ),
        child: SizedBox.square(
          dimension: size,
          child: Icon(LucideIcons.lock, size: 11, color: t.textMuted),
        ),
      ),
    );
  }
}
