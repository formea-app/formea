import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notebook/notebook_rig.dart';
import 'support/harness.dart';
import 'support/overflow.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

final Finder _dockSticky = _key('dock:insert.sticky');
final Finder _fill = _key('style:fill');

List<String> _offered(WidgetTester tester) => [
  for (final dot in tester.widgetList<SwatchDot>(
    find.descendant(
      of: find.byType(ColorPicker),
      matching: find.byType(SwatchDot),
    ),
  ))
    if (dot.value case SwatchColor(:final color)) color.toHex(),
];

Finder _swatch(String hex) => find.descendant(
  of: find.byType(ColorPicker),
  matching: find.byWidgetPredicate(
    (w) =>
        w is ChromeButton &&
        w.child is SwatchDot &&
        switch ((w.child! as SwatchDot).value) {
          SwatchColor(:final color) => color.toHex() == hex,
          _ => false,
        },
  ),
);

Future<void> _open(
  WidgetTester tester,
  EditorController c, {
  Size size = const Size(390, 844),
  double keyboard = 0,
  Locale locale = const Locale('en'),
}) async {
  setSurface(tester, size);
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.resetViewInsets);
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        controller: c,
        initialDensity: BoardDensity.touch,
        canvas: BoardView(controller: c),
        title: const Text('Plan'),
        phoneCornerAbove: const ChromeButton(
          key: ValueKey('corner'),
          tooltip: 'corner',
          icon: Icons.message,
        ),
      ),
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
}

List<ShapeNode> _notes(EditorController c) => [
  for (final n in c.document.allNodes.whereType<ShapeNode>())
    if (n.shape == stickyShapeId) n,
];

void main() {
  testWidgets('three notes in three colours with their text: no double tap, '
      'no sheet', (tester) async {
    final c = makeController();
    addTearDown(c.dispose);
    await _open(tester, c);
    for (final (word, hex) in const [
      ('Buy', '#FFE066'),
      ('Cook', '#FF9EC4'),
      ('Eat', '#9BE39B'),
    ]) {
      await tester.tap(_dockSticky);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isTrue, reason: word);
      await tester.enterText(
        find.descendant(
          of: find.byType(BoardView),
          matching: find.byType(EditableText),
        ),
        word,
      );
      if (_notes(c).last.fill.toJson() != hex) {
        await tester.tap(_fill);
        await tester.pumpAndSettle();
        await tester.tap(_swatch(hex));
        await tester.pumpAndSettle();
        expect(find.byType(ColorPicker), findsNothing);
        expect(tester.testTextInput.isVisible, isTrue, reason: word);
      }
      expect(c.textEdit, isNotNull, reason: word);
      await tester.tap(_key('topbar:done'));
      await tester.pumpAndSettle();
    }
    expect(
      [for (final n in _notes(c)) (n.text.plainText, n.fill.toJson())],
      const [('Buy', '#FFE066'), ('Cook', '#FF9EC4'), ('Eat', '#9BE39B')],
    );
  });

  testWidgets('a notebook with the pen in hand does the same', (tester) async {
    final c = notebookController(pages: 1);
    addTearDown(c.dispose);
    await _open(tester, c);
    c.setTool('pen');
    await tester.pumpAndSettle();
    await tester.tap(_dockSticky);
    await tester.pumpAndSettle();
    expect(c.textEdit?.nodeId, _notes(c).single.id);
    expect(_fill, findsOneWidget);
  });

  testWidgets('the seven colours of notes, while writing and after', (
    tester,
  ) async {
    final c = makeController();
    addTearDown(c.dispose);
    final seven = [for (final p in c.profile.style.stickyPalette) p.toHex()];
    expect(seven, hasLength(7));
    await _open(tester, c, keyboard: 336);
    await tester.tap(_dockSticky);
    await tester.pumpAndSettle();
    await tester.tap(_fill);
    await tester.pumpAndSettle();
    expect(_offered(tester), seven);
    expect(
      tester.getRect(find.byType(ColorPicker)).bottom,
      lessThan(844 - 336),
    );
    await tester.tapAt(const Offset(4, 300));
    await tester.pumpAndSettle();
    await tester.tap(_key('topbar:done'));
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();

    expect(find.byType(ContextualBar), findsOneWidget);
    await tester.tap(_fill);
    await tester.pumpAndSettle();
    expect(_offered(tester), seven);
    await tester.tap(_swatch('#8FC7FF'));
    await tester.pumpAndSettle();
    expect(_notes(c).single.fill.toJson(), '#8FC7FF');
  });

  testWidgets('a shape, or a note and a shape, keep the colours of shapes', (
    tester,
  ) async {
    final c = makeController();
    addTearDown(c.dispose);
    await _open(tester, c);
    final shapes = [
      for (final p in [
        ...c.profile.style.shapePalette,
        ...c.profile.style.shapeTints,
      ])
        p.toHex(),
    ];
    final note = c.insertShape(stickyShapeId, center: const Vec2(150, 200));
    final box = c.insertShape('basic.rect', center: const Vec2(150, 450));
    for (final ids in [
      [box],
      [note, box],
    ]) {
      c.select(ids);
      await tester.pumpAndSettle();
      await tester.tap(_fill);
      await tester.pumpAndSettle();
      expect(_offered(tester), shapes);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the Style tab has the note colours first and the rest after', (
    tester,
  ) async {
    final c = makeController();
    addTearDown(c.dispose);
    setSurface(tester, const Size(320, 900));
    c.insertShape(stickyShapeId);
    await tester.pumpWidget(
      host(SingleChildScrollView(child: StyleTab(controller: c))),
    );
    final style = c.profile.style;
    expect(_offered(tester).take(17), [
      for (final p in [...style.stickyPalette, ...style.shapePalette])
        p.toHex(),
    ]);
  });

  for (final width in const [320.0, 360.0, 390.0]) {
    testWidgets('${width.toInt()} px: no control of a note is out of the bar', (
      tester,
    ) async {
      final c = makeController();
      addTearDown(c.dispose);
      await _open(
        tester,
        c,
        size: Size(width, 640),
        keyboard: 250,
        locale: const Locale('es'),
      );
      await tester.tap(_dockSticky);
      await tester.pumpAndSettle();
      expect(overflowingFlexes(tester), isEmpty);
      final corner = tester.getRect(_key('corner'));
      expect(corner.right, lessThanOrEqualTo(width - 8));
      final controls = find.descendant(
        of: find.byType(TextEditBar),
        matching: find.byWidgetPredicate(
          (w) => w is ChromeButton && w.key != const ValueKey('corner'),
        ),
      );
      expect(controls, findsNWidgets(5));
      for (final e in controls.evaluate()) {
        final box = tester.getRect(find.byWidget(e.widget));
        expect(box.width, greaterThanOrEqualTo(dockMinSlot));
        expect(box.left, greaterThanOrEqualTo(8));
        expect(box.right, lessThanOrEqualTo(corner.left - 3));
      }
    });
  }
}
