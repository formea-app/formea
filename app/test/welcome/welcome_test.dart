import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_app/welcome/welcome_flow.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';
import '../support/plus_welcome.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

final class _NoTrialStore implements PurchaseBridge {
  @override
  bool get canSell => true;

  @override
  Future<List<PlanOffer>> offers() async => const [
    PlanOffer(id: PlanProducts.yearly, kind: OfferKind.yearly, price: '20 €'),
  ];

  @override
  Future<PurchaseOutcome> buy(PlanOffer offer) async => PurchaseOutcome.bought;

  @override
  Future<Set<String>> owned() async => const {};

  @override
  Future<Set<String>?> current() async => null;

  @override
  Future<Set<String>?> claim() async => null;

  @override
  Future<void> identify(String? accountId) async {}

  @override
  Stream<Set<String>> get updates => const Stream.empty();
}

Future<(ShellController, PlanStore)> _launch(
  WidgetTester tester, {
  MemoryStorageFs? fs,
  PurchaseBridge? bridge,
  bool sells = true,
  bool everything = false,
  Size size = const Size(390, 844),
  String language = 'en',
}) async {
  final plan = PlanStore.memory(
    bridge: sells ? bridge ?? PreviewPurchaseBridge() : const NoStoreBridge(),
  );
  final services = await memoryServices(fs: fs, plan: plan, welcome: true);
  if (everything) {
    plan
      ..includesAi = true
      ..includesCloud = true;
  }
  final shell = await pumpApp(
    tester,
    services,
    width: size.width,
    language: language,
  );
  setWindow(tester, size);
  await frames(tester, 8);
  return (shell, plan);
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(_key('welcome:next'));
  await frames(tester, 12);
}

Future<void> _expectHome(WidgetTester tester) async {
  await frames(tester, 10);
  expect(find.byType(WelcomeFlow), findsNothing);
  expect(_key('home:scroll'), findsOneWidget);
  await tester.tap(_key('home:more'));
  await frames(tester, 8);
  expect(tester.takeException(), isNull);
  await tester.tapAt(const Offset(4, 500));
  await frames(tester, 8);
}

void main() {
  final phone = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets(
    'tests and previews start on the home screen: the welcome is '
    'off unless asked for',
    variant: phone,
    (tester) async {
      final services = await memoryServices();
      expect(services.welcome.enabled, isFalse);
      await pumpApp(tester, services, width: 390);
      await frames(tester, 8);
      expect(find.byType(WelcomeFlow), findsNothing);
      expect(services.welcome.shownThisRun, isFalse);
      expect(services.settings.value.welcomeSeen, isFalse);
    },
  );

  testWidgets(
    'a new install is greeted: three pages, then "Continue free" '
    'lands on the home screen',
    variant: phone,
    (tester) async {
      final (shell, plan) = await _launch(tester, everything: true);
      final services = shell.services;
      expect(_key('welcome:screen'), findsOneWidget);
      expect(services.welcome.shownThisRun, isTrue);
      expect(
        find.text('Notes, whiteboard and diagrams in one place'),
        findsOneWidget,
      );
      for (final name in ['Notebook', 'Board', 'Diagram', 'Sketch']) {
        expect(
          find.descendant(of: _key('welcome:pages'), matching: find.text(name)),
          findsOneWidget,
        );
      }
      expect(find.text('Skip'), findsOneWidget);
      expect(overflowingFlexes(tester), isEmpty);

      await _next(tester);
      expect(find.text('Your documents are yours'), findsOneWidget);
      expect(find.text('Unlimited and free on this device'), findsOneWidget);
      expect(find.text('PDF and every export included'), findsOneWidget);
      expect(find.text('No account needed'), findsOneWidget);
      expect(_key('welcome:start'), findsNothing);

      await _next(tester);
      expect(find.text('Try Formea+ free'), findsOneWidget);
      expect(find.text('AI that draws and organizes for you'), findsOneWidget);
      expect(find.text('Cloud copy on all your devices'), findsOneWidget);
      expect(find.text('Templates, papers and covers'), findsOneWidget);
      expect(
        find.text('It is optional. Everything else stays free.'),
        findsOneWidget,
      );
      expect(find.textContaining(r'$'), findsNothing);
      final see = tester.getSize(_key('welcome:plan'));
      final free = tester.getSize(_key('welcome:free'));
      expect(free.width, see.width);
      expect(free.height, see.height);
      expect(
        tester.widget<BoardButton>(_key('welcome:free')).style,
        BoardButtonStyle.tinted,
      );
      expect(_key('welcome:next'), findsNothing);
      expect(find.text('Skip'), findsOneWidget);
      expect(overflowingFlexes(tester), isEmpty);

      await tester.tap(_key('welcome:free'));
      await _expectHome(tester);
      expect(plan.isPlus, isFalse);
      expect(find.byType(PlusSheet), findsNothing);
      expect(services.settings.value.welcomeSeen, isTrue);
    },
  );

  testWidgets('Skip closes it from the first page, for good', variant: phone, (
    tester,
  ) async {
    final fs = MemoryStorageFs();
    final (shell, _) = await _launch(tester, fs: fs);
    await tester.tap(_key('welcome:skip'));
    await _expectHome(tester);
    expect(shell.services.settings.value.welcomeSeen, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    final (again, _) = await _launch(tester, fs: fs);
    expect(find.byType(WelcomeFlow), findsNothing);
    expect(again.services.welcome.shownThisRun, isFalse);
    await _expectHome(tester);
  });

  testWidgets(
    'finished once, it is not shown again after a restart',
    variant: phone,
    (tester) async {
      final fs = MemoryStorageFs();
      await _launch(tester, fs: fs);
      await _next(tester);
      await _next(tester);
      await tester.tap(_key('welcome:free'));
      await frames(tester, 10);
      await tester.pumpWidget(const SizedBox.shrink());

      await _launch(tester, fs: fs);
      expect(find.byType(WelcomeFlow), findsNothing);
    },
  );

  testWidgets(
    'closed in the middle, it greets again on the next launch',
    variant: phone,
    (tester) async {
      final fs = MemoryStorageFs();
      await _launch(tester, fs: fs);
      await _next(tester);
      await tester.pumpWidget(const SizedBox.shrink());

      await _launch(tester, fs: fs);
      expect(find.byType(WelcomeFlow), findsOneWidget);
    },
  );

  testWidgets(
    'a build that does not sell has two pages and a "Start" that '
    'lands on the home screen',
    variant: phone,
    (tester) async {
      final (shell, _) = await _launch(tester, sells: false);
      await _next(tester);
      expect(find.text('Your documents are yours'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(_key('welcome:next'), findsNothing);
      expect(_key('welcome:plan'), findsNothing);
      expect(_key('welcome:free'), findsNothing);
      await tester.drag(_key('welcome:pages'), const Offset(-300, 0));
      await frames(tester, 12);
      expect(find.text('Your documents are yours'), findsOneWidget);
      expect(find.textContaining('Formea+'), findsNothing);

      await tester.tap(_key('welcome:start'));
      await _expectHome(tester);
      expect(shell.services.settings.value.welcomeSeen, isTrue);
    },
  );

  testWidgets('the pages follow a swipe, both ways', variant: phone, (
    tester,
  ) async {
    await _launch(tester);
    await tester.fling(_key('welcome:pages'), const Offset(-300, 0), 1200);
    await frames(tester, 14);
    expect(find.text('Your documents are yours'), findsOneWidget);
    await tester.fling(_key('welcome:pages'), const Offset(-300, 0), 1200);
    await frames(tester, 14);
    expect(_key('welcome:plan'), findsOneWidget);
    await tester.fling(_key('welcome:pages'), const Offset(300, 0), 1200);
    await frames(tester, 14);
    expect(find.text('Your documents are yours'), findsOneWidget);
    expect(_key('welcome:next'), findsOneWidget);
  });

  testWidgets(
    '"See the plan" opens the payment sheet; closing it keeps the '
    'free way out, buying ends the welcome',
    variant: phone,
    (tester) async {
      final (shell, plan) = await _launch(tester);
      await _next(tester);
      await _next(tester);
      await tester.tap(_key('welcome:plan'));
      await frames(tester, 12);
      expect(find.byType(PlusSheet), findsOneWidget);
      expect(find.text(r'US$19.99 a year'), findsOneWidget);
      Navigator.of(tester.element(find.byType(PlusSheet))).pop();
      await frames(tester, 12);
      expect(plan.isPlus, isFalse);
      expect(_key('welcome:free'), findsOneWidget);
      expect(shell.services.settings.value.welcomeSeen, isFalse);

      await tester.tap(_key('welcome:plan'));
      await frames(tester, 12);
      await tester.ensureVisible(_key('plus:buy'));
      await tester.tap(_key('plus:buy'));
      await startAfterWelcome(tester);
      expect(plan.isPlus, isTrue);
      await _expectHome(tester);
      expect(shell.services.settings.value.welcomeSeen, isTrue);
    },
  );

  testWidgets(
    '"free" is only said when the store has a trial to give; the '
    'page lists only what this build has',
    variant: phone,
    (tester) async {
      await _launch(tester, bridge: _NoTrialStore());
      await _next(tester);
      await _next(tester);
      expect(find.text('There is more with Formea+'), findsOneWidget);
      expect(find.text('Try Formea+ free'), findsNothing);
      expect(find.text('AI that draws and organizes for you'), findsNothing);
      expect(find.text('Cloud copy on all your devices'), findsNothing);
      expect(find.text('Templates, papers and covers'), findsOneWidget);
    },
  );

  testWidgets(
    'the person who owns the plan is not offered it',
    variant: phone,
    (tester) async {
      final plan = PlanStore.memory(
        bridge: PreviewPurchaseBridge(),
        owned: {PlanProducts.entitlement},
      );
      final services = await memoryServices(plan: plan, welcome: true);
      await pumpApp(tester, services, width: 390);
      await frames(tester, 8);
      await _next(tester);
      expect(_key('welcome:start'), findsOneWidget);
      expect(_key('welcome:plan'), findsNothing);
    },
  );

  testWidgets('one switch takes the paid page out', variant: phone, (
    tester,
  ) async {
    var done = 0;
    final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
    final services = await memoryServices(plan: plan);
    await pumpApp(tester, services, width: 390);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: _delegates(tester),
        home: Scaffold(
          body: WelcomeFlow(
            plan: plan,
            offersPlus: false,
            onDone: () => done++,
          ),
        ),
      ),
    );
    await frames(tester, 6);
    await _next(tester);
    expect(_key('welcome:start'), findsOneWidget);
    expect(_key('welcome:plan'), findsNothing);
    await tester.tap(_key('welcome:start'));
    expect(done, 1);
  });

  testWidgets('in Spanish', variant: phone, (tester) async {
    await _launch(tester, language: 'es', everything: true);
    expect(find.text('Omitir'), findsOneWidget);
    expect(find.text('Siguiente'), findsOneWidget);
    expect(
      find.text('Apuntes, pizarra y diagramas en un solo lugar'),
      findsOneWidget,
    );
    await _next(tester);
    expect(find.text('Tus documentos son tuyos'), findsOneWidget);
    expect(
      find.text('Sin límite y gratis en este dispositivo'),
      findsOneWidget,
    );
    expect(
      find.text('PDF y todas las exportaciones incluidas'),
      findsOneWidget,
    );
    expect(find.text('No necesitas una cuenta'), findsOneWidget);
    await _next(tester);
    expect(find.text('Prueba Formea+ gratis'), findsOneWidget);
    expect(find.text('Ver el plan'), findsOneWidget);
    expect(find.text('Seguir gratis'), findsOneWidget);
    expect(
      find.text('Es opcional. Todo lo demás sigue gratis.'),
      findsOneWidget,
    );
  });

  for (final language in testLanguages) {
    for (final size in const [Size(320, 568), Size(320, 480), Size(360, 640)]) {
      testWidgets(
        'fits a small phone, ${size.width.round()}x${size.height.round()}: '
        '$language',
        variant: phone,
        (tester) async {
          await _launch(
            tester,
            size: size,
            language: language,
            everything: true,
          );
          for (var page = 0; page < 3; page++) {
            expect(tester.takeException(), isNull, reason: 'page $page');
            expect(overflowingFlexes(tester), isEmpty, reason: 'page $page');
            final screen = Offset.zero & size;
            expect(
              screen.contains(tester.getCenter(_key('welcome:skip'))),
              isTrue,
            );
            if (page < 2) {
              expect(
                screen.contains(tester.getCenter(_key('welcome:next'))),
                isTrue,
              );
              await _next(tester);
            }
          }
          for (final key in ['welcome:plan', 'welcome:free']) {
            final rect = tester.getRect(_key(key));
            expect(rect.bottom, lessThanOrEqualTo(size.height), reason: key);
            expect(rect.left, greaterThanOrEqualTo(0), reason: key);
          }
          await tester.tap(_key('welcome:free'));
          await frames(tester, 10);
          expect(find.byType(WelcomeFlow), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    testWidgets(
      '${platform.name}: a wide window gets a dialog card over the home; '
      'dismissing it counts as skipping',
      variant: TargetPlatformVariant.only(platform),
      (tester) async {
        final fs = MemoryStorageFs();
        final (shell, _) = await _launch(
          tester,
          fs: fs,
          size: const Size(1100, 800),
        );
        expect(_key('welcome:screen'), findsNothing);
        expect(
          find.ancestor(
            of: find.byType(WelcomeFlow),
            matching: find.byType(BoardDialogCard),
          ),
          findsOneWidget,
        );
        final card = tester.getRect(find.byType(WelcomeFlow));
        expect(card.width, lessThanOrEqualTo(540));
        expect(card.height, lessThan(800));
        expect(card.center.dx, closeTo(550, 1));
        expect(overflowingFlexes(tester), isEmpty);
        await _next(tester);
        await _next(tester);
        expect(_key('welcome:plan'), findsOneWidget);
        expect(overflowingFlexes(tester), isEmpty);

        await tester.tapAt(const Offset(8, 400));
        await _expectHome(tester);
        expect(shell.services.settings.value.welcomeSeen, isTrue);

        await tester.pumpWidget(const SizedBox.shrink());
        await _launch(tester, fs: fs, size: const Size(1100, 800));
        expect(find.byType(WelcomeFlow), findsNothing);
      },
    );
  }
}

List<LocalizationsDelegate<Object?>> _delegates(WidgetTester tester) => tester
    .widget<MaterialApp>(find.byType(MaterialApp))
    .localizationsDelegates!
    .toList();
