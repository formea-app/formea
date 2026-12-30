import 'package:board_app/home/home_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';

void main() {
  test('the content fills a laptop and four fifths of a large screen', () {
    expect(homeContentWidth(350), 350);
    expect(homeContentWidth(1100), 1100);
    expect(homeContentWidth(1400), 1120);
    expect(homeContentWidth(1880), 1504);
    expect(homeContentWidth(2520), homeMaxWidth);
    expect(homeContentWidth(5000), homeMaxWidth);
  });

  for (final size in const [
    Size(1280, 800),
    Size(1440, 900),
    Size(1920, 1080),
    Size(2560, 1440),
    Size(3440, 1440),
  ]) {
    testWidgets(
      'the templates stay inside the column at ${size.width.round()}',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (tester) async {
        await tester.runAsync(loadAppFonts);
        await pumpApp(tester, await memoryServices(), width: size.width);
        setWindow(tester, size);
        await frames(tester);
        expect(tester.takeException(), isNull);
        final row = find.byKey(const ValueKey('home:templates'));
        final column = tester.getRect(row);
        final cards = find.descendant(
          of: row,
          matching: find.byWidgetPredicate(
            (w) => switch (w.key) {
              ValueKey<String>(:final value) => value.startsWith('template:'),
              _ => false,
            },
          ),
        );
        expect(cards, findsWidgets);
        for (final e in cards.evaluate()) {
          final box = e.renderObject! as RenderBox;
          final right = box.localToGlobal(Offset(box.size.width, 0)).dx;
          expect(right, lessThanOrEqualTo(column.right + 0.5));
        }
      },
    );
  }
}
