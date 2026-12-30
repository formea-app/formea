library;

export 'tab_guard_stub.dart'
    if (dart.library.js_interop) 'tab_guard_web.dart'
    show platformTabGuard;

abstract interface class TabGuard {
  Future<bool> claim();

  Future<void> get granted;

  void askForIt();

  bool get lost;

  set beforeYield(Future<void> Function()? save);
}
