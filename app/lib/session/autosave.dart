library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'clock.dart';

const Duration autosaveDelay = Duration(milliseconds: 1500);

final class Autosave {
  Autosave({
    required this.controller,
    required this.clock,
    required this.onChange,
    required this.onDue,
    this.delay = autosaveDelay,
  }) {
    _unlisten = controller.document.changes.listen(_onDocumentChange);
  }

  final EditorController controller;

  final AppClock clock;

  final void Function() onChange;

  final void Function() onDue;

  final Duration delay;

  late final void Function() _unlisten;
  ScheduledTask? _task;
  bool _disposed = false;

  bool get isPending => _task != null;

  static bool counts(DocumentChange change) {
    final tx = change.transaction;
    if (tx.interim) return false;
    return tx.origin == TxOrigin.local || tx.origin == TxOrigin.history;
  }

  void _onDocumentChange(DocumentChange change) {
    if (!counts(change)) return;
    onChange();
    _reschedule();
  }

  void _reschedule() {
    if (_disposed) return;
    _task?.cancel();
    _task = clock.schedule(delay, _fire);
  }

  void _fire() {
    _task = null;
    if (_disposed) return;
    if (controller.isBusy || controller.textEdit != null) {
      _reschedule();
      return;
    }
    onDue();
  }

  void schedule() {
    onChange();
    _reschedule();
  }

  void cancel() {
    _task?.cancel();
    _task = null;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    cancel();
    _unlisten();
  }
}
