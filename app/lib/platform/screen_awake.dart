library;

import 'dart:async';

import 'package:flutter/services.dart';

import 'screen_awake_stub.dart'
    if (dart.library.js_interop) 'screen_awake_web.dart';

const BasicMessageChannel<Object?> awakeChannel = BasicMessageChannel(
  'formea/awake',
  StandardMessageCodec(),
);

const Duration screenAwakeFor = Duration(minutes: 10);

final class ScreenAwake {
  Timer? _until;
  bool _on = false;

  bool get isOn => _on;

  void touch() {
    _send(true);
    _until?.cancel();
    _until = Timer(screenAwakeFor, release);
  }

  void hold() {
    _until?.cancel();
    _until = null;
    _send(true);
  }

  void release() {
    _until?.cancel();
    _until = null;
    _send(false);
  }

  void _send(bool on) {
    if (on == _on) return;
    _on = on;
    keepBrowserAwake(on);
    unawaited(awakeChannel.send(on));
  }
}
