import 'package:board_ui/src/theme/density.dart';
import 'package:board_ui/src/widgets/action_group.dart';
import 'package:board_ui/src/widgets/alert.dart';
import 'package:board_ui/src/widgets/locks.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart' show setSurface;
import 'support/design_harness.dart';

Future<List<Object?>> _show(
  WidgetTester tester,
  Future<Object?> Function(BuildContext context) show, {
  BoardDensity density = BoardDensity.touch,
}) async {
  setSurface(tester, const Size(390, 844));
  final results = <Object?>[];
  late BuildContext screen;
  await tester.pumpWidget(
    stage(
      Builder(
        builder: (context) {
          screen = context;
          return const SizedBox.expand();
        },
      ),
      density: density,
    ),
  );
  show(screen).then(results.add).ignore();
  await tester.pumpAndSettle();
  return results;
}

const _discard = [
  BoardAlertAction(label: 'Cancel', value: 'cancel', isCancel: true),
  BoardAlertAction(label: 'Discard', value: 'discard', destructive: true),
];

void main() {
  group('alert', () {
    testWidgets('completes with the value of the pressed button', (
      tester,
    ) async {
      final results = await _show(
        tester,
        (c) => showBoardAlert<String>(
          context: c,
          title: 'Discard changes?',
          message: 'They have not been saved.',
          actions: _discard,
        ),
      );
      expect(find.text('Discard changes?'), findsOneWidget);
      expect(find.text('They have not been saved.'), findsOneWidget);
      await tester.tap(byKey('alert:Discard'));
      await tester.pumpAndSettle();
      expect(results, ['discard']);
      expect(find.byType(BoardAlert<String>), findsNothing);
    });

    testWidgets('Escape answers Cancel; the scrim does nothing', (
      tester,
    ) async {
      final results = await _show(
        tester,
        (c) => showBoardAlert<String>(
          context: c,
          title: 'Discard changes?',
          actions: _discard,
        ),
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(BoardAlert<String>), findsOneWidget);
      expect(results, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(results, ['cancel']);
    });

    testWidgets('Enter answers the default action', (tester) async {
      final results = await _show(
        tester,
        (c) => showBoardAlert<String>(
          context: c,
          title: 'Rename the page?',
          actions: const [
            BoardAlertAction(label: 'Cancel', value: 'cancel', isCancel: true),
            BoardAlertAction(label: 'Rename', value: 'rename', isDefault: true),
          ],
        ),
        density: BoardDensity.mouse,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(results, ['rename']);
    });

    testWidgets('two buttons sit side by side, Cancel first', (tester) async {
      await _show(
        tester,
        (c) => showBoardAlert<bool>(
          context: c,
          title: 'Discard changes?',
          actions: const [
            BoardAlertAction(label: 'Yes', value: true, destructive: true),
            BoardAlertAction(label: 'No', value: false, isCancel: true),
          ],
        ),
      );
      final cancel = tester.getRect(byKey('alert:No'));
      final discard = tester.getRect(byKey('alert:Yes'));
      expect(cancel.center.dy, discard.center.dy);
      expect(cancel.left, lessThan(discard.left));
      expect(cancel.height, greaterThanOrEqualTo(44));
    });

    testWidgets('a label too long for half a row stacks the two', (
      tester,
    ) async {
      const long = 'Add icons';
      await _show(
        tester,
        (c) => showBoardAlert<bool>(
          context: c,
          title: 'Imported with differences',
          actions: const [
            BoardAlertAction(label: 'OK', value: false, isCancel: true),
            BoardAlertAction(label: long, value: true, isDefault: true),
          ],
        ),
      );
      final add = tester.getRect(byKey('alert:$long'));
      final ok = tester.getRect(byKey('alert:OK'));
      expect(add.bottom, lessThanOrEqualTo(ok.top));
      final label = tester.renderObject<RenderParagraph>(find.text(long));
      expect(label.didExceedMaxLines, isFalse);
    });

    testWidgets('what it lists are rows, the figures in one column', (
      tester,
    ) async {
      await _show(
        tester,
        (c) => showBoardAlert<bool>(
          context: c,
          title: 'Imported',
          message: 'What is different:',
          items: const [
            BoardAlertItem(label: 'Icons shown as boxes for now', value: '12'),
            BoardAlertItem(label: 'Links', value: '3'),
            BoardAlertItem(label: 'Notes'),
          ],
          actions: const [
            BoardAlertAction(label: 'OK', value: false, isCancel: true),
          ],
        ),
      );
      Rect of(String text) => tester.getRect(find.text(text));
      final intro = of('What is different:');
      final first = of('Icons shown as boxes for now');
      final second = of('Links');
      expect(first.top - intro.bottom, greaterThanOrEqualTo(16));
      expect(second.top - first.bottom, greaterThanOrEqualTo(16));
      expect(first.left, intro.left);
      expect(second.left, intro.left);
      expect(first.height, greaterThan(second.height));
      expect(of('12').right, of('3').right);
      expect(of('12').top, first.top);
      expect(of('12').left, greaterThan(first.right));
      expect(
        tester.getSemantics(find.text('Links')),
        isSemantics(label: 'Links\n3'),
      );
    });

    testWidgets('a label and its lock wider than the card are never cut', (
      tester,
    ) async {
      const long = 'Add all the AWS icons';
      await _show(
        tester,
        (c) => showBoardAlert<bool>(
          context: c,
          title: 'Imported',
          actions: const [
            BoardAlertAction(label: 'OK', value: false, isCancel: true),
            BoardAlertAction(label: long, value: true, locked: true),
          ],
        ),
      );
      final button = tester.getRect(byKey('alert:$long'));
      final label = find.text(long);
      expect(
        tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
        isFalse,
      );
      final lock = tester.getRect(find.byType(BoardLockBadge));
      expect(tester.getRect(label).left, greaterThan(button.left));
      expect(tester.getRect(label).right, lessThan(lock.left));
      expect(lock.right, lessThan(button.right));
    });

    testWidgets('three buttons stack, Cancel last', (tester) async {
      await _show(
        tester,
        (c) => showBoardAlert<String>(
          context: c,
          title: 'Save before closing?',
          actions: const [
            BoardAlertAction(label: 'Cancel', value: 'cancel', isCancel: true),
            BoardAlertAction(label: 'Save', value: 'save', isDefault: true),
            BoardAlertAction(
              label: 'Do not save',
              value: 'drop',
              destructive: true,
            ),
          ],
        ),
      );
      final save = tester.getRect(byKey('alert:Save'));
      final drop = tester.getRect(byKey('alert:Do not save'));
      final cancel = tester.getRect(byKey('alert:Cancel'));
      expect(save.left, drop.left);
      expect(save.top, lessThan(drop.top));
      expect(drop.top, lessThan(cancel.top));
    });
  });

  group('confirm', () {
    for (final (label, key, expected) in [
      ('confirm', 'alert:Delete', true),
      ('cancel', 'alert:Cancel', false),
    ]) {
      testWidgets('with a mouse it is an alert; $label gives $expected', (
        tester,
      ) async {
        final results = await _show(
          tester,
          (c) => showBoardConfirm(
            context: c,
            title: 'Delete the page?',
            confirmLabel: 'Delete',
            destructive: true,
          ),
          density: BoardDensity.mouse,
        );
        expect(find.byType(BoardAlert<bool>), findsOneWidget);
        await click(tester, byKey(key));
        await tester.pumpAndSettle();
        expect(results, [expected]);
      });
    }

    testWidgets('under a finger a destructive confirm is an action group', (
      tester,
    ) async {
      final results = await _show(
        tester,
        (c) => showBoardConfirm(
          context: c,
          title: 'Delete the page?',
          confirmLabel: 'Delete',
          destructive: true,
        ),
      );
      expect(find.byType(BoardAlert<bool>), findsNothing);
      expect(find.byType(BoardActionGroup<bool>), findsOneWidget);
      await tester.tap(byKey('actions:Delete'));
      await tester.pumpAndSettle();
      expect(results, [true]);
    });

    testWidgets('a scrim tap on that action group answers false', (
      tester,
    ) async {
      final results = await _show(
        tester,
        (c) => showBoardConfirm(
          context: c,
          title: 'Delete the page?',
          confirmLabel: 'Delete',
          destructive: true,
        ),
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(results, [false]);
    });
  });

  group('action group', () {
    Future<Object?> show(BuildContext c) => showBoardActionGroup<String>(
      context: c,
      title: 'Page',
      actions: const [
        BoardAlertAction(label: 'Duplicate', value: 'duplicate'),
        BoardAlertAction(label: 'Delete', value: 'delete', destructive: true),
      ],
    );

    testWidgets('a row completes with its value', (tester) async {
      final results = await _show(tester, show);
      await tester.tap(byKey('actions:Duplicate'));
      await tester.pumpAndSettle();
      expect(results, ['duplicate']);
    });

    testWidgets('Cancel and the scrim complete with null', (tester) async {
      final results = await _show(tester, show);
      expect(
        tester.getRect(byKey('actions:cancel')).top,
        greaterThan(tester.getRect(byKey('actions:Delete')).bottom),
      );
      await tester.tap(byKey('actions:cancel'));
      await tester.pumpAndSettle();
      expect(results, [null]);
      final again = await _show(tester, show);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(again, [null]);
    });

    testWidgets('rows are 44 px targets or more under a finger', (
      tester,
    ) async {
      await _show(tester, show);
      for (final key in [
        'actions:Duplicate',
        'actions:Delete',
        'actions:cancel',
      ]) {
        expect(tester.getSize(byKey(key)).height, greaterThanOrEqualTo(44));
      }
    });
  });
}
