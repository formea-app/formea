import 'package:board_app/l10n/app_languages.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/recognition/text_recognizer.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';

const _menu = ValueKey('workspace:actions');
const _entry = ValueKey('document:pageText');

const _lines = [
  RecognizedLine(
    text: 'Homework for Thursday',
    left: 0.1,
    top: 0.3,
    width: 0.5,
    height: 0.04,
  ),
  RecognizedLine(
    text: 'Chemistry class',
    left: 0.1,
    top: 0.1,
    width: 0.5,
    height: 0.04,
  ),
];

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(_menu));
  await frames(tester, 8);
  await tester.ensureVisible(find.byKey(_entry));
  await tester.tap(find.byKey(_entry));
  await frames(tester, 12);
}

List<String> _recordClipboard(WidgetTester tester) {
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add(
          (call.arguments as Map<Object?, Object?>)['text']! as String,
        );
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return copied;
}

void main() {
  for (final width in [320.0, 360.0, 1400.0]) {
    for (final language in testLanguages) {
      testWidgets('the page is read, shown in order and copied '
          '($width, $language)', (tester) async {
        final reader = FakeTextRecognizer()..lines = _lines;
        final copied = _recordClipboard(tester);
        final shell = await pumpApp(
          tester,
          await memoryServices(recognizer: reader),
          width: width,
          language: language,
        );
        shell.quickPage();
        await frames(tester, 8);
        final l = lookupAppL10n(localeOfLanguage(language));

        await _openSheet(tester);
        expect(find.text(l.pageTextTitle), findsOneWidget);
        expect(
          find.text('Chemistry class\nHomework for Thursday'),
          findsOneWidget,
        );
        final read = switch (language) {
          'zh' => 'zh-Hans',
          'zh_Hant' => 'zh-Hant',
          _ => language,
        };
        expect(reader.asked.single.first, read);
        expect(reader.asked.single.toSet(), {read, 'es', 'en'});
        expect(overflowingFlexes(tester), isEmpty);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey('pageText:copy')));
        await frames(tester, 12);
        expect(copied, ['Chemistry class\nHomework for Thursday']);
        expect(find.byKey(const ValueKey('pageText:copy')), findsNothing);
        expect(find.text(l.pageTextCopied), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a page without text says so and offers nothing to copy', (
    tester,
  ) async {
    final shell = await pumpApp(
      tester,
      await memoryServices(recognizer: FakeTextRecognizer()),
      width: 360,
    );
    shell.quickPage();
    await frames(tester, 8);
    await _openSheet(tester);
    expect(find.text('No text was found on this page.'), findsOneWidget);
    expect(find.byKey(const ValueKey('pageText:copy')), findsNothing);
  });

  testWidgets('a failed reading can be tried again', (tester) async {
    final reader = FakeTextRecognizer()..lines = null;
    final shell = await pumpApp(
      tester,
      await memoryServices(recognizer: reader),
      width: 360,
    );
    shell.quickPage();
    await frames(tester, 8);
    await _openSheet(tester);
    expect(find.text('The page could not be read.'), findsOneWidget);

    reader.lines = _lines;
    await tester.tap(find.byKey(const ValueKey('pageText:retry')));
    await frames(tester, 8);
    expect(find.byKey(const ValueKey('pageText:text')), findsOneWidget);
    expect(reader.asked, hasLength(2));
  });

  testWidgets('not offered where the platform cannot read', (tester) async {
    final shell = await pumpApp(tester, await memoryServices(), width: 360);
    shell.quickPage();
    await frames(tester, 8);
    await tester.tap(find.byKey(_menu));
    await frames(tester, 8);
    expect(find.byKey(_entry), findsNothing);
  });
}
