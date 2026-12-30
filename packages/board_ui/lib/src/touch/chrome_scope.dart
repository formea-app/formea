library;

import 'package:board_core/board_core.dart';
import 'package:flutter/widgets.dart';

import '../menu/menu_parts.dart';
import '../theme/board_theme.dart';
import '../theme/layout.dart';
import '../widgets/glass.dart';
import '../widgets/popover.dart';
import '../widgets/sheet.dart';

enum PictureSource { photos, files, camera }

typedef InsertPictureCallback = void Function(PictureSource source, Vec2? at);

class BoardChromeScope extends InheritedTheme {
  const BoardChromeScope({
    super.key,
    required this.layout,
    required super.child,
    this.onSheetHeight,
    this.onInsertPicture,
    this.onOpenLibraries,
    this.onChooseShape,
  });

  final BoardLayout layout;

  final ValueChanged<double>? onSheetHeight;

  final InsertPictureCallback? onInsertPicture;

  final VoidCallback? onOpenLibraries;

  final ValueChanged<Vec2?>? onChooseShape;

  static BoardChromeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BoardChromeScope>();

  static BoardLayout layoutOf(BuildContext context) =>
      maybeOf(context)?.layout ??
      BoardLayout.of(MediaQuery.sizeOf(context).width);

  @override
  Widget wrap(BuildContext context, Widget child) => BoardChromeScope(
    layout: layout,
    onSheetHeight: onSheetHeight,
    onInsertPicture: onInsertPicture,
    onOpenLibraries: onOpenLibraries,
    onChooseShape: onChooseShape,
    child: child,
  );

  @override
  bool updateShouldNotify(BoardChromeScope old) =>
      old.layout != layout ||
      old.onSheetHeight != onSheetHeight ||
      old.onInsertPicture != onInsertPicture ||
      old.onOpenLibraries != onOpenLibraries ||
      old.onChooseShape != onChooseShape;
}

Future<T?> showAdaptiveSurface<T>({
  required BuildContext context,
  required Rect anchor,
  required Widget Function(BuildContext context, bool inSheet) builder,
  BoardSheetSize sheetSize = BoardSheetSize.content,
  bool preferAbove = false,
  bool startAligned = false,
  EdgeInsets padding = const EdgeInsets.all(4),
  String? title,
  bool menu = false,
}) {
  final scope = BoardChromeScope.maybeOf(context);
  final layout = BoardChromeScope.layoutOf(context);
  Widget headed(BuildContext c, Widget content) {
    final heading = title;
    if (heading == null) return content;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoardSheetHeader(title: heading, onClose: () => closeRouteOf(c)),
        Flexible(child: content),
      ],
    );
  }

  if (layout == BoardLayout.compact) {
    return showBoardSheet<T>(
      context: context,
      size: sheetSize,
      onHeight: scope?.onSheetHeight,
      builder: (c) => headed(
        c,
        menu
            ? SheetMenuCard(child: builder(c, true))
            : Padding(padding: padding, child: builder(c, true)),
      ),
    );
  }
  return showBoardPopover<T>(
    context: context,
    anchor: anchor,
    preferAbove: preferAbove,
    startAligned: startAligned,
    builder: (c) => menu
        ? BoardMenuPanel(child: builder(c, false))
        : GlassPanel(
            blur: true,
            padding: title == null ? padding : EdgeInsets.zero,
            child: headed(
              c,
              title == null
                  ? builder(c, false)
                  : Padding(padding: padding, child: builder(c, false)),
            ),
          ),
  );
}

class SheetMenuCard extends StatelessWidget {
  const SheetMenuCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final radius = BoardRadii.of(context).card;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BoardSpace.l,
        BoardSpace.xs,
        BoardSpace.l,
        BoardSpace.l,
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.all(Radius.circular(radius)),
        child: ColoredBox(
          color: Color.alphaBlend(t.fill, t.raised),
          child: child,
        ),
      ),
    );
  }
}
