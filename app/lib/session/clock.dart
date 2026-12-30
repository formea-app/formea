library;

import 'dart:async';

abstract interface class ScheduledTask {
  void cancel();
}

abstract interface class AppClock {
  DateTime now();

  ScheduledTask schedule(Duration delay, void Function() callback);
}

final class SystemClock implements AppClock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();

  @override
  ScheduledTask schedule(Duration delay, void Function() callback) =>
      _TimerTask(Timer(delay, callback));
}

final class _TimerTask implements ScheduledTask {
  _TimerTask(this._timer);
  final Timer _timer;

  @override
  void cancel() => _timer.cancel();
}

final class ManualClock implements AppClock {
  ManualClock([DateTime? start]) : _now = start ?? DateTime.utc(2026, 1, 1, 9);

  DateTime _now;
  final List<_ManualTask> _tasks = [];

  @override
  DateTime now() => _now;

  int get pending => _tasks.where((t) => !t.cancelled).length;

  @override
  ScheduledTask schedule(Duration delay, void Function() callback) {
    final t = _ManualTask(_now.add(delay), callback);
    _tasks.add(t);
    return t;
  }

  void advance(Duration by) {
    final end = _now.add(by);
    while (true) {
      _tasks.removeWhere((t) => t.cancelled);
      _ManualTask? next;
      for (final t in _tasks) {
        if (!t.at.isAfter(end) && (next == null || t.at.isBefore(next.at))) {
          next = t;
        }
      }
      if (next == null) break;
      _tasks.remove(next);
      if (next.at.isAfter(_now)) _now = next.at;
      next.callback();
    }
    _now = end;
  }
}

final class _ManualTask implements ScheduledTask {
  _ManualTask(this.at, this.callback);
  final DateTime at;
  final void Function() callback;
  bool cancelled = false;

  @override
  void cancel() => cancelled = true;
}
