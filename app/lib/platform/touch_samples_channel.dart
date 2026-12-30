library;

import 'package:board_view/board_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const BasicMessageChannel<ByteData> touchSamplesChannel = BasicMessageChannel(
  'formea/touch_samples',
  BinaryCodec(),
);

void listenToTouchSamples() {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
  touchSamplesChannel.setMessageHandler((message) async {
    if (message != null) TouchSamples.instance.addMessage(message);
    return ByteData(0);
  });
}
