library;

import 'package:flutter/material.dart';

import '../theme/board_theme.dart';

class BoardDialogRoute<T> extends PopupRoute<T> {
  BoardDialogRoute({
    required this.barrierColor,
    required this.barrierLabel,
    required this.builder,
    this.dismissible = true,
  });

  final WidgetBuilder builder;

  final bool dismissible;

  @override
  final Color barrierColor;

  @override
  final String barrierLabel;

  @override
  bool get barrierDismissible => dismissible;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 250);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curve = CurvedAnimation(
      parent: animation,
      curve: BoardMotion.settleCurve,
      reverseCurve: Curves.easeIn,
    );
    return FadeTransition(
      opacity: curve,
      child: ScaleTransition(
        scale: Tween<double>(begin: 1.06, end: 1).animate(curve),
        child: child,
      ),
    );
  }
}

class BoardSheetRoute<T> extends PopupRoute<T> {
  BoardSheetRoute({
    required this.barrierColor,
    required this.barrierLabel,
    required this.builder,
  });

  final WidgetBuilder builder;

  @override
  final Color barrierColor;

  @override
  final String barrierLabel;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => BoardMotion.settle;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 250);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => SlideTransition(
    position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: animation,
            curve: BoardMotion.settleCurve,
            reverseCurve: Curves.easeIn,
          ),
        ),
    child: child,
  );
}
