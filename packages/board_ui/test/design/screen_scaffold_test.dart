import 'package:board_ui/src/widgets/chrome_button.dart';
import 'package:board_ui/src/widgets/grouped_list.dart';
import 'package:board_ui/src/widgets/screen_scaffold.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../support/harness.dart' show setSurface;
import 'support/design_harness.dart';

const Size _phone = Size(390, 844);

Widget _root() => BoardRootScreen(
  title: 'Notebooks',
  actions: [
    ChromeButton(tooltip: 'New', icon: LucideIcons.plus, onPressed: () {}),
  ],
  slivers: [
    SliverList.list(
      children: [for (var i = 0; i < 30; i++) GroupedRow(title: 'Notebook $i')],
    ),
  ],
);

double _smallTitle(WidgetTester tester) =>
    tester.widget<AnimatedOpacity>(byKey('screen:smallTitle')).opacity;

void main() {
  testWidgets('the large title hands over to a small one as it scrolls', (
    tester,
  ) async {
    setSurface(tester, _phone);
    await tester.pumpWidget(stage(_root()));
    expect(find.text('Notebooks'), findsNWidgets(2));
    expect(_smallTitle(tester), 0);
    expect(byKey('screen:largeTitle'), findsOneWidget);
    await tester.timedDrag(
      find.byType(Scrollable).first,
      const Offset(0, -10),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(_smallTitle(tester), 0);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(_smallTitle(tester), 1);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(_smallTitle(tester), 0);
  });

  testWidgets('the actions are 44 px targets under a finger', (tester) async {
    setSurface(tester, _phone);
    await tester.pumpWidget(stage(_root()));
    final add = tester.getSize(find.byType(ChromeButton));
    expect(add.width, greaterThanOrEqualTo(44));
    expect(add.height, greaterThanOrEqualTo(44));
  });

  testWidgets('a pushed screen goes back, and its body starts under the '
      'controls', (tester) async {
    setSurface(tester, _phone);
    late NavigatorState navigator;
    await tester.pumpWidget(
      stage(
        Navigator(
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            pageBuilder: (context, _, _) {
              navigator = Navigator.of(context);
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    navigator
        .push(
          PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => BoardPushedScreen(
              title: 'Paper',
              body: Builder(
                builder: (context) => Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.paddingOf(context).top,
                  ),
                  child: const Text('Body', key: ValueKey('body')),
                ),
              ),
            ),
          ),
        )
        .ignore();
    await tester.pumpAndSettle();
    final back = byKey('screen:back');
    expect(back, findsOneWidget);
    expect(tester.getSize(back).height, greaterThanOrEqualTo(44));
    expect(
      tester.getTopLeft(byKey('body')).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(back).dy),
    );
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.text('Paper'), findsNothing);
  });

  testWidgets('a pushed screen with nothing under it has no back button', (
    tester,
  ) async {
    setSurface(tester, _phone);
    await tester.pumpWidget(
      stage(const BoardPushedScreen(title: 'Paper', body: SizedBox.expand())),
    );
    expect(byKey('screen:back'), findsNothing);
  });

  testWidgets('onBack replaces the pop', (tester) async {
    setSurface(tester, _phone);
    var backs = 0;
    await tester.pumpWidget(
      stage(
        BoardPushedScreen(
          title: 'Paper',
          onBack: () => backs++,
          body: const SizedBox.expand(),
        ),
      ),
    );
    await tester.tap(byKey('screen:back'));
    await tester.pump();
    expect(backs, 1);
  });
}
