import 'package:board_app/ai/ai_sheet.dart';
import 'package:board_app/cloud/account_sheet.dart';
import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/plus_welcome.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/plus_welcome.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  for (final width in [390.0, 1024.0]) {
    testWidgets(
      'AI with no account on the free plan: straight to the prices, then '
      'the AI (${width.toInt()} wide)',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        final cloud = FakeCloud();
        final CloudAccount account = cloud.account();
        final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
        final shell = await pumpApp(
          tester,
          await memoryServices(cloud: account, plan: plan),
          width: width,
        );
        shell.newDocument(profile: BoardProfile.diagram);
        await frames(tester, 12);
        await tester.tap(_key('workspace:ai'));
        await frames(tester, 12);
        expect(find.byType(AccountSheet), findsNothing);
        expect(find.byType(PlusSheet), findsOneWidget);

        await tester.tap(_key('plus:buy'));
        await frames(tester, 20);
        await tester.pumpAndSettle(const Duration(milliseconds: 50));
        expect(find.byType(PlusWelcome), findsOneWidget);
        await startAfterWelcome(tester);
        await tester.pumpAndSettle(const Duration(milliseconds: 50));
        expect(find.byType(AccountSheet), findsNothing);
        expect(find.byType(PlusSheet), findsNothing);
        expect(find.byType(AiSheet), findsOneWidget);
        expect(account.isDeviceAccount, isTrue);
        expect(cloud.to('/api/plan/refresh'), hasLength(1));
      },
    );
  }
}
