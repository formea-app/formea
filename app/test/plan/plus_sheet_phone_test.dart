import 'dart:async';

import 'package:board_app/plan/plan.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_benefits.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fake_video.dart';
import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/overflow.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<ShellController> _pump(
  WidgetTester tester,
  Size size,
  String language,
) async {
  await tester.runAsync(loadAppFonts);
  final shell = await pumpApp(
    tester,
    await memoryServices(
      plan: PlanStore.memory(bridge: PreviewPurchaseBridge()),
      cloud: FakeCloud().account(),
      cloudCopy: true,
      video: fakeVideoServices(),
    ),
    width: size.width,
    language: language,
  );
  setWindow(tester, size);
  await frames(tester);
  return shell;
}

void _expectInSight(WidgetTester tester, Finder target, Size size) {
  expect(target, findsOneWidget);
  final rect = tester.getRect(target);
  final reason = '${target.describeMatch(Plurality.one)} at $rect';
  final scroll = find.ancestor(of: target, matching: find.byType(Scrollable));
  if (scroll.evaluate().isNotEmpty) {
    final view = tester.getRect(scroll.first);
    expect(rect.top, greaterThanOrEqualTo(view.top - 0.5), reason: reason);
    expect(rect.bottom, lessThanOrEqualTo(view.bottom + 0.5), reason: reason);
  }
  expect(rect.top, greaterThanOrEqualTo(0), reason: reason);
  expect(rect.bottom, lessThanOrEqualTo(size.height), reason: reason);
}

void main() {
  for (final size in [const Size(390, 844), const Size(430, 932)]) {
    for (final language in ['en', 'es']) {
      testWidgets(
        '${size.width.toInt()} x ${size.height.toInt()} ($language): every '
        'benefit and every control at once, nothing to scroll',
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
        (tester) async {
          final shell = await _pump(tester, size, language);
          for (final reason in [
            null,
            PlusFeature.ai,
            PlusFeature.videoExport,
          ]) {
            if (reason == null) {
              await _open(tester);
            } else {
              unawaited(shell.offerPlus!(reason));
            }
            await frames(tester, 12);
            expect(find.byType(PlusSheet), findsOneWidget);
            for (final kind in PlusBenefitKind.values) {
              _expectInSight(tester, _key('plus:benefit:${kind.name}'), size);
            }
            for (final key in [
              'plus:headline',
              'plus:offer:${PlanProducts.yearly}',
              'plus:offer:${PlanProducts.monthly}',
              'plus:offer:${PlanProducts.lifetime}',
              'plus:buy',
              'plus:terms',
              'plus:restore',
              'plus:termsOfUse',
              'plus:privacy',
            ]) {
              _expectInSight(tester, _key(key), size);
            }
            for (final s in tester.stateList<ScrollableState>(
              find.descendant(
                of: find.byType(PlusSheet),
                matching: find.byType(Scrollable),
              ),
            )) {
              if (s.position.axis != Axis.vertical) continue;
              expect(s.position.maxScrollExtent, 0);
            }
            expect(tester.takeException(), isNull);
            expect(overflowingFlexes(tester), isEmpty);
            Navigator.of(tester.element(find.byType(PlusSheet))).pop();
            await frames(tester, 12);
          }
        },
      );
    }
  }

  testWidgets(
    'on a phone the benefits are one line each, the one asked for first',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final shell = await _pump(tester, const Size(390, 844), 'en');
      unawaited(shell.offerPlus!(PlusFeature.documentTemplates));
      await frames(tester, 12);
      final rows = tester
          .widgetList<PlusBenefitRow>(find.byType(PlusBenefitRow))
          .toList();
      expect(rows.first.benefit.kind, PlusBenefitKind.templates);
      expect(rows.every((r) => r.compact), isTrue);
      expect(find.text('Ready-made templates'), findsOneWidget);
      expect(find.text(rows.first.benefit.detail), findsNothing);
      for (final r in rows) {
        expect(
          tester.getSize(find.byWidget(r)).height,
          inInclusiveRange(PlusBenefitRow.compactHeight, 40),
        );
      }
    },
  );

  testWidgets(
    'a dialog keeps the details',
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (tester) async {
      final shell = await _pump(tester, const Size(1024, 900), 'en');
      unawaited(shell.offerPlus!(PlusFeature.ai));
      await frames(tester, 12);
      final rows = tester.widgetList<PlusBenefitRow>(
        find.byType(PlusBenefitRow),
      );
      expect(rows.first.benefit.kind, PlusBenefitKind.ai);
      expect(rows.any((r) => r.compact), isFalse);
      expect(find.text(rows.first.benefit.detail), findsOneWidget);
    },
  );

  for (final size in [const Size(375, 667), const Size(320, 568)]) {
    for (final language in ['en', 'es']) {
      for (final scale in [1.0, 1.6]) {
        testWidgets(
          '${size.width.toInt()} x ${size.height.toInt()} at ${scale}x '
          '($language): may scroll, never overflows',
          variant: TargetPlatformVariant.only(TargetPlatform.iOS),
          (tester) async {
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            final shell = await _pump(tester, size, language);
            for (final feature in [null, ...PlusFeature.values]) {
              if (feature == null) {
                await _open(tester);
              } else {
                unawaited(shell.offerPlus!(feature));
              }
              await frames(tester, 12);
              expect(tester.takeException(), isNull, reason: '$feature');
              expect(overflowingFlexes(tester), isEmpty, reason: '$feature');
              final buy = tester.getRect(_key('plus:buy'));
              expect(buy.bottom, lessThanOrEqualTo(size.height));
              Navigator.of(tester.element(find.byType(PlusSheet))).pop();
              await frames(tester, 12);
            }
          },
        );
      }
    }
  }
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(_key('home:plus'));
}
