import 'package:board_ui/src/theme/density.dart';
import 'package:board_ui/src/widgets/board_search_field.dart';
import 'package:board_ui/src/widgets/text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart' show setSurface;
import 'support/design_harness.dart';

Widget _padded(Widget child, {BoardDensity density = BoardDensity.touch}) =>
    stage(
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 80, 16, 0),
        child: Align(alignment: Alignment.topCenter, child: child),
      ),
      density: density,
    );

void main() {
  group('text field', () {
    testWidgets('the clear button shows only with text, and empties it', (
      tester,
    ) async {
      final changes = <String>[];
      await tester.pumpWidget(
        _padded(
          BoardTextField(
            label: 'Name',
            placeholder: 'Untitled notebook',
            onChanged: changes.add,
          ),
        ),
      );
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Untitled notebook'), findsOneWidget);
      expect(byKey('field:clear'), findsNothing);
      await tester.enterText(find.byType(CupertinoTextField), 'Physics');
      await tester.pump();
      expect(byKey('field:clear'), findsOneWidget);
      final clear = tester.getSize(byKey('field:clear'));
      expect(clear.width, greaterThanOrEqualTo(44));
      expect(clear.height, greaterThanOrEqualTo(44));
      await tester.tap(byKey('field:clear'));
      await tester.pump();
      expect(find.text('Physics'), findsNothing);
      expect(byKey('field:clear'), findsNothing);
      expect(changes.last, '');
    });

    testWidgets('a disabled field has no clear button', (tester) async {
      await tester.pumpWidget(
        _padded(
          BoardTextField(
            enabled: false,
            controller: TextEditingController(text: 'Physics'),
          ),
        ),
      );
      expect(find.text('Physics'), findsOneWidget);
      expect(byKey('field:clear'), findsNothing);
    });
  });

  group('search field', () {
    testWidgets('on a phone, Cancel slides in with the focus and clears', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      var cancels = 0;
      await tester.pumpWidget(
        _padded(BoardSearchField(onCancel: () => cancels++)),
      );
      expect(find.text('Search'), findsOneWidget);
      expect(byKey('search:cancel'), findsNothing);
      await tester.tap(byKey('search:field'));
      await tester.pumpAndSettle();
      expect(byKey('search:cancel'), findsOneWidget);
      expect(tester.getSize(byKey('search:cancel')).height, 44);

      await tester.enterText(find.byType(CupertinoTextField), 'Rect');
      await tester.pump();
      await tester.tap(byKey('field:clear'));
      await tester.pumpAndSettle();
      expect(find.text('Rect'), findsNothing);
      expect(byKey('search:cancel'), findsOneWidget);

      await tester.enterText(find.byType(CupertinoTextField), 'Rect');
      await tester.pump();
      await tester.tap(byKey('search:cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Rect'), findsNothing);
      expect(byKey('search:cancel'), findsNothing);
      expect(cancels, 1);
      final field = tester.widget<CupertinoTextField>(
        find.byType(CupertinoTextField),
      );
      expect(field.focusNode?.hasFocus ?? false, isFalse);
    });

    testWidgets('with a mouse there is no Cancel', (tester) async {
      setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(
        _padded(const BoardSearchField(), density: BoardDensity.mouse),
      );
      await click(tester, byKey('search:field'));
      await tester.pumpAndSettle();
      expect(byKey('search:cancel'), findsNothing);
    });

    testWidgets('on a wide screen there is no Cancel', (tester) async {
      setSurface(tester, const Size(1024, 768));
      await tester.pumpWidget(_padded(const BoardSearchField()));
      await tester.tap(byKey('search:field'));
      await tester.pumpAndSettle();
      expect(byKey('search:cancel'), findsNothing);
    });
  });
}
