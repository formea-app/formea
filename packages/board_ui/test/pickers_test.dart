import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  group('ColorPicker', () {
    testWidgets('reports the colour or null for none, marks the selected '
        'one', (tester) async {
      const colors = [ColorValue(0xFFE5484D), ColorValue(0xFF3E63DD)];
      final picked = <ColorValue?>[];
      await tester.pumpWidget(
        hostCentered(
          ColorPicker(
            colors: colors,
            allowNone: true,
            selected: const SwatchColor(ColorValue(0xFF3E63DD)),
            onSelected: picked.add,
          ),
        ),
      );
      final blue = find.byTooltip('Colour ${colors[1].toHex()}');
      expect(
        tester
            .widget<ChromeButton>(
              find.ancestor(of: blue, matching: find.byType(ChromeButton)),
            )
            .selected,
        isTrue,
      );
      await tester.tap(find.byTooltip('Colour ${colors[0].toHex()}'));
      await tester.tap(find.byTooltip('None'));
      expect(picked, [colors[0], null]);
    });

    testWidgets('a mixed selection marks nothing', (tester) async {
      await tester.pumpWidget(
        hostCentered(
          ColorPicker(
            colors: const [ColorValue(0xFFE5484D)],
            selected: const SwatchMixed(),
            onSelected: (_) {},
          ),
        ),
      );
      final buttons = tester.widgetList<ChromeButton>(
        find.byType(ChromeButton),
      );
      expect(buttons.any((b) => b.selected), isFalse);
    });
  });

  group('StrokePicker', () {
    testWidgets('none, dash and colour patches', (tester) async {
      final patches = <Map<String, Object?>>[];
      await tester.pumpWidget(
        hostCentered(
          StrokePicker(
            color: '#1A1A1A',
            width: 1.5,
            dash: null,
            palette: const [ColorValue(0xFFE5484D)],
            onChanged: (p, {mergeKey}) => patches.add(p),
          ),
        ),
      );
      await tester.tap(find.byTooltip('No line'));
      await tester.tap(find.byTooltip('Dashed'));
      await tester.tap(find.byTooltip('Colour #E5484D'));
      expect(patches, [
        {K.stroke: 'none'},
        {K.dash: 'dashed'},
        {K.stroke: '#E5484D'},
      ]);
    });

    testWidgets('a width scrub carries one merge key', (tester) async {
      final keys = <String?>[];
      final widths = <Object?>[];
      await tester.pumpWidget(
        hostCentered(
          StrokePicker(
            color: '#1A1A1A',
            width: 1.5,
            dash: 'solid',
            palette: const [],
            onChanged: (p, {mergeKey}) {
              keys.add(mergeKey);
              widths.add(p[K.strokeW]);
            },
          ),
        ),
      );
      final g = await tester.startGesture(
        tester.getCenter(find.byType(ScrubSlider)),
      );
      for (var i = 0; i < 5; i++) {
        await g.moveBy(const Offset(10, 0));
        await tester.pump();
      }
      await g.up();
      expect(keys, isNotEmpty);
      expect(keys.toSet(), hasLength(1));
      expect(keys.first, isNotNull);
      expect(widths.every((w) => w is num && (w * 2) % 1 == 0), isTrue);
    });
  });

  testWidgets('MarkerPicker reports the marker and marks the current one', (
    tester,
  ) async {
    final picked = <Marker>[];
    await tester.pumpWidget(
      hostCentered(
        MarkerPicker(
          selected: Marker.values.last,
          atStart: false,
          onSelected: picked.add,
        ),
      ),
    );
    final l = l10nOf('en');
    expect(find.byType(MarkerGlyph), findsNWidgets(Marker.values.length));
    await tester.tap(find.byTooltip(markerLabel(l, Marker.values.first)));
    expect(picked, [Marker.values.first]);
  });

  group('NumberField', () {
    Future<List<(double, String?)>> pump(
      WidgetTester tester, {
      double? value = 10,
      Locale locale = const Locale('en'),
    }) async {
      final out = <(double, String?)>[];
      await tester.pumpWidget(
        hostCentered(
          SizedBox(
            width: 120,
            child: NumberField(
              label: 'W',
              value: value,
              step: 1,
              onChanged: (v, k) => out.add((v, k)),
            ),
          ),
          locale: locale,
        ),
      );
      return out;
    }

    testWidgets('typing commits on Enter', (tester) async {
      final out = await pump(tester);
      await tester.enterText(find.byType(TextField), '42.5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(out, [(42.5, null)]);
    });

    testWidgets('reads a decimal comma in Spanish', (tester) async {
      final out = await pump(tester, locale: const Locale('es'));
      expect(find.text('10'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '7,5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(out.single.$1, 7.5);
    });

    testWidgets('arrow keys step, ten with Shift', (tester) async {
      final out = await pump(tester);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      expect(out.map((e) => e.$1), [11, 1]);
    });

    testWidgets('a label scrub carries one merge key', (tester) async {
      final out = await pump(tester);
      final g = await tester.startGesture(tester.getCenter(find.text('W')));
      for (var i = 0; i < 6; i++) {
        await g.moveBy(const Offset(4, 0));
        await tester.pump();
      }
      await g.up();
      expect(out, isNotEmpty);
      expect(out.map((e) => e.$2).toSet(), hasLength(1));
      expect(out.first.$2, isNotNull);
      expect(out.last.$1, greaterThan(10));
    });

    testWidgets('null shows the mixed hint', (tester) async {
      await pump(tester, value: null);
      expect(find.text('Mixed'), findsOneWidget);
    });
  });

  testWidgets('BoardSegmented reports the chosen value', (tester) async {
    final picked = <int>[];
    await tester.pumpWidget(
      hostCentered(
        SizedBox(
          width: 240,
          child: BoardSegmented<int>(
            selected: 1,
            segments: const [Segment(1, 'One'), Segment(2, 'Two')],
            onChanged: picked.add,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Two'));
    expect(picked, [2]);
  });
}
