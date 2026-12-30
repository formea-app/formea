library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'sound_device.dart';

SoundDevice createSoundDevice() => PluginSoundDevice();

final class PluginSoundDevice implements SoundDevice {
  AudioRecorder? _recorder;
  AudioPlayer? _player;
  bool _recording = false;
  int _serial = 0;
  final Map<String, String> _prepared = {};
  final List<StreamSubscription<Object?>> _subs = [];
  final StreamController<int> _position = StreamController<int>.broadcast();
  final StreamController<void> _completed = StreamController<void>.broadcast();

  @override
  bool get canRecord =>
      Platform.isIOS ||
      Platform.isAndroid ||
      Platform.isMacOS ||
      Platform.isWindows;

  @override
  Future<RecordStart> startRecording() async {
    if (!canRecord) return RecordStart.unavailable;
    if (_recording) return RecordStart.busy;
    try {
      final recorder = _recorder ??= AudioRecorder();
      if (!await recorder.hasPermission()) return RecordStart.denied;
      final dir = await getTemporaryDirectory();
      final path = p.join(dir.path, 'recording-${_serial++}.m4a');
      await recorder.start(
        const RecordConfig(bitRate: 64000, numChannels: 1),
        path: path,
      );
      _recording = true;
      return RecordStart.started;
    } on Object {
      return RecordStart.unavailable;
    }
  }

  @override
  Future<RecordedSound?> stopRecording() async {
    if (!_recording) return null;
    _recording = false;
    try {
      final path = await _recorder?.stop();
      if (path == null) return null;
      final file = File(path);
      final bytes = await file.readAsBytes();
      await file.delete();
      return RecordedSound(bytes: bytes, mime: 'audio/mp4');
    } on Object {
      return null;
    }
  }

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer();
    _subs
      ..add(
        player.onPositionChanged.listen((d) => _position.add(d.inMilliseconds)),
      )
      ..add(player.onPlayerComplete.listen((_) => _completed.add(null)));
    return _player = player;
  }

  @override
  Future<void> play(String id, Uint8List bytes, String mime) async {
    var path = _prepared[id];
    if (path == null || !File(path).existsSync()) {
      final dir = await getTemporaryDirectory();
      path = p.join(dir.path, 'play-$id.m4a');
      await File(path).writeAsBytes(bytes, flush: true);
      _prepared[id] = path;
    }
    await _ensurePlayer().play(DeviceFileSource(path, mimeType: mime));
  }

  @override
  Future<void> pause() async => _player?.pause();

  @override
  Future<void> resume() async => _player?.resume();

  @override
  Future<void> seek(int ms) async =>
      _player?.seek(Duration(milliseconds: ms < 0 ? 0 : ms));

  @override
  Future<void> stopPlayback() async => _player?.stop();

  @override
  Stream<int> get positionMs => _position.stream;

  @override
  Stream<void> get completed => _completed.stream;

  @override
  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    await _recorder?.dispose();
    await _player?.dispose();
    await _position.close();
    await _completed.close();
    for (final path in _prepared.values) {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    }
    _prepared.clear();
  }
}
