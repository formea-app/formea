import 'dart:ui' show Tristate;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart'
    hide kMiddleButton, kPrimaryButton, kSecondaryButton;
import 'package:board_view/src/canvas/layer_painter.dart' show BoardLayer;
import 'package:flutter/material.dart' hide RichText;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../render/test_shapes.dart';
import '../render/test_support.dart';
import 'canvas_rig.dart';

void main() {
  setUpAll(loadBoardFontsForTest);

  late EditorController c;
  setUp(() => c = newController(shapes: testRegistry()));
  tearDown(() => c.dispose());

  NodeId rect(Vec2 center, {double w = 160, double h = 80}) =>
      c.insertShape('basic.rect', center: center, w: w, h: h, select: false);

  ShapeNode shape(NodeId id) => c.document.node(id)! as ShapeNode;

  final field = find.byType(EditableText);

  EditableTextState fieldState(WidgetTester tester) =>
      tester.state<EditableTextState>(field);

  testWidgets('a double click edits the text in place; Escape commits it '
      'as one undo step', (tester) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(300, 200));
    await tester.pump();
    expect(field, findsNothing);

    await PointerScript(tester).doubleClick(const Offset(300, 200));
    await tester.pump();
    expect(c.textEdit?.nodeId, id);
    expect(field, findsOneWidget);
    expect(fieldState(tester).widget.focusNode.hasFocus, isTrue);

    await tester.enterText(field, 'Hello');
    await tester.pump();
    expect(shape(id).text.plainText, 'Hello');
    await tester.enterText(field, 'Hello board');
    await tester.pump();
    expect(shape(id).text.plainText, 'Hello board');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(c.textEdit, isNull);
    expect(field, findsNothing);
    expect(shape(id).text.plainText, 'Hello board');
    expect(c.history.undoLabel, 'Edit text');
    c.undo();
    expect(shape(id).text.plainText, isEmpty);
  });

  testWidgets('assistive technology finds the field beside the canvas, not '
      'inside it, and with the keyboard', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBoard(tester, c);
    final id = rect(const Vec2(300, 200));
    await tester.tapAt(const Offset(300, 200));
    await tester.pump();
    await tester.pump();
    SemanticsNode canvas() =>
        tester.getSemantics(find.byKey(const ValueKey(BoardLayer.scene)));
    expect(canvas().flagsCollection.isFocused, Tristate.isTrue);
    expect(canvas().childrenCount, 0);
    final before = canvas().id;
    c.beginTextEdit(id);
    await tester.pump();
    await tester.pump();
    final typed = tester.getSemantics(field);
    expect(typed.flagsCollection.isTextField, isTrue);
    expect(typed.flagsCollection.isEnabled, Tristate.isTrue);
    expect(typed.flagsCollection.isFocused, Tristate.isTrue);
    expect(canvas().id, before);
    expect(canvas().childrenCount, 0);
    expect(canvas().flagsCollection.isFocused, Tristate.isFalse);
    semantics.dispose();
  });

  testWidgets('keys typed into the field do not reach the tools', (
    tester,
  ) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(300, 200));
    c.beginTextEdit(id);
    await tester.pump();
    for (final key in [
      LogicalKeyboardKey.keyR,
      LogicalKeyboardKey.keyP,
      LogicalKeyboardKey.space,
    ]) {
      await tester.sendKeyEvent(key);
    }
    expect(c.toolId, 'select');
    expect(c.textEdit?.nodeId, id);
  });

  testWidgets('primary + Enter commits', (tester) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(300, 200));
    c.beginTextEdit(id);
    await tester.pump();
    await tester.enterText(field, 'Done');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(c.textEdit, isNull);
    expect(shape(id).text.plainText, 'Done');
  });

  testWidgets('losing the focus commits', (tester) async {
    final panel = FocusNode();
    addTearDown(panel.dispose);
    await pumpBoard(
      tester,
      c,
      wrap: (board) => Column(
        children: [
          Focus(focusNode: panel, child: const SizedBox(height: 10)),
          Expanded(child: board),
        ],
      ),
    );
    final id = rect(const Vec2(300, 200));
    c.beginTextEdit(id);
    await tester.pump();
    await tester.enterText(field, 'Kept');
    panel.requestFocus();
    await tester.pump();
    expect(c.textEdit, isNull);
    expect(field, findsNothing);
    expect(shape(id).text.plainText, 'Kept');
  });

  testWidgets('a click on the canvas commits and gives the keyboard back to '
      'the canvas', (tester) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(300, 200));
    c.beginTextEdit(id);
    await tester.pump();
    await tester.enterText(field, 'Kept');
    await PointerScript(tester).click(const Offset(700, 500));
    await tester.pump();
    expect(c.textEdit, isNull);
    expect(shape(id).text.plainText, 'Kept');
    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    expect(c.toolId, 'pen');
  });

  testWidgets('a press inside the field stays in the field', (tester) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(300, 200));
    c.beginTextEdit(id);
    await tester.pump();
    await tester.enterText(field, 'Some words');
    await tester.pump();
    final before = shape(id);
    await PointerScript(tester).drag(
      tester.getCenter(field),
      tester.getCenter(field) + const Offset(30, 0),
    );
    await tester.pump();
    expect(c.textEdit?.nodeId, id);
    expect(fieldState(tester).widget.focusNode.hasFocus, isTrue);
    expect(shape(id).x, before.x);
  });

  testWidgets('typing with one shape selected starts editing its text', (
    tester,
  ) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(300, 200));
    await PointerScript(tester).click(const Offset(300, 200));
    await tester.pump();
    expect(c.selection.ids, [id]);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA, character: 'a');
    await tester.pump();
    expect(c.textEdit?.nodeId, id);
    expect(shape(id).text.plainText, 'a');
    final state = fieldState(tester);
    expect(state.textEditingValue.text, 'a');
    expect(
      state.textEditingValue.selection,
      const TextSelection.collapsed(offset: 1),
    );
    expect(state.widget.focusNode.hasFocus, isTrue);
    await tester.enterText(field, 'ab');
    await tester.pump();
    expect(shape(id).text.plainText, 'ab');
  });

  testWidgets('an outside change of the text resets the field', (tester) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(300, 200));
    c.beginTextEdit(id);
    await tester.pump();
    c.updateTextEdit(RichText.plain('From elsewhere'));
    await tester.pump();
    expect(fieldState(tester).textEditingValue.text, 'From elsewhere');
  });

  for (final zoom in [0.25, 4.0]) {
    testWidgets('at ${(zoom * 100).round()} % the field breaks lines where '
        'the text is painted, and sits on it', (tester) async {
      await pumpBoard(tester, c);
      final id = rect(const Vec2(300, 200), w: 120, h: 160);
      c.camera = Camera(
        origin: zoom > 1 ? const Vec2(250, 160) : Vec2.zero,
        zoom: zoom,
      );
      c.beginTextEdit(id);
      await tester.pump();
      const text =
          'The quick brown fox jumps over the lazy dog near the old river bank';
      await tester.enterText(field, text);
      await tester.pump();

      final layout = c.scene.textLayout(shape(id))!;
      final painted = [
        for (final line in layout.result.lines)
          line.runs.map((r) => r.text).join().trimRight(),
      ];
      expect(painted.length, greaterThanOrEqualTo(3));

      final editable = fieldState(tester).renderEditable;
      expect(fieldLines(editable, text), painted);
      expect(editable.size.height, closeTo(layout.result.height, 0.5));

      final page = shape(id).toPage.apply(layout.origin);
      final expected = screenOf(c, page);
      final actual = editable.localToGlobal(Offset.zero);
      expect(actual.dx, closeTo(expected.dx, 1));
      expect(actual.dy, closeTo(expected.dy, 1));
      for (var i = 0, start = 0; i < painted.length; i++) {
        final caret = editable.getLocalRectForCaret(
          TextPosition(offset: start),
        );
        expect(
          caret.left,
          closeTo(layout.result.lines[i].x, 0.5),
          reason: 'line $i',
        );
        start = editable.getLineAtOffset(TextPosition(offset: start)).end;
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    });
  }

  testWidgets('turned text (textTurns: 3) is typed in place, reading bottom '
      'to top', (tester) async {
    await pumpBoard(tester, c);
    final id = c.insertShape(
      'test.lane',
      center: const Vec2(300, 250),
      w: 200,
      h: 160,
      select: false,
    );
    c.camera = const Camera(origin: Vec2(100, 100), zoom: 2);
    c.beginTextEdit(id);
    await tester.pump();
    final s = c.textEdit!;
    expect(s.rotation, 270);

    await tester.enterText(field, 'Lane');
    await tester.pump();
    expect(shape(id).text.plainText, 'Lane');
    final layout = c.scene.textLayout(shape(id))!;
    expect(s.box.width, closeTo(layout.box.width, 1e-9));
    expect(s.box.height, closeTo(layout.box.height, 1e-9));
    expect(s.box.width, greaterThan(s.box.height));

    final editable = fieldState(tester).renderEditable;
    final o = editable.localToGlobal(Offset.zero);
    final along = editable.localToGlobal(const Offset(10, 0)) - o;
    expect(along.dx, closeTo(0, 1e-6));
    expect(along.dy, closeTo(-20, 1e-6));
    final page = shape(id).toPage.apply(layout.frame.apply(layout.origin));
    final expected = screenOf(c, page);
    expect(o.dx, closeTo(expected.dx, 1));
    expect(o.dy, closeTo(expected.dy, 1));
    final painted = layout.result.lines.map(
      (l) => l.runs.map((r) => r.text).join().trimRight(),
    );
    expect(fieldLines(editable, 'Lane'), painted.toList());
  });
}

List<String> fieldLines(RenderEditable editable, String text) {
  final lines = <String>[];
  var offset = 0;
  while (offset < text.length) {
    final line = editable.getLineAtOffset(TextPosition(offset: offset));
    final end = line.end > offset ? line.end : offset + 1;
    lines.add(text.substring(offset, end).trimRight());
    offset = end;
  }
  return lines;
}
