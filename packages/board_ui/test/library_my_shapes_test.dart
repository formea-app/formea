import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

final class _Actions implements MyShapesActions {
  final List<String> calls = [];

  @override
  void createWithAi(BuildContext context, EditorController controller) =>
      calls.add('ai');

  @override
  void upload(BuildContext context, EditorController controller) =>
      calls.add('upload');

  @override
  void manage(BuildContext context, EditorController controller) =>
      calls.add('manage');
}

EditorController _withMine(List<ShapeDef> mine) {
  final c = makeController();
  (c.shapes as MapShapeRegistry).addLibrary(
    ShapeLibrary(id: customShapeLibraryId, name: 'My shapes', shapes: mine),
  );
  return c;
}

ShapeDef _bolt() => const CustomShapeSpec(
  name: 'Bolt',
  width: 100,
  height: 100,
  parts: [
    CustomShapePart(
      'M55 5 L20 55 H50 L45 95 L80 40 H50 Z',
      CustomPartPaint.solid,
    ),
  ],
).validate().toShapeDef('custom.${'a' * 64}');

Widget _panel(
  EditorController c,
  MyShapesActions? actions, {
  bool locked = false,
  bool offersAi = true,
  Locale locale = const Locale('en'),
  ValueChanged<ShapeDef>? onPicked,
}) {
  Widget panel = Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: BoardMetrics.libraryWidth,
      height: 700,
      child: onPicked == null
          ? LibraryPanel(controller: c)
          : ShapeLibraryView(controller: c, onPicked: onPicked),
    ),
  );
  if (actions != null) {
    panel = MyShapesScope(
      actions: actions,
      libraryId: customShapeLibraryId,
      locked: locked,
      offersAi: offersAi,
      child: panel,
    );
  }
  return host(panel, locale: locale);
}

Future<void> _reveal(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      ),
    );

void main() {
  final ai = find.byKey(const ValueKey('myShapes:ai'));
  final upload = find.byKey(const ValueKey('myShapes:upload'));
  final manage = find.byKey(const ValueKey('myShapes:manage'));

  testWidgets('an empty My shapes shows its actions below the scope', (
    tester,
  ) async {
    final actions = _Actions();
    await tester.pumpWidget(_panel(_withMine(const []), actions));
    await _reveal(tester, upload);
    expect(find.text('My shapes'), findsWidgets);
    expect(ai, findsOneWidget);
    expect(upload, findsOneWidget);
    expect(manage, findsNothing);
    await tester.tap(ai);
    await tester.tap(upload);
    expect(actions.calls, ['ai', 'upload']);
  });

  testWidgets('without the scope an empty library is not listed', (
    tester,
  ) async {
    await tester.pumpWidget(_panel(_withMine(const []), null));
    expect(find.text('My shapes'), findsNothing);
    expect(ai, findsNothing);
  });

  testWidgets('with shapes it offers to manage them, and finds them', (
    tester,
  ) async {
    final actions = _Actions();
    await tester.pumpWidget(_panel(_withMine([_bolt()]), actions));
    await _reveal(tester, find.bySemanticsLabel('Bolt'));
    expect(find.bySemanticsLabel('Bolt'), findsOneWidget);
    await tester.tap(manage);
    expect(actions.calls, ['manage']);
    await tester.enterText(find.byType(EditableText), 'bolt');
    await tester.pump();
    expect(find.bySemanticsLabel('Bolt'), findsOneWidget);
  });

  testWidgets('locked actions wear the lock; no AI, no AI row', (tester) async {
    await tester.pumpWidget(
      _panel(_withMine(const []), _Actions(), locked: true, offersAi: false),
    );
    await _reveal(tester, upload);
    expect(ai, findsNothing);
    expect(
      find.descendant(of: upload, matching: find.byType(BoardLockBadge)),
      findsOneWidget,
    );
  });

  testWidgets('in Spanish', (tester) async {
    await tester.pumpWidget(
      _panel(_withMine(const []), _Actions(), locale: const Locale('es')),
    );
    await _reveal(tester, upload);
    expect(find.text('Mis formas'), findsWidgets);
    expect(find.text('Crear forma con IA'), findsOneWidget);
    expect(find.text('Subir forma…'), findsOneWidget);
  });

  testWidgets('the quick insert picker only picks', (tester) async {
    await tester.pumpWidget(
      _panel(_withMine([_bolt()]), _Actions(), onPicked: (_) {}),
    );
    expect(ai, findsNothing);
    expect(upload, findsNothing);
  });
}
