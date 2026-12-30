library;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

bool _wanted = false;
bool _listening = false;
web.WakeLockSentinel? _lock;

void keepBrowserAwake(bool on) {
  _wanted = on;
  if (!_listening && on) {
    _listening = true;
    web.document.addEventListener(
      'visibilitychange',
      ((web.Event _) => unawaited(_ask())).toJS,
    );
  }
  unawaited(_ask());
}

Future<void> _ask() async {
  try {
    if (!_wanted) {
      final lock = _lock;
      _lock = null;
      await lock?.release().toDart;
      return;
    }
    if (web.document.visibilityState != 'visible') return;
    if (_lock case final held? when !held.released) return;
    final lock = await web.window.navigator.wakeLock.request('screen').toDart;
    if (_wanted) {
      _lock = lock;
    } else {
      await lock.release().toDart;
    }
  } on Object {
    return;
  }
}
