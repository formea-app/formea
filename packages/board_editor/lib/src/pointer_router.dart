library;

import 'package:board_core/board_core.dart';

import 'input.dart';
import 'touch.dart';

enum PointerOwner {
  tool,

  eraser,

  pan,

  pinch,

  contextMenu,

  hold,

  assist,

  waiting,

  none,
}

final class PinchStep {
  const PinchStep(this.previousFocal, this.focal, this.scale);

  final Vec2 previousFocal;

  final Vec2 focal;

  final double scale;
}

final class PointerRoute {
  const PointerRoute(
    this.owner, {
    this.cancelPointers = const [],
    this.panDelta = Vec2.zero,
    this.pinch,
    this.fingerTap = 0,
    this.begins = false,
    this.restoresView = false,
  });

  final PointerOwner owner;

  final List<int> cancelPointers;

  final Vec2 panDelta;

  final PinchStep? pinch;

  final int fingerTap;

  final bool begins;

  final bool restoresView;
}

final class RouterContext {
  const RouterContext({
    required this.toolId,
    required this.penOnlyDrawing,
    required this.spaceHeld,
    this.fingerDraws,
    this.assistable = false,
    this.restHand = false,
  });

  final String toolId;

  final bool penOnlyDrawing;

  final bool spaceHeld;

  final bool? fingerDraws;

  final bool assistable;

  final bool restHand;

  bool get inks => toolId == 'pen' || toolId == 'eraser';
}

final class _Track {
  _Track(this.owner, this.kind, this.position, this.downMs) : start = position;

  PointerOwner owner;
  final PointerKind kind;
  Vec2 position;
  final Vec2 start;
  final int downMs;

  double travel = 0;

  bool holdArmed = false;

  bool palm = false;

  bool ink = false;

  bool nearPen = false;
}

final class _TapGroup {
  _TapGroup(this.startMs);

  final int startMs;
  final Set<int> live = <int>{};
  int count = 0;
  bool spoiled = false;
}

final class PointerRouter {
  final Map<int, _Track> _tracks = {};
  final Set<int> _pens = <int>{};
  int? _penUpMs;
  bool _stylusSeen = false;
  _TapGroup? _tap;
  bool _handSeen = false;

  double? _narrowest;

  bool get stylusSeen => _stylusSeen;

  PointerOwner? ownerOf(int pointer) => _tracks[pointer]?.owner;

  Vec2? downPositionOf(int pointer) => _tracks[pointer]?.start;

  bool get anyDown => _tracks.isNotEmpty;

  bool get holdPending => _tracks.values.any((t) => t.holdArmed);

  bool get penDown => _pens.isNotEmpty;

  bool takeHandSeen() {
    if (!_handSeen || _tracks.values.any((t) => t.ink)) return false;
    _handSeen = false;
    return true;
  }

  bool get navigating => _tracks.values.any((t) => _moves(t.owner));

  static bool _moves(PointerOwner owner) =>
      owner == PointerOwner.pan || owner == PointerOwner.pinch;

  bool get pinching => _tracks.values.any((t) => t.owner == PointerOwner.pinch);

  void reset() {
    _tracks.clear();
    _pens.clear();
    _tap = null;
  }

  void allowHold(int pointer) {
    final t = _tracks[pointer];
    if (t == null || t.kind != PointerKind.touch) return;
    if (!_canHold(t.owner) || t.travel >= touchSlopPx) return;
    if (t.owner == PointerOwner.pan && t.nearPen) return;
    t.holdArmed = true;
  }

  static bool _canHold(PointerOwner owner) =>
      owner == PointerOwner.tool || owner == PointerOwner.pan;

  void takeOver(int pointer, PointerOwner owner) {
    final t = _tracks[pointer];
    if (t == null) return;
    t
      ..owner = owner
      ..holdArmed = false;
  }

  List<int> dueHolds(int nowMs) {
    final out = <int>[];
    for (final e in _tracks.entries) {
      final t = e.value;
      if (!t.holdArmed) continue;
      final writing = t.owner == PointerOwner.pan && _pens.isNotEmpty;
      if (!_canHold(t.owner) || t.travel >= touchSlopPx || writing) {
        t.holdArmed = false;
        continue;
      }
      if (nowMs - t.downMs >= longPressMs) {
        t
          ..owner = PointerOwner.hold
          ..holdArmed = false;
        out.add(e.key);
      }
    }
    return out;
  }

  PointerRoute route(PointerInput e, RouterContext ctx) {
    switch (e.phase) {
      case PointerPhase.hover:
        if (_isPen(e.kind)) _stylusSeen = true;
        return const PointerRoute(PointerOwner.tool);
      case PointerPhase.down:
        return _down(e, ctx);
      case PointerPhase.move:
        return _move(e, ctx);
      case PointerPhase.up:
      case PointerPhase.cancel:
        return _up(e, ctx);
    }
  }

  static bool _isPen(PointerKind k) =>
      k == PointerKind.stylus || k == PointerKind.eraser;

  PointerRoute _down(PointerInput e, RouterContext ctx) {
    final kind = e.kind;
    if (_isPen(kind)) {
      _stylusSeen = true;
      _pens.add(e.pointer);
    }
    if (_isPen(kind)) return _penOverHand(e, ctx);
    if (kind != PointerKind.touch) return _plain(e, ctx);

    if (_pens.isNotEmpty) {
      _tracks[e.pointer] = _Track(PointerOwner.none, kind, e.position, e.timeMs)
        ..palm = true;
      return const PointerRoute(PointerOwner.none);
    }

    final inks = ctx.inks && _ownerForNew(e, ctx) == PointerOwner.tool;
    if (inks && _palmSized(e)) {
      _handSeen |= _strokeUnderWay;
      _tracks[e.pointer] = _Track(PointerOwner.none, kind, e.position, e.timeMs)
        ..palm = true;
      return const PointerRoute(PointerOwner.none);
    }

    final touches = _touches().toList();
    if (touches.any((t) => t.value.owner == PointerOwner.assist)) {
      _tracks[e.pointer] = _Track(
        PointerOwner.none,
        kind,
        e.position,
        e.timeMs,
      );
      return const PointerRoute(PointerOwner.none);
    }
    if (touches.length == 1) {
      final first = touches.single.value;
      final precise =
          first.owner == PointerOwner.hold ||
          (first.owner == PointerOwner.tool && ctx.assistable);
      if (precise) {
        _tracks[e.pointer] = _Track(
          PointerOwner.assist,
          kind,
          e.position,
          e.timeMs,
        );
        return const PointerRoute(PointerOwner.assist);
      }
    }
    if (inks && touches.isNotEmpty) {
      final owner = _besideInk(e, ctx, [for (final t in touches) t.value]);
      if (owner != null) {
        _tracks[e.pointer] = _Track(owner, kind, e.position, e.timeMs)
          ..palm = owner == PointerOwner.none;
        if (!((e.radius ?? 0) > 0)) _handSeen |= owner == PointerOwner.none;
        return PointerRoute(owner);
      }
    }
    if (touches.isNotEmpty) {
      final cancel = <int>[
        for (final t in touches)
          if (t.value.owner == PointerOwner.tool ||
              t.value.owner == PointerOwner.eraser ||
              t.value.owner == PointerOwner.hold)
            t.key,
      ];
      for (final t in touches) {
        t.value
          ..owner = PointerOwner.pinch
          ..holdArmed = false;
      }
      _tracks[e.pointer] = _Track(
        PointerOwner.pinch,
        kind,
        e.position,
        e.timeMs,
      );
      _joinTap([...touches.map((t) => t.key), e.pointer]);
      return PointerRoute(PointerOwner.pinch, cancelPointers: cancel);
    }

    final penUp = _penUpMs;
    if (penUp != null && e.timeMs - penUp < palmWindowMs) {
      final owner = _ownerForNew(e, ctx) == PointerOwner.pan
          ? PointerOwner.pan
          : PointerOwner.none;
      _tracks[e.pointer] = _Track(owner, kind, e.position, e.timeMs)
        ..nearPen = true;
      return PointerRoute(owner);
    }
    return _plain(e, ctx);
  }

  PointerRoute _plain(PointerInput e, RouterContext ctx) {
    final owner = _ownerForNew(e, ctx);
    _tracks[e.pointer] = _Track(owner, e.kind, e.position, e.timeMs)
      ..ink =
          ctx.inks && e.kind == PointerKind.touch && owner == PointerOwner.tool;
    return PointerRoute(owner);
  }

  PointerRoute _penOverHand(PointerInput e, RouterContext ctx) {
    final restores = _justNavigating(e.timeMs);
    final begun = <int>[];
    for (final t in _touches().toList()) {
      final o = t.value;
      final young = e.timeMs - o.downMs <= handBeforePenMs;
      final tool = o.owner == PointerOwner.tool;
      if (tool && o.travel >= touchSlopPx && !(o.ink && young)) continue;
      if (!tool && !_moves(o.owner) && o.owner != PointerOwner.waiting) {
        continue;
      }
      if (tool) begun.add(t.key);
      _toPalm(o);
    }
    if (!pinching) _tap = null;
    final own = _plain(e, ctx);
    return PointerRoute(
      own.owner,
      cancelPointers: begun,
      restoresView: restores,
    );
  }

  bool _justNavigating(int nowMs) {
    int? first;
    for (final t in _tracks.values) {
      if (t.kind != PointerKind.touch || !_moves(t.owner)) continue;
      if (first == null || t.downMs < first) first = t.downMs;
    }
    return first != null && nowMs - first <= handBeforePenMs;
  }

  static void _toPalm(_Track t) => t
    ..owner = PointerOwner.none
    ..holdArmed = false
    ..palm = true;

  Iterable<MapEntry<int, _Track>> _touches() => _tracks.entries.where(
    (t) => t.value.kind == PointerKind.touch && !t.value.palm,
  );

  PointerOwner? _besideInk(
    PointerInput e,
    RouterContext ctx,
    List<_Track> others,
  ) {
    if (others.any((t) => t.owner == PointerOwner.hold)) return null;
    final moved = others.where((t) => t.travel >= touchSlopPx);
    if (moved.any((t) => t.ink)) return PointerOwner.none;
    final slid = ctx.restHand && _justNavigating(e.timeMs);
    if (moved.isNotEmpty && !slid) return null;
    if (ctx.restHand || others.any((t) => t.owner == PointerOwner.waiting)) {
      return PointerOwner.waiting;
    }
    var first = e.timeMs;
    for (final t in others) {
      if (t.downMs < first) first = t.downMs;
    }
    final together = others.any((t) => t.owner == PointerOwner.pinch)
        ? fingerTapMs
        : pinchTogetherMs;
    return e.timeMs - first <= together ? null : PointerOwner.waiting;
  }

  bool get _strokeUnderWay =>
      _tracks.values.any((t) => t.ink && t.travel >= touchSlopPx);

  bool _palmSized(PointerInput e) {
    final r = e.radius;
    if (r == null || !(r > 0)) return false;
    final least = _narrowest;
    if (least == null || r < least) _narrowest = r;
    return r >= palmRadiusPx && r >= 2 * _narrowest!;
  }

  List<int> _othersArePalms(int pen) {
    final begun = <int>[];
    for (final t in _touches().toList()) {
      if (t.key == pen) continue;
      if (t.value.owner == PointerOwner.tool ||
          t.value.owner == PointerOwner.hold) {
        begun.add(t.key);
      }
      _toPalm(t.value);
    }
    return begun;
  }

  void _joinTap(List<int> pointers) {
    var g = _tap;
    if (g == null) {
      int? start;
      for (final p in pointers) {
        final t = _tracks[p];
        if (t != null && (start == null || t.downMs < start)) start = t.downMs;
      }
      g = _tap = _TapGroup(start ?? 0);
    }
    for (final p in pointers) {
      if (!g.live.add(p)) continue;
      g.count++;
      final t = _tracks[p];
      if (t == null || t.travel >= touchSlopPx) g.spoiled = true;
    }
  }

  PointerOwner _ownerForNew(PointerInput e, RouterContext ctx) {
    final kind = e.kind;
    if (e.buttons & kMiddleButton != 0) return PointerOwner.pan;
    if (kind == PointerKind.eraser) return PointerOwner.eraser;
    if (kind == PointerKind.stylus) {
      return e.buttons & kSecondaryButton != 0
          ? PointerOwner.eraser
          : PointerOwner.tool;
    }
    if (e.buttons & kSecondaryButton != 0 &&
        (kind == PointerKind.mouse || kind == PointerKind.trackpad)) {
      return PointerOwner.contextMenu;
    }
    if (ctx.toolId == 'hand') return PointerOwner.pan;
    if (ctx.spaceHeld) return PointerOwner.pan;
    final fingerDraws = ctx.fingerDraws ?? !_stylusSeen;
    if (kind == PointerKind.touch &&
        ctx.penOnlyDrawing &&
        !fingerDraws &&
        (ctx.toolId == 'pen' || ctx.toolId == 'eraser')) {
      return PointerOwner.pan;
    }
    return PointerOwner.tool;
  }

  List<_Track> _pinchTracks() => [
    for (final t in _tracks.values)
      if (t.owner == PointerOwner.pinch) t,
  ];

  PointerRoute _move(PointerInput e, RouterContext ctx) {
    final t = _tracks[e.pointer];
    if (t == null) return const PointerRoute(PointerOwner.none);
    final travel = (e.position - t.start).length;
    if (travel > t.travel) t.travel = travel;
    if (t.travel >= touchSlopPx) {
      t.holdArmed = false;
      final g = _tap;
      if (g != null && g.live.contains(e.pointer)) g.spoiled = true;
    }
    if (t.palm && !_handSeen && _strokeUnderWay && _palmSized(e)) {
      _handSeen = true;
    }
    if ((t.ink || t.owner == PointerOwner.waiting) &&
        t.travel < touchSlopPx &&
        _palmSized(e)) {
      final began = t.owner == PointerOwner.tool;
      t
        ..owner = PointerOwner.none
        ..holdArmed = false
        ..ink = false
        ..palm = true;
      return PointerRoute(
        PointerOwner.none,
        cancelPointers: [if (began) e.pointer],
      );
    }
    if (t.owner == PointerOwner.waiting) {
      t.position = e.position;
      if (t.travel < touchSlopPx) {
        return const PointerRoute(PointerOwner.waiting);
      }
      final restores = _justNavigating(t.downMs);
      final palms = _othersArePalms(e.pointer);
      t
        ..owner = PointerOwner.tool
        ..ink = true;
      return PointerRoute(
        PointerOwner.tool,
        cancelPointers: palms,
        begins: true,
        restoresView: restores,
      );
    }
    if (!t.palm && t.travel >= touchSlopPx) {
      for (final o in _touches().toList()) {
        if (o.value.owner != PointerOwner.waiting) continue;
        o.value
          ..owner = PointerOwner.none
          ..palm = true;
      }
    }
    final cancel = <int>[];
    if (t.owner == PointerOwner.assist && t.travel >= touchSlopPx) {
      final pair = <int>[e.pointer];
      for (final entry in _tracks.entries) {
        final o = entry.value;
        if (entry.key == e.pointer || o.kind != PointerKind.touch || o.palm) {
          continue;
        }
        if (o.owner == PointerOwner.tool || o.owner == PointerOwner.hold) {
          cancel.add(entry.key);
          o.owner = PointerOwner.pinch;
          pair.add(entry.key);
        }
      }
      t.owner = PointerOwner.pinch;
      _joinTap(pair);
    }
    switch (t.owner) {
      case PointerOwner.pan:
        if (t.holdArmed) return const PointerRoute(PointerOwner.pan);
        final d = e.position - t.position;
        t.position = e.position;
        return PointerRoute(PointerOwner.pan, panDelta: d);
      case PointerOwner.pinch:
        final before = _pinchTracks();
        final f0 = _centroid(before);
        final s0 = _spread(before, f0);
        t.position = e.position;
        final f1 = _centroid(before);
        final s1 = _spread(before, f1);
        final scale = (s0 > 1e-6 && s1 > 1e-6) ? s1 / s0 : 1.0;
        return PointerRoute(
          PointerOwner.pinch,
          cancelPointers: cancel,
          pinch: PinchStep(f0, f1, scale),
        );
      default:
        t.position = e.position;
        return PointerRoute(t.owner);
    }
  }

  PointerRoute _up(PointerInput e, RouterContext ctx) {
    if (_pens.remove(e.pointer) && _pens.isEmpty) _penUpMs = e.timeMs;
    final t = _tracks.remove(e.pointer);
    if (t == null) return const PointerRoute(PointerOwner.none);
    final rested = e.timeMs - t.downMs >= longPressMs;
    if (t.owner == PointerOwner.waiting) {
      final others = _touches().any(
        (o) => o.value.owner != PointerOwner.waiting,
      );
      if (e.phase == PointerPhase.cancel || rested || !others) {
        return const PointerRoute(PointerOwner.none);
      }
      final restores = _justNavigating(t.downMs);
      return PointerRoute(
        PointerOwner.tool,
        cancelPointers: _othersArePalms(e.pointer),
        begins: true,
        restoresView: restores,
      );
    }
    if (t.ink &&
        t.owner == PointerOwner.tool &&
        ctx.toolId == 'pen' &&
        rested &&
        t.travel < touchSlopPx) {
      return PointerRoute(PointerOwner.none, cancelPointers: [e.pointer]);
    }
    if (t.owner == PointerOwner.pinch) {
      final rest = _pinchTracks();
      if (rest.length == 1) rest.first.owner = PointerOwner.none;
    }
    if (t.owner == PointerOwner.tool || t.owner == PointerOwner.hold) {
      for (final o in _tracks.values) {
        if (o.owner == PointerOwner.assist) o.owner = PointerOwner.none;
      }
    }
    var tap = 0;
    final g = _tap;
    if (g != null && g.live.remove(e.pointer) && g.live.isEmpty) {
      _tap = null;
      final quick = e.timeMs - g.startMs <= fingerTapMs;
      if (e.phase == PointerPhase.up &&
          quick &&
          !g.spoiled &&
          (g.count == 2 || g.count == 3)) {
        tap = g.count;
      }
    }
    return PointerRoute(t.owner, fingerTap: tap);
  }

  static Vec2 _centroid(List<_Track> ts) {
    var x = 0.0, y = 0.0;
    for (final t in ts) {
      x += t.position.x;
      y += t.position.y;
    }
    return ts.isEmpty ? Vec2.zero : Vec2(x / ts.length, y / ts.length);
  }

  static double _spread(List<_Track> ts, Vec2 c) {
    if (ts.length < 2) return 0;
    var sum = 0.0;
    for (final t in ts) {
      sum += t.position.distanceTo(c);
    }
    return sum / ts.length;
  }
}
