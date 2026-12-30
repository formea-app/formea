import 'package:board_app/cloud/account_sheet.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';

void main() {
  group('Formea+ on the home screen', () {
    for (final width in testWidths) {
      testWidgets('shown to whoever can buy it at ${width.toInt()} px', (
        tester,
      ) async {
        final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
        final services = await memoryServices(plan: plan);
        await pumpApp(tester, services, width: width);
        await frames(tester);
        final pill = find.byKey(const ValueKey('home:plus'));
        expect(pill, findsOneWidget);
        expect(overflowingFlexes(tester), isEmpty);

        await tester.tap(pill);
        await frames(tester, 10);
        expect(find.byType(PlusSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('hidden once the plan is owned', (tester) async {
      final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
      final services = await memoryServices(plan: plan);
      await pumpApp(tester, services, width: 390);
      await frames(tester);
      expect(find.byKey(const ValueKey('home:plus')), findsOneWidget);

      await tester.runAsync(() async => plan.buy((await plan.offers()).first));
      await frames(tester);
      expect(plan.isPlus, isTrue);
      expect(find.byKey(const ValueKey('home:plus')), findsNothing);
    });

    testWidgets('hidden in a build that cannot sell', (tester) async {
      final services = await memoryServices(plan: PlanStore.memory());
      await pumpApp(tester, services, width: 390);
      await frames(tester);
      expect(find.byKey(const ValueKey('home:plus')), findsNothing);
    });
  });

  group('AI in every document', () {
    for (final width in testWidths) {
      for (final profile in [
        BoardProfile.notebook,
        BoardProfile.board,
        BoardProfile.diagram,
      ]) {
        testWidgets('always in the top bar: $profile at ${width.toInt()} px', (
          tester,
        ) async {
          final services = await memoryServices(
            plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
            cloud: FakeCloud().account(),
          );
          final shell = await pumpApp(tester, services, width: width);
          shell.newDocument(profile: profile);
          await frames(tester, 10);
          expect(find.byKey(const ValueKey('workspace:ai')), findsOneWidget);
          expect(overflowingFlexes(tester), isEmpty);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('a tap without an account goes straight to the prices', (
      tester,
    ) async {
      final services = await memoryServices(
        plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
        cloud: FakeCloud().account(),
      );
      final shell = await pumpApp(tester, services, width: 390);
      shell.newDocument(profile: BoardProfile.diagram);
      await frames(tester, 10);
      await tester.tap(find.byKey(const ValueKey('workspace:ai')));
      await frames(tester, 10);
      expect(find.byType(AccountSheet), findsNothing);
      expect(find.byType(PlusSheet), findsOneWidget);
    });

    testWidgets('absent in a build without a cloud', (tester) async {
      final services = await memoryServices();
      final shell = await pumpApp(tester, services, width: 390);
      shell.newDocument(profile: BoardProfile.board);
      await frames(tester, 10);
      expect(find.byKey(const ValueKey('workspace:ai')), findsNothing);
    });
  });
}
