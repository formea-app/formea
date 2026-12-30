import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart' as be;
import 'package:board_view/board_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'canvas_rig.dart';

void main() {
  late be.EditorController c;
  late InputBridge bridge;
  setUp(() {
    c = newController();
    bridge = InputBridge(c);
  });
  tearDown(() => c.dispose());

  const none = be.Modifiers.none;
  Duration at(int ms) => Duration(milliseconds: ms);

  be.PointerInput down(
    int pointer,
    Offset position,
    int ms, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
    int buttons = kPrimaryButton,
  }) => bridge.toPointerInput(
    PointerDownEvent(
      pointer: pointer,
      kind: kind,
      position: position,
      buttons: buttons,
      timeStamp: at(ms),
    ),
    modifiers: none,
  )!;

  void up(
    int pointer,
    Offset position,
    int ms, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) => bridge.toPointerInput(
    PointerUpEvent(
      pointer: pointer,
      kind: kind,
      position: position,
      timeStamp: at(ms),
    ),
    modifiers: none,
  );

  group('pointer conversion', () {
    test('device kinds map to the editor kinds; an inverted stylus erases', () {
      expect(InputBridge.kindOf(PointerDeviceKind.mouse), be.PointerKind.mouse);
      expect(InputBridge.kindOf(PointerDeviceKind.touch), be.PointerKind.touch);
      expect(
        InputBridge.kindOf(PointerDeviceKind.stylus),
        be.PointerKind.stylus,
      );
      expect(
        InputBridge.kindOf(PointerDeviceKind.invertedStylus),
        be.PointerKind.eraser,
      );
      expect(
        InputBridge.kindOf(PointerDeviceKind.trackpad),
        be.PointerKind.trackpad,
      );
      expect(
        InputBridge.kindOf(PointerDeviceKind.unknown),
        be.PointerKind.mouse,
      );
    });

    test('position, time and buttons are carried over; buttons are 0 on '
        'release', () {
      final d = down(
        1,
        const Offset(12.5, 40),
        1000,
        buttons: kPrimaryButton | kSecondaryButton,
      );
      expect(d.phase, be.PointerPhase.down);
      expect(d.position, const Vec2(12.5, 40));
      expect(d.timeMs, 1000);
      expect(d.buttons, be.kPrimaryButton | be.kSecondaryButton);
      final u = bridge.toPointerInput(
        const PointerUpEvent(
          pointer: 1,
          position: Offset(12.5, 40),
          buttons: 1,
        ),
        modifiers: none,
      )!;
      expect(u.phase, be.PointerPhase.up);
      expect(u.buttons, 0);
    });

    test('pressure is normalised for a stylus and ignored for mouse and '
        'touch', () {
      final pen = bridge.toPointerInput(
        const PointerDownEvent(
          pointer: 1,
          kind: PointerDeviceKind.stylus,
          pressure: 3,
          pressureMin: 1,
          pressureMax: 5,
        ),
        modifiers: none,
      )!;
      expect(pen.hasPressure, isTrue);
      expect(pen.pressure, closeTo(0.5, 1e-12));
      for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
        final e = bridge.toPointerInput(
          PointerDownEvent(
            pointer: 2,
            kind: kind,
            pressure: 0.9,
            pressureMax: 1,
          ),
          modifiers: none,
        )!;
        expect(e.hasPressure, isFalse, reason: '$kind');
      }
      final flat = bridge.toPointerInput(
        const PointerDownEvent(
          pointer: 3,
          kind: PointerDeviceKind.stylus,
          pressureMin: 1,
          pressureMax: 1,
        ),
        modifiers: none,
      )!;
      expect(flat.hasPressure, isFalse);
    });

    test(
      'tilt becomes altitude and orientation azimuth, for a stylus only',
      () {
        final pen = bridge.toPointerInput(
          const PointerMoveEvent(
            pointer: 1,
            kind: PointerDeviceKind.stylus,
            tilt: math.pi / 6,
            orientation: 0.25,
          ),
          modifiers: none,
        )!;
        expect(pen.altitude, closeTo(math.pi / 3, 1e-12));
        expect(pen.azimuth, 0.25);
        final upright = bridge.toPointerInput(
          const PointerMoveEvent(pointer: 1, kind: PointerDeviceKind.stylus),
          modifiers: none,
        )!;
        expect(upright.altitude, isNull);
        expect(upright.azimuth, isNull);
      },
    );

    test('scroll and pan-zoom events are not contacts', () {
      expect(InputBridge.phaseOf(const PointerScrollEvent()), isNull);
      expect(
        InputBridge.phaseOf(const PointerHoverEvent()),
        be.PointerPhase.hover,
      );
      expect(
        InputBridge.phaseOf(const PointerCancelEvent()),
        be.PointerPhase.cancel,
      );
    });
  });

  group('click counting', () {
    test('quick presses at the same place count up to three', () {
      var ms = 1000;
      final counts = <int>[];
      for (var i = 0; i < 4; i++) {
        counts.add(down(i, const Offset(100, 100), ms += 50).clickCount);
        up(i, const Offset(100, 100), ms += 50);
      }
      expect(counts, [1, 2, 3, 3]);
    });

    test('a slow second press starts over', () {
      expect(down(1, const Offset(100, 100), 1000).clickCount, 1);
      up(1, const Offset(100, 100), 1050);
      expect(
        down(2, const Offset(100, 100), 1050 + clickIntervalMs + 1).clickCount,
        1,
      );
    });

    test('a press beyond the slop starts over; touch has a wider slop', () {
      expect(down(1, const Offset(100, 100), 1000).clickCount, 1);
      up(1, const Offset(100, 100), 1050);
      expect(down(2, const Offset(110, 100), 1100).clickCount, 1);
      up(2, const Offset(110, 100), 1150);

      const touch = PointerDeviceKind.touch;
      expect(down(3, const Offset(300, 300), 2000, kind: touch).clickCount, 1);
      up(3, const Offset(300, 300), 2050, kind: touch);
      expect(down(4, const Offset(315, 300), 2100, kind: touch).clickCount, 2);
    });

    test('a drag is not a click', () {
      expect(down(1, const Offset(100, 100), 1000).clickCount, 1);
      up(1, const Offset(160, 100), 1100);
      expect(down(2, const Offset(160, 100), 1150).clickCount, 1);
    });

    test('another button or another device starts over', () {
      expect(down(1, const Offset(100, 100), 1000).clickCount, 1);
      up(1, const Offset(100, 100), 1050);
      expect(
        down(
          2,
          const Offset(100, 100),
          1100,
          buttons: kSecondaryButton,
        ).clickCount,
        1,
      );
      up(2, const Offset(100, 100), 1150);
      expect(
        down(
          3,
          const Offset(100, 100),
          1200,
          kind: PointerDeviceKind.touch,
        ).clickCount,
        1,
      );
    });
  });

  group('key names', () {
    String? name(
      LogicalKeyboardKey key, {
      String? character,
      be.Modifiers m = none,
      PhysicalKeyboardKey? physical,
    }) => InputBridge.keyName(
      key,
      character: character,
      modifiers: m,
      physical: physical,
    );

    test('a layout of another script names letter keys by position', () {
      const em = LogicalKeyboardKey(0x43C);
      expect(name(em, character: 'м', physical: PhysicalKeyboardKey.keyV), 'v');
      const omega = LogicalKeyboardKey(0x3C9);
      expect(
        name(
          omega,
          m: const be.Modifiers(primary: true),
          physical: PhysicalKeyboardKey.keyV,
        ),
        'v',
      );
      expect(
        name(
          LogicalKeyboardKey.keyA,
          character: 'a',
          physical: PhysicalKeyboardKey.keyQ,
        ),
        'a',
      );
      const enye = LogicalKeyboardKey(0xF1);
      expect(
        name(enye, character: 'ñ', physical: PhysicalKeyboardKey.semicolon),
        'ñ',
      );
    });

    test('named keys use the editor names', () {
      expect(name(LogicalKeyboardKey.enter), 'Enter');
      expect(name(LogicalKeyboardKey.numpadEnter), 'Enter');
      expect(name(LogicalKeyboardKey.escape), 'Escape');
      expect(name(LogicalKeyboardKey.space, character: ' '), 'Space');
      expect(name(LogicalKeyboardKey.arrowLeft), 'ArrowLeft');
      expect(name(LogicalKeyboardKey.f2), 'F2');
      expect(name(LogicalKeyboardKey.backspace), 'Backspace');
    });

    test('letters are lowercase whatever the modifiers', () {
      expect(name(LogicalKeyboardKey.keyV, character: 'v'), 'v');
      expect(
        name(
          LogicalKeyboardKey.keyZ,
          character: 'Z',
          m: const be.Modifiers(shift: true),
        ),
        'z',
      );
      expect(
        name(
          LogicalKeyboardKey.keyZ,
          m: const be.Modifiers(primary: true, shift: true),
        ),
        'z',
      );
    });

    test('other characters are the typed character, or the key label in a '
        'command chord', () {
      expect(
        name(
          LogicalKeyboardKey.digit1,
          character: '!',
          m: const be.Modifiers(shift: true),
        ),
        '!',
      );
      expect(
        name(
          LogicalKeyboardKey.equal,
          character: '+',
          m: const be.Modifiers(primary: true, shift: true),
        ),
        '=',
      );
      expect(
        name(LogicalKeyboardKey.minus, m: const be.Modifiers(primary: true)),
        '-',
      );
    });

    test('modifiers alone have no name', () {
      expect(name(LogicalKeyboardKey.shiftLeft), isNull);
      expect(name(LogicalKeyboardKey.controlLeft), isNull);
    });
  });
}
