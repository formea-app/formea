import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart'
    hide kPrimaryButton, kSecondaryButton;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

Finder get _colors => find.byWidgetPredicate(
  (w) =>
      w is ChromeButton &&
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('pen:color:'),
);

Future<EditorController> _pump(
  WidgetTester tester,
  Size size, {
  BoardProfile profile = BoardProfile.notebook,
  BoardDensity density = BoardDensity.touch,
  Locale locale = const Locale('en'),
}) async {
  setSurface(tester, size);
  final c = makeController(profile: profile);
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        controller: c,
        canvas: const FakeCanvas(),
        initialDensity: density,
      ),
      locale: locale,
    ),
  );
  c.run('tool.pen');
  await tester.pumpAndSettle();
  return c;
}

void main() {
  for (final width in const [320.0, 360.0, 390.0, 430.0]) {
    testWidgets('a ${width.toInt()} px phone shows the brush, the size and '
        'several colours, whole', (tester) async {
      final c = await _pump(tester, Size(width, 700));
      final row = find.byType(PenRow);
      expect(
        find.ancestor(of: row, matching: find.byType(SingleChildScrollView)),
        findsNothing,
      );
      final dock = tester.getRect(find.byType(ToolDock));
      final buttons = find.descendant(
        of: row,
        matching: find.byType(ChromeButton),
      );
      double? last;
      for (final e in buttons.evaluate()) {
        final box = tester.getRect(find.byWidget(e.widget));
        expect(box.left, greaterThanOrEqualTo(dock.left));
        expect(box.right, lessThanOrEqualTo(dock.right));
        expect(box.width, greaterThanOrEqualTo(dockMinSlot));
        expect(box.height, 44);
        if (last != null) expect(box.left, greaterThanOrEqualTo(last - 0.01));
        last = box.right;
      }
      expect(
        tester.getTopLeft(buttons.first),
        tester.getTopLeft(_key('pen:brush')),
      );
      expect(_key('pen:size'), findsOneWidget);
      expect(_colors.evaluate().length, greaterThanOrEqualTo(5));
      expect(_key('pen:fingerDraws'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(_key('pen:color:#E5484D'));
      await tester.pump();
      expect(c.toolArgs[ToolArgs.color], '#E5484D');

      expect(_key('pen:color:#D6409F'), findsNothing);
      await tester.tap(_key('pen:colors'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (w) =>
              w is ChromeButton &&
              w.tooltip == l10nOf('en').colorLabel('#D6409F'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ColorPicker), findsNothing);
      expect(c.toolArgs[ToolArgs.color], '#D6409F');
      expect(
        tester.widget<ChromeButton>(_key('pen:color:#D6409F')).selected,
        isTrue,
      );
    });
  }

  testWidgets('a phone opens the brushes by name, with "Draw with finger" '
      'under them', (tester) async {
    final c = await _pump(tester, const Size(390, 844));
    final l = l10nOf('en');
    await tester.tap(_key('pen:brush'));
    await tester.pumpAndSettle();
    for (final b in InkBrush.values) {
      expect(find.text(brushLabel(l, b)), findsOneWidget);
    }
    expect(c.settings.fingerDraws, isTrue);
    await tester.tap(_key('pen:fingerDraws'));
    await tester.pumpAndSettle();
    expect(c.settings.fingerDraws, isFalse);
    expect(find.text('Rest your hand'), findsOneWidget);
    expect(find.text('To move the page, choose Select first.'), findsOneWidget);
    await tester.tap(_key('pen:restHand'));
    await tester.pumpAndSettle();
    expect(c.settings.restHand, isTrue);
    await tester.tap(_key('pen:brush:highlighter'));
    await tester.pumpAndSettle();
    expect(find.byType(MenuRow), findsNothing);
    expect(c.toolArgs[ToolArgs.brush], InkBrush.highlighter.id);
    expect(
      tester.widget<ChromeButton>(_colors.first).key,
      ValueKey('pen:color:${InkMemory.highlighterColor.toHex()}'),
    );
    expect(tester.widget<ChromeButton>(_colors.first).selected, isTrue);
  });

  testWidgets('a phone opens the five sizes; one tap takes one and closes '
      'them', (tester) async {
    final c = await _pump(tester, const Size(320, 640));
    await tester.tap(_key('pen:size'));
    await tester.pumpAndSettle();
    expect(find.byType(InkSizeChoice), findsNWidgets(5));
    expect(
      tester.widget<ChromeButton>(_key('pen:size:1.5').last).selected,
      isTrue,
    );
    await tester.tap(_key('pen:size:5.0').last);
    await tester.pumpAndSettle();
    expect(find.byType(InkSizeChoice), findsNothing);
    expect(c.toolArgs[ToolArgs.size], 5);
  });

  for (final width in const [744.0, 820.0, 1024.0, 1366.0]) {
    testWidgets('a ${width.toInt()} px tablet shows every colour, and the '
        'button that mixes another last', (tester) async {
      for (final brush in InkBrush.values) {
        final c = await _pump(tester, Size(width, 1180));
        c.setTool('pen', args: {ToolArgs.brush: brush.id});
        await tester.pumpAndSettle();
        final palette = c.profile.style.inkPalette(brush);
        expect(_colors, findsNWidgets(palette.length));
        final window = Offset.zero & Size(width, 1180);
        final buttons = find.descendant(
          of: find.byType(PenRow),
          matching: find.byType(ChromeButton),
        );
        for (final e in buttons.evaluate()) {
          final box = tester.getRect(find.byWidget(e.widget));
          expect(window.contains(box.topLeft), isTrue);
          expect(window.contains(box.bottomRight), isTrue);
          expect(box.width, greaterThanOrEqualTo(40));
        }
        expect(
          tester.widget<ChromeButton>(buttons.last).key,
          const ValueKey('pen:colors'),
        );
        expect(_key('pen:saved'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('with a mouse everything is side by side, and there is no '
      'finger switch', (tester) async {
    await _pump(tester, const Size(1280, 800), density: BoardDensity.mouse);
    expect(find.byType(InkSizeChoice), findsNWidgets(5));
    expect(_colors, findsNWidgets(10));
    await tester.tap(_key('pen:saved'));
    await tester.pumpAndSettle();
    expect(_key('pen:save'), findsOneWidget);
    expect(_key('pen:fingerDraws'), findsNothing);
  });

  test('the layout never asks for more than the width', () {
    for (var w = 200.0; w < 1600; w += 7) {
      for (final target in [44.0, 32.0]) {
        for (final palette in [9, 10]) {
          final l = PenRowLayout.of(w, target: target, palette: palette);
          final used = switch (l.form) {
            PenRowForm.full => (11 + l.colors) * target + 2 * BarDivider.extent,
            PenRowForm.medium =>
              (7 + l.colors) * l.slot + 2 * BarDivider.extent,
            PenRowForm.compact => (3 + l.colors) * l.slot,
          };
          expect(used, lessThanOrEqualTo(w + 1e-6), reason: '$w $target');
          expect(l.colors, greaterThanOrEqualTo(1));
        }
      }
    }
  });
}
