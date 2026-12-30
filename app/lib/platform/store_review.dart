library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract interface class StoreReview {
  Future<void> ask();
}

final class ChannelStoreReview implements StoreReview {
  const ChannelStoreReview();

  static const MethodChannel _channel = MethodChannel('formea/store_review');

  @override
  Future<void> ask() async {
    try {
      await _channel.invokeMethod<void>('ask');
    } on PlatformException {
    } on MissingPluginException {}
  }
}

StoreReview? platformStoreReview() =>
    !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)
    ? const ChannelStoreReview()
    : null;
