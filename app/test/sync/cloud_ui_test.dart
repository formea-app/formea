import 'dart:async';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/cloud/share_sheet.dart';
import 'package:board_app/home/home_page.dart';
import 'package:board_app/plan/plan.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/sync/board_ops.dart';
import 'package:board_app/sync/cloud_api.dart';
import 'package:board_app/sync/cloud_sync.dart';
import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart' show ChromeButton;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_cloud.dart';
import '../support/fake_sync_server.dart';
import '../support/fakes.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  late FakeCloud cloud;
  late FakeSyncServer server;
  late ManualClock clock;

  setUp(() {
    cloud = FakeCloud();
    server = FakeSyncServer(cloud);
    clock = ManualClock();
  });

  Future<CloudAccount> person(String email, {bool plus = false}) async {
    final a = cloud.account();
    await a.signUp(
      name: email.split('@').first.replaceFirst('ana', 'Ana'),
      email: email,
      password: 'long enough password',
    );
    if (plus) server.plus.add(cloud.ids[email]!);
    return a;
  }

  Future<(ShellController, AppServices)> pump(
    WidgetTester tester,
    CloudAccount account, {
    PlanStore? plan,
  }) async {
    final services = await memoryServices(
      clock: clock,
      cloud: account,
      cloudCopy: true,
      plan: plan,
    );
    final shell = await pumpApp(tester, services, width: 390);
    return (shell, services);
  }

  Future<String> makeDocument(
    WidgetTester tester,
    ShellController shell,
  ) async {
    final s = shell.newDocument(profile: BoardProfile.diagram);
    s.controller.insertShape('basic.rect');
    await frames(tester, 2);
    await tester.runAsync(() async {});
    expect(await shell.close(s), isTrue);
    await frames(tester, 12);
    return shell.services.library.documents.single.id;
  }

  Future<void> sync(WidgetTester tester, AppServices services) async {
    var done = false;
    unawaited(services.sync!.syncNow().whenComplete(() => done = true));
    for (var i = 0; i < 400 && !done; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(done, isTrue);
    await frames(tester, 4);
  }

  testWidgets(
    'the home and Settings show the cloud copy; a document goes up',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final account = await person('ana@x.io', plus: true);
      final (shell, services) = await pump(tester, account);
      await makeDocument(tester, shell);
      await sync(tester, services);
      expect(server.boards, hasLength(1));
      expect(
        tester.widget<ChromeButton>(_key('home:cloud')).tooltip,
        'Cloud copy: Up to date',
      );

      await tester.tap(_key('home:cloud'));
      await frames(tester, 12);
      expect(_key('settings:cloud:status'), findsOneWidget);
      expect(find.text('Up to date'), findsOneWidget);
      expect(_key('settings:cloud:join'), findsOneWidget);
    },
  );

  testWidgets(
    'nobody signed in: no status on the home, no cloud group',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final (shell, _) = await pump(tester, cloud.account());
      expect(_key('home:cloud'), findsNothing);
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      expect(_key('settings:cloud:status'), findsNothing);
    },
  );

  testWidgets(
    'sharing: a copied link, names only, and deleting the cloud copy '
    'keeps the document',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final account = await person('ana@x.io', plus: true);
      final (shell, services) = await pump(tester, account);
      final id = await makeDocument(tester, shell);
      await sync(tester, services);
      final board = server.boards.keys.single;
      final guest = cloud.ids[(await person('bo@x.io')).profile!.email]!;
      server.boards[board]!.members[guest] = 'editor';

      String? copied;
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

      final context = tester.element(find.byType(HomePage));
      unawaited(showShareSheet(context, services.sync!, id));
      await frames(tester, 12);
      expect(find.text('Ana (you)'), findsOneWidget);
      expect(find.text('bo'), findsOneWidget);
      expect(find.textContaining('@'), findsNothing);

      await tester.tap(find.text('Can view'));
      await frames(tester, 2);
      await tester.tap(_key('share:copy'));
      await frames(tester, 12);
      expect(copied, contains('/join#'));
      expect(server.invites.values.single.role, 'viewer');
      expect(find.text('Link copied.'), findsOneWidget);

      await tester.ensureVisible(_key('share:delete'));
      await frames(tester, 4);
      await tester.tap(_key('share:delete'));
      await frames(tester, 12);
      await tester.tap(find.text('Delete').last);
      await frames(tester, 16);
      expect(server.boards, isEmpty);
      expect(services.library.documents.single.id, id);
      expect(services.sync!.linkOf(id), isNull);
    },
  );

  testWidgets(
    'a free guest joins from a pasted link and gets the document',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final link = await _invite(await person('ana@x.io', plus: true));
      final guest = await person('bo@x.io');
      final (shell, services) = await pump(tester, guest);
      unawaited(shell.prompts!.showSettings());
      await frames(tester, 12);
      await tester.ensureVisible(_key('settings:cloud:join'));
      await frames(tester, 4);
      await tester.tap(_key('settings:cloud:join'));
      await frames(tester, 12);
      await tester.enterText(_key('join:link'), 'Join me: $link');
      await frames(tester, 2);
      await tester.tap(_key('join:submit'));
      await frames(tester, 30);
      expect(_key('settings:cloud:join'), findsNothing);
      expect(shell.active, isNotNull);
      expect(services.library.documents, hasLength(1));
      expect(services.sync!.state.name, 'needsPlus');
    },
  );

  testWidgets(
    'the offer lists the cloud copy and sharing where the build has them',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final plan = PlanStore.memory(bridge: PreviewPurchaseBridge());
      final account = await person('ana@x.io');
      final (shell, _) = await pump(tester, account, plan: plan);
      unawaited(shell.offerPlus!(PlusFeature.documentTemplates));
      await frames(tester, 12);
      expect(find.text('Cloud copy on all your devices'), findsOneWidget);
      expect(find.text('Share by link'), findsOneWidget);
    },
  );
}

Future<String> _invite(CloudAccount owner) async {
  final api = CloudApi(owner);
  final board =
      (await api.rpc('board_create', {'title': 'Plan'})).map['id']! as String;
  final doc = Document.blank(profile: BoardProfile.diagram);
  for (final (i, ops) in uploadBatches(doc).indexed) {
    await api.rpc('sync_push', {
      'board': board,
      'client_id': 'owner',
      'tx_id': 'up$i',
      'ops': [for (final op in ops) op.toJson()],
    });
  }
  final invite = await api.rpc('board_invite_create', {
    'board': board,
    'role': 'editor',
    'days': 7,
    'max_uses': 10,
  });
  return 'https://formea.test/join#${invite.map['token']}';
}
