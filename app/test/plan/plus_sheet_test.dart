import 'dart:async';

import 'package:board_app/plan/plan.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart' show GroupedRow;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';
import '../support/plus_welcome.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<(ShellController, PlanStore)> _pump(
  WidgetTester tester, {
  double width = 390,
  String language = 'en',
  bool cloud = false,
}) async {
  final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
  final shell = await pumpApp(
    tester,
    await memoryServices(
      plan: plan,
      cloud: cloud ? FakeCloud().account() : null,
    ),
    width: width,
    language: language,
  );
  return (shell, plan);
}

Future<bool> Function() _offer(
  WidgetTester tester,
  ShellController shell,
  PlusFeature feature,
) {
  bool? answer;
  unawaited(shell.offerPlus!(feature).then((v) => answer = v));
  return () async {
    await frames(tester, 12);
    return answer!;
  };
}

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    final variant = TargetPlatformVariant.only(platform);
    final name = platform.name;

    testWidgets(
      '$name: the offer names why, lists the store\'s prices and '
      'buys',
      variant: variant,
      (tester) async {
        final (shell, plan) = await _pump(tester);
        final closed = _offer(tester, shell, PlusFeature.documentTemplates);
        await frames(tester, 12);
        expect(
          find.text('Ready-made templates are part of Formea+'),
          findsOneWidget,
        );
        expect(find.text('Every paper and cover'), findsOneWidget);
        expect(find.text('Ready-made templates'), findsOneWidget);
        expect(find.text('Import shape libraries'), findsOneWidget);
        expect(find.text(r'US$19.99 a year'), findsOneWidget);
        expect(find.text(r'US$2.99 a month'), findsOneWidget);
        expect(find.text(r'US$49.99, paid once'), findsOneWidget);
        expect(find.text('7 days free'), findsOneWidget);
        expect(find.text('Start 7-day free trial'), findsOneWidget);
        expect(
          find.text(
            r'Free for 7 days, then US$19.99 per year. Cancel anytime.',
          ),
          findsOneWidget,
        );
        expect(find.text('Preview: nothing is charged.'), findsOneWidget);
        expect(overflowingFlexes(tester), isEmpty);

        await tester.ensureVisible(_key('plus:offer:plus_monthly'));
        await tester.tap(_key('plus:offer:plus_monthly'));
        await frames(tester);
        expect(find.text('Continue'), findsOneWidget);
        expect(
          find.text('Subscriptions renew until you cancel.'),
          findsOneWidget,
        );

        await tester.ensureVisible(_key('plus:buy'));
        await tester.tap(_key('plus:buy'));
        await startAfterWelcome(tester);
        expect(await closed(), isTrue);
        expect(plan.isPlus, isTrue);
        expect(find.byType(PlusSheet), findsNothing);
      },
    );
  }

  testWidgets(
    'closing the offer answers no and keeps the free plan',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final (shell, plan) = await _pump(tester);
      final closed = _offer(tester, shell, PlusFeature.externalLibraries);
      await frames(tester, 12);
      expect(
        find.text('Importing libraries is part of Formea+'),
        findsOneWidget,
      );
      Navigator.of(tester.element(find.byType(PlusSheet))).pop();
      expect(await closed(), isFalse);
      expect(plan.isPlus, isFalse);
    },
  );

  testWidgets(
    'restoring with nothing bought says so and stays open',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final (shell, _) = await _pump(tester);
      _offer(tester, shell, PlusFeature.documentTemplates);
      await frames(tester, 12);
      await tester.ensureVisible(_key('plus:restore'));
      await tester.tap(_key('plus:restore'));
      await frames(tester, 12);
      expect(
        find.text('There are no earlier purchases on this account.'),
        findsOneWidget,
      );
      expect(find.byType(PlusSheet), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await frames(tester);
    },
  );

  for (final language in ['en', 'es']) {
    testWidgets(
      'fits a small phone: $language',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        final (shell, _) = await _pump(tester, width: 320, language: language);
        for (final feature in PlusFeature.values) {
          _offer(tester, shell, feature);
          await frames(tester, 12);
          expect(tester.takeException(), isNull, reason: feature.name);
          expect(overflowingFlexes(tester), isEmpty, reason: feature.name);
          Navigator.of(tester.element(find.byType(PlusSheet))).pop();
          await frames(tester, 12);
        }
      },
    );
  }

  testWidgets(
    'the home\'s templates wear a lock; tapping one offers the plan, and '
    'buying makes the document',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final (shell, plan) = await _pump(tester);
      final card = _key('template:classDiagram');
      Finder lock() =>
          find.descendant(of: card, matching: find.byIcon(LucideIcons.lock));
      await tester.ensureVisible(card);
      await frames(tester);
      expect(lock(), findsOneWidget);

      await tester.tap(card);
      await frames(tester, 12);
      expect(
        find.text('Ready-made templates are part of Formea+'),
        findsOneWidget,
      );
      Navigator.of(tester.element(find.byType(PlusSheet))).pop();
      await frames(tester, 12);
      expect(shell.sessions, isEmpty);

      await tester.tap(card);
      await frames(tester, 12);
      await tester.ensureVisible(_key('plus:buy'));
      await tester.tap(_key('plus:buy'));
      await startAfterWelcome(tester);
      expect(plan.isPlus, isTrue);
      expect(find.byType(PlusSheet), findsNothing);
      expect(shell.sessions, hasLength(1));
      expect(shell.active!.document.root.profile, BoardProfile.diagram);
      shell.activate(null);
      await frames(tester, 12);
      expect(lock(), findsNothing);
    },
  );

  testWidgets(
    'a blank document from the home never asks',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final (shell, _) = await _pump(tester);
      for (var i = 0; i < 5; i++) {
        await shell.createDocument();
        shell.activate(null);
        await frames(tester, 6);
      }
      expect(find.byType(PlusSheet), findsNothing);
      expect(shell.sessions, hasLength(5));
    },
  );

  testWidgets(
    'a paid paper wears a lock; tapping it offers the plan, and '
    'buying takes the paper',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final (shell, plan) = await _pump(tester);
      unawaited(shell.newNotebook());
      await frames(tester, 12);
      final scrollable = find
          .descendant(
            of: _key('notebook:scroll'),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        _key('notebook:paper:music.staff'),
        120,
        scrollable: scrollable,
      );
      await frames(tester);
      Finder lock(String id) => find.descendant(
        of: _key('notebook:paper:$id'),
        matching: find.byIcon(LucideIcons.lock),
      );
      expect(lock('music.staff'), findsOneWidget);

      await tester.tap(_key('notebook:paper:music.staff'));
      await frames(tester, 12);
      expect(find.text('This paper is part of Formea+'), findsOneWidget);
      await tester.ensureVisible(_key('plus:buy'));
      await tester.tap(_key('plus:buy'));
      await startAfterWelcome(tester);
      expect(plan.isPlus, isTrue);
      expect(find.byType(PlusSheet), findsNothing);
      expect(lock('music.staff'), findsNothing);
      await tester.tap(_key('notebook:create'));
      await frames(tester, 12);
      expect(shell.active!.document.pages.first.paper, 'music.staff');
    },
  );

  testWidgets(
    'settings lead with "Get Formea+", which opens the offer',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final (shell, _) = await _pump(tester);
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      expect(find.text('Get Formea+'), findsOneWidget);
      final top = tester.getTopLeft(_key('settings:plus')).dy;
      for (final row in find.byType(GroupedRow).evaluate()) {
        final key = row.widget.key;
        if (key == const ValueKey('settings:plus')) continue;
        expect(
          tester.getTopLeft(find.byWidget(row.widget)).dy,
          greaterThan(top),
          reason: '$key',
        );
      }
      expect(_key('settings:plusOwned'), findsNothing);
      await tester.tap(_key('settings:plus'));
      await frames(tester, 12);
      expect(find.text('Everything, without limits'), findsOneWidget);
    },
  );

  testWidgets(
    'a build that cannot sell shows no plan in settings',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final shell = await pumpApp(tester, await memoryServices(), width: 390);
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      expect(_key('settings:plusOwned'), findsNothing);
      expect(_key('settings:plus'), findsNothing);
    },
  );

  testWidgets(
    'the AI is listed only in a build that has it',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final (shell, _) = await _pump(tester);
      unawaited(shell.offerPlus!(PlusFeature.documentTemplates));
      await frames(tester, 12);
      expect(find.text('Import shape libraries'), findsOneWidget);
      expect(find.text('AI that draws and organizes for you'), findsNothing);
    },
  );

  testWidgets(
    'with the cloud, the offer lists the AI and names it when it was '
    'the reason',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final (shell, _) = await _pump(tester, cloud: true);
      unawaited(shell.offerPlus!(PlusFeature.ai));
      await frames(tester, 12);
      expect(find.text('AI that draws and organizes for you'), findsOneWidget);
      expect(
        find.text('AI in your documents is part of Formea+'),
        findsOneWidget,
      );
    },
  );
}
