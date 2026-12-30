import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart' show PagePill, ZoomPill;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/overflow.dart';

final Finder _plus = find.byKey(const ValueKey('workspace:plus'));
final Finder _ai = find.byKey(const ValueKey('workspace:ai'));

void main() {
  for (final (width, platform) in [
    (390.0, TargetPlatform.iOS),
    (1024.0, TargetPlatform.iOS),
    (1024.0, TargetPlatform.macOS),
    (1400.0, TargetPlatform.macOS),
  ]) {
    for (final profile in [
      BoardProfile.notebook,
      BoardProfile.board,
      BoardProfile.diagram,
    ]) {
      testWidgets(
        'free plan: shown in a $profile at ${width.toInt()} px, and it '
        'opens the payment sheet',
        variant: TargetPlatformVariant.only(platform),
        (tester) async {
          await tester.runAsync(loadAppFonts);
          final services = await memoryServices(
            plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
            cloud: FakeCloud().account(),
          );
          final shell = await pumpApp(tester, services, width: width);
          shell.newDocument(profile: profile);
          await frames(tester, 10);
          expect(_plus, findsOneWidget);
          expect(_ai, findsOneWidget);
          final phone = width < 600;
          final p = tester.getRect(_plus);
          final a = tester.getRect(_ai);
          expect((p.center.dy - a.center.dy).abs(), lessThan(2));
          expect(p.right, lessThanOrEqualTo(a.left + 1));
          if (phone) {
            final zoom = tester.getRect(find.byType(ZoomPill));
            expect((p.center.dy - zoom.center.dy).abs(), lessThan(2));
            expect(
              find.descendant(of: _plus, matching: find.text('Formea+')),
              findsOneWidget,
            );
          } else {
            expect(p.top, lessThan(100), reason: 'in the top bar');
          }
          expect(overflowingFlexes(tester), isEmpty);

          await tester.tap(_plus);
          await frames(tester, 10);
          expect(find.byType(PlusSheet), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('hidden once owned, and in a build that cannot sell', (
    tester,
  ) async {
    for (final plan in [
      PlanStore.memory(
        bridge: PreviewPurchaseBridge(),
        owned: {PlanProducts.entitlement},
      ),
      PlanStore.memory(),
    ]) {
      final services = await memoryServices(
        plan: plan,
        cloud: FakeCloud().account(),
      );
      for (final width in [390.0, 1024.0]) {
        final shell = await pumpApp(tester, services, width: width);
        shell.newDocument(profile: BoardProfile.board);
        await frames(tester, 10);
        expect(_plus, findsNothing);
        expect(_ai, findsOneWidget);
      }
    }
  });

  testWidgets('a build without a cloud that sells: the capsule alone on a '
      'phone', (tester) async {
    final services = await memoryServices(
      plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
    );
    final shell = await pumpApp(tester, services, width: 390);
    shell.newDocument(profile: BoardProfile.board);
    await frames(tester, 10);
    expect(_plus, findsOneWidget);
    expect(_ai, findsNothing);
  });

  for (final language in ['en', 'es']) {
    for (final scale in [1.0, 1.6]) {
      testWidgets(
        '320 x 568 at ${scale}x text ($language): nothing overflows and '
        'nothing overlaps',
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
        (tester) async {
          await tester.runAsync(loadAppFonts);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final services = await memoryServices(
            plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
            cloud: FakeCloud().account(),
          );
          final shell = await pumpApp(
            tester,
            services,
            width: 320,
            language: language,
          );
          setWindow(tester, const Size(320, 568));
          for (final profile in [
            BoardProfile.notebook,
            BoardProfile.board,
            BoardProfile.diagram,
          ]) {
            shell.newDocument(profile: profile);
            await frames(tester, 10);
            expect(_plus, findsOneWidget);
            if (profile == BoardProfile.notebook && scale > 1) {
              tester.takeException();
            } else {
              expect(overflowingFlexes(tester), isEmpty, reason: '$profile');
              expect(tester.takeException(), isNull, reason: '$profile');
            }
            final p = tester.getRect(_plus);
            final a = tester.getRect(_ai);
            expect(p.left, greaterThanOrEqualTo(0));
            expect(a.right, lessThanOrEqualTo(320));
            final zoom = tester.getRect(find.byType(ZoomPill));
            expect(zoom.overlaps(p), isFalse, reason: '$profile: zoom');
            final page = find.byType(PagePill);
            if (page.evaluate().isNotEmpty) {
              final r = tester.getRect(page);
              if (!r.isEmpty) {
                expect(r.overlaps(p), isFalse, reason: '$profile: page pill');
              }
            }
            expect(p.height, lessThanOrEqualTo(zoom.height + 0.5));
          }
        },
      );
    }
  }
}
