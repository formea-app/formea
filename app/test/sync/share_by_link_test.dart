import 'dart:async';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/cloud/account_sheet.dart';
import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/cloud/share_sheet.dart';
import 'package:board_app/home/home_page.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/shell/link_arrival.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fake_sync_server.dart';
import '../support/fakes.dart';
import '../support/plus_welcome.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  late FakeCloud cloud;
  late FakeSyncServer server;
  late ManualClock clock;
  String? copied;

  setUp(() {
    cloud = FakeCloud();
    server = FakeSyncServer(cloud);
    clock = ManualClock();
    copied = null;
  });

  void storeKnowsThePurchase() => cloud.onPlanRefresh = server.plus.add;

  void watchClipboard(WidgetTester tester) {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
  }

  Future<PlanStore> paidPlan() async {
    final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
    await plan.buy((await plan.offers()).first);
    expect(plan.isPlus, isTrue);
    return plan;
  }

  Future<(ShellController, AppServices)> pump(
    WidgetTester tester,
    CloudAccount account, {
    PlanStore? plan,
    Stream<Uri>? links,
    FakeDialogs? dialogs,
    double width = 390,
  }) async {
    final services = await memoryServices(
      clock: clock,
      cloud: account,
      cloudCopy: true,
      plan: plan,
      appLinks: links,
      dialogs: dialogs,
    );
    return (await pumpApp(tester, services, width: width), services);
  }

  for (final paid in [false, true]) {
    testWidgets(
      'the PDF leads the menu, and the link ${paid ? 'is open' : 'wears the '
                'lock of Formea+'}',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        final (shell, _) = await pump(
          tester,
          cloud.account(),
          plan: paid
              ? await paidPlan()
              : PlanStore.memory(bridge: PreviewPurchaseBridge()),
          dialogs: FakeDialogs()..canChooseSaveLocation = false,
        );
        shell.newDocument(profile: BoardProfile.diagram);
        await frames(tester, 12);
        await tester.tap(_key('workspace:actions'));
        await frames(tester, 12);
        final pdf = _key('document:sendPdf'), link = _key('document:share');
        expect(
          find.descendant(of: pdf, matching: find.text('Send as PDF…')),
          findsOneWidget,
        );
        expect(
          tester.getRect(pdf).bottom,
          lessThanOrEqualTo(tester.getRect(link).top),
        );
        expect(
          find.descendant(of: link, matching: find.byType(BoardLockBadge)),
          paid ? findsNothing : findsOneWidget,
        );
        expect(
          find.descendant(of: link, matching: find.text('Formea+')),
          paid ? findsNothing : findsOneWidget,
        );
      },
    );
  }

  for (final width in [360.0, 390.0, 1024.0]) {
    testWidgets(
      'a document just made, paid and with no account: one button gives the '
      'link, and nobody is asked to pay or to sign in '
      '(${width.toInt()} wide)',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        watchClipboard(tester);
        storeKnowsThePurchase();
        final account = cloud.account();
        final (shell, services) = await pump(
          tester,
          account,
          plan: await paidPlan(),
          width: width,
        );
        shell.newDocument(profile: BoardProfile.diagram);
        await frames(tester, 12);
        if (width < 700) {
          await tester.tap(_key('workspace:actions'));
          await frames(tester, 12);
          await tester.tap(_key('document:share'));
        } else {
          await tester.tap(_key('workspace:share'));
        }
        await frames(tester, 12);
        expect(find.byType(ShareSheet), findsOneWidget);
        await tester.tap(_key('share:copy'));
        await frames(tester, 40);
        expect(find.byType(PlusSheet), findsNothing);
        expect(find.byType(AccountSheet), findsNothing);
        expect(copied, startsWith('https://site.test/join#'));
        expect(account.isDeviceAccount, isTrue);
        expect(server.boards, hasLength(1));
        expect(services.library.documents, hasLength(1));
        expect(find.text('You'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'the main button hands the link to the system; what cannot open copies',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      watchClipboard(tester);
      storeKnowsThePurchase();
      final (shell, services) = await pump(
        tester,
        cloud.account(),
        plan: await paidPlan(),
      );
      final s = shell.newDocument(profile: BoardProfile.diagram);
      expect(await shell.save(s, evenUntouched: true), isTrue);
      await frames(tester, 12);
      final id = services.library.documents.single.id;
      final sent = <Uri>[];
      unawaited(
        showShareSheet(
          tester.element(_key('workspace:actions')),
          services.sync!,
          id,
          plan: services.plan,
          share: (link) async {
            sent.add(link);
            if (sent.length > 1) throw StateError('no share sheet');
          },
        ),
      );
      await frames(tester, 12);
      await tester.tap(_key('share:send'));
      await frames(tester, 40);
      expect(sent, hasLength(1));
      expect(copied, isNull);
      await tester.tap(_key('share:send'));
      await frames(tester, 40);
      expect(copied, '${sent.last}');
    },
  );

  testWidgets(
    'without Formea+: the offer, then the link; paid once',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      watchClipboard(tester);
      storeKnowsThePurchase();
      final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
      final (shell, _) = await pump(tester, cloud.account(), plan: plan);
      shell.newDocument(profile: BoardProfile.diagram);
      await frames(tester, 12);
      await tester.tap(_key('workspace:actions'));
      await frames(tester, 12);
      await tester.tap(_key('document:share'));
      await frames(tester, 12);
      await tester.tap(_key('share:copy'));
      await frames(tester, 12);
      expect(find.byType(PlusSheet), findsOneWidget);
      await tester.tap(_key('plus:buy'));
      await frames(tester, 40);
      await startAfterWelcome(tester);
      await frames(tester, 40);
      expect(find.byType(AccountSheet), findsNothing);
      expect(find.byType(PlusSheet), findsNothing);
      expect(copied, startsWith('https://site.test/join#'));
    },
  );

  testWidgets(
    'the store has not told the server yet: it says to wait, never to pay',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      cloud.planRefreshAnswer = (
        200,
        {'ok': true, 'plus': false, 'until': null},
      );
      final (shell, _) = await pump(
        tester,
        cloud.account(),
        plan: await paidPlan(),
      );
      shell.newDocument(profile: BoardProfile.diagram);
      await frames(tester, 12);
      await tester.tap(_key('workspace:actions'));
      await frames(tester, 12);
      await tester.tap(_key('document:share'));
      await frames(tester, 12);
      await tester.tap(_key('share:copy'));
      await frames(tester, 40);
      expect(find.byType(PlusSheet), findsNothing);
      expect(find.textContaining('you will not be charged again'), findsOne);
    },
  );

  testWidgets(
    'a link tapped in a message opens the same document, with no account '
    'form, and the change made there reaches its owner',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      watchClipboard(tester);
      storeKnowsThePurchase();
      final (host, hostServices) = await pump(
        tester,
        cloud.account(),
        plan: await paidPlan(),
      );
      final mine = host.newDocument(profile: BoardProfile.diagram);
      mine.controller.insertShape('basic.rect');
      await frames(tester, 12);
      await tester.tap(_key('workspace:actions'));
      await frames(tester, 12);
      await tester.tap(_key('document:share'));
      await frames(tester, 12);
      await tester.tap(_key('share:copy'));
      await frames(tester, 40);
      final link = Uri.parse(copied!);

      await tester.pumpWidget(const SizedBox());
      final taps = StreamController<Uri>();
      addTearDown(taps.close);
      final guest = cloud.account();
      await guest.restore();
      final (shell, _) = await pump(tester, guest, links: taps.stream);
      await frames(tester, 12);
      taps
        ..add(Uri.parse('https://elsewhere.test/join#${link.fragment}'))
        ..add(link)
        ..add(link);
      await frames(tester, 12);
      expect(find.byType(JoinSheet), findsOneWidget);
      expect(_key('join:link'), findsNothing);
      expect(guest.isSignedIn, isFalse);
      await tester.tap(_key('join:submit'));
      await frames(tester, 60);
      expect(find.byType(JoinSheet), findsNothing);
      expect(find.byType(AccountSheet), findsNothing);
      expect(find.byType(HomePage), findsNothing);
      expect(guest.isDeviceAccount, isTrue);
      final theirs = shell.active!;
      expect(documentJson(theirs.document), documentJson(mine.document));

      theirs.controller.insertShape('basic.ellipse');
      await frames(tester, 12);
      for (var i = 0; i < 12; i++) {
        clock.advance(const Duration(seconds: 5));
        await frames(tester, 10);
      }
      expect(hostServices.sync!.account.isSignedIn, isTrue);
      expect(documentJson(theirs.document), documentJson(mine.document));
    },
  );

  test('only this site\'s invitations are links the app answers', () {
    final token = 'a' * 64;
    String? of(String link) => inviteTokenOf(Uri.parse(link), fakeCloudConfig);
    expect(of('https://site.test/join#$token'), token);
    expect(of('https://site.test/join/#$token'), token);
    expect(of('http://site.test/join#$token'), isNull);
    expect(of('https://site.test/other#$token'), isNull);
    expect(of('https://evil.test/join#$token'), isNull);
    expect(of('https://site.test/join#short'), isNull);
  });

  testWidgets(
    'signed out, Settings still lets a person join from a pasted link',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final (shell, _) = await pump(tester, cloud.account());
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      expect(_key('settings:cloud:status'), findsNothing);
      expect(_key('settings:cloud:join'), findsOneWidget);
    },
  );
}
