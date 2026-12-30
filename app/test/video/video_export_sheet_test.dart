import 'dart:async';
import 'dart:typed_data';

import 'package:board_app/plan/plan_store.dart';
import 'package:board_app/plan/plus_sheet.dart';
import 'package:board_app/plan/purchase_bridge.dart';
import 'package:board_app/platform/file_dialogs.dart' show FileKind;
import 'package:board_app/session/document_session.dart';
import 'package:board_app/shell/command_ids.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_app/video/video_export.dart';
import 'package:board_app/video/video_export_sheet.dart';
import 'package:board_app/video/video_options.dart';
import 'package:board_core/board_core.dart' show BoardProfile, VideoBoard;
import 'package:board_ui/board_ui.dart'
    show BoardLockBadge, BoardSheetSize, showBoardSheet;
import 'package:board_view/board_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_video.dart';
import '../support/fakes.dart';
import '../support/overflow.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _settle(WidgetTester tester) => frames(tester, 12);

typedef _App = ({
  ShellController shell,
  DocumentSession session,
  FakeDialogs dialogs,
  MemoryStorageFs fs,
  List<RevealVideo> made,
});

Future<_App> _pump(
  WidgetTester tester, {
  FakeVideoEncoder? encoder,
  FakeVideoPhotos? photos,
  PlanStore? plan,
  double width = 390,
  String language = 'en',
  bool empty = false,
  int pages = 1,
}) async {
  final dialogs = FakeDialogs();
  final fs = MemoryStorageFs();
  final made = <RevealVideo>[];
  final services = await memoryServices(
    dialogs: dialogs,
    fs: fs,
    plan: plan,
    video: fakeVideoServices(encoder: encoder, photos: photos, made: made),
  );
  final shell = await pumpApp(
    tester,
    services,
    width: width,
    language: language,
  );
  final session = pages > 1
      ? shell.quickPage()
      : shell.newDocument(profile: BoardProfile.diagram);
  if (!empty) session.controller.insertShape('basic.rect');
  for (var i = 1; i < pages; i++) {
    session.controller
      ..run('page.add')
      ..insertShape('basic.rect');
  }
  await _settle(tester);
  return (shell: shell, session: session, dialogs: dialogs, fs: fs, made: made);
}

PlanStore _freePlan() => PlanStore.memory(bridge: PreviewPurchaseBridge());

Future<void> _open(WidgetTester tester) async {
  await tester.tap(_key('workspace:actions'));
  await _settle(tester);
  await tester.tap(_key('workspace:export'));
  await _settle(tester);
  await tester.tap(_key('export:${ShellCommand.exportVideo}'));
  await _settle(tester);
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await _settle(tester);
  await tester.tap(_key(key));
  await _settle(tester);
}

Future<void> _closePlan(WidgetTester tester) async {
  Navigator.of(tester.element(find.byType(PlusSheet))).pop();
  await _settle(tester);
}

void main() {
  testWidgets('the export menu offers the video only with an encoder', (
    tester,
  ) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 390);
    shell.newDocument(profile: BoardProfile.diagram);
    await _settle(tester);
    await tester.tap(_key('workspace:actions'));
    await _settle(tester);
    await tester.tap(_key('workspace:export'));
    await _settle(tester);
    expect(_key('export:${ShellCommand.exportPng}'), findsOneWidget);
    expect(_key('export:${ShellCommand.exportVideo}'), findsNothing);
    expect(shell.offersVideo, isFalse);
    expect(services.plan.includesVideo, isFalse);
  });

  for (final width in testWidths) {
    testWidgets('at $width the sheet shows its preview and choices', (
      tester,
    ) async {
      await _pump(tester, width: width);
      await _open(tester);
      expect(find.text('Export video'), findsOneWidget);
      for (final k in ['preview', 'format', 'length', 'board', 'hand']) {
        expect(_key('video:$k'), findsOneWidget, reason: k);
      }
      for (final k in ['tool', 'skin', 'sleeve', 'left', 'export']) {
        expect(_key('video:$k'), findsOneWidget, reason: k);
      }
      expect(find.byType(BoardLockBadge), findsNothing);
      expect(_key('video:clean'), findsNothing);
      expect(_key('video:free'), findsNothing);
      expect(_key('video:pages'), findsNothing);
      expect(find.text('3 min'), findsOneWidget);
      expect(overflowingFlexes(tester), isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('at $width the free plan\'s sheet fits, in Spanish too', (
      tester,
    ) async {
      await _pump(tester, width: width, plan: _freePlan(), language: 'es');
      await _open(tester);
      await _tap(tester, 'video:board:greenScreen');
      expect(_key('video:green'), findsOneWidget);
      await _tap(tester, 'video:clean');
      expect(find.byType(PlusSheet), findsOneWidget);
      expect(overflowingFlexes(tester), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('at 360 with large text every choice still fits', (tester) async {
    final app = await _pump(
      tester,
      width: 360,
      plan: _freePlan(),
      language: 'es',
    );
    final context = tester.element(_key('workspace:actions'));
    unawaited(
      showBoardSheet<void>(
        context: context,
        size: BoardSheetSize.content,
        builder: (c) => MediaQuery(
          data: MediaQuery.of(
            c,
          ).copyWith(textScaler: const TextScaler.linear(1.6)),
          child: VideoExportSheet(setup: app.shell.videoSetup(app.session)!),
        ),
      ),
    );
    await _settle(tester);
    for (final k in ['board:greenScreen', 'tool:marker', 'length:s180']) {
      await _tap(tester, 'video:$k');
      expect(overflowingFlexes(tester), isEmpty, reason: k);
    }
    await _tap(tester, 'video:export');
    await _tap(tester, 'plus:free');
    expect(_key('video:done'), findsOneWidget);
    expect(overflowingFlexes(tester), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a whole export: progress, the file, then the save panel', (
    tester,
  ) async {
    final encoder = FakeVideoEncoder();
    final app = await _pump(tester, encoder: encoder);
    app.session.rename('Plan');
    await _open(tester);
    await _tap(tester, 'video:length:s30');
    await _tap(tester, 'segment:${VideoFormat.square}');
    await _tap(tester, 'video:export');

    expect(_key('video:done'), findsOneWidget);
    expect(encoder.started!.path, '/tmp/video/Plan.mp4');
    expect(encoder.started!.fps, 30);
    final video = app.made.single;
    expect([video.width, video.height], [1080, 1080]);
    expect(video.watermark, isNull);
    expect(video.endCard, isNull);
    expect(encoder.frames, hasLength(30 * 30));
    expect(encoder.finished, isTrue);
    expect(encoder.frames.last, isNull);
    expect(_key('video:photos'), findsNothing);
    expect(_key('video:keep'), findsNothing);

    await app.fs.writeAtomic(encoder.started!.path, Uint8List(4));
    await _tap(tester, 'video:deliver');
    expect(app.dialogs.exports.single.$1, 'Plan');
    expect(app.dialogs.exports.single.$3, FileKind.mp4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('progress shows while frames go, and Cancel stops them', (
    tester,
  ) async {
    final encoder = FakeVideoEncoder()..gate = Completer<void>();
    await _pump(tester, encoder: encoder);
    await _open(tester);
    await _tap(tester, 'video:export');
    expect(_key('video:progress'), findsOneWidget);
    expect(find.text('Making the video… 0 %'), findsOneWidget);
    await _tap(tester, 'video:cancel');
    encoder.gate!.complete();
    await _settle(tester);
    expect(encoder.cancelled, isTrue);
    expect(encoder.finished, isFalse);
    expect(_key('video:export'), findsOneWidget);
  });

  testWidgets('a failing encoder says so and lets the person retry', (
    tester,
  ) async {
    await _pump(tester, encoder: FakeVideoEncoder()..failAfter = 3);
    await _open(tester);
    await _tap(tester, 'video:export');
    expect(_key('video:failed'), findsOneWidget);
    await _tap(tester, 'video:retry');
    expect(_key('video:export'), findsOneWidget);
  });

  testWidgets('on iOS the finished video can go to Photos', (tester) async {
    final photos = FakeVideoPhotos();
    await _pump(tester, photos: photos);
    await _open(tester);
    await _tap(tester, 'video:export');
    await _tap(tester, 'video:photos');
    expect(photos.saved, ['/tmp/video/Untitled.mp4']);
    expect(find.text('Saved to Photos.'), findsOneWidget);

    photos.answer = false;
    await _tap(tester, 'video:photos');
    expect(find.textContaining('could not be saved to Photos'), findsOneWidget);
  });

  testWidgets('on a phone sharing comes first, with the editors\' line', (
    tester,
  ) async {
    final app = await _pump(tester);
    final base = app.shell.videoSetup(app.session)!;
    final shared = <String>[];
    unawaited(
      showVideoExportSheet(
        tester.element(_key('workspace:actions')),
        VideoExportSetup(
          video: base.video,
          plan: base.plan,
          encoder: base.encoder,
          outputPath: base.outputPath,
          frames: base.frames,
          deliver: (path) async {
            shared.add(path);
            return true;
          },
        ),
      ),
    );
    await _settle(tester);
    await _tap(tester, 'video:export');
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Keep editing in CapCut or any editor'), findsOneWidget);
    final share = tester.getTopLeft(_key('video:deliver')).dy;
    expect(share, lessThan(tester.getTopLeft(_key('video:keep')).dy));
    expect(share, lessThan(tester.getTopLeft(_key('video:again')).dy));
    await _tap(tester, 'video:deliver');
    expect(shared, ['/tmp/video/Untitled.mp4']);
  });

  testWidgets('an empty page has nothing to draw', (tester) async {
    await _pump(tester, empty: true);
    await _open(tester);
    expect(_key('video:empty'), findsOneWidget);
    await _tap(tester, 'video:export');
    expect(_key('video:progress'), findsNothing);
    expect(_key('video:done'), findsNothing);
  });

  testWidgets('the hand: its skin, its side, its tool, or none', (
    tester,
  ) async {
    final app = await _pump(tester);
    await _open(tester);
    await _tap(tester, 'video:skin:3');
    await _tap(tester, 'video:sleeve:2');
    await _tap(tester, 'video:left');
    await _tap(tester, 'video:tool:pencil');
    await _tap(tester, 'video:export');
    final hand = app.made.single.hand;
    expect(hand.kind, VideoHandKind.hand);
    expect([hand.skin, hand.sleeve], [3, 2]);
    expect(hand.leftHanded, isTrue);
    expect(hand.tool, VideoTool.pencil);

    await _tap(tester, 'video:again');
    await _tap(tester, 'segment:${VideoHandKind.tool}');
    expect(_key('video:tool'), findsOneWidget);
    expect(_key('video:skin'), findsNothing);
    await _tap(tester, 'segment:${VideoHandKind.none}');
    expect(_key('video:tool'), findsNothing);
    await _tap(tester, 'video:export');
    expect(app.made.last.hand.kind, VideoHandKind.none);
  });

  testWidgets('the chalk comes with the chalkboard until a tool is picked', (
    tester,
  ) async {
    final app = await _pump(tester);
    await _open(tester);
    await _tap(tester, 'video:board:chalkboard');
    await _tap(tester, 'video:export');
    expect(app.made.last.board, VideoBoard.chalkboard);
    expect(app.made.last.hand.tool, VideoTool.chalk);

    await _tap(tester, 'video:again');
    await _tap(tester, 'video:board:whiteboard');
    await _tap(tester, 'video:tool:marker');
    await _tap(tester, 'video:board:chalkboard');
    await _tap(tester, 'video:export');
    expect(app.made.last.hand.tool, VideoTool.marker);
  });

  group('several pages', () {
    testWidgets('"All pages" draws them one after another', (tester) async {
      final app = await _pump(tester, pages: 2);
      await _open(tester);
      expect(_key('video:pages'), findsOneWidget);
      await _tap(tester, 'video:export');
      expect(app.made.single.scenes, hasLength(1));

      await _tap(tester, 'video:again');
      await _tap(tester, 'video:pages:all');
      await _tap(tester, 'video:export');
      final video = app.made.last;
      expect(video.scenes, hasLength(2));
      expect(video.duration, closeTo(15, 1e-6));
    });

    testWidgets('on the free plan it is tried, then offered', (tester) async {
      final app = await _pump(tester, pages: 2, plan: _freePlan());
      await _open(tester);
      await _tap(tester, 'video:pages:all');
      expect(find.byType(PlusSheet), findsNothing);
      await _tap(tester, 'video:export');
      expect(
        find.text('Your video with all the pages and no watermark'),
        findsOneWidget,
      );
      await _tap(tester, 'plus:free');
      expect(app.made.single.scenes, hasLength(1));
    });
  });

  group('the free plan', () {
    testWidgets('marks the video and says what it includes', (tester) async {
      final encoder = FakeVideoEncoder();
      final app = await _pump(tester, plan: _freePlan(), encoder: encoder);
      await _open(tester);
      expect(find.textContaining('“Made with Formea”'), findsOneWidget);
      expect(_key('video:clean'), findsOneWidget);
      expect(find.byType(BoardLockBadge), findsNWidgets(2 + 3 + 3 + 5 + 1));

      await _tap(tester, 'video:length:s30');
      await _tap(tester, 'video:skin:4');
      await _tap(tester, 'video:export');
      expect(find.byType(PlusSheet), findsNothing);
      final video = app.made.single;
      expect([video.width, video.height], [720, 1280]);
      expect(video.watermark, 'Made with Formea · formea.io');
      expect(video.endCard, 'Made with Formea\nformea.io');
      expect(video.hand.skin, 4);
      expect(encoder.frames, hasLength(936));
    });

    testWidgets('a paid choice is tried in the preview, offered at "Make '
        'video", and the free way keeps the choices', (tester) async {
      final plan = _freePlan();
      final app = await _pump(tester, plan: plan);
      await _open(tester);
      await _tap(tester, 'video:board:chalkboard');
      await _tap(tester, 'video:length:s60');
      expect(find.byType(PlusSheet), findsNothing);

      await _tap(tester, 'video:export');
      expect(
        find.text('Your video with the chalkboard and no watermark'),
        findsOneWidget,
      );
      expect(find.text('Make it with the free options'), findsOneWidget);

      await _closePlan(tester);
      expect(app.made, isEmpty);
      expect(_key('video:export'), findsOneWidget);

      await _tap(tester, 'video:export');
      await _tap(tester, 'plus:free');
      expect(plan.isPlus, isFalse);
      expect(_key('video:done'), findsOneWidget);
      final video = app.made.single;
      expect(video.board, VideoBoard.whiteboard);
      expect(video.hand.tool, VideoTool.pen);
      expect(video.watermark, isNotNull);
      expect(video.width, 720);
      expect(video.duration, closeTo(30 + videoEndCardSeconds, 1e-6));

      await _tap(tester, 'video:again');
      await _tap(tester, 'video:export');
      expect(
        find.text('Your video with the chalkboard and no watermark'),
        findsOneWidget,
      );
    });

    testWidgets('buying at the offer makes the video as chosen', (
      tester,
    ) async {
      final plan = _freePlan();
      final app = await _pump(tester, plan: plan);
      await _open(tester);
      await _tap(tester, 'video:board:glass');
      await _tap(tester, 'video:length:s60');
      await _tap(tester, 'video:export');
      expect(
        find.text('Your video with the glass board and no watermark'),
        findsOneWidget,
      );
      await _tap(tester, 'plus:buy');
      await _tap(tester, 'plusWelcome:start');
      expect(plan.isPlus, isTrue);
      expect(find.byType(PlusSheet), findsNothing);
      final video = app.made.single;
      expect(video.board, VideoBoard.glass);
      expect([video.width, video.height], [1080, 1920]);
      expect(video.watermark, isNull);
      expect(video.endCard, isNull);
      expect(video.duration, closeTo(60, 1e-6));
    });

    testWidgets('"Remove watermark" offers the plan and turns once bought', (
      tester,
    ) async {
      final plan = _freePlan();
      final app = await _pump(tester, plan: plan);
      await _open(tester);
      await _tap(tester, 'video:clean');
      expect(
        find.text('Your video in 1080p with no watermark'),
        findsOneWidget,
      );
      expect(_key('plus:free'), findsNothing);
      await _closePlan(tester);
      expect(_key('video:free'), findsOneWidget);

      await _tap(tester, 'video:clean');
      await _tap(tester, 'plus:buy');
      await _tap(tester, 'plusWelcome:start');
      expect(plan.isPlus, isTrue);
      expect(_key('video:free'), findsNothing);
      expect(find.byType(BoardLockBadge), findsNothing);
      await _tap(tester, 'video:export');
      expect(app.made.single.watermark, isNull);
      expect(app.made.single.width, 1080);

      await _tap(tester, 'video:again');
      await _tap(tester, 'video:clean');
      await _tap(tester, 'video:export');
      expect(app.made.last.watermark, 'Made with Formea · formea.io');
    });

    testWidgets('each paid choice has its headline', (tester) async {
      await _pump(tester, plan: _freePlan());
      await _open(tester);
      Future<void> offered(String choice, String headline) async {
        await _tap(tester, choice);
        await _tap(tester, 'video:export');
        expect(find.text(headline), findsOneWidget, reason: choice);
        await _closePlan(tester);
      }

      await offered('video:length:s180', 'Your 3 min video with no watermark');
      await offered(
        'video:tool:marker',
        'Your video with the hand you chose and no watermark',
      );
      await offered(
        'video:board:greenScreen',
        'Your video with the green screen and no watermark',
      );
    });
  });

  testWidgets('in Spanish', (tester) async {
    await _pump(tester, plan: _freePlan(), language: 'es');
    await _open(tester);
    expect(find.text('Exportar video'), findsOneWidget);
    expect(find.textContaining('«Hecho con Formea»'), findsOneWidget);
    expect(find.text('Crear video'), findsOneWidget);
    expect(find.text('Pizarra'), findsOneWidget);
    expect(find.text('Quitar marca de agua'), findsOneWidget);
    await _tap(tester, 'video:board:chalkboard');
    await _tap(tester, 'video:export');
    expect(
      find.text('Tu video en la pizarra de tiza y sin marca de agua'),
      findsOneWidget,
    );
    expect(find.text('Crearlo con las opciones gratis'), findsOneWidget);
    expect(overflowingFlexes(tester), isEmpty);
  });
}
