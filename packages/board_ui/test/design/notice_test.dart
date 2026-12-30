import 'package:board_ui/src/theme/board_theme.dart';
import 'package:board_ui/src/widgets/notice.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../support/harness.dart' show host, setSurface;
import 'support/design_harness.dart';

Future<BuildContext> _screen(WidgetTester tester) async {
  setSurface(tester, const Size(390, 844));
  late BuildContext screen;
  await tester.pumpWidget(
    stage(
      Builder(
        builder: (context) {
          screen = context;
          return const SizedBox.expand();
        },
      ),
    ),
  );
  return screen;
}

List<NoticeOutcome> _notice(
  BuildContext context, {
  String message = 'Page deleted',
  String? actionLabel = 'Undo',
}) {
  final outcomes = <NoticeOutcome>[];
  showBoardNotice(
    context,
    message: message,
    icon: LucideIcons.trash2,
    actionLabel: actionLabel,
  ).then(outcomes.add).ignore();
  return outcomes;
}

void main() {
  testWidgets('stays four seconds, then leaves by itself', (tester) async {
    final outcomes = _notice(await _screen(tester));
    await tester.pump();
    expect(find.text('Page deleted'), findsOneWidget);
    await tester.pump(BoardMotion.notice - const Duration(milliseconds: 500));
    expect(outcomes, isEmpty);
    await tester.pump(const Duration(milliseconds: 600));
    expect(outcomes, [NoticeOutcome.timedOut]);
    await tester.pumpAndSettle();
    expect(find.text('Page deleted'), findsNothing);
  });

  testWidgets('a swipe up sends it away', (tester) async {
    final outcomes = _notice(await _screen(tester));
    await tester.pumpAndSettle();
    await tester.drag(byKey('notice'), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(outcomes, [NoticeOutcome.dismissed]);
    expect(find.text('Page deleted'), findsNothing);
  });

  testWidgets('a pull down resists, springs back and restarts the clock', (
    tester,
  ) async {
    final outcomes = _notice(await _screen(tester));
    await tester.pumpAndSettle();
    final rest = tester.getTopLeft(byKey('notice')).dy;
    await tester.pump(const Duration(seconds: 3));
    final g = await tester.startGesture(tester.getCenter(byKey('notice')));
    for (var i = 0; i < 8; i++) {
      await g.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    final pulled = tester.getTopLeft(byKey('notice')).dy - rest;
    expect(pulled, greaterThan(0));
    expect(pulled, lessThan(40));
    await g.up();
    await tester.pump();
    await tester.pump(BoardMotion.settle * 2);
    expect(tester.getTopLeft(byKey('notice')).dy, rest);
    await tester.pump(
      BoardMotion.notice -
          BoardMotion.settle * 2 -
          const Duration(milliseconds: 300),
    );
    expect(outcomes, isEmpty);
    await tester.pump(const Duration(milliseconds: 600));
    expect(outcomes, [NoticeOutcome.timedOut]);
    await tester.pumpAndSettle();
  });

  testWidgets('its action ends it with action', (tester) async {
    final outcomes = _notice(await _screen(tester));
    await tester.pumpAndSettle();
    final action = tester.getSize(byKey('notice:action'));
    expect(action.height, greaterThanOrEqualTo(44));
    await tester.tap(byKey('notice:action'));
    await tester.pumpAndSettle();
    expect(outcomes, [NoticeOutcome.action]);
    expect(find.text('Page deleted'), findsNothing);
  });

  testWidgets('a second notice replaces the first', (tester) async {
    final screen = await _screen(tester);
    final first = _notice(screen);
    await tester.pumpAndSettle();
    final second = _notice(screen, message: 'Page moved', actionLabel: null);
    await tester.pumpAndSettle();
    expect(first, [NoticeOutcome.dismissed]);
    expect(find.text('Page deleted'), findsNothing);
    expect(find.text('Page moved'), findsOneWidget);
    expect(byKey('notice:action'), findsNothing);
    await tester.pump(BoardMotion.notice);
    await tester.pumpAndSettle();
    expect(second, [NoticeOutcome.timedOut]);
  });

  testWidgets('without a host it says where to mount one', (tester) async {
    late BuildContext screen;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) {
            screen = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    expect(
      () => showBoardNotice(screen, message: 'Page deleted'),
      throwsA(isA<FlutterError>()),
    );
  });
}
