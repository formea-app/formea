library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/board_theme.dart';
import '../theme/layout.dart';
import '../touch/chrome_scope.dart';
import '../widgets/grouped_list.dart';
import '../widgets/popover.dart';
import '../widgets/sheet.dart';

Future<T?> showNotebookSurface<T>({
  required BuildContext context,
  required Widget Function(BuildContext context, bool inSheet) builder,
  Rect? anchor,
  bool startFull = false,
  Size panelSize = const Size(400, 560),
}) {
  final scope = BoardChromeScope.maybeOf(context);
  if (BoardChromeScope.layoutOf(context) == BoardLayout.compact) {
    return showBoardSheet<T>(
      context: context,
      size: BoardSheetSize.detents,
      startFull: startFull,
      onHeight: scope?.onSheetHeight,
      builder: (c) => builder(c, true),
    );
  }
  if (anchor != null) {
    return showBoardPopover<T>(
      context: context,
      anchor: anchor,
      builder: (c) {
        final window = MediaQuery.sizeOf(c);
        final w = math.min(panelSize.width, window.width - 2 * BoardSpace.l);
        final h = math.min(panelSize.height, window.height * 0.8);
        return NotebookPopoverCard(
          child: SizedBox(
            width: math.max(0, w),
            height: math.max(0, h),
            child: builder(c, false),
          ),
        );
      },
    );
  }
  final navigator = Navigator.of(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push(
    BoardDialogRoute<T>(
      barrierColor: BoardTheme.of(context).scrim,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      builder: (c) => themes.wrap(
        BoardDialogCard(
          width: panelSize.width,
          child: LayoutBuilder(
            builder: (c, box) => SizedBox(
              height: math.min(panelSize.height, box.maxHeight),
              child: builder(c, false),
            ),
          ),
        ),
      ),
    ),
  );
}

class NotebookPopoverCard extends StatelessWidget {
  const NotebookPopoverCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final radius = BoardRadii.of(context).card;
    return DecoratedBox(
      decoration: BoardShape.decoration(
        radius: radius,
        color: t.raised,
        shadows: t.floatingShadow,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoardShape.decoration(
          radius: radius,
          side: BoardShape.hairlineSide(context, t.border),
        ),
        child: ClipRSuperellipse(
          borderRadius: BorderRadius.all(Radius.circular(radius)),
          child: Material(
            type: MaterialType.transparency,
            child: RaisedSurface(child: child),
          ),
        ),
      ),
    );
  }
}
