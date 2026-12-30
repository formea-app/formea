library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'board_theme.dart';
import 'density.dart';

class BoardScrollBehavior extends ScrollBehavior {
  const BoardScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.unknown,
  };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      BoardDensity.of(context).isTouch
      ? const BouncingScrollPhysics(parent: RangeMaintainingScrollPhysics())
      : const ClampingScrollPhysics(parent: RangeMaintainingScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (BoardDensity.of(context).isTouch) return child;
    final t = BoardTheme.of(context);
    return RawScrollbar(
      controller: details.controller,
      thickness: 5,
      radius: const Radius.circular(2.5),
      crossAxisMargin: 2,
      mainAxisMargin: 2,
      thumbColor: t.textFaint,
      child: child,
    );
  }
}
