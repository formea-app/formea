import 'package:board_app/shell/command_ids.dart';
import 'package:board_app/shell/shortcuts.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no shell chord collides with an editor chord', () {
    for (final chord in shellChords.keys) {
      expect(
        ShortcutTable.standard.bindings.containsKey(chord),
        isFalse,
        reason: chord,
      );
    }
    expect(
      appShortcutTable.bindings.length,
      ShortcutTable.standard.bindings.length + shellChords.length,
    );
  });

  for (final platform in TargetPlatform.values) {
    test('no two chords press the same keys on ${platform.name}', () {
      final seen = <String, String>{};
      for (final chord in appShortcutTable.bindings.keys) {
        final a = activatorForChord(chord, platform: platform);
        if (a == null) continue;
        final keys =
            '${a.trigger.keyId}|${a.control}|${a.meta}|${a.shift}|${a.alt}';
        expect(
          seen[keys],
          isNull,
          reason: '$chord and ${seen[keys]} are the same keys',
        );
        seen[keys] = chord;
      }
    });
  }

  test('every shell chord runs a shell command', () {
    for (final b in shellChords.values) {
      expect(ShellCommand.all, contains(b.commandId));
    }
  });

  test('primary is Command on Apple platforms and Control elsewhere', () {
    final mac = activatorForChord(
      'primary+shift+s',
      platform: TargetPlatform.macOS,
    )!;
    expect(mac.meta, isTrue);
    expect(mac.control, isFalse);
    expect(mac.shift, isTrue);
    expect(mac.trigger, LogicalKeyboardKey.keyS);
    final win = activatorForChord(
      'primary+s',
      platform: TargetPlatform.windows,
    )!;
    expect(win.control, isTrue);
    expect(win.meta, isFalse);
    expect(
      activatorForChord('primary+]')!.trigger,
      LogicalKeyboardKey.bracketRight,
    );
    expect(activatorForChord('Delete')!.trigger, LogicalKeyboardKey.delete);
  });
}
