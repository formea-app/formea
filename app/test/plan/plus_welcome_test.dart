import 'dart:async';

import 'package:board_app/ai/ai_sheet.dart';
import 'package:board_app/packs/library_manager.dart';
import 'package:board_app/plan/plan.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/plus_welcome.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_app/video/video_export_sheet.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fake_video.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/overflow.dart';
import '../support/plus_welcome.dart';
import 'plan_store_test.dart' show ScriptedBridge;

Finder _key(String key) => find.byKey(ValueKey(key));

final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);

Future<bool> Function() _offer(
  WidgetTester tester,
  ShellController shell, [
  PlusFeature feature = PlusFeature.documentTemplates,
]) {
  bool? answer;
  unawaited(shell.offerPlus!(feature).then((v) => answer = v));
  return () async {
    await frames(tester, 12);
    return answer!;
  };
}

Future<void> _buy(WidgetTester tester) async {
  await frames(tester, 12);
  await tester.ensureVisible(_key('plus:buy'));
  await tester.tap(_key('plus:buy'));
  await frames(tester, 12);
}

void main() {
  for (final (platform, width) in [
    (TargetPlatform.iOS, 390.0),
    (TargetPlatform.macOS, 1024.0),
  ]) {
    testWidgets(
      '${platform.name} $width: the welcome follows a purchase once, and '
      'Start answers yes',
      variant: TargetPlatformVariant.only(platform),
      (tester) async {
        final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
        final shell = await pumpApp(
          tester,
          await memoryServices(plan: plan),
          width: width,
        );
        final answer = _offer(tester, shell);
        await _buy(tester);
        expect(find.byType(PlusSheet), findsNothing);
        expect(find.text('Welcome to Formea+'), findsOneWidget);
        expect(_key('plusWelcome:benefit:papers'), findsOneWidget);
        expect(_key('plusWelcome:benefit:templates'), findsOneWidget);
        expect(_key('plusWelcome:benefit:libraries'), findsOneWidget);
        final welcome = tester.widget<PlusWelcome>(find.byType(PlusWelcome));
        expect(welcome.fullScreen, platform == TargetPlatform.iOS);
        final size = tester.getSize(find.byType(PlusWelcome));
        if (platform == TargetPlatform.iOS) {
          expect(size.width, width);
        } else {
          expect(size.width, lessThan(width * 0.8));
        }
        await startAfterWelcome(tester);
        expect(await answer(), isTrue);
        expect(find.byType(PlusWelcome), findsNothing);

        unawaited(
          showPlusSheet(tester.element(find.byType(Navigator).first), plan),
        );
        await frames(tester, 12);
        await tester.tap(_key('plus:done'));
        await frames(tester, 12);
        expect(find.byType(PlusWelcome), findsNothing);
      },
    );
  }

  testWidgets(
    'a relaunch with the plan owned shows no welcome',
    variant: _ios,
    (tester) async {
      final fs = MemoryStorageFs();
      final bought = await PlanStore.open(
        fs,
        'plan.json',
        PreviewPurchaseBridge(),
      );
      await bought.buy(
        const PlanOffer(
          id: PlanProducts.yearly,
          kind: OfferKind.yearly,
          price: 'X',
        ),
      );
      expect(bought.takeActivation(), isTrue);
      final again = await PlanStore.open(
        fs,
        'plan.json',
        PreviewPurchaseBridge(),
      );
      expect(again.isPlus, isTrue);
      expect(again.takeActivation(), isFalse);
      await pumpApp(tester, await memoryServices(plan: again), width: 390);
      await frames(tester, 12);
      expect(find.byType(PlusWelcome), findsNothing);
      expect(_key('home:plusOwned'), findsOneWidget);
    },
  );

  testWidgets(
    'a restore that finds nothing shows no welcome; one that turns the '
    'plan on does',
    variant: _ios,
    (tester) async {
      final bridge = ScriptedBridge();
      final plan = PlanStore.memory(bridge: bridge);
      final shell = await pumpApp(
        tester,
        await memoryServices(plan: plan),
        width: 390,
      );
      final answer = _offer(tester, shell);
      await frames(tester, 12);
      await tester.ensureVisible(_key('plus:restore'));
      await tester.tap(_key('plus:restore'));
      await frames(tester, 12);
      expect(find.byType(PlusSheet), findsOneWidget);
      expect(find.byType(PlusWelcome), findsNothing);

      bridge.ownedNow = {PlanProducts.monthly};
      await tester.ensureVisible(_key('plus:restore'));
      await tester.tap(_key('plus:restore'));
      await frames(tester, 12);
      expect(find.byType(PlusSheet), findsNothing);
      expect(find.byType(PlusWelcome), findsOneWidget);
      await startAfterWelcome(tester);
      expect(await answer(), isTrue);
      await tester.pump(const Duration(seconds: 6));
      await frames(tester);
    },
  );

  group('"Try it" goes there and drops what opened the sheet', () {
    for (final kind in [
      'ai',
      'cloud',
      'papers',
      'templates',
      'libraries',
      'video',
    ]) {
      testWidgets(kind, variant: _ios, (tester) async {
        final cloud = FakeCloud();
        final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
        final shell = await pumpApp(
          tester,
          await memoryServices(
            plan: plan,
            cloud: cloud.account(),
            cloudCopy: true,
            video: fakeVideoServices(),
          ),
          width: 390,
        );
        shell.newDocument(profile: BoardProfile.diagram);
        await frames(tester, 12);
        final answer = _offer(tester, shell, PlusFeature.ai);
        await _buy(tester);
        await tester.ensureVisible(_key('plusWelcome:try:$kind'));
        await tester.tap(_key('plusWelcome:try:$kind'));
        await frames(tester, 20);
        expect(await answer(), isFalse);
        expect(find.byType(PlusWelcome), findsNothing);
        switch (kind) {
          case 'ai':
            expect(shell.sessions, hasLength(2));
            expect(shell.active!.document.root.profile, BoardProfile.diagram);
            expect(find.byType(AiSheet), findsOneWidget);
          case 'cloud':
            expect(_key('settings:plusOwned'), findsOneWidget);
          case 'papers':
            expect(_key('notebook:scroll'), findsOneWidget);
          case 'templates':
            expect(shell.active, isNull);
            expect(find.byType(AiSheet), findsNothing);
          case 'libraries':
            expect(find.byType(LibraryManagerDialog), findsOneWidget);
          case 'video':
            expect(find.byType(VideoExportSheet), findsOneWidget);
        }
      });
    }

    testWidgets(
      'the video has no "Try it" with no document on screen',
      variant: _ios,
      (tester) async {
        final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
        final shell = await pumpApp(
          tester,
          await memoryServices(plan: plan, video: fakeVideoServices()),
          width: 390,
        );
        _offer(tester, shell);
        await _buy(tester);
        expect(_key('plusWelcome:benefit:video'), findsOneWidget);
        expect(_key('plusWelcome:try:video'), findsNothing);
        expect(_key('plusWelcome:try:templates'), findsOneWidget);
      },
    );
  });

  for (final language in ['en', 'es']) {
    for (final scale in [1.0, 1.6]) {
      testWidgets(
        '320 x 568 at ${scale}x text ($language): the welcome fits',
        variant: _ios,
        (tester) async {
          await tester.runAsync(loadAppFonts);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
          final shell = await pumpApp(
            tester,
            await memoryServices(
              plan: plan,
              cloud: FakeCloud().account(),
              cloudCopy: true,
              video: fakeVideoServices(),
            ),
            width: 320,
            language: language,
          );
          setWindow(tester, const Size(320, 568));
          shell.newDocument(profile: BoardProfile.diagram);
          await frames(tester, 12);
          _offer(tester, shell, PlusFeature.ai);
          await _buy(tester);
          expect(find.byType(PlusWelcome), findsOneWidget);
          expect(tester.takeException(), isNull);
          expect(overflowingFlexes(tester), isEmpty);
          expect(
            tester.getBottomLeft(plusWelcomeStart).dy,
            lessThanOrEqualTo(568),
          );
        },
      );
    }
  }

  for (final reduce in [false, true]) {
    testWidgets(
      reduce
          ? 'with reduced motion the sparkles stand still'
          : 'the sparkles play once',
      variant: _ios,
      (tester) async {
        if (reduce) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
        final shell = await pumpApp(
          tester,
          await memoryServices(plan: plan),
          width: 390,
        );
        _offer(tester, shell);
        await frames(tester, 12);
        await tester.ensureVisible(_key('plus:buy'));
        await tester.tap(_key('plus:buy'));
        for (
          var i = 0;
          i < 40 && find.byType(PlusSparkles).evaluate().isEmpty;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        expect(find.byType(PlusSparkles), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.hasRunningAnimations, !reduce);
        await tester.pump(PlusSparkles.duration);
        expect(tester.hasRunningAnimations, isFalse);
      },
    );
  }
}
