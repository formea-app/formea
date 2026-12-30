import 'package:board_ui/src/menu/menu_pages.dart';
import 'package:board_ui/src/menu/menu_parts.dart';
import 'package:board_ui/src/menu/menu_row.dart';
import 'package:board_ui/src/theme/board_theme.dart';
import 'package:board_ui/src/theme/density.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/catalog.dart';
import 'support/design_harness.dart';

Widget _menu({
  BoardDensity density = BoardDensity.touch,
  VoidCallback? onTap,
}) => stageCentered(
  SizedBox(
    width: 280,
    child: CatalogMenu(text: CatalogText.en, onTap: onTap),
  ),
  density: density,
);

Color? _labelColor(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style?.color;

void main() {
  test('a null entry starts a group; edges and doubles are dropped', () {
    const a = SizedBox(key: ValueKey('a'));
    const b = SizedBox(key: ValueKey('b'));
    const c = SizedBox(key: ValueKey('c'));
    final out = menuRowsWithSeparators([null, a, b, null, null, c, null]);
    expect(out.map((w) => w.runtimeType), [
      SizedBox,
      MenuHairline,
      SizedBox,
      MenuGroupGap,
      SizedBox,
    ]);
  });

  testWidgets('rows are 44 px under a finger; danger and disabled read so', (
    tester,
  ) async {
    await tester.pumpWidget(_menu());
    for (final e in find.byType(MenuRow).evaluate()) {
      expect(
        (e.renderObject! as RenderBox).size.height,
        greaterThanOrEqualTo(44),
      );
    }
    expect(_labelColor(tester, 'Delete'), BoardTheme.light.danger);
    expect(_labelColor(tester, 'Paste'), BoardTheme.light.textFaint);
    expect(_labelColor(tester, 'Cut'), BoardTheme.light.text);
    expect(find.byType(MenuGroupGap), findsNWidgets(2));
    expect(find.text('⌘X'), findsNothing);
  });

  testWidgets('a mouse gets compact rows with their shortcuts', (tester) async {
    await tester.pumpWidget(_menu(density: BoardDensity.mouse));
    expect(find.text('⌘X'), findsOneWidget);
    final cut = find.ancestor(
      of: find.text('Cut'),
      matching: find.byType(MenuRow),
    );
    expect(tester.getSize(cut).height, lessThan(44));
  });

  testWidgets('a disabled row does nothing; an enabled one runs', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(_menu(onTap: () => taps++));
    await tester.tap(find.text('Paste'));
    await tester.pump();
    expect(taps, 0);
    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('a submenu slides in its page, and Back returns', (tester) async {
    await tester.pumpWidget(_menu());
    final pages = tester.state<BoardMenuPagesState>(
      find.byType(BoardMenuPages),
    );
    expect(pages.canGoBack, isFalse);
    await tester.tap(byKey('catalog:arrange'));
    await tester.pumpAndSettle();
    expect(pages.canGoBack, isTrue);
    expect(find.text('Send to back'), findsOneWidget);
    expect(find.text('Cut'), findsNothing);
    expect(
      find.descendant(
        of: byKey('menu:back'),
        matching: find.text('Bring to front'),
      ),
      findsOneWidget,
    );
    await tester.tap(byKey('menu:back'));
    await tester.pumpAndSettle();
    expect(pages.canGoBack, isFalse);
    expect(find.text('Cut'), findsOneWidget);
    expect(find.text('Send to back'), findsNothing);
  });
}
