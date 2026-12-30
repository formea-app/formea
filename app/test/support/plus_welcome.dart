import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

final Finder plusWelcomeStart = find.byKey(const ValueKey('plusWelcome:start'));

Future<void> startAfterWelcome(WidgetTester tester) async {
  await frames(tester, 12);
  expect(plusWelcomeStart, findsOneWidget);
  await tester.ensureVisible(plusWelcomeStart);
  await tester.tap(plusWelcomeStart);
  await frames(tester, 12);
}
