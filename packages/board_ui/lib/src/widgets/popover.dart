library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/board_theme.dart';

void closeRouteOf(BuildContext context, [Object? result]) {
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive) return;
  final navigator = Navigator.of(context);
  if (route.isCurrent) {
    navigator.pop(result);
  } else {
    navigator.removeRoute(route, result);
  }
}

Rect anchorRectOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return Rect.zero;
  return box.localToGlobal(Offset.zero) & box.size;
}

Future<T?> showBoardPopover<T>({
  required BuildContext context,
  required Rect anchor,
  required WidgetBuilder builder,
  bool preferAbove = false,
  bool startAligned = false,
  bool keepFocus = false,
}) {
  final navigator = Navigator.of(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push(
    _PopoverRoute<T>(
      keepFocus: keepFocus,
      anchor: anchor,
      preferAbove: preferAbove,
      startAligned: startAligned,
      builder: (c) => themes.wrap(builder(c)),
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    ),
  );
}

class _PopoverRoute<T> extends PopupRoute<T> {
  _PopoverRoute({
    required bool keepFocus,
    required this.anchor,
    required this.preferAbove,
    required this.startAligned,
    required this.builder,
    required this.barrierLabel,
  }) : super(requestFocus: keepFocus ? false : null);

  final Rect anchor;
  final bool preferAbove;
  final bool startAligned;
  final WidgetBuilder builder;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => BoardMotion.settle;

  @override
  Duration get reverseTransitionDuration => BoardMotion.pressOut;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => CustomSingleChildLayout(
    delegate: PopoverLayoutDelegate(
      anchor: anchor,
      preferAbove: preferAbove,
      startAligned: startAligned,
    ),
    child: MediaQuery.removePadding(
      context: context,
      removeLeft: true,
      removeTop: true,
      removeRight: true,
      removeBottom: true,
      child: FocusTraversalGroup(child: Builder(builder: builder)),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final window = MediaQuery.sizeOf(context);
    final origin = window.isEmpty
        ? Alignment.center
        : Alignment(
            (anchor.center.dx / window.width) * 2 - 1,
            (anchor.center.dy / window.height) * 2 - 1,
          );
    final curve = CurvedAnimation(
      parent: animation,
      curve: BoardMotion.settleCurve,
      reverseCurve: Curves.easeIn,
    );
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: ScaleTransition(
        alignment: origin,
        scale: Tween<double>(begin: 0.6, end: 1).animate(curve),
        child: child,
      ),
    );
  }
}

class PopoverLayoutDelegate extends SingleChildLayoutDelegate {
  const PopoverLayoutDelegate({
    required this.anchor,
    this.preferAbove = false,
    this.startAligned = false,
    this.gap = 8,
    this.margin = 8,
    this.avoid,
  });

  final Rect anchor;

  final bool preferAbove;

  final bool startAligned;

  final double gap;

  final double margin;

  final Offset? avoid;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        Size(
          math.max(0, constraints.maxWidth - 2 * margin),
          math.max(0, constraints.maxHeight - 2 * margin),
        ),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final child = childSize;
    final maxX = math.max(margin, size.width - margin - child.width);
    final left = startAligned
        ? anchor.left
        : anchor.center.dx - child.width / 2;
    final x = left.clamp(margin, maxX);
    final below = anchor.bottom + gap;
    final above = anchor.top - gap - child.height;
    final fitsBelow = below + child.height <= size.height - margin;
    final fitsAbove = above >= margin;
    final double y;
    if (preferAbove) {
      y = fitsAbove || !fitsBelow ? above : below;
    } else {
      y = fitsBelow || !fitsAbove ? below : above;
    }
    final maxY = math.max(margin, size.height - margin - child.height);
    var at = Offset(x, y.clamp(margin, maxY));
    final avoid = this.avoid;
    if (avoid != null && (at & child).inflate(gap).contains(avoid)) {
      final other = Offset(x, (y == above ? below : above).clamp(margin, maxY));
      if (!(other & child).inflate(gap).contains(avoid)) at = other;
    }
    return at;
  }

  @override
  bool shouldRelayout(PopoverLayoutDelegate old) =>
      old.anchor != anchor ||
      old.preferAbove != preferAbove ||
      old.startAligned != startAligned ||
      old.gap != gap ||
      old.margin != margin ||
      old.avoid != avoid;
}
