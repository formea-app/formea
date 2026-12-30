import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart'
    hide kPrimaryButton, kSecondaryButton;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

Future<EditorController> _pump(
  WidgetTester tester,
  Size size, {
  Locale locale = const Locale('en'),
}) async {
  setSurface(tester, size);
  final c = makeController(profile: BoardProfile.notebook);
  c.setTool('eraser');
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        key: ValueKey('$size $locale'),
        controller: c,
        canvas: const FakeCanvas(),
        initialDensity: BoardDensity.touch,
      ),
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
  return c;
}

void main() {
  for (final width in const [320.0, 360.0, 390.0, 700.0, 820.0, 1200.0]) {
    testWidgets(
      'the whole row fits at ${width.toInt()} px, in every language',
      (tester) async {
        for (final locale in BoardL10n.supportedLocales) {
          await _pump(tester, Size(width, 900), locale: locale);
          expect(tester.takeException(), isNull, reason: '$locale');
          final row = find.byType(EraserRow);
          final dock = tester.getRect(find.byType(ToolDock));
          final buttons = find.descendant(
            of: row,
            matching: find.byType(ChromeButton),
          );
          expect(buttons.evaluate().length, greaterThanOrEqualTo(5));
          for (final e in buttons.evaluate()) {
            final box = tester.getRect(find.byWidget(e.widget));
            expect(
              box.left,
              greaterThanOrEqualTo(dock.left),
              reason: '$locale',
            );
            expect(box.right, lessThanOrEqualTo(dock.right), reason: '$locale');
            expect(box.height, 44);
            expect(box.width, greaterThanOrEqualTo(44));
          }
        }
      },
    );
  }

  testWidgets('a phone: a width in one tap, the rest by name in a menu', (
    tester,
  ) async {
    final c = await _pump(tester, const Size(320, 700));
    final l = l10nOf('en');
    expect(c.settings.eraser, const EraserChoice());
    await tester.tap(_key('eraser:size:large'));
    await tester.pump();
    expect(c.settings.eraser.size, EraserSize.large);

    await tester.tap(_key('eraser:mode'));
    await tester.pumpAndSettle();
    expect(find.text(l.eraserPartLabel), findsOneWidget);
    await tester.tap(find.text(l.eraserWholeLabel));
    await tester.pumpAndSettle();
    expect(find.text(l.eraserPartLabel), findsNothing, reason: 'closed');
    expect(
      c.settings.eraser,
      const EraserChoice(size: EraserSize.large, wholeStrokes: true),
    );
    expect(tester.widget<ChromeButton>(_key('eraser:mode')).selected, isTrue);

    await tester.tap(_key('eraser:mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.eraserHighlighterLabel));
    await tester.pump();
    expect(c.settings.eraser.highlighterOnly, isTrue);
    await tester.tap(find.text(l.eraserPartLabel));
    await tester.pumpAndSettle();
    expect(
      c.settings.eraser,
      const EraserChoice(size: EraserSize.large, highlighterOnly: true),
    );
    await tester.tap(_key('dock:tool.pen'));
    await tester.pump();
    await tester.tap(_key('dock:tool.eraser'));
    await tester.pump();
    expect(c.settings.eraser.size, EraserSize.large);
  });

  testWidgets('with room, the row itself names the switches', (tester) async {
    final c = await _pump(tester, const Size(1500, 1000));
    final l = l10nOf('en');
    expect(_key('eraser:mode'), findsNothing);
    await tester.tap(find.text(l.eraserWholeLabel));
    await tester.pump();
    expect(c.settings.eraser.wholeStrokes, isTrue);
    await tester.tap(find.text(l.eraserHighlighterLabel));
    await tester.pump();
    expect(c.settings.eraser.highlighterOnly, isTrue);
    await tester.tap(find.text(l.eraserWholeLabel));
    await tester.pump();
    expect(c.settings.eraser.wholeStrokes, isFalse);
  });
}
