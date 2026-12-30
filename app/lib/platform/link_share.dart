library;

import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import 'touch_dialogs.dart' show sharePopoverOrigin;

typedef LinkShare = Future<void> Function(Uri link);

LinkShare? platformLinkShare() {
  if (kIsWeb) return null;
  return switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.android => _share,
    _ => null,
  };
}

Future<void> _share(Uri link) async {
  final ios = defaultTargetPlatform == TargetPlatform.iOS;
  await SharePlus.instance.share(
    ShareParams(
      uri: ios ? link : null,
      text: ios ? null : link.toString(),
      sharePositionOrigin: sharePopoverOrigin(),
    ),
  );
}
