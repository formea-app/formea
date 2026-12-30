import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart' as ed;
import 'package:board_editor/board_editor.dart'
    hide kPrimaryButton, kSecondaryButton;
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/overflow.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  for (final size in const [Size(360, 640), Size(390, 844)]) {
    for (final locale in testLocales) {
      final name =
          '${size.width.toInt()}×${size.height.toInt()}, '
          '${locale.languageCode}';

      testWidgets('touch chrome without overflow: $name', (tester) async {
        setSurface(tester, size);
        final c = makeController();
        await tester.pumpWidget(
          host(
            BoardWorkspace(
              controller: c,
              canvas: const FakeCanvas(),
              initialDensity: BoardDensity.touch,
              onInsertPicture: (_, _) {},
              leading: const BackButtonIcon(),
              title: const Text('Quarterly architecture review'),
            ),
            locale: locale,
          ),
        );
        addRect(c, center: const Vec2(150, 200));
        await tester.pump();

        Future<void> check(String step) async {
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: step);
          expect(overflowingFlexes(tester), isEmpty, reason: step);
        }

        Future<void> closeSheet() async {
          while (find.byType(BoardSheet).evaluate().isNotEmpty) {
            await tester.fling(
              _key('sheet:handle').last,
              const Offset(0, 500),
              3000,
            );
            await tester.pumpAndSettle();
          }
        }

        await check('contextual bar');
        expect(find.byType(ContextualBar), findsOneWidget);

        await tester.tap(_key('bar:more'));
        await check('More sheet, half');
        await tester.tap(_key('sheet:handle'));
        await check('More sheet, full');
        await closeSheet();

        await tester.tap(_key('topbar:menu'));
        await check('overflow menu');
        await tester.tapAt(Offset(5, size.height - 20));
        await tester.pumpAndSettle();

        if (size.width < insertInBarMin) {
          await tester.tap(_key('topbar:menu'));
          await tester.pumpAndSettle();
          await tester.tap(_key('menu:insert'));
        } else {
          await tester.tap(_key('topbar:insert'));
        }
        await check('Insert sheet');
        await tester.tap(_key('insert:shape'));
        await check('quick insert sheet');
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();

        for (final phase in [PointerPhase.down, PointerPhase.up]) {
          c.pointer(
            PointerInput(
              pointer: 4,
              phase: phase,
              position: c.camera.toScreen(const Vec2(150, 200)),
              buttons: phase == PointerPhase.down ? ed.kSecondaryButton : 0,
            ),
          );
        }
        await check('node menu sheet');
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();

        await tester.tap(_key('topbar:menu'));
        await tester.pumpAndSettle();
        await tester.tap(_key('menu:library'));
        await check('libraries sheet');
        await closeSheet();

        c.select({c.document.allNodes.whereType<ShapeNode>().first.id});
        c.run('edit.editText');
        await check('text controls');
        expect(_key('textbar'), findsOneWidget);
        expect(_key('topbar:done'), findsOneWidget);
      });
    }
  }
}
