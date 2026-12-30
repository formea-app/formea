library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'tab_guard.dart';

TabGuard? platformTabGuard() => _guard;

final WebTabGuard _guard = WebTabGuard._();

final class WebTabGuard implements TabGuard {
  WebTabGuard._();

  static const String _name = 'formea.app';
  static const String _takeOver = 'take-over';
  static const String _saving = 'saving';
  static const String _saved = 'saved';

  static const Duration _silence = Duration(seconds: 3);

  static const Duration _patience = Duration(seconds: 15);

  static const Duration _relief = Duration(seconds: 2);

  final Completer<void> _granted = Completer<void>();
  Future<bool>? _claim;
  Future<void> Function()? _save;
  web.BroadcastChannel? _channel;
  Timer? _deadline;
  bool _asking = false;
  bool _yielding = false;
  bool _lost = false;

  @override
  set beforeYield(Future<void> Function()? save) => _save = save;

  @override
  Future<void> get granted => _granted.future;

  @override
  bool get lost => _lost;

  @override
  Future<bool> claim() => _claim ??= _ask();

  Future<bool> _ask() async {
    try {
      final navigator = web.window.navigator;
      if (!(navigator as JSObject).has('locks')) return true;
      _channel = web.BroadcastChannel(_name)
        ..onmessage = ((web.MessageEvent e) => _hear(e.data.dartify())).toJS;
      final first = Completer<bool>();
      _request(
        web.LockOptions(ifAvailable: true),
        (lock) => first.complete(lock != null),
        refused: () => first.isCompleted ? null : first.complete(true),
      );
      if (await first.future) {
        _have();
        return true;
      }
      _request(null, (_) => _have());
      return false;
    } on Object {
      return true;
    }
  }

  void _request(
    web.LockOptions? options,
    void Function(web.Lock? lock) answer, {
    void Function()? refused,
  }) {
    var held = false;
    final callback = ((web.Lock? lock) {
      held = lock != null;
      answer(lock);
      return (held ? Completer<JSAny?>().future : Future<JSAny?>.value()).toJS;
    }).toJS;
    final locks = web.window.navigator.locks;
    unawaited(
      (options == null
              ? locks.request(_name, callback)
              : locks.request(_name, options, callback))
          .toDart
          .then(
            (_) {},
            onError: (Object _) => held ? _lose() : refused?.call(),
          ),
    );
  }

  void _hear(Object? message) {
    if (_granted.isCompleted) {
      if (message == _takeOver) unawaited(_yield());
    } else if (_asking) {
      if (message == _saving) _takeIn(_patience);
      if (message == _saved) _take();
    }
  }

  void _have() {
    _deadline?.cancel();
    if (!_granted.isCompleted) _granted.complete();
  }

  void _lose() {
    _lost = true;
    web.window.location.reload();
  }

  Future<void> _yield() async {
    if (_yielding || _lost) return;
    _yielding = true;
    _channel?.postMessage(_saving.toJS);
    try {
      await _save?.call();
    } on Object {}
    _channel?.postMessage(_saved.toJS);
    await Future<void>.delayed(_relief);
    if (!_lost) web.window.location.reload();
  }

  @override
  void askForIt() {
    if (_asking || _granted.isCompleted) return;
    _asking = true;
    _takeIn(_silence);
    _channel?.postMessage(_takeOver.toJS);
  }

  void _takeIn(Duration wait) {
    _deadline?.cancel();
    _deadline = Timer(wait, _take);
  }

  void _take() {
    _deadline?.cancel();
    if (_granted.isCompleted) return;
    _request(web.LockOptions(steal: true), (_) => _have());
  }
}
