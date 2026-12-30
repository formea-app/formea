library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter/foundation.dart';

import '../session/clock.dart';
import '../session/document_session.dart';
import 'sound_device.dart';

final class AudioDeck extends ChangeNotifier {
  AudioDeck({required SoundDevice device, required AppClock clock})
    : _device = device,
      _clock = clock {
    _subs
      ..add(device.positionMs.listen(_onPosition))
      ..add(device.completed.listen((_) => _onCompleted()));
  }

  final SoundDevice _device;
  final AppClock _clock;
  final List<StreamSubscription<Object?>> _subs = [];

  DocumentSession? _recSession;
  NodeId? _recPage;
  DateTime? _recStartedAt;
  ScheduledTask? _tick;
  bool _starting = false;
  bool _stopping = false;

  DocumentSession? _playSession;
  String? _playing;
  bool _paused = false;
  int _positionMs = 0;

  bool get canRecord => _device.canRecord;

  bool get isRecording => _recStartedAt != null;

  bool isRecordingIn(DocumentSession session) =>
      isRecording && identical(_recSession, session);

  Duration get elapsed {
    final t = _recStartedAt;
    return t == null ? Duration.zero : _clock.now().difference(t);
  }

  String? playingIn(DocumentSession session) =>
      identical(_playSession, session) ? _playing : null;

  bool get isPaused => _paused;

  int get positionMs => _positionMs;

  Future<RecordStart> start(DocumentSession session) async {
    if (isRecording || _starting || _stopping) return RecordStart.busy;
    _starting = true;
    try {
      await stopPlayback();
      final outcome = await _device.startRecording();
      if (outcome != RecordStart.started) return outcome;
      _recSession = session;
      _recPage = session.controller.pageId;
      _recStartedAt = _clock.now();
      _armTick();
      notifyListeners();
      return outcome;
    } finally {
      _starting = false;
    }
  }

  void _armTick() {
    _tick = _clock.schedule(const Duration(seconds: 1), () {
      if (!isRecording) return;
      notifyListeners();
      _armTick();
    });
  }

  Future<bool> stop() async {
    final session = _recSession;
    final page = _recPage;
    final startedAt = _recStartedAt;
    if (session == null || page == null || startedAt == null || _stopping) {
      return false;
    }
    _stopping = true;
    final ms = _clock.now().difference(startedAt).inMilliseconds;
    _tick?.cancel();
    _tick = null;
    _recSession = null;
    _recPage = null;
    _recStartedAt = null;
    notifyListeners();
    try {
      final sound = await _device.stopRecording();
      if (sound == null || sound.bytes.isEmpty || session.isClosed) {
        return false;
      }
      final c = session.controller;
      final target = c.document.node(page) is PageNode ? page : c.pageId;
      return addPageRecording(
        c,
        target,
        StoredAsset(
          id: assetIdOf(sound.bytes),
          bytes: sound.bytes,
          mime: sound.mime,
        ),
        durationMs: ms,
        startedAtMs: startedAt.toUtc().millisecondsSinceEpoch,
      );
    } finally {
      _stopping = false;
    }
  }

  Future<void> toggle(DocumentSession session, PageRecording recording) async {
    if (isRecording || _starting) return;
    if (playingIn(session) == recording.asset) {
      _paused = !_paused;
      notifyListeners();
      await (_paused ? _device.pause() : _device.resume());
      return;
    }
    final sound = session.assets[recording.asset];
    if (sound == null) return;
    await _device.stopPlayback();
    _playSession = session;
    _playing = recording.asset;
    _paused = false;
    _positionMs = 0;
    notifyListeners();
    try {
      await _device.play(recording.asset, sound.bytes, sound.mime);
    } on Object {
      _forgetPlayback();
    }
  }

  Future<void> seek(int ms) async {
    if (_playing == null) return;
    _positionMs = ms < 0 ? 0 : ms;
    notifyListeners();
    await _device.seek(_positionMs);
  }

  Future<void> stopPlayback() async {
    if (_playing == null) return;
    _forgetPlayback();
    await _device.stopPlayback();
  }

  Future<void> finishFor(DocumentSession session) async {
    if (isRecordingIn(session)) await stop();
    if (identical(_playSession, session)) await stopPlayback();
  }

  void _forgetPlayback() {
    _playSession = null;
    _playing = null;
    _paused = false;
    _positionMs = 0;
    notifyListeners();
  }

  void _onPosition(int ms) {
    if (_playing == null || ms == _positionMs) return;
    _positionMs = ms;
    notifyListeners();
  }

  void _onCompleted() {
    if (_playing != null) _forgetPlayback();
  }

  @override
  void dispose() {
    _tick?.cancel();
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    unawaited(_device.dispose());
    super.dispose();
  }
}
