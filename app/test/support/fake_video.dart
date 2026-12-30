import 'dart:async';
import 'dart:typed_data';

import 'package:board_app/video/video_encoder.dart';
import 'package:board_app/video/video_export.dart';
import 'package:board_view/board_view.dart' show RevealVideo;

final class FakeVideoEncoder implements VideoEncoder {
  ({String path, int width, int height, int fps, int bitRate})? started;

  final List<Uint8List?> frames = [];

  bool finished = false, cancelled = false;

  int? failAfter;

  Completer<void>? gate;

  @override
  Future<void> start({
    required String path,
    required int width,
    required int height,
    required int fps,
    required int bitRate,
  }) async {
    started = (
      path: path,
      width: width,
      height: height,
      fps: fps,
      bitRate: bitRate,
    );
  }

  @override
  Future<void> addFrame(Uint8List rgba) async {
    await gate?.future;
    if (failAfter case final n? when frames.length >= n) {
      throw StateError('encoder failed');
    }
    frames.add(rgba);
  }

  @override
  Future<void> repeatFrame() async {
    await gate?.future;
    frames.add(null);
  }

  @override
  Future<void> finish() async => finished = true;

  @override
  Future<void> cancel() async => cancelled = true;
}

final class FakeFrameSource implements VideoFrameSource {
  FakeFrameSource({this.stillFrom = double.infinity, this.broken = false});

  final double stillFrom;

  final bool broken;

  final List<double> painted = [];

  bool prepared = false;

  @override
  int get width => 2;

  @override
  int get height => 1;

  @override
  Future<void> prepare() async {
    if (broken) throw StateError('no pictures');
    prepared = true;
  }

  @override
  Future<Uint8List> frameAt(double t) async {
    painted.add(t);
    return Uint8List(8)..[0] = (t * 10).round() & 0xFF;
  }

  @override
  bool isStill(double a, double b) => a >= stillFrom && b >= stillFrom;
}

final class FakeVideoPhotos implements VideoPhotos {
  FakeVideoPhotos({this.answer = true});

  bool answer;

  final List<String> saved = [];

  @override
  Future<bool> saveVideo(String path) async {
    saved.add(path);
    return answer;
  }
}

VideoServices fakeVideoServices({
  FakeVideoEncoder? encoder,
  FakeVideoPhotos? photos,
  FakeFrameSource Function()? frames,
  List<RevealVideo>? made,
}) {
  final e = encoder ?? FakeVideoEncoder();
  return VideoServices(
    encoder: () => e,
    photos: photos,
    frames: (video) {
      made?.add(video);
      return frames?.call() ?? FakeFrameSource(stillFrom: 12);
    },
    temporaryDirectory: () async => '/tmp',
  );
}
