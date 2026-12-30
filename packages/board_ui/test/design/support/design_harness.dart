library;

import 'package:board_ui/src/theme/density.dart';
import 'package:board_ui/src/widgets/notice.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

Widget stage(
  Widget child, {
  BoardDensity density = BoardDensity.touch,
  Locale locale = const Locale('en'),
}) => host(
  BoardDensityScope(
    initial: density,
    child: BoardNoticeHost(child: child),
  ),
  locale: locale,
);

Widget stageCentered(
  Widget child, {
  BoardDensity density = BoardDensity.touch,
}) => stage(Center(child: child), density: density);

Future<void> click(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, kind: PointerDeviceKind.mouse);
  await tester.pump();
}

Finder byKey(String key) => find.byKey(ValueKey(key));
