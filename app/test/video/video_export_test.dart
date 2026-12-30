import 'dart:async';

import 'package:board_app/video/video_export.dart';
import 'package:board_app/video/video_options.dart';
import 'package:board_core/board_core.dart' show VideoBoard;
import 'package:board_view/board_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_video.dart';

void main() {
  test(
    'every frame goes to the encoder, in order, then the file ends',
    () async {
      final frames = FakeFrameSource();
      final encoder = FakeVideoEncoder();
      final job = VideoExportJob(
        frames: frames,
        encoder: encoder,
        path: '/tmp/a.mp4',
        seconds: 2,
      );
      final progress = <double>[];
      job.progress.addListener(() => progress.add(job.progress.value));

      expect(await job.run(), VideoExportOutcome.done);
      expect(frames.prepared, isTrue);
      expect(encoder.started, (
        path: '/tmp/a.mp4',
        width: 2,
        height: 1,
        fps: videoFps,
        bitRate: videoBitRate(2, 1, videoFps),
      ));
      expect(encoder.frames, hasLength(2 * videoFps));
      expect(encoder.frames.every((f) => f != null), isTrue);
      expect(frames.painted[30], closeTo(1, 1e-9));
      expect(encoder.frames[30]![0], 10);
      expect(encoder.finished, isTrue);
      expect(encoder.cancelled, isFalse);
      expect(progress.last, 1);
      expect(progress, orderedEquals([...progress]..sort()));
      job.dispose();
    },
  );

  test('still frames are repeated, not painted again', () async {
    final frames = FakeFrameSource(stillFrom: 1);
    final encoder = FakeVideoEncoder();
    final job = VideoExportJob(
      frames: frames,
      encoder: encoder,
      path: 'v.mp4',
      seconds: 2,
    );
    expect(await job.run(), VideoExportOutcome.done);
    expect(encoder.frames, hasLength(60));
    expect(encoder.frames.take(31).every((f) => f != null), isTrue);
    expect(encoder.frames.skip(31).every((f) => f == null), isTrue);
    expect(frames.painted, hasLength(31));
  });

  test('cancel stops after the frame in hand and removes the file', () async {
    final encoder = FakeVideoEncoder()..gate = Completer<void>();
    final job = VideoExportJob(
      frames: FakeFrameSource(),
      encoder: encoder,
      path: 'v.mp4',
      seconds: 15,
    );
    final outcome = job.run();
    await pumpEventQueue();
    job.cancel();
    encoder.gate!.complete();
    expect(await outcome, VideoExportOutcome.cancelled);
    expect(encoder.frames, hasLength(1));
    expect(encoder.cancelled, isTrue);
    expect(encoder.finished, isFalse);
    expect(job.isCancelled, isTrue);
  });

  test(
    'a failing encoder ends in failed, cancelled, without throwing',
    () async {
      final encoder = FakeVideoEncoder()..failAfter = 5;
      final job = VideoExportJob(
        frames: FakeFrameSource(),
        encoder: encoder,
        path: 'v.mp4',
        seconds: 1,
      );
      expect(await job.run(), VideoExportOutcome.failed);
      expect(encoder.frames, hasLength(5));
      expect(encoder.cancelled, isTrue);
      expect(encoder.finished, isFalse);
    },
  );

  test('a failure before the start leaves the encoder alone', () async {
    final encoder = FakeVideoEncoder();
    final job = VideoExportJob(
      frames: FakeFrameSource(broken: true),
      encoder: encoder,
      path: 'v.mp4',
      seconds: 1,
    );
    expect(await job.run(), VideoExportOutcome.failed);
    expect(encoder.started, isNull);
    expect(encoder.cancelled, isFalse);
  });

  test('the bit rate keeps a vertical 1080p video near 7.5 Mb/s', () {
    expect(videoBitRate(1080, 1920, 30), closeTo(7.5e6, 0.1e6));
  });

  test('free lengths stop at 30 s; frames are 1080p or 720p', () {
    expect(
      [for (final l in VideoLength.values) VideoRules.lengthNeedsPlus(l)],
      [false, false, true, true],
    );
    expect(VideoLength.s180.seconds, 180);
    const v = VideoFormat.vertical, h = VideoFormat.horizontal;
    expect([v.widthAt(hd: true), v.heightAt(hd: true)], [1080, 1920]);
    expect([v.widthAt(hd: false), v.heightAt(hd: false)], [720, 1280]);
    expect([h.widthAt(hd: false), h.heightAt(hd: false)], [1280, 720]);
    expect(VideoFormat.square.heightAt(hd: false), 720);
  });

  test('a video of a fraction of a second more has its frames', () {
    final job = VideoExportJob(
      frames: FakeFrameSource(),
      encoder: FakeVideoEncoder(),
      path: 'v.mp4',
      seconds: 16.2,
    );
    expect(job.frameCount, 486);
    job.dispose();
  });

  group('what the free plan includes', () {
    const free = VideoChoices();

    test('the default choices are free', () {
      expect(VideoRules.locks(free), isEmpty);
      expect(VideoRules.free(free), free);
    });

    test('showing the hand, its skin and its side are everybody\'s', () {
      for (final kind in VideoHandKind.values) {
        for (var skin = 0; skin < VideoHandStyle.skinCount; skin++) {
          final hand = VideoHandStyle(
            kind: kind,
            skin: skin,
            leftHanded: skin.isOdd,
          );
          expect(VideoRules.handNeedsPlus(hand), isFalse);
        }
      }
    });

    test('boards, tools, sleeves, all pages and long videos are paid', () {
      expect(
        [for (final b in VideoBoard.values) VideoRules.boardNeedsPlus(b)],
        [false, true, true, true],
      );
      expect(
        [for (final t in VideoTool.values) VideoRules.toolNeedsPlus(t)],
        [false, true, true, true],
      );
      expect(VideoRules.sleeveNeedsPlus(VideoHandStyle.defaultSleeve), isFalse);
      expect(VideoRules.sleeveNeedsPlus(2), isTrue);
      expect(
        VideoRules.handNeedsPlus(
          const VideoHandStyle(kind: VideoHandKind.tool, sleeve: 2),
        ),
        isFalse,
      );
      final all = free.copyWith(
        length: VideoLength.s180,
        board: VideoBoard.glass,
        hand: const VideoHandStyle(tool: VideoTool.marker),
        pages: VideoPages.all,
      );
      expect(VideoRules.locks(all), VideoLock.values);
    });

    test('the free way keeps the frame and the person\'s hand', () {
      const tried = VideoChoices(
        format: VideoFormat.square,
        length: VideoLength.s60,
        board: VideoBoard.chalkboard,
        hand: VideoHandStyle(
          kind: VideoHandKind.hand,
          tool: VideoTool.chalk,
          skin: 3,
          sleeve: 4,
          leftHanded: true,
        ),
        pages: VideoPages.all,
      );
      final made = VideoRules.free(tried);
      expect(VideoRules.locks(made), isEmpty);
      expect(made.format, VideoFormat.square);
      expect(made.length, VideoLength.s30);
      expect(made.board, VideoBoard.whiteboard);
      expect(made.pages, VideoPages.current);
      expect(made.hand.skin, 3);
      expect(made.hand.leftHanded, isTrue);
      expect(made.hand.tool, VideoTool.pen);
      expect(made.hand.sleeve, VideoHandStyle.defaultSleeve);
      expect(
        VideoRules.free(tried.copyWith(length: VideoLength.s15)).length,
        VideoLength.s15,
      );
    });
  });
}
