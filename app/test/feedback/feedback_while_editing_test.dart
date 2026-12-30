import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';

final Finder _button = find.byKey(const ValueKey('workspace:feedback'));

enum _Edit { nothing, pen, selection, text, note }

const List<(Size, double)> _windows = [
  (Size(320, 640), 250),
  (Size(390, 844), 336),
  (Size(844, 390), 200),
  (Size(667, 375), 206),
  (Size(744, 1133), 320),
  (Size(1024, 768), 380),
  (Size(1440, 900), 0),
];

Future<ShellController> _open(
  WidgetTester tester,
  Size size,
  BoardProfile profile,
) async {
  final account = FakeCloud().account();
  await account.restore();
  final shell = await pumpApp(tester, await memoryServices(cloud: account));
  setWindow(tester, size);
  await frames(tester);
  shell.newDocument(profile: profile);
  await frames(tester, 14);
  return shell;
}

Future<void> _start(
  WidgetTester tester,
  EditorController c,
  _Edit edit,
  double keyboard,
) async {
  switch (edit) {
    case _Edit.nothing:
      break;
    case _Edit.pen:
      c.setTool('pen');
    case _Edit.selection:
      c.insertShape('basic.rect');
    case _Edit.text:
      c.insertShape('basic.rect');
      c.beginTextEdit(c.selection.ids.single);
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    case _Edit.note:
      c.run('insert.sticky');
      expect(c.textEdit, isNotNull);
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  }
  await frames(tester, 10);
}

void main() {
  final phoneOrTablet = TargetPlatformVariant.only(TargetPlatform.iOS);

  for (final (size, keyboard) in _windows) {
    for (final profile in [BoardProfile.board, BoardProfile.notebook]) {
      testWidgets('in reach all through an edit: '
          '${size.width.toInt()}x${size.height.toInt()} ${profile.name}', (
        tester,
      ) async {
        final shell = await _open(tester, size, profile);
        for (final edit in _Edit.values) {
          await _start(tester, shell.active!.controller, edit, keyboard);
          expect(_button, findsOneWidget, reason: edit.name);
          expect(_button.hitTestable(), findsOneWidget, reason: edit.name);
          final up = edit.index >= _Edit.text.index ? keyboard : 0.0;
          final rect = tester.getRect(_button);
          expect(
            rect.bottom,
            lessThanOrEqualTo(size.height - up),
            reason: edit.name,
          );
          expect(rect.left, greaterThanOrEqualTo(0), reason: edit.name);
          expect(rect.right, lessThanOrEqualTo(size.width), reason: edit.name);
          expect(overflowingFlexes(tester), isEmpty, reason: edit.name);
          expect(tester.takeException(), isNull, reason: edit.name);
        }
      }, variant: phoneOrTablet);
    }
  }

  testWidgets('opening it while typing keeps what was typed', (tester) async {
    const size = Size(390, 844);
    final shell = await _open(tester, size, BoardProfile.board);
    final c = shell.active!.controller;
    await _start(tester, c, _Edit.text, 336);
    await tester.enterText(
      find.descendant(
        of: find.byType(BoardView),
        matching: find.byType(EditableText),
      ),
      'half a sentence',
    );
    await frames(tester);

    await tester.tap(_button);
    await frames(tester, 14);
    expect(find.byKey(const ValueKey('feedback:text')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await frames(tester, 14);
    expect(find.byKey(const ValueKey('feedback:text')), findsNothing);
    c.commitTextEdit();
    await frames(tester);
    expect(documentJson(c.document), contains('half a sentence'));
  }, variant: phoneOrTablet);
}
