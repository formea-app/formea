library;

final class Emitter<T> {
  List<_Entry<T>> _entries = const [];
  bool _disposed = false;

  void Function() listen(void Function(T event) listener) {
    if (_disposed) {
      throw StateError('Emitter.listen called after dispose');
    }
    final entry = _Entry<T>(listener);
    _entries = [..._entries, entry];
    return () {
      if (!entry.active) return;
      entry.active = false;
      _entries = [
        for (final e in _entries)
          if (!identical(e, entry)) e,
      ];
    };
  }

  void emit(T event) {
    final snapshot = _entries;
    Object? firstError;
    StackTrace? firstStack;
    for (final entry in snapshot) {
      if (!entry.active) continue;
      try {
        entry.listener(event);
      } catch (error, stack) {
        if (firstError == null) {
          firstError = error;
          firstStack = stack;
        }
      }
    }
    if (firstError != null) {
      Error.throwWithStackTrace(firstError, firstStack!);
    }
  }

  bool get hasListeners => _entries.isNotEmpty;

  void dispose() {
    for (final e in _entries) {
      e.active = false;
    }
    _entries = const [];
    _disposed = true;
  }
}

final class _Entry<T> {
  _Entry(this.listener);
  final void Function(T event) listener;
  bool active = true;
}
