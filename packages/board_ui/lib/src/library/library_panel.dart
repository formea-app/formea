library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/sheet.dart';
import 'shape_library_view.dart';

typedef OpenLibraryManager = void Function(BuildContext context);

final class MissingLibraries {
  const MissingLibraries({
    required this.nameOf,
    required this.add,
    this.locked = false,
  });

  final Future<String?> Function(String id) nameOf;

  final void Function(BuildContext context, String id) add;

  final bool locked;

  @override
  bool operator ==(Object other) =>
      other is MissingLibraries &&
      other.nameOf == nameOf &&
      other.add == add &&
      other.locked == locked;

  @override
  int get hashCode => Object.hash(nameOf, add, locked);
}

class LibraryManagerScope extends InheritedWidget {
  const LibraryManagerScope({
    super.key,
    required this.open,
    this.missing,
    required super.child,
  });

  final OpenLibraryManager open;

  final MissingLibraries? missing;

  static OpenLibraryManager? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LibraryManagerScope>()?.open;

  static MissingLibraries? missingOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<LibraryManagerScope>()
      ?.missing;

  @override
  bool updateShouldNotify(LibraryManagerScope oldWidget) =>
      oldWidget.open != open || oldWidget.missing != missing;
}

class LibraryPanel extends StatelessWidget {
  const LibraryPanel({
    super.key,
    required this.controller,
    this.onClose,
    this.onUsed,
    this.onMoreShapes,
  });

  final EditorController controller;

  final VoidCallback? onClose;

  final VoidCallback? onUsed;

  final OpenLibraryManager? onMoreShapes;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final more = onMoreShapes ?? LibraryManagerScope.maybeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(title: l.librariesToggle, onClose: onClose),
        Expanded(
          child: ShapeLibraryView(controller: controller, onUsed: onUsed),
        ),
        if (more != null) MoreShapesButton(onPressed: () => more(context)),
      ],
    );
  }
}

class MoreShapesButton extends StatelessWidget {
  const MoreShapesButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final l = BoardL10n.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BoardShape.hairlineSide(context, t.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(BoardSpace.xs),
        child: ChromeButton(
          key: const ValueKey('library:more'),
          tooltip: l.moreShapesTooltip,
          semanticLabel: l.moreShapes,
          width: double.infinity,
          onPressed: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
            child: Row(
              children: [
                Icon(
                  LucideIcons.plus,
                  size: BoardMetrics.of(context).glyph,
                  color: t.accent,
                ),
                const SizedBox(width: BoardSpace.s),
                Expanded(
                  child: Text(
                    l.moreShapes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BoardType.of(context).body.copyWith(color: t.accent),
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

class PanelTitle extends StatelessWidget {
  const PanelTitle({super.key, required this.title, this.onClose});

  final String title;

  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final l = BoardL10n.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BoardSpace.m,
        BoardSpace.s,
        BoardSpace.xs,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BoardType.of(context).headline.copyWith(color: t.text),
            ),
          ),
          if (onClose != null)
            ChromeButton(
              tooltip: l.closeLabel,
              icon: LucideIcons.x,
              onPressed: onClose,
            ),
        ],
      ),
    );
  }
}
