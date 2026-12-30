library;

export 'page_session_stub.dart'
    if (dart.library.js_interop) 'page_session_web.dart'
    show platformPageSession;

abstract interface class PageSession {
  Uri get location;

  String? read(String key);

  void write(String key, String? value);

  void replaceAddress(Uri to);

  void leaveTo(Uri to);

  Stream<void> get restored;
}
