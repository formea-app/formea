library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show SingleActivator;

import 'command_ids.dart';

const Map<String, ShortcutBinding> shellChords = {
  'primary+n': ShortcutBinding(ShellCommand.newDocument),
  'primary+o': ShortcutBinding(ShellCommand.open),
  'primary+s': ShortcutBinding(ShellCommand.save),
  'primary+shift+s': ShortcutBinding(ShellCommand.saveAs),
  'primary+w': ShortcutBinding(ShellCommand.close),
  'primary+f': ShortcutBinding(ShellCommand.find),
  'primary+,': ShortcutBinding(ShellCommand.settings),
};

final ShortcutTable appShortcutTable = ShortcutTable({
  ...ShortcutTable.standard.bindings,
  ...shellChords,
});

SingleActivator? activatorForChord(String chord, {TargetPlatform? platform}) {
  final p = platform ?? defaultTargetPlatform;
  final apple = p == TargetPlatform.macOS || p == TargetPlatform.iOS;
  var rest = chord;
  var primary = false, shift = false, alt = false;
  while (true) {
    if (rest.startsWith('primary+') && rest.length > 8) {
      primary = true;
      rest = rest.substring(8);
    } else if (rest.startsWith('shift+') && rest.length > 6) {
      shift = true;
      rest = rest.substring(6);
    } else if (rest.startsWith('alt+') && rest.length > 4) {
      alt = true;
      rest = rest.substring(4);
    } else {
      break;
    }
  }
  final key = logicalKeyFor(rest);
  if (key == null) return null;
  return SingleActivator(
    key,
    meta: primary && apple,
    control: primary && !apple,
    shift: shift,
    alt: alt,
  );
}

LogicalKeyboardKey? logicalKeyFor(String name) {
  switch (name) {
    case 'Delete':
      return LogicalKeyboardKey.delete;
    case 'Backspace':
      return LogicalKeyboardKey.backspace;
    case 'Escape':
      return LogicalKeyboardKey.escape;
    case 'Enter':
      return LogicalKeyboardKey.enter;
    case 'Tab':
      return LogicalKeyboardKey.tab;
    case 'Space':
      return LogicalKeyboardKey.space;
  }
  if (name.length != 1) return null;
  final c = name.toLowerCase();
  final code = c.codeUnitAt(0);
  if (code >= 0x61 && code <= 0x7A) {
    return LogicalKeyboardKey.findKeyByKeyId(code) ?? LogicalKeyboardKey(code);
  }
  return switch (c) {
    '0' => LogicalKeyboardKey.digit0,
    '1' => LogicalKeyboardKey.digit1,
    '2' => LogicalKeyboardKey.digit2,
    '3' => LogicalKeyboardKey.digit3,
    '4' => LogicalKeyboardKey.digit4,
    '5' => LogicalKeyboardKey.digit5,
    '6' => LogicalKeyboardKey.digit6,
    '7' => LogicalKeyboardKey.digit7,
    '8' => LogicalKeyboardKey.digit8,
    '9' => LogicalKeyboardKey.digit9,
    '=' => LogicalKeyboardKey.equal,
    '-' => LogicalKeyboardKey.minus,
    '[' => LogicalKeyboardKey.bracketLeft,
    ']' => LogicalKeyboardKey.bracketRight,
    "'" => LogicalKeyboardKey.quote,
    ',' => LogicalKeyboardKey.comma,
    '.' => LogicalKeyboardKey.period,
    '/' => LogicalKeyboardKey.slash,
    ';' => LogicalKeyboardKey.semicolon,
    '\\' => LogicalKeyboardKey.backslash,
    _ => null,
  };
}
