import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';

const List<(Size, double)> _phones = [
  (Size(320, 640), 250),
  (Size(390, 844), 336),
  (Size(667, 375), 206),
  (Size(844, 390), 200),
  (Size(932, 430), 209),
];

Rect _caret(WidgetTester tester) {
  final field = find.descendant(
    of: find.byType(BoardView),
    matching: find.byType(EditableText),
  );
  final state = tester.state<EditableTextState>(field);
  final render = state.renderEditable;
  final at = state.textEditingValue.selection.extent;
  return MatrixUtils.transformRect(
    render.getTransformTo(null),
    render.getLocalRectForCaret(at),
  );
}

void main() {
  for (final (size, keyboard) in _phones) {
    for (final profile in [BoardProfile.board, BoardProfile.notebook]) {
      for (final what in ['basic.rect', 'note.sticky']) {
        testWidgets(
          '${size.width.toInt()}x${size.height.toInt()} ${profile.name} $what',
          (tester) async {
            final account = FakeCloud().account();
            await account.restore();
            final shell = await pumpApp(
              tester,
              await memoryServices(cloud: account),
            );
            setWindow(tester, size);
            await frames(tester);
            final c = shell.newDocument(profile: profile).controller;
            await frames(tester, 14);
            final id = c.insertShape(what);
            await frames(tester, 6);
            c.beginTextEdit(id);
            tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
            addTearDown(tester.view.resetViewInsets);
            await frames(tester, 20);

            final caret = _caret(tester);
            final bars = tester.getRect(find.byType(WorkspaceTopBar));
            expect(caret.top, greaterThanOrEqualTo(bars.bottom));
            expect(caret.bottom, lessThanOrEqualTo(size.height - keyboard));
            final hits = tester.hitTestOnBinding(caret.center).path;
            expect(
              hits.any((h) => h.target is RenderEditable),
              isTrue,
              reason: 'something lies over the caret at $caret',
            );
            expect(tester.takeException(), isNull);
          },
          variant: TargetPlatformVariant.only(TargetPlatform.iOS),
        );
      }
    }
  }
}
