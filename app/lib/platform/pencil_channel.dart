library;

import 'dart:async';

import 'package:board_editor/board_editor.dart' show StylusAction;
import 'package:flutter/services.dart';

const BasicMessageChannel<String?> pencilChannel = BasicMessageChannel(
  'formea/pencil',
  StringCodec(),
);

Stream<StylusAction> get pencilActions {
  if (!_listening) {
    _listening = true;
    pencilChannel.setMessageHandler((name) async {
      if (stylusActionOf(name) case final action?) _actions.add(action);
      return null;
    });
  }
  return _actions.stream;
}

bool _listening = false;
final StreamController<StylusAction> _actions = StreamController.broadcast();

StylusAction? stylusActionOf(String? name) => switch (name) {
  'switchEraser' => StylusAction.swapEraser,
  'switchPrevious' => StylusAction.lastTool,
  'showColorPalette' ||
  'showInkAttributes' ||
  'showContextualPalette' => StylusAction.palette,
  _ => null,
};
