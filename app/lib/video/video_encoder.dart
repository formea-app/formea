library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract interface class VideoEncoder {
  Future<void> start({
    required String path,
    required int width,
    required int height,
    required int fps,
    required int bitRate,
  });

  Future<void> addFrame(Uint8List rgba);

  Future<void> repeatFrame();

  Future<void> finish();

  Future<void> cancel();
}

abstract interface class VideoPhotos {
  Future<bool> saveVideo(String path);
}

const MethodChannel videoChannel = MethodChannel('board/video_encoder');

final class ChannelVideoEncoder implements VideoEncoder {
  const ChannelVideoEncoder();

  @override
  Future<void> start({
    required String path,
    required int width,
    required int height,
    required int fps,
    required int bitRate,
  }) => videoChannel.invokeMethod<void>('start', {
    'path': path,
    'width': width,
    'height': height,
    'fps': fps,
    'bitRate': bitRate,
  });

  @override
  Future<void> addFrame(Uint8List rgba) =>
      videoChannel.invokeMethod<void>('frame', {'rgba': rgba});

  @override
  Future<void> repeatFrame() => videoChannel.invokeMethod<void>('repeat');

  @override
  Future<void> finish() => videoChannel.invokeMethod<void>('finish');

  @override
  Future<void> cancel() => videoChannel.invokeMethod<void>('cancel');
}

final class ChannelVideoPhotos implements VideoPhotos {
  const ChannelVideoPhotos();

  @override
  Future<bool> saveVideo(String path) async {
    try {
      return await videoChannel.invokeMethod<bool>('saveToPhotos', {
            'path': path,
          }) ??
          false;
    } on PlatformException {
      return false;
    }
  }
}

VideoEncoder Function()? platformVideoEncoder() {
  if (kIsWeb) return null;
  return switch (defaultTargetPlatform) {
    TargetPlatform.iOS ||
    TargetPlatform.macOS ||
    TargetPlatform.android => ChannelVideoEncoder.new,
    _ => null,
  };
}

VideoPhotos? platformVideoPhotos() =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
    ? const ChannelVideoPhotos()
    : null;
