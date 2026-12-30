import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/ai/ai_client.dart';
import 'package:board_app/ai/ai_shape.dart';
import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/plan/plan.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/shell/notices.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart' show StyleTheme;
import 'package:board_io/board_io.dart' show SvgShapeProblem;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';
import '../support/fakes.dart';

final class _ShapePrompts implements ShapePrompts {
  String typed = 'centrifugal pump';
  bool insert = false;
  String? rename;
  final List<String> sent = [];

  @override
  Future<AiShapeOutcome?> runAiShape(
    AiRequest request, {
    required StyleTheme style,
    required bool canInsert,
  }) async {
    sent.add(typed);
    final outcome = await request.run(typed, AiCancel());
    switch (outcome) {
      case AiAnswer(:final data, :final remaining):
        final spec = parseAiShape(data, fallbackName: typed);
        if (spec == null) return null;
        return AiShapeKept(
          spec: spec,
          name: rename ?? spec.name,
          insert: insert && canInsert,
          remaining: remaining,
        );
      case AiFailed(:final problem):
        return AiShapeFailed(problem);
      case AiCancelled():
        return null;
    }
  }
}

final class _AiPrompts implements AiPrompts {
  int accountOffers = 0;

  @override
  Future<bool> offerAccount() async {
    accountOffers++;
    return false;
  }

  @override
  Future<AiOutcome?> runAi(AiRequest request) async => null;
}

Map<String, Object?> pumpAnswer() => {
  'data': {
    'name': 'Centrifugal pump',
    'keywords': ['pump'],
    'parts': [
      {'d': 'M 50 10 A 40 40 0 1 1 49.9 10 Z', 'paint': 'body'},
      {'d': 'M 50 10 L 95 10', 'paint': 'line'},
    ],
    'ports': [
      {'x': 10, 'y': 50, 'side': 'w'},
    ],
    'label': 'below',
  },
  'remaining': 40,
};

PickedFile svg(String name, String body) =>
    PickedFile(name: name, bytes: Uint8List.fromList(utf8.encode(body)));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCloud cloud;
  late CloudAccount account;
  late PlanStore plan;
  late FakeDialogs dialogs;
  late ShellController shell;
  late _ShapePrompts prompts;
  late _AiPrompts aiPrompts;
  late List<PlusFeature> offered;
  late List<ShellNotice> notices;
  late StreamSubscription<ShellNotice> sub;

  Future<void> start({required bool plus}) async {
    cloud = FakeCloud();
    account = cloud.account();
    await account.restore();
    plan = PlanStore.memory(
      bridge: PreviewPurchaseBridge(),
      owned: plus ? {PlanProducts.entitlement} : const {},
    );
    dialogs = FakeDialogs();
    final services = await memoryServices(
      plan: plan,
      cloud: account,
      dialogs: dialogs,
    );
    await services.packs.load();
    shell = ShellController(services);
    prompts = _ShapePrompts();
    aiPrompts = _AiPrompts();
    shell
      ..shapePrompts = prompts
      ..aiPrompts = aiPrompts;
    offered = [];
    shell.offerPlus = (f) async {
      offered.add(f);
      return false;
    };
    notices = [];
    sub = shell.notices.listen(notices.add);
  }

  tearDown(() async {
    await sub.cancel();
    shell.dispose();
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  List<String> myShapes() => [
    for (final s in shell.services.packs.myShapes.shapes) s.name,
  ];

  group('free plan', () {
    test('"Create shape with AI" offers Formea+ for My shapes and sends '
        'nothing when declined', () async {
      await start(plus: false);
      final s = shell.newDocument(profile: BoardProfile.diagram);
      await shell.createShapeWithAi(s.controller);
      expect(offered, [PlusFeature.customShapes]);
      expect(prompts.sent, isEmpty);
      expect(cloud.to('/api/ai'), isEmpty);
      expect(myShapes(), isEmpty);
    });

    test('"Upload shape" offers Formea+ and opens no file dialog when '
        'declined', () async {
      await start(plus: false);
      dialogs.svgs = [svg('valve.svg', '<svg/>')];
      await shell.uploadShapes();
      expect(offered, [PlusFeature.customShapes]);
      expect(dialogs.svgAsks, 0);
      expect(myShapes(), isEmpty);
    });

    test('shapes already made stay usable after the plan ends', () async {
      await start(plus: false);
      final mine = await shell.services.packs.myShapes.add(
        parseAiShape(pumpAnswer()['data'], fallbackName: 'x')!,
      );
      final s = shell.newDocument(profile: BoardProfile.diagram);
      s.controller.run('insert.shape', mine.id);
      await settle();
      expect(
        s.document.toNodeList().whereType<ShapeNode>().single.shape,
        mine.id,
      );
      expect(offered, isEmpty);
    });
  });

  group('Formea+', () {
    test('the shape drawn goes into My shapes under the name kept, and '
        'the notice tells the allowance left', () async {
      await start(plus: true);
      cloud.aiAnswer = (200, pumpAnswer());
      prompts.rename = 'Feed pump';
      await shell.createShapeWithAi();
      await settle();
      expect(offered, isEmpty);
      expect(cloud.to('/api/ai'), hasLength(1));
      final body =
          jsonDecode(utf8.decode(cloud.to('/api/ai').single.bodyBytes))
              as Map<String, Object?>;
      expect(body['kind'], 'shape');
      expect(myShapes(), ['Feed pump']);
      final done = notices.whereType<AiDoneNotice>().single;
      expect(done.kind, AiKind.shape);
      expect(done.remaining, 40);
    });

    test('"Add and insert" puts it on the page, carried by the '
        'document', () async {
      await start(plus: true);
      cloud.aiAnswer = (200, pumpAnswer());
      prompts.insert = true;
      final s = shell.newDocument(profile: BoardProfile.diagram);
      await shell.createShapeWithAi(s.controller);
      await settle();
      final mine = shell.services.packs.myShapes.shapes.single;
      final node = s.document.toNodeList().whereType<ShapeNode>().single;
      expect(node.shape, mine.id);
      expect(s.assets.contains(mine.assetId), isTrue);
    });

    test('the monthly allowance used up is told, nothing is kept', () async {
      await start(plus: true);
      cloud.aiAnswer = (402, {'error': 'limit_reached'});
      await shell.createShapeWithAi();
      await settle();
      expect(myShapes(), isEmpty);
      expect(
        notices.whereType<AiProblemNotice>().single.problem,
        AiProblem.limitReached,
      );
    });

    test('an answer that is no shape keeps nothing', () async {
      await start(plus: true);
      cloud.aiAnswer = (
        200,
        {
          'data': {
            'name': 'Bad',
            'parts': [
              {'d': 'javascript:alert(1)', 'paint': 'body'},
            ],
          },
        },
      );
      await shell.createShapeWithAi();
      await settle();
      expect(myShapes(), isEmpty);
    });

    test('uploaded SVG files: the drawing is kept without its script or '
        'picture, and a file that is no drawing is named', () async {
      await start(plus: true);
      dialogs.svgs = [
        svg(
          'ball-valve.svg',
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
              '<script>alert(1)</script>'
              '<image href="https://example.com/x.png" width="4" height="4"/>'
              '<path d="M2 6 L12 12 L2 18 Z M22 6 L12 12 L22 18 Z" '
              'fill="none" stroke="#000"/></svg>',
        ),
        svg(
          'notes.svg',
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
              '<text>hi</text></svg>',
        ),
        svg('photo.svg', 'not xml at all'),
      ];
      await shell.uploadShapes();
      await settle();
      expect(dialogs.svgAsks, 1);
      expect(myShapes(), ['ball-valve']);
      final kept = shell.services.packs.myShapes.shapes.single.spec;
      final json = utf8.decode(kept.encode());
      expect(json, isNot(contains('script')));
      expect(json, isNot(contains('example.com')));
      final added = notices.whereType<ShapesAddedNotice>().single;
      expect(added.count, 1);
      expect(added.partsLeftOut, isTrue);
      expect(
        {
          for (final n in notices.whereType<ShapeUploadFailedNotice>())
            n.name: n.problem,
        },
        {
          'notes.svg': SvgShapeProblem.noDrawing,
          'photo.svg': SvgShapeProblem.unreadable,
        },
      );
    });

    test('a cancelled file dialog does nothing', () async {
      await start(plus: true);
      await shell.uploadShapes();
      expect(dialogs.svgAsks, 1);
      expect(notices, isEmpty);
      expect(myShapes(), isEmpty);
    });
  });
}
