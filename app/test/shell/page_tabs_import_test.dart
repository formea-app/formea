import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/shell/shell_controller.dart' show DrawioFlows;
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart' show PageTabs;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/drawio_files.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/overflow.dart';

void main() {
  for (final width in <double>[320, 390, 820, 1400]) {
    testWidgets(
      'four pages from draw.io at ${width.toInt()} px',
      variant: TargetPlatformVariant.only(
        width < 1000 ? TargetPlatform.iOS : TargetPlatform.macOS,
      ),
      (tester) async {
        await tester.runAsync(loadAppFonts);
        final services = await memoryServices(
          dialogs: FakeDialogs()..drawio = drawioFile('pages.drawio'),
          plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
          cloud: FakeCloud().account(),
        );
        final shell = await pumpApp(tester, services, width: width);
        await shell.importDrawio();
        await frames(tester, 16);
        final c = shell.active!.controller;
        final row = tester.getRect(find.byType(PageTabs));
        for (final (i, name) in [
          'Context',
          'Containers',
          'Network',
          'Deployment',
        ].indexed) {
          final tab = find.byKey(
            ValueKey('pageTab:${c.document.pages[i].id.value}'),
          );
          final r = tester.getRect(tab);
          expect(r.left, greaterThanOrEqualTo(row.left));
          expect(r.right, lessThanOrEqualTo(row.right));
          expect(
            find.descendant(of: tab, matching: find.text(name)),
            findsOneWidget,
          );
          if (i > 0) await tester.tap(tab);
          await frames(tester, 8);
          expect(c.pageIndex, i);
          final seen = c.camera.visibleRect(c.viewportSize);
          expect(
            c.document.allNodes
                .whereType<ShapeNode>()
                .where((n) => c.document.pageOf(n.id)?.id == c.pageId)
                .every((n) => seen.containsRect(c.scene.boundsOf(n.id))),
            isTrue,
            reason: name,
          );
        }
        for (final id in ['workspace:feedback', 'workspace:ai']) {
          final button = find.byKey(ValueKey(id));
          expect(button, findsOneWidget, reason: id);
          expect(tester.getRect(button).overlaps(row), isFalse, reason: id);
        }
        expect(find.byKey(const ValueKey('workspace:plus')), findsOneWidget);
        expect(overflowingFlexes(tester), isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
