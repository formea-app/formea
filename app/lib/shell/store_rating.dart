library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

import '../platform/store_review.dart';
import '../session/clock.dart';
import '../session/document_session.dart';
import 'notices.dart';
import 'shell_controller.dart';

const int ratingDocuments = 3;

const Duration ratingPause = Duration(seconds: 2);

const Duration ratingInterval = Duration(days: 122);

final class StoreRating {
  StoreRating({
    required this.shell,
    required this.review,
    required this.inSight,
  }) : _last = shell.active {
    _notices = shell.notices.listen((n) {
      if (n is ExportedNotice) _succeeded();
    });
    shell.addListener(_onShell);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  final ShellController shell;

  final StoreReview review;

  final bool Function() inSight;

  late final StreamSubscription<ShellNotice> _notices;
  DocumentSession? _last;
  ScheduledTask? _wait;

  bool _owed = false;

  AppClock get _clock => shell.services.env.clock;

  void dispose() {
    _wait?.cancel();
    unawaited(_notices.cancel());
    shell.removeListener(_onShell);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    HardwareKeyboard.instance.removeHandler(_onKey);
  }

  void _succeeded() {
    _owed = true;
    _wait?.cancel();
    _wait = _clock.schedule(ratingPause, _ask);
  }

  void _onShell() {
    final left = _last;
    _last = shell.active;
    if (left == null || shell.active != null) return;
    final worked =
        left.controller.history.canUndo &&
        shell.services.library.documents.length >= ratingDocuments;
    if (worked || _owed) _succeeded();
  }

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent || event is PointerScrollEvent) _busy();
  }

  bool _onKey(KeyEvent event) {
    _busy();
    return false;
  }

  void _busy() {
    _wait?.cancel();
    _wait = null;
  }

  void _ask() {
    _wait = null;
    if (!_mayAsk) return;
    _owed = false;
    final now = _clock.now();
    unawaited(
      shell.services.settings.update((s) => s.copyWith(ratingAskedAt: now)),
    );
    unawaited(review.ask());
  }

  bool get _mayAsk {
    final services = shell.services;
    if (!_owed || !inSight()) return false;
    if (shell.isPresenting || services.audio.isRecording) return false;
    if (services.welcome.shownThisRun) return false;
    final c = shell.active?.controller;
    if (c != null &&
        (c.isBusy ||
            c.textEdit != null ||
            c.toolId == 'pen' ||
            c.toolId == 'eraser')) {
      return false;
    }
    final asked = services.settings.value.ratingAskedAt;
    return asked == null ||
        _clock.now().difference(asked).abs() >= ratingInterval;
  }
}
