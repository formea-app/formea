import 'dart:async';

import 'package:board_app/ai/ai_client.dart';
import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/plan/plan.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/shell/notices.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../plan/plan_store_test.dart' show ScriptedBridge;
import '../support/fake_cloud.dart';
import '../support/fakes.dart';

final class _Prompts implements AiPrompts {
  _Prompts(this.account);

  final CloudAccount account;

  bool signsIn = false;

  int accountOffers = 0;
  final List<String> sent = [];

  String typed = 'a login flow';

  @override
  Future<bool> offerAccount() async {
    accountOffers++;
    if (signsIn) {
      await account.signUp(
        name: 'Ana',
        email: 'ana@example.com',
        password: 'long enough password',
      );
    }
    return account.isSignedIn;
  }

  @override
  Future<AiOutcome?> runAi(AiRequest request) async {
    final prompt = request.prepare == null
        ? typed
        : (await request.prepare!()).prompt;
    sent.add(prompt);
    return request.run(prompt, AiCancel());
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCloud cloud;
  late CloudAccount account;
  late PlanStore plan;
  late ShellController shell;
  late _Prompts prompts;
  late List<PlusFeature> offered;
  late List<ShellNotice> notices;
  late StreamSubscription<ShellNotice> sub;
  late ScriptedBridge store;

  var buys = false;

  Future<void> start({
    required bool sells,
    bool scripted = false,
    Set<String> owned = const {},
  }) async {
    cloud = FakeCloud();
    account = cloud.account();
    await account.restore();
    store = ScriptedBridge();
    plan = scripted
        ? PlanStore.memory(bridge: store, owned: owned)
        : sells
        ? PlanStore.memory(bridge: PreviewPurchaseBridge(), owned: owned)
        : PlanStore.memory();
    shell = ShellController(await memoryServices(plan: plan, cloud: account));
    prompts = _Prompts(account);
    shell.aiPrompts = prompts;
    offered = [];
    buys = false;
    shell.offerPlus = (f) async {
      offered.add(f);
      if (!buys) return false;
      await plan.buy((await plan.offers()).first);
      return plan.isPlus;
    };
    notices = [];
    sub = shell.notices.listen(notices.add);
  }

  tearDown(() async {
    await sub.cancel();
    shell.dispose();
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  final diagram = <String, Object?>{
    'data': {
      'title': 'Login',
      'nodes': [
        {'id': 'a', 'label': 'Open app', 'shape': 'round'},
        {'id': 'b', 'label': 'Signed in?', 'shape': 'diamond'},
      ],
      'edges': [
        {'from': 'a', 'to': 'b'},
      ],
    },
    'remaining': 41,
  };

  test('free plan, no account: the payment sheet opens straight away, '
      'with no account sheet, and nothing is sent when not bought', () async {
    await start(sells: true);
    final s = shell.newDocument(profile: BoardProfile.diagram);
    final count = s.document.nodeCount;
    await shell.createWithAi(s);
    expect(prompts.accountOffers, 0);
    expect(offered, [PlusFeature.ai]);
    expect(prompts.sent, isEmpty);
    expect(cloud.to('/api/ai'), isEmpty);
    expect(s.document.nodeCount, count);
  });

  test('bought from the AI: the account is made silently and the store '
      'knows it before the purchase, the server is refreshed, then the '
      'action runs', () async {
    await start(sells: true, scripted: true);
    buys = true;
    cloud.aiAnswer = (200, diagram);
    final s = shell.newDocument(profile: BoardProfile.diagram);
    final count = s.document.nodeCount;
    await shell.createWithAi(s);
    await settle();
    expect(prompts.accountOffers, 0);
    expect(account.isDeviceAccount, isTrue);
    expect(cloud.to('/auth/sign-up/email'), hasLength(1));
    final id = account.profile!.id!;
    final buyAt = store.log.indexOf('buy:${PlanProducts.yearly}');
    expect(store.log.indexOf('identify:$id'), inInclusiveRange(0, buyAt - 1));
    final paths = [for (final r in cloud.requests) r.url.path];
    expect(
      paths.indexOf('/api/plan/refresh'),
      lessThan(paths.indexOf('/api/ai')),
    );
    expect(cloud.to('/api/plan/refresh'), hasLength(1));
    expect(prompts.sent, ['a login flow']);
    expect(s.document.nodeCount, count + 3);
  });

  test('already Formea+ but signed out: an account is made silently, the '
      'button shows it is working, and the action runs', () async {
    await start(sells: true, owned: {PlanProducts.entitlement});
    final states = <bool>[];
    shell.aiPreparing.addListener(() => states.add(shell.aiPreparing.value));
    await shell.completeWithAi(shell.newDocument());
    expect(cloud.requests, isEmpty);
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await shell.createWithAi(s);
    await settle();
    expect(offered, isEmpty);
    expect(prompts.accountOffers, 0);
    expect(account.isDeviceAccount, isTrue);
    expect(states, [true, false]);
    expect(cloud.to('/api/ai'), hasLength(1));
  });

  test('no connection while making the account: the notice, nothing '
      'sent, no crash', () async {
    await start(sells: true, owned: {PlanProducts.entitlement});
    cloud.offline = true;
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await shell.createWithAi(s);
    await settle();
    expect(account.isSignedIn, isFalse);
    expect(shell.aiPreparing.value, isFalse);
    expect(
      notices.whereType<AiProblemNotice>().single.problem,
      AiProblem.network,
    );
    expect(prompts.sent, isEmpty);
  });

  test('a real account whose session ended is offered the account sheet, '
      'and no device account is made', () async {
    await start(sells: false);
    await account.signUp(
      name: 'Ana',
      email: 'ana@example.com',
      password: 'long enough password',
    );
    cloud.sessions.clear();
    await expectLater(account.token(fresh: true), throwsA(anything));
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await shell.createWithAi(s);
    expect(prompts.accountOffers, 1);
    expect(cloud.to('/auth/sign-up/email'), hasLength(1));
    expect(cloud.to('/api/ai'), isEmpty);
  });

  test('the server still says no once: the plan is refreshed and the '
      'action sent once more', () async {
    await start(sells: true, owned: {PlanProducts.entitlement});
    cloud.aiQueue.add((402, {'error': 'needs_plus'}));
    cloud.aiAnswer = (200, diagram);
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await shell.createWithAi(s);
    await settle();
    expect(cloud.to('/api/plan/refresh'), hasLength(1));
    expect(cloud.to('/api/ai'), hasLength(2));
    expect(notices.whereType<AiDoneNotice>(), hasLength(1));
    expect(notices.whereType<AiPlanPendingNotice>(), isEmpty);
  });

  test('the server says no twice: one refresh, one retry, then the '
      'message', () async {
    await start(sells: true, owned: {PlanProducts.entitlement});
    cloud.aiAnswer = (402, {'error': 'needs_plus'});
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await shell.createWithAi(s);
    await settle();
    expect(cloud.to('/api/plan/refresh'), hasLength(1));
    expect(cloud.to('/api/ai'), hasLength(2));
    expect(offered, isEmpty);
    expect(notices.whereType<AiPlanPendingNotice>(), hasLength(1));
  });

  test('a diagram lands as one undo step with the remaining count', () async {
    await start(sells: false);
    prompts.signsIn = true;
    cloud.aiAnswer = (200, diagram);
    final s = shell.newDocument(profile: BoardProfile.diagram);
    final count = s.document.nodeCount;
    await shell.createWithAi(s);
    await settle();
    expect(prompts.sent, ['a login flow']);
    expect(s.document.nodeCount, count + 3);
    expect(s.controller.selection.ids, hasLength(3));
    expect(notices.whereType<AiDoneNotice>().single.remaining, 41);
    s.controller.undo();
    expect(s.document.nodeCount, count);
  });

  test('the server says the plan is missing: the payment sheet', () async {
    await start(sells: false);
    prompts.signsIn = true;
    cloud.aiAnswer = (402, {'error': 'needs_plus'});
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await shell.createWithAi(s);
    await settle();
    expect(offered, [PlusFeature.ai]);
  });

  test('the monthly allowance used up is told plainly', () async {
    await start(sells: false);
    prompts.signsIn = true;
    cloud.aiAnswer = (402, {'error': 'limit_reached', 'remaining': 0});
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await shell.createWithAi(s);
    await settle();
    expect(offered, isEmpty);
    expect(
      notices.whereType<AiProblemNotice>().single.problem,
      AiProblem.limitReached,
    );
  });

  test('each action is offered only where it applies', () async {
    await start(sells: false);
    final board = shell.newDocument(profile: BoardProfile.board);
    final notebook = shell.newDocument(profile: BoardProfile.notebook);
    expect(shell.offersAi, isTrue);
    expect(shell.canCreateWithAi(board), isTrue);
    expect(shell.canOrganizeWithAi(board), isFalse);
    expect(shell.canCreateWithAi(notebook), isFalse);
    expect(shell.canOrganizeWithAi(notebook), isTrue);
    expect(shell.canCompleteWithAi(board), isFalse, reason: 'no text');
  });

  test('a build without the cloud offers no AI at all', () async {
    await start(sells: false);
    final services = await memoryServices();
    final bare = ShellController(services);
    addTearDown(bare.dispose);
    final s = bare.newDocument(profile: BoardProfile.board);
    expect(bare.offersAi, isFalse);
    expect(bare.canCreateWithAi(s), isFalse);
  });
}
