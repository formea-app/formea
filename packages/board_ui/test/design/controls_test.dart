import 'package:board_ui/src/theme/board_theme.dart';
import 'package:board_ui/src/theme/density.dart';
import 'package:board_ui/src/widgets/buttons.dart';
import 'package:board_ui/src/widgets/capsule.dart';
import 'package:board_ui/src/widgets/controls.dart';
import 'package:board_ui/src/widgets/grouped_list.dart';
import 'package:board_ui/src/widgets/pressable.dart';
import 'package:board_ui/src/widgets/segmented.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../support/harness.dart' show setSurface;
import 'support/design_harness.dart';

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(BoardPressable),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  group('press feedback', () {
    testWidgets('a held press dims, and the release brings it back', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        stageCentered(
          BoardPressable(
            onPressed: () => taps++,
            child: const SizedBox(width: 60, height: 44),
          ),
        ),
      );
      final g = await tester.startGesture(
        tester.getCenter(find.byType(BoardPressable)),
      );
      await tester.pump(kPressTimeout);
      await tester.pump();
      await tester.pump(BoardMotion.pressIn);
      expect(_opacity(tester), closeTo(BoardMotion.pressedOpacity, 0.01));
      await tester.pump(const Duration(seconds: 1));
      expect(_opacity(tester), closeTo(BoardMotion.pressedOpacity, 0.01));
      await g.up();
      await tester.pump();
      await tester.pump(BoardMotion.pressOut);
      expect(_opacity(tester), 1);
      expect(taps, 1);
    });

    testWidgets('a quick tap still shows the whole press once', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        stageCentered(
          BoardPressable(
            onPressed: () => taps++,
            child: const SizedBox(width: 60, height: 44),
          ),
        ),
      );
      await tester.tap(find.byType(BoardPressable));
      await tester.pump();
      await tester.pump(BoardMotion.pressIn ~/ 2);
      expect(_opacity(tester), lessThan(0.9));
      await tester.pumpAndSettle();
      expect(_opacity(tester), 1);
      expect(taps, 1);
    });

    testWidgets('Enter and Space activate a focused control', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        stageCentered(
          BoardPressable(
            autofocus: true,
            onPressed: () => taps++,
            child: const SizedBox(width: 60, height: 44),
          ),
          density: BoardDensity.mouse,
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(taps, 2);
    });

    testWidgets('a screen reader presses and holds a named control', (
      tester,
    ) async {
      final calls = <String>[];
      Widget control({required bool enabled}) => stage(
        BoardPressable(
          semanticLabel: 'Open',
          onPressed: enabled ? () => calls.add('press') : null,
          onLongPress: () => calls.add('hold'),
          child: const SizedBox(width: 80, height: 44),
        ),
      );
      await tester.pumpWidget(control(enabled: true));
      tester.semantics.tap(find.semantics.byLabel('Open'));
      tester.semantics.longPress(find.semantics.byLabel('Open'));
      expect(calls, ['press', 'hold']);
      await tester.pumpWidget(control(enabled: false));
      final data = tester.getSemantics(find.bySemanticsLabel('Open'));
      expect(data.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    });

    testWidgets('a disabled control neither dims nor calls', (tester) async {
      await tester.pumpWidget(
        stageCentered(
          const BoardPressable(
            onPressed: null,
            child: SizedBox(width: 60, height: 44),
          ),
        ),
      );
      final g = await tester.startGesture(
        tester.getCenter(find.byType(BoardPressable)),
      );
      await tester.pump(kPressTimeout);
      await tester.pump(BoardMotion.pressIn);
      expect(_opacity(tester), 1);
      await g.up();
    });
  });

  group('buttons', () {
    testWidgets('a busy button shows its spinner inside and ignores taps', (
      tester,
    ) async {
      var taps = 0;
      Widget button(bool busy) => stageCentered(
        BoardButton(label: 'Save', busy: busy, onPressed: () => taps++),
      );
      await tester.pumpWidget(button(false));
      final idle = tester.getSize(find.byType(BoardButton));
      await tester.pumpWidget(button(true));
      expect(
        find.descendant(
          of: find.byType(BoardButton),
          matching: find.byType(CupertinoActivityIndicator),
        ),
        findsOneWidget,
      );
      expect(tester.getSize(find.byType(BoardButton)), idle);
      await tester.tap(find.byType(BoardButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('a destructive prominent button fills with danger', (
      tester,
    ) async {
      await tester.pumpWidget(
        stageCentered(
          BoardButton(
            label: 'Delete',
            icon: LucideIcons.trash2,
            destructive: true,
            onPressed: () {},
          ),
        ),
      );
      final fills = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(BoardButton),
              matching: find.byType(Container),
            ),
          )
          .map((c) => c.decoration)
          .whereType<ShapeDecoration>()
          .map((d) => d.color);
      expect(fills, contains(BoardTheme.light.danger));
      expect(find.byIcon(LucideIcons.trash2), findsOneWidget);
    });

    testWidgets('every style and size is a 44 px target under a finger', (
      tester,
    ) async {
      await tester.pumpWidget(
        stageCentered(
          Wrap(
            children: [
              for (final style in BoardButtonStyle.values)
                for (final size in BoardButtonSize.values)
                  BoardButton(
                    label: 'A',
                    style: style,
                    size: size,
                    onPressed: () {},
                  ),
            ],
          ),
        ),
      );
      for (final e in find.byType(BoardButton).evaluate()) {
        final size = (e.renderObject! as RenderBox).size;
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      }
    });
  });

  group('segmented control', () {
    testWidgets('a tap selects, and the thumb slides to it', (tester) async {
      var selected = 'a';
      await tester.pumpWidget(
        stageCentered(
          StatefulBuilder(
            builder: (context, setState) => SizedBox(
              width: 300,
              child: BoardSegmented<String>(
                segments: const [
                  Segment('a', 'One'),
                  Segment('b', 'Two'),
                  Segment('c', 'Three'),
                ],
                selected: selected,
                onChanged: (v) => setState(() => selected = v),
              ),
            ),
          ),
        ),
      );
      Alignment thumb() =>
          tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).alignment
              as Alignment;
      expect(thumb().x, -1);
      await tester.tap(byKey('segment:c'));
      await tester.pumpAndSettle();
      expect(selected, 'c');
      expect(thumb().x, 1);
      final rect = tester.getRect(find.byType(BoardSegmented<String>));
      expect(rect.height, greaterThanOrEqualTo(44));
      await tester.tapAt(
        Offset(tester.getCenter(byKey('segment:a')).dx, rect.top + 1),
      );
      await tester.pumpAndSettle();
      expect(selected, 'a');
    });

    testWidgets('icon segments are at least an icon button wide', (
      tester,
    ) async {
      await tester.pumpWidget(
        stageCentered(
          BoardSegmented<int>(
            compact: true,
            segments: const [
              Segment(0, 'Pen', icon: LucideIcons.pen),
              Segment(1, 'Eraser', icon: LucideIcons.eraser),
            ],
            selected: 0,
            onChanged: (_) {},
          ),
        ),
      );
      expect(
        tester.getSize(byKey('segment:0')).width,
        greaterThanOrEqualTo(44),
      );
      expect(
        tester.getSize(byKey('segment:1')).width,
        greaterThanOrEqualTo(44),
      );
    });
  });

  testWidgets('a capsule toggles without changing its width', (tester) async {
    var on = false;
    await tester.pumpWidget(
      stageCentered(
        StatefulBuilder(
          builder: (context, setState) => FilterCapsule(
            label: 'Physics',
            selected: on,
            onPressed: () => setState(() => on = !on),
          ),
        ),
      ),
    );
    final before = tester.getSize(find.byType(FilterCapsule));
    expect(before.height, greaterThanOrEqualTo(44));
    await tester.tap(find.byType(FilterCapsule));
    await tester.pumpAndSettle();
    expect(on, isTrue);
    expect(tester.getSize(find.byType(FilterCapsule)), before);
  });

  testWidgets('the switch answers anywhere in its 44 px target', (
    tester,
  ) async {
    final values = <bool>[];
    await tester.pumpWidget(
      stageCentered(BoardSwitch(value: false, onChanged: values.add)),
    );
    final box = tester.getRect(find.byType(BoardSwitch));
    expect(box.height, greaterThanOrEqualTo(44));
    await tester.tapAt(box.topCenter + const Offset(0, 2));
    await tester.pumpAndSettle();
    expect(values, [true]);
  });

  testWidgets('a press on the slider track jumps there; a drag carries it', (
    tester,
  ) async {
    var value = 0.0;
    var starts = 0;
    await tester.pumpWidget(
      stageCentered(
        StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 244,
            child: BoardSlider(
              value: value,
              onChangeStart: (_) => starts++,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(BoardSlider));
    expect(rect.height, greaterThanOrEqualTo(44));
    await tester.tapAt(Offset(rect.left + 22 + 150, rect.center.dy));
    await tester.pump();
    expect(value, closeTo(0.75, 0.01));
    expect(starts, 1);
    await tester.drag(find.byType(BoardSlider), const Offset(-100, 0));
    await tester.pump();
    expect(value, lessThan(0.75));
    expect(starts, 2);
  });

  group('grouped list', () {
    testWidgets('rows open with a chevron; a destructive row has none', (
      tester,
    ) async {
      var opened = 0;
      await tester.pumpWidget(
        stage(
          ListView(
            children: [
              GroupedSection(
                header: 'Paper',
                footer: 'Applies to new pages.',
                children: [
                  GroupedRow(
                    title: 'Style',
                    value: 'Lined',
                    icon: LucideIcons.fileText,
                    onTap: () => opened++,
                  ),
                  GroupedRow(title: 'Delete', destructive: true, onTap: () {}),
                  const GroupedRow(title: 'Static'),
                ],
              ),
            ],
          ),
        ),
      );
      expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
      expect(find.text('Paper'), findsOneWidget);
      expect(find.text('Applies to new pages.'), findsOneWidget);
      await tester.tap(find.text('Style'));
      await tester.pump();
      expect(opened, 1);
      for (final e in find.byType(GroupedRow).evaluate()) {
        expect(
          (e.renderObject! as RenderBox).size.height,
          greaterThanOrEqualTo(44),
        );
      }
    });

    testWidgets('the title keeps its line; a long value is cut', (
      tester,
    ) async {
      setSurface(tester, const Size(320, 640));
      const title = 'Size';
      const value = 'Carta estadounidense';
      await tester.pumpWidget(
        stage(
          ListView(
            children: const [
              GroupedSection(
                children: [GroupedRow(title: title, value: value)],
              ),
            ],
          ),
        ),
      );
      final row = tester.getSize(find.byType(GroupedRow));
      expect(tester.getSize(find.text(title)).height, lessThan(30));
      expect(
        tester.getSize(find.text(value)).width,
        lessThan(row.width - tester.getSize(find.text(title)).width),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
