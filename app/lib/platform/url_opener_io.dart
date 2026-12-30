library;

import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

import 'url_opener.dart';

UrlOpener platformUrlOpener() {
  if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
    return const DesktopUrlOpener();
  }
  if (Platform.isIOS || Platform.isAndroid) return const LauncherUrlOpener();
  return const NoUrlOpener();
}

final class LauncherUrlOpener implements UrlOpener {
  const LauncherUrlOpener();

  @override
  bool get canOpen => true;

  @override
  Future<bool> open(Uri url) async {
    if (!isWebAddress(url)) return false;
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}

final class DesktopUrlOpener implements UrlOpener {
  const DesktopUrlOpener();

  @override
  bool get canOpen => true;

  @override
  Future<bool> open(Uri url) async {
    if (!isWebAddress(url)) return false;
    final address = url.toString();
    try {
      if (Platform.isMacOS) {
        final r = await Process.run('/usr/bin/open', [address]);
        return r.exitCode == 0;
      }
      if (Platform.isWindows) {
        final r = await Process.run('rundll32', [
          'url.dll,FileProtocolHandler',
          address,
        ]);
        return r.exitCode == 0;
      }
      await Process.start('xdg-open', [
        address,
      ], mode: ProcessStartMode.detached);
      return true;
    } on ProcessException {
      return false;
    }
  }
}
