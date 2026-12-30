import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/platform/url_opener.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

final class _Browser implements UrlOpener {
  final List<Uri> opened = [];

  @override
  bool get canOpen => true;

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return true;
  }
}

void main() {
  const address = 'https://docs.example.com/guide?id=7';

  Future<EditorController> linked(
    WidgetTester tester,
    UrlOpener browser, {
    double width = 1400,
    String language = 'en',
    String link = address,
  }) async {
    final shell = await pumpApp(
      tester,
      await memoryServices(links: browser),
      width: width,
      language: language,
    );
    final c = shell.newDocument(profile: BoardProfile.diagram).controller;
    await frames(tester);
    c.run('insert.sticky');
    c.commitTextEdit();
    final id = c.document.allNodes.whereType<ShapeNode>().single.id;
    c.apply([
      UpdateOp(id, {K.link: link}),
    ], label: 'test');
    c.select([id]);
    await frames(tester);
    return c;
  }

  for (final language in testLanguages) {
    for (final width in testWidths) {
      testWidgets('it asks first, with the address in sight '
          '($language, $width)', (tester) async {
        final browser = _Browser();
        final l = lookupAppL10n(Locale(language));
        final c = await linked(
          tester,
          browser,
          width: width,
          language: language,
        );
        c.run('edit.openLink');
        await frames(tester, 12);
        expect(find.text(l.openLinkTitle('docs.example.com')), findsOneWidget);
        expect(find.text(address), findsOneWidget);
        expect(browser.opened, isEmpty);
        await tester.tap(find.text(l.dialogCancel));
        await frames(tester, 12);
        expect(browser.opened, isEmpty);

        c.run('edit.openLink');
        await frames(tester, 12);
        await tester.tap(find.text(l.openLinkAction));
        await frames(tester, 12);
        expect(browser.opened, [Uri.parse(address)]);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('nothing but a web address gets to the question', (tester) async {
    final browser = _Browser();
    final c = await linked(tester, browser, link: 'file:///etc/passwd');
    expect(c.canRun('edit.openLink'), isFalse);
    for (final other in const [
      'file:///etc/passwd',
      'javascript:alert(1)',
      'tel:123',
      'https:',
    ]) {
      c.requests.emit(OpenLinkRequest(other));
      await frames(tester, 6);
      expect(
        find.text(lookupAppL10n(const Locale('en')).openLinkAction),
        findsNothing,
      );
    }
    expect(browser.opened, isEmpty);
  });

  testWidgets('without a browser the address is shown to copy', (tester) async {
    final c = await linked(tester, const NoUrlOpener());
    c.run('edit.openLink');
    await frames(tester, 12);
    await tester.tap(
      find.text(lookupAppL10n(const Locale('en')).openLinkAction),
    );
    await frames(tester, 12);
    expect(find.text(address), findsOneWidget);
  });
}
