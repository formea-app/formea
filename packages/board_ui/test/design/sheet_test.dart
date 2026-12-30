import 'package:board_ui/src/theme/density.dart';
import 'package:board_ui/src/widgets/grouped_list.dart';
import 'package:board_ui/src/widgets/sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart' show setSurface;
import 'support/design_harness.dart';

const Size _phone = Size(390, 844);

Widget _opener(
  List<Object?> results, {
  BoardSheetSize size = BoardSheetSize.detents,
  BoardDensity density = BoardDensity.touch,
}) => stage(
  Builder(
    builder: (context) => GestureDetector(
      key: const ValueKey('open'),
      behavior: HitTestBehavior.opaque,
      onTap: () async => results.add(
        await showBoardSheet<String>(
          context: context,
          size: size,
          builder: (c) => GroupedSection(
            children: [
              for (final name in ['Lined', 'Grid', 'Dots'])
                GroupedRow(title: name, onTap: () => Navigator.of(c).pop(name)),
            ],
          ),
        ),
      ),
      child: const SizedBox.expand(),
    ),
  ),
  density: density,
);

Future<void> _open(WidgetTester tester) async {
  await tester.tapAt(const Offset(20, 400));
  await tester.pumpAndSettle();
}

double _top(WidgetTester tester) => tester.getTopLeft(byKey('sheet:handle')).dy;

void main() {
  group('a sheet with detents', () {
    testWidgets('opens at half height; the grabber switches to full', (
      tester,
    ) async {
      setSurface(tester, _phone);
      await tester.pumpWidget(_opener([]));
      await _open(tester);
      expect(find.byType(BoardSheet), findsOneWidget);
      final half = _top(tester);
      expect(half, closeTo(_phone.height / 2, 20));
      await tester.tap(byKey('sheet:handle'));
      await tester.pumpAndSettle();
      expect(_top(tester), lessThan(40));
      await tester.tap(byKey('sheet:handle'));
      await tester.pumpAndSettle();
      expect(_top(tester), half);
    });

    testWidgets('a slow drag past two thirds down closes it', (tester) async {
      setSurface(tester, _phone);
      final results = <Object?>[];
      await tester.pumpWidget(_opener(results));
      await _open(tester);
      await tester.timedDrag(
        byKey('sheet:handle'),
        const Offset(0, 300),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BoardSheet), findsNothing);
      expect(results, [null]);
    });

    testWidgets('a short slow drag springs back to half', (tester) async {
      setSurface(tester, _phone);
      await tester.pumpWidget(_opener([]));
      await _open(tester);
      final half = _top(tester);
      final g = await tester.startGesture(
        tester.getCenter(byKey('sheet:handle')),
      );
      for (var i = 0; i < 10; i++) {
        await g.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(_top(tester), greaterThan(half + 60));
      await g.up();
      await tester.pumpAndSettle();
      expect(find.byType(BoardSheet), findsOneWidget);
      expect(_top(tester), half);
    });

    testWidgets('a fast flick down closes it from half height', (tester) async {
      setSurface(tester, _phone);
      final results = <Object?>[];
      await tester.pumpWidget(_opener(results));
      await _open(tester);
      await tester.fling(byKey('sheet:handle'), const Offset(0, 80), 1500);
      await tester.pumpAndSettle();
      expect(find.byType(BoardSheet), findsNothing);
      expect(results, [null]);
    });

    testWidgets('a flick up opens it to full, a flick down returns to half', (
      tester,
    ) async {
      setSurface(tester, _phone);
      await tester.pumpWidget(_opener([]));
      await _open(tester);
      final half = _top(tester);
      await tester.fling(byKey('sheet:handle'), const Offset(0, -80), 1500);
      await tester.pumpAndSettle();
      expect(_top(tester), lessThan(40));
      await tester.fling(byKey('sheet:handle'), const Offset(0, 80), 1500);
      await tester.pumpAndSettle();
      expect(find.byType(BoardSheet), findsOneWidget);
      expect(_top(tester), half);
    });

    testWidgets('a row pops with its value', (tester) async {
      setSurface(tester, _phone);
      final results = <Object?>[];
      await tester.pumpWidget(_opener(results));
      await _open(tester);
      await tester.tap(find.text('Grid'));
      await tester.pumpAndSettle();
      expect(results, ['Grid']);
    });
  });

  group('a sheet as tall as its content', () {
    testWidgets('a short drag returns; one past a third of it closes', (
      tester,
    ) async {
      setSurface(tester, _phone);
      final results = <Object?>[];
      await tester.pumpWidget(_opener(results, size: BoardSheetSize.content));
      await _open(tester);
      final top = _top(tester);
      final height = _phone.height - top;
      await tester.timedDrag(
        byKey('sheet:handle'),
        Offset(0, height / 6),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(_top(tester), top);
      await tester.timedDrag(
        byKey('sheet:handle'),
        Offset(0, height / 2 + 20),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BoardSheet), findsNothing);
      expect(results, [null]);
    });
  });

  testWidgets('a tap on the scrim and Escape close it', (tester) async {
    setSurface(tester, _phone);
    final results = <Object?>[];
    await tester.pumpWidget(_opener(results));
    await _open(tester);
    await tester.tapAt(const Offset(20, 100));
    await tester.pumpAndSettle();
    expect(find.byType(BoardSheet), findsNothing);
    await _open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(BoardSheet), findsNothing);
    expect(results, [null, null]);
  });

  group('the dialog card', () {
    testWidgets('replaces the sheet with a mouse', (tester) async {
      setSurface(tester, _phone);
      await tester.pumpWidget(_opener([], density: BoardDensity.mouse));
      await click(tester, find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      expect(find.byType(BoardSheet), findsNothing);
      expect(find.byType(BoardDialogCard), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(BoardDialogCard), findsNothing);
    });

    testWidgets('replaces the sheet under a finger on a wide screen', (
      tester,
    ) async {
      setSurface(tester, const Size(1024, 768));
      await tester.pumpWidget(_opener([]));
      await _open(tester);
      expect(find.byType(BoardDialogCard), findsOneWidget);
      expect(find.byType(BoardSheet), findsNothing);
    });
  });
}
