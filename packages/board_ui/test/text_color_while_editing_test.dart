import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart' hide RichText;
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

class _EditingCanvas extends StatefulWidget {
  const _EditingCanvas(this.c, {super.key});
  final EditorController c;
  @override
  State<_EditingCanvas> createState() => _EditingCanvasState();
}

class _EditingCanvasState extends State<_EditingCanvas> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus && widget.c.textEdit != null) {
        widget.c.commitTextEdit();
      }
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 10,
      height: 10,
      child: EditableText(
        controller: TextEditingController(),
        focusNode: _focus,
        style: const TextStyle(),
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF000000),
      ),
    ),
  );

  void focus() => _focus.requestFocus();
}

void main() {
  for (final typedFirst in [false, true]) {
    testWidgets('a colour picked while typing styles the text and keeps the '
        'edit open (${typedFirst ? 'text typed' : 'box still empty'})', (
      tester,
    ) async {
      setSurface(tester, const Size(390, 844));
      final c = makeController();
      final canvasKey = GlobalKey<_EditingCanvasState>();
      await tester.pumpWidget(
        host(
          BoardWorkspace(
            controller: c,
            initialDensity: BoardDensity.touch,
            canvasBuilder: (context, h) => _EditingCanvas(c, key: canvasKey),
            title: const Text('Plan'),
          ),
        ),
      );
      final id = c.createTextAt(const Vec2(200, 300));
      if (typedFirst) c.updateTextEdit(RichText.plain('Hola'));
      canvasKey.currentState!.focus();
      await tester.pump();
      expect(c.textEdit, isNotNull);

      await tester.tap(
        find.descendant(
          of: find.byType(TextEditBar),
          matching: find.byType(TextColorButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        c.textEdit,
        isNotNull,
        reason: 'opening the picker keeps the edit',
      );

      final swatches = find.descendant(
        of: find.byType(ColorPicker),
        matching: find.byType(ChromeButton),
      );
      await tester.tap(swatches.at(3));
      await tester.pumpAndSettle();

      expect(c.textEdit, isNotNull, reason: 'the keyboard stays up');
      final n = c.document.node(id);
      expect(n, isNotNull, reason: 'the box is not deleted');
      expect(
        (n! as ShapeNode).props[K.tColor],
        isNot(anyOf(isNull, '#1F2328')),
      );
    });
  }
}
