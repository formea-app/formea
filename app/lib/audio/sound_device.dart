library;

import 'dart:async';
import 'dart:typed_data';

final class RecordedSound {
  const RecordedSound({required this.bytes, required this.mime});

  final Uint8List bytes;

  final String mime;
}

enum RecordStart { started, denied, unavailable, busy }

abstract interface class SoundDevice {
  bool get canRecord;

  Future<RecordStart> startRecording();

  Future<RecordedSound?> stopRecording();

  Future<void> play(String id, Uint8List bytes, String mime);

  Future<void> pause();

  Future<void> resume();

  Future<void> seek(int ms);

  Future<void> stopPlayback();

  Stream<int> get positionMs;

  Stream<void> get completed;

  Future<void> dispose();
}

final class NoSoundDevice implements SoundDevice {
  const NoSoundDevice();

  @override
  bool get canRecord => false;

  @override
  Future<RecordStart> startRecording() async => RecordStart.unavailable;

  @override
  Future<RecordedSound?> stopRecording() async => null;

  @override
  Future<void> play(String id, Uint8List bytes, String mime) async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> seek(int ms) async {}

  @override
  Future<void> stopPlayback() async {}

  @override
  Stream<int> get positionMs => const Stream.empty();

  @override
  Stream<void> get completed => const Stream.empty();

  @override
  Future<void> dispose() async {}
}
