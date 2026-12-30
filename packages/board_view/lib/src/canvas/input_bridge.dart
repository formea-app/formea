library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' as fg;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show KeyEventResult;

import 'touch_samples.dart';

const int clickIntervalMs = 400;

const double mouseClickSlop = 6;

const double stylusClickSlop = 12;

const double touchClickSlop = 24;

final class InputBridge {
  InputBridge(this.controller, {TouchSamples? touchSamples})
    : _touchSamples = touchSamples ?? TouchSamples.instance;

  final TouchSamples _touchSamples;

  final EditorController controller;

  final Set<int> _foreign = <int>{};

  int _clicks = 0;
  int _lastUpMs = 0;
  Vec2 _lastDownAt = Vec2.zero;
  PointerKind _lastKind = PointerKind.mouse;
  int _lastButtons = 0;
  int? _clickPointer;

  final Map<int, Vec2> _panZoomStart = <int, Vec2>{};

  bool _spaceDown = false;

  static bool get primaryIsMeta =>
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.iOS;

  static Modifiers modifiersNow() {
    final k = HardwareKeyboard.instance;
    final meta = k.isMetaPressed;
    final control = k.isControlPressed;
    return Modifiers(
      shift: k.isShiftPressed,
      alt: k.isAltPressed,
      control: control,
      meta: meta,
      primary: primaryIsMeta ? meta : control,
    );
  }

  void claimPointer(int pointer) => _foreign.add(pointer);

  static PointerKind kindOf(fg.PointerDeviceKind kind) => switch (kind) {
    fg.PointerDeviceKind.mouse => PointerKind.mouse,
    fg.PointerDeviceKind.touch => PointerKind.touch,
    fg.PointerDeviceKind.stylus => PointerKind.stylus,
    fg.PointerDeviceKind.invertedStylus => PointerKind.eraser,
    fg.PointerDeviceKind.trackpad => PointerKind.trackpad,
    fg.PointerDeviceKind.unknown => PointerKind.mouse,
  };

  static PointerPhase? phaseOf(fg.PointerEvent e) => switch (e) {
    fg.PointerDownEvent() => PointerPhase.down,
    fg.PointerMoveEvent() => PointerPhase.move,
    fg.PointerUpEvent() => PointerPhase.up,
    fg.PointerCancelEvent() => PointerPhase.cancel,
    fg.PointerHoverEvent() => PointerPhase.hover,
    _ => null,
  };

  PointerInput? toPointerInput(fg.PointerEvent e, {Modifiers? modifiers}) {
    final phase = phaseOf(e);
    if (phase == null) return null;
    final kind = kindOf(e.kind);
    final position = Vec2(e.localPosition.dx, e.localPosition.dy);
    final timeMs = e.timeStamp.inMilliseconds;
    final stylus = kind == PointerKind.stylus || kind == PointerKind.eraser;
    final hasPressure = stylus && e.pressureMax > e.pressureMin;
    final pressure = hasPressure
        ? ((e.pressure - e.pressureMin) / (e.pressureMax - e.pressureMin))
              .clamp(0.0, 1.0)
              .toDouble()
        : 0.5;
    final tilted = stylus && (e.tilt != 0 || e.orientation != 0);
    final buttons = switch (phase) {
      PointerPhase.up || PointerPhase.cancel || PointerPhase.hover => 0,
      _ => e.buttons & (kPrimaryButton | kSecondaryButton | kMiddleButton),
    };
    var clicks = 1;
    switch (phase) {
      case PointerPhase.down:
        clicks = _press(e.pointer, kind, position, timeMs, buttons);
      case PointerPhase.up || PointerPhase.cancel:
        _release(e.pointer, kind, position, timeMs, phase);
      case PointerPhase.move || PointerPhase.hover:
        break;
    }
    return PointerInput(
      pointer: e.pointer,
      phase: phase,
      kind: kind,
      position: position,
      buttons: buttons,
      pressure: pressure,
      hasPressure: hasPressure,
      altitude: tilted ? math.max(0, math.pi / 2 - e.tilt) : null,
      azimuth: tilted ? e.orientation : null,
      modifiers: modifiers ?? modifiersNow(),
      clickCount: clicks,
      timeMs: timeMs,
      samples: _samplesOf(e, phase, stylus),
      radius: kind == PointerKind.touch && e.radiusMajor > 0
          ? e.radiusMajor
          : null,
    );
  }

  List<PointerSample> _samplesOf(
    fg.PointerEvent e,
    PointerPhase phase,
    bool stylus,
  ) {
    final taken = phase == PointerPhase.hover
        ? const <TouchSample>[]
        : _touchSamples.take(e.device, e.timeStamp.inMicroseconds);
    if (phase == PointerPhase.up || phase == PointerPhase.cancel) {
      _touchSamples.drop(e.device);
    }
    if (phase == PointerPhase.down || taken.isEmpty) return const [];
    return [
      for (final s in taken)
        () {
          final at = fg.PointerEvent.transformPosition(
            e.transform,
            Offset(s.x, s.y),
          );
          return PointerSample(
            position: Vec2(at.dx, at.dy),
            timeMs: s.timeUs ~/ 1000,
            pressure: s.pressure.clamp(0.0, 1.0),
            altitude: stylus ? s.altitude : null,
            azimuth: stylus ? s.azimuth : null,
          );
        }(),
    ];
  }

  int _press(int pointer, PointerKind kind, Vec2 at, int ms, int buttons) {
    final slop = _slopFor(kind);
    final continues =
        _clicks > 0 &&
        _clickPointer == null &&
        kind == _lastKind &&
        buttons == _lastButtons &&
        ms - _lastUpMs <= clickIntervalMs &&
        at.distanceTo(_lastDownAt) <= slop;
    _clicks = continues ? math.min(_clicks + 1, 3) : 1;
    _lastDownAt = at;
    _lastKind = kind;
    _lastButtons = buttons;
    _clickPointer = pointer;
    return _clicks;
  }

  void _release(
    int pointer,
    PointerKind kind,
    Vec2 at,
    int ms,
    PointerPhase phase,
  ) {
    if (pointer != _clickPointer) return;
    _clickPointer = null;
    _lastUpMs = ms;
    if (phase == PointerPhase.cancel ||
        at.distanceTo(_lastDownAt) > _slopFor(kind)) {
      _clicks = 0;
    }
  }

  static double _slopFor(PointerKind kind) => switch (kind) {
    PointerKind.touch => touchClickSlop,
    PointerKind.stylus || PointerKind.eraser => stylusClickSlop,
    PointerKind.mouse || PointerKind.trackpad => mouseClickSlop,
  };

  bool pointer(fg.PointerEvent e) {
    if (_foreign.contains(e.pointer)) {
      if (e is fg.PointerUpEvent || e is fg.PointerCancelEvent) {
        _foreign.remove(e.pointer);
      }
      return false;
    }
    final input = toPointerInput(e);
    if (input == null) return false;
    controller.pointer(input);
    return true;
  }

  void signal(fg.PointerSignalEvent e) {
    _traceEvent('signal', e);
    if (e is! fg.PointerScrollEvent && e is! fg.PointerScaleEvent) return;
    fg.GestureBinding.instance.pointerSignalResolver.register(e, (event) {
      final at = Vec2(event.localPosition.dx, event.localPosition.dy);
      switch (event) {
        case fg.PointerScrollEvent(:final scrollDelta):
          controller.scroll(
            ScrollInput(
              position: at,
              delta: Vec2(scrollDelta.dx, scrollDelta.dy),
              modifiers: modifiersNow(),
            ),
          );
        case fg.PointerScaleEvent(:final scale):
          controller
            ..scale(ScaleInput(focal: at, phase: ScalePhase.start))
            ..scale(
              ScaleInput(focal: at, phase: ScalePhase.update, scale: scale),
            )
            ..scale(ScaleInput(focal: at, phase: ScalePhase.end));
        default:
          break;
      }
    });
  }

  void panZoomStart(fg.PointerPanZoomStartEvent e) {
    _traceEvent('panZoomStart', e);
    final at = Vec2(e.localPosition.dx, e.localPosition.dy);
    _panZoomStart[e.pointer] = at;
    controller.scale(ScaleInput(focal: at, phase: ScalePhase.start));
  }

  void panZoomUpdate(fg.PointerPanZoomUpdateEvent e) {
    _traceEvent('panZoomUpdate pan=${e.pan} scale=${e.scale}', e);
    final start = _panZoomStart[e.pointer];
    if (start == null) return;
    final local = fg.PointerEvent.transformDeltaViaPositions(
      untransformedEndPosition: e.position + e.pan,
      untransformedDelta: e.pan,
      transform: e.transform,
    );
    final pan = Vec2(local.dx, local.dy);
    controller.scale(
      ScaleInput(focal: start + pan, phase: ScalePhase.update, scale: e.scale),
    );
  }

  void panZoomEnd(fg.PointerPanZoomEndEvent e) {
    _traceEvent('panZoomEnd', e);
    final start = _panZoomStart.remove(e.pointer);
    if (start == null) return;
    controller.scale(ScaleInput(focal: start, phase: ScalePhase.end));
  }

  static const bool _trace = bool.fromEnvironment('BOARDS_TRACE_INPUT');

  void _traceEvent(String what, fg.PointerEvent e) {
    if (!_trace) return;
    final c = controller.camera;
    debugPrint(
      '[input] $what ${e.runtimeType} kind=${e.kind} p=${e.pointer} '
      'at=${e.localPosition} camera=(${c.origin.x.toStringAsFixed(1)}, '
      '${c.origin.y.toStringAsFixed(1)}) zoom=${c.zoom.toStringAsFixed(3)}',
    );
  }

  static final Map<LogicalKeyboardKey, String> _named = {
    LogicalKeyboardKey.enter: 'Enter',
    LogicalKeyboardKey.numpadEnter: 'Enter',
    LogicalKeyboardKey.escape: 'Escape',
    LogicalKeyboardKey.backspace: 'Backspace',
    LogicalKeyboardKey.delete: 'Delete',
    LogicalKeyboardKey.tab: 'Tab',
    LogicalKeyboardKey.space: 'Space',
    LogicalKeyboardKey.arrowLeft: 'ArrowLeft',
    LogicalKeyboardKey.arrowRight: 'ArrowRight',
    LogicalKeyboardKey.arrowUp: 'ArrowUp',
    LogicalKeyboardKey.arrowDown: 'ArrowDown',
    LogicalKeyboardKey.home: 'Home',
    LogicalKeyboardKey.end: 'End',
    LogicalKeyboardKey.pageUp: 'PageUp',
    LogicalKeyboardKey.pageDown: 'PageDown',
    LogicalKeyboardKey.f1: 'F1',
    LogicalKeyboardKey.f2: 'F2',
    LogicalKeyboardKey.f3: 'F3',
    LogicalKeyboardKey.f4: 'F4',
    LogicalKeyboardKey.f5: 'F5',
    LogicalKeyboardKey.f6: 'F6',
    LogicalKeyboardKey.f7: 'F7',
    LogicalKeyboardKey.f8: 'F8',
    LogicalKeyboardKey.f9: 'F9',
    LogicalKeyboardKey.f10: 'F10',
    LogicalKeyboardKey.f11: 'F11',
    LogicalKeyboardKey.f12: 'F12',
  };

  static final Map<PhysicalKeyboardKey, String> _letterAt = {
    PhysicalKeyboardKey.keyA: 'a',
    PhysicalKeyboardKey.keyB: 'b',
    PhysicalKeyboardKey.keyC: 'c',
    PhysicalKeyboardKey.keyD: 'd',
    PhysicalKeyboardKey.keyE: 'e',
    PhysicalKeyboardKey.keyF: 'f',
    PhysicalKeyboardKey.keyG: 'g',
    PhysicalKeyboardKey.keyH: 'h',
    PhysicalKeyboardKey.keyI: 'i',
    PhysicalKeyboardKey.keyJ: 'j',
    PhysicalKeyboardKey.keyK: 'k',
    PhysicalKeyboardKey.keyL: 'l',
    PhysicalKeyboardKey.keyM: 'm',
    PhysicalKeyboardKey.keyN: 'n',
    PhysicalKeyboardKey.keyO: 'o',
    PhysicalKeyboardKey.keyP: 'p',
    PhysicalKeyboardKey.keyQ: 'q',
    PhysicalKeyboardKey.keyR: 'r',
    PhysicalKeyboardKey.keyS: 's',
    PhysicalKeyboardKey.keyT: 't',
    PhysicalKeyboardKey.keyU: 'u',
    PhysicalKeyboardKey.keyV: 'v',
    PhysicalKeyboardKey.keyW: 'w',
    PhysicalKeyboardKey.keyX: 'x',
    PhysicalKeyboardKey.keyY: 'y',
    PhysicalKeyboardKey.keyZ: 'z',
  };

  static String? keyName(
    LogicalKeyboardKey key, {
    String? character,
    Modifiers modifiers = Modifiers.none,
    PhysicalKeyboardKey? physical,
  }) {
    final named = _named[key];
    if (named != null) return named;
    final label = key.keyLabel;
    if (label.length == 1) {
      final code = label.codeUnitAt(0);
      final isLetter = code >= 0x41 && code <= 0x5A;
      if (isLetter) return label.toLowerCase();
    }
    final byPosition = _letterAt[physical];
    if (byPosition != null && _isOtherScript(label, character)) {
      return byPosition;
    }
    if (!modifiers.anyCommand && character != null && character.length == 1) {
      final code = character.codeUnitAt(0);
      if (code >= 0x20 && code != 0x7F) return character;
    }
    if (label.length == 1) return label.toLowerCase();
    return null;
  }

  static bool _isOtherScript(String label, String? character) {
    final shown = label.isNotEmpty ? label : (character ?? '');
    return shown.isNotEmpty && shown.codeUnitAt(0) > 0x7F;
  }

  KeyInput? toKeyInput(KeyEvent e, {Modifiers? modifiers}) {
    final m = modifiers ?? modifiersNow();
    final name = keyName(
      e.logicalKey,
      character: e.character,
      modifiers: m,
      physical: e.physicalKey,
    );
    if (name == null) return null;
    return KeyInput(
      name,
      isDown: e is! KeyUpEvent,
      isRepeat: e is KeyRepeatEvent,
      modifiers: m,
      text: e.character,
    );
  }

  KeyEventResult key(KeyEvent e) {
    final k = toKeyInput(e);
    if (k == null) return KeyEventResult.ignored;
    if (controller.textEdit != null) {
      if (!k.isDown) return KeyEventResult.ignored;
      if (k.key == 'Escape') {
        controller.key(k);
        return KeyEventResult.handled;
      }
      if (k.key == 'Enter' && k.modifiers.primary) {
        controller.commitTextEdit();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (k.key == 'Space') _spaceDown = k.isDown;
    return controller.key(k) ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  void releaseKeys() {
    if (!_spaceDown) return;
    _spaceDown = false;
    controller.key(const KeyInput('Space', isDown: false));
  }
}
