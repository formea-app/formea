library;

import 'package:board_core/board_core.dart';

enum PointerKind { mouse, touch, stylus, eraser, trackpad }

enum PointerPhase { hover, down, move, up, cancel }

final class Modifiers {
  const Modifiers({
    this.shift = false,
    this.alt = false,
    this.control = false,
    this.meta = false,
    this.primary = false,
  });

  static const Modifiers none = Modifiers();

  final bool shift;

  final bool alt;

  final bool control;

  final bool meta;

  final bool primary;

  bool get anyCommand => alt || control || meta || primary;

  @override
  bool operator ==(Object other) =>
      other is Modifiers &&
      other.shift == shift &&
      other.alt == alt &&
      other.control == control &&
      other.meta == meta &&
      other.primary == primary;

  @override
  int get hashCode => Object.hash(shift, alt, control, meta, primary);

  @override
  String toString() =>
      'Modifiers(${[if (shift) 'shift', if (alt) 'alt', if (control) 'control', if (meta) 'meta', if (primary) 'primary'].join('+')})';
}

const int kPrimaryButton = 1;

const int kSecondaryButton = 2;

const int kMiddleButton = 4;

final class PointerSample {
  const PointerSample({
    required this.position,
    required this.timeMs,
    this.pressure = 0.5,
    this.altitude,
    this.azimuth,
  });

  final Vec2 position;

  final int timeMs;

  final double pressure;

  final double? altitude;

  final double? azimuth;
}

final class PointerInput {
  const PointerInput({
    required this.pointer,
    required this.phase,
    required this.position,
    this.kind = PointerKind.mouse,
    this.buttons = kPrimaryButton,
    this.pressure = 0.5,
    this.hasPressure = false,
    this.altitude,
    this.azimuth,
    this.modifiers = Modifiers.none,
    this.clickCount = 1,
    this.timeMs = 0,
    this.samples = const [],
    this.radius,
  });

  final int pointer;

  final PointerPhase phase;

  final PointerKind kind;

  final Vec2 position;

  final int buttons;

  final double pressure;

  final bool hasPressure;

  final double? altitude;

  final double? azimuth;

  final Modifiers modifiers;

  final int clickCount;

  final int timeMs;

  final List<PointerSample> samples;

  final double? radius;

  PointerInput copyWith({
    PointerPhase? phase,
    Vec2? position,
    int? buttons,
    Modifiers? modifiers,
    int? timeMs,
  }) => PointerInput(
    pointer: pointer,
    phase: phase ?? this.phase,
    kind: kind,
    position: position ?? this.position,
    buttons: buttons ?? this.buttons,
    pressure: pressure,
    hasPressure: hasPressure,
    altitude: altitude,
    azimuth: azimuth,
    modifiers: modifiers ?? this.modifiers,
    clickCount: clickCount,
    timeMs: timeMs ?? this.timeMs,
    samples: samples,
    radius: radius,
  );

  @override
  String toString() =>
      'PointerInput(#$pointer ${phase.name} ${kind.name} $position b$buttons)';
}

final class ScrollInput {
  const ScrollInput({
    required this.position,
    required this.delta,
    this.modifiers = Modifiers.none,
  });

  final Vec2 position;

  final Vec2 delta;

  final Modifiers modifiers;
}

enum ScalePhase { start, update, end }

final class ScaleInput {
  const ScaleInput({required this.focal, required this.phase, this.scale = 1});

  final Vec2 focal;

  final double scale;

  final ScalePhase phase;
}

final class KeyInput {
  const KeyInput(
    this.key, {
    this.isDown = true,
    this.isRepeat = false,
    this.modifiers = Modifiers.none,
    this.text,
  });

  final String key;

  final String? text;

  final bool isDown;

  final bool isRepeat;

  final Modifiers modifiers;

  String? get printable {
    if (key.length != 1 || modifiers.anyCommand) return null;
    final typed = text;
    if (typed != null && typed.isNotEmpty) {
      final first = typed.codeUnitAt(0);
      return first < 0x20 || first == 0x7F ? null : typed;
    }
    final code = key.codeUnitAt(0);
    if (code < 0x20 || code == 0x7F) return null;
    return modifiers.shift ? key.toUpperCase() : key;
  }

  @override
  String toString() => 'KeyInput($key ${isDown ? 'down' : 'up'} $modifiers)';
}

enum StylusAction { swapEraser, lastTool, palette }
