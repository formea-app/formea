library;

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';

Stream<Uri>? platformAppLinks() {
  if (kIsWeb) return null;
  return switch (defaultTargetPlatform) {
    TargetPlatform.iOS ||
    TargetPlatform.android ||
    TargetPlatform.macOS => AppLinks().uriLinkStream,
    _ => null,
  };
}
