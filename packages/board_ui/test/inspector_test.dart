import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart' hide RichText;
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/overflow.dart';

Widget _inspector(EditorController c, {Locale locale = const Locale('en')}) =>
    host(
      Align(
        alignment: Alignment.topRight,
        child: SizedBox(
          width: BoardMetrics.inspectorWidth,
          height: 900,
          child: InspectorPanel(controller: c),
        ),
      ),
      locale: locale,
    );

PageNode _page(EditorController c) => c.document.node(c.pageId)! as PageNode;

const Size _surface = Size(1000, 1000);

ShapeNode _shape(EditorController c, NodeId id) =>
    c.document.node(id)! as ShapeNode;

Future<void> _type(WidgetTester tester, Key key, String text) async {
  final field = find.descendant(
    of: find.byKey(key),
    matching: find.byType(TextField),
  );
  await tester.enterText(field, text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

void main() {
  testWidgets('with nothing selected it edits the page', (tester) async {
    setSurface(tester, _surface);
    final c = makeController();
    await tester.pumpWidget(_inspector(c));
    expect(find.text('Page'), findsOneWidget);
    expect(find.byKey(const ValueKey('inspector:tabs')), findsNothing);

    await tester.tap(find.text('Lines'));
    await tester.pump();
    expect(_page(c).grid, GridKind.lines);
    c.undo();
    await tester.pump();
    expect(_page(c).grid, GridKind.dots);

    final tint = c.profile.style.shapeTints.first;
    await tester.tap(find.byTooltip('Colour ${tint.toHex()}'));
    await tester.pump();
    expect(_page(c).background, tint);
    await tester.tap(find.byTooltip('Paper'));
    await tester.pump();
    expect(_page(c).background, isNull);

    await _type(tester, const ValueKey('page:gridSize'), '40');
    expect(_page(c).gridSize, 40);

    final grid = c.settings.showGrid;
    await tester.tap(find.text('Show grid'));
    await tester.pump();
    expect(c.settings.showGrid, !grid);
  });

  testWidgets('scrubbing the grid size is one undo step', (tester) async {
    setSurface(tester, _surface);
    final c = makeController();
    await tester.pumpWidget(_inspector(c));
    final original = _page(c).gridSize;
    final handle = find.descendant(
      of: find.byKey(const ValueKey('page:gridSize')),
      matching: find.byType(Icon),
    );
    final g = await tester.startGesture(tester.getCenter(handle.first));
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(12, 0));
      await tester.pump();
    }
    await g.up();
    await tester.pump();
    expect(_page(c).gridSize, greaterThan(original));
    c.undo();
    expect(_page(c).gridSize, original);
  });

  testWidgets('a shape gets Style, Text and Arrange', (tester) async {
    setSurface(tester, _surface);
    final c = makeController();
    await tester.pumpWidget(_inspector(c));
    final id = addRect(c);
    await tester.pump();
    expect(find.text('Style'), findsOneWidget);
    expect(find.text('Text'), findsWidgets);
    expect(find.text('Arrange'), findsOneWidget);
    expect(find.byType(StyleTab), findsOneWidget);
    expect(find.byType(StrokePicker), findsOneWidget);

    await tester.tap(find.text('Arrange'));
    await tester.pump();
    expect(find.byType(ArrangeTab), findsOneWidget);

    await _type(tester, const ValueKey('arrange:x'), '500');
    expect(_shape(c, id).x, 500);
    await _type(tester, const ValueKey('arrange:w'), '240');
    expect(_shape(c, id).w, 240);
    await _type(tester, const ValueKey('arrange:rot'), '30');
    expect(_shape(c, id).rotation, 30);

    final other = addRect(c, center: const Vec2(700, 600));
    await tester.pump();
    expect(find.byType(ArrangeTab), findsOneWidget);
    expect(other, isNot(id));
  });

  testWidgets('a note of an older document fills only when asked to', (
    tester,
  ) async {
    setSurface(tester, _surface);
    final c = makeController();
    await tester.pumpWidget(_inspector(c));
    const fills = 'Short text fills the note';
    final rect = addRect(c);
    await tester.pump();
    await tester.tap(find.text('Text').first);
    await tester.pump();
    expect(find.text(fills), findsNothing);

    c
      ..select([rect])
      ..run('edit.delete')
      ..run('insert.sticky');
    final id = c.selection.single!;
    c.apply([
      UpdateOp(id, {K.text: RichText.plain('Milk').toJson(), K.tFitMax: null}),
    ], label: 'Older');
    await tester.pump();
    await tester.tap(find.text('Text').first);
    await tester.pump();
    final own = _shape(c, id).textStyle.fontSize;
    expect(shownFontSize(c.scene, _shape(c, id)), own);

    await tester.ensureVisible(find.text(fills));
    await tester.tap(find.text(fills));
    await tester.pump();
    expect(shownFontSize(c.scene, _shape(c, id)), greaterThan(own));
    await tester.tap(find.text(fills));
    await tester.pump();
    expect(shownFontSize(c.scene, _shape(c, id)), own);
  });

  testWidgets('a connector gets route and ends, no fill', (tester) async {
    setSurface(tester, _surface);
    final c = makeController();
    await tester.pumpWidget(_inspector(c));
    c.insertConnector(
      const FreeEndpoint(Vec2(100, 100)),
      const FreeEndpoint(Vec2(400, 100)),
    );
    await tester.pump();
    expect(find.byType(MarkerButton), findsNWidgets(2));
    expect(find.byKey(const ValueKey('cmd:connector.elbow')), findsOneWidget);
    expect(find.byType(ColorPicker), findsOneWidget, reason: 'line colour');
    await tester.tap(find.byKey(const ValueKey('cmd:connector.elbow')));
    await tester.pump();
    final n = c.document.node(c.selection.single!)! as ConnectorNode;
    expect(n.route, RouteKind.elbow);
  });

  testWidgets('the Text tab edits the text style', (tester) async {
    setSurface(tester, _surface);
    final c = makeController();
    await tester.pumpWidget(_inspector(c));
    final id = addRect(c);
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('inspector:tabs')),
        matching: find.text('Text'),
      ),
    );
    await tester.pump();
    expect(find.byType(TextTab), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cmd:format.bold')));
    await tester.pump();
    expect(_shape(c, id).textStyle.bold, isTrue);
    await tester.tap(find.text('Grow'));
    await tester.pump();
    expect(_shape(c, id).textFit, TextFit.grow);
    await tester.tap(find.text('Caveat'));
    await tester.pump();
    expect(_shape(c, id).textStyle.font, 'Caveat');
  });

  testWidgets('a drag of the opacity slider is one undo step', (tester) async {
    setSurface(tester, _surface);
    final c = makeController();
    await tester.pumpWidget(_inspector(c));
    final id = addRect(c);
    await tester.pump();
    final slider = find.descendant(
      of: find.byType(StyleTab),
      matching: find.byType(ScrubSlider),
    );
    await tester.ensureVisible(slider.last);
    final g = await tester.startGesture(tester.getCenter(slider.last));
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(-10, 0));
      await tester.pump();
    }
    await g.up();
    await tester.pump();
    expect(_shape(c, id).opacity, lessThan(1));
    c.undo();
    expect(_shape(c, id).opacity, 1);
    expect(c.document.node(id), isNotNull);
  });

  testWidgets('a locked selection shows the hint', (tester) async {
    setSurface(tester, _surface);
    final c = makeController();
    await tester.pumpWidget(_inspector(c));
    addRect(c);
    c.run('arrange.lock');
    await tester.pump();
    expect(find.text(l10nOf('en').lockedSelectionHint), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cmd:arrange.lock')));
    await tester.pump();
    expect(find.byType(StyleTab), findsOneWidget);
  });

  testWidgets('Spanish labels', (tester) async {
    setSurface(tester, _surface);
    final c = makeController();
    await tester.pumpWidget(_inspector(c, locale: const Locale('es')));
    expect(find.text('Página'), findsOneWidget);
    addRect(c);
    await tester.pump();
    expect(overflowingFlexes(tester), isEmpty);
    expect(find.text('Organizar'), findsOneWidget);
  });
}
