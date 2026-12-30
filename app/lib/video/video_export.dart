library;

import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../plan/plan_store.dart';
import '../session/document_session.dart';
import 'video_encoder.dart';
import 'video_options.dart';

abstract interface class VideoFrameSource {
  int get width;

  int get height;

  Future<void> prepare();

  Future<Uint8List> frameAt(double t);

  bool isStill(double a, double b);
}

final class RevealFrameSource implements VideoFrameSource {
  RevealFrameSource(this.video);

  final RevealVideo video;

  @override
  int get width => video.width;

  @override
  int get height => video.height;

  @override
  Future<void> prepare() => video.prepare();

  @override
  Future<Uint8List> frameAt(double t) => renderRevealFrameRgba(video, t);

  @override
  bool isStill(double a, double b) => video.isStill(a, b);
}

typedef VideoRender = ({bool hd, String? watermark, String? endCard});

List<NodeId> videoPagesOf(DocumentSession session) {
  final c = session.controller;
  return [
    for (final page in c.document.pages)
      if (!planReveal(c.scene, page.id, duration: 1).isEmpty) page.id,
  ];
}

RevealVideo revealVideoOf(
  DocumentSession session,
  VideoChoices choices,
  VideoRender render,
) {
  final c = session.controller;
  final measurer = c.scene.textMeasurer;
  final all = choices.pages == VideoPages.all
      ? videoPagesOf(session)
      : const <NodeId>[];
  return RevealVideo(
    scene: c.scene,
    show: planRevealShow(
      c.scene,
      all.isEmpty ? [c.pageId] : all,
      duration: choices.length.seconds.toDouble(),
    ),
    width: choices.format.widthAt(hd: render.hd),
    height: choices.format.heightAt(hd: render.hd),
    board: choices.board,
    hand: choices.hand,
    watermark: render.watermark,
    endCard: render.endCard,
    images: session.images,
    text: measurer is FlutterTextMeasurer ? measurer : null,
    backdrops: session.backdrops,
  );
}

int videoBitRate(int width, int height, int fps) =>
    (width * height * fps * 0.12).round();

enum VideoExportOutcome { done, cancelled, failed }

final class VideoExportJob {
  VideoExportJob({
    required this.frames,
    required this.encoder,
    required this.path,
    required this.seconds,
    this.fps = videoFps,
  });

  final VideoFrameSource frames;

  final VideoEncoder encoder;

  final String path;

  final double seconds;

  final int fps;

  final ValueNotifier<double> progress = ValueNotifier(0);

  bool _cancelled = false;

  void cancel() => _cancelled = true;

  bool get isCancelled => _cancelled;

  int get frameCount => (seconds * fps).round();

  Future<VideoExportOutcome> run() async {
    var started = false;
    try {
      await frames.prepare();
      if (_cancelled) return VideoExportOutcome.cancelled;
      await encoder.start(
        path: path,
        width: frames.width,
        height: frames.height,
        fps: fps,
        bitRate: videoBitRate(frames.width, frames.height, fps),
      );
      started = true;
      final count = frameCount;
      double? previous;
      for (var i = 0; i < count; i++) {
        if (_cancelled) {
          await encoder.cancel();
          return VideoExportOutcome.cancelled;
        }
        final t = RevealPlan.timeOfFrame(i, fps);
        if (previous != null && frames.isStill(previous, t)) {
          await encoder.repeatFrame();
        } else {
          await encoder.addFrame(await frames.frameAt(t));
        }
        previous = t;
        progress.value = (i + 1) / count;
      }
      await encoder.finish();
      return VideoExportOutcome.done;
    } on Object {
      if (started) {
        try {
          await encoder.cancel();
        } on Object {}
      }
      return VideoExportOutcome.failed;
    }
  }

  void dispose() => progress.dispose();
}

typedef RevealVideoBuilder =
    RevealVideo Function(VideoChoices choices, VideoRender render);

final class VideoExportSetup {
  const VideoExportSetup({
    required this.video,
    required this.plan,
    this.pageCount = 1,
    required this.encoder,
    required this.outputPath,
    required this.deliver,
    this.saveToPhotos,
    this.savesWithPanel = false,
    this.frames = RevealFrameSource.new,
  });

  final RevealVideoBuilder video;

  final PlanStore plan;

  final int pageCount;

  final VideoEncoder Function() encoder;

  final Future<String> Function() outputPath;

  final Future<bool> Function(String path) deliver;

  final Future<bool> Function(String path)? saveToPhotos;

  final bool savesWithPanel;

  final VideoFrameSource Function(RevealVideo video) frames;
}

final class VideoServices {
  const VideoServices({
    required this.encoder,
    this.photos,
    this.frames = RevealFrameSource.new,
    this.temporaryDirectory = _systemTemporaryDirectory,
  });

  final VideoEncoder Function() encoder;

  final VideoPhotos? photos;

  final VideoFrameSource Function(RevealVideo video) frames;

  final Future<String> Function() temporaryDirectory;

  static Future<String> _systemTemporaryDirectory() async =>
      (await getTemporaryDirectory()).path;
}

VideoServices? platformVideoServices() => switch (platformVideoEncoder()) {
  final encoder? => VideoServices(
    encoder: encoder,
    photos: platformVideoPhotos(),
  ),
  null => null,
};
