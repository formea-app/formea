library;

import 'package:web/web.dart' as web;

import 'url_opener.dart';

UrlOpener platformUrlOpener() => const WebUrlOpener();

final class WebUrlOpener implements UrlOpener {
  const WebUrlOpener();

  @override
  bool get canOpen => true;

  @override
  Future<bool> open(Uri url) async {
    if (!isWebAddress(url)) return false;
    try {
      web.window.open(url.toString(), '_blank', 'noopener,noreferrer');
      return true;
    } on Object {
      return false;
    }
  }
}
