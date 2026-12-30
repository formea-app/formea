library;

export 'url_opener_stub.dart'
    if (dart.library.io) 'url_opener_io.dart'
    if (dart.library.js_interop) 'url_opener_web.dart'
    show platformUrlOpener;

abstract interface class UrlOpener {
  bool get canOpen;

  Future<bool> open(Uri url);
}

final class NoUrlOpener implements UrlOpener {
  const NoUrlOpener();

  @override
  bool get canOpen => false;

  @override
  Future<bool> open(Uri url) async => false;
}

bool isWebAddress(Uri url) =>
    (url.scheme == 'https' || url.scheme == 'http') && url.host.isNotEmpty;
