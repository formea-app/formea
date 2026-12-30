import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

PointerInput _p(
  PointerPhase phase, {
  int pointer = 1,
  PointerKind kind = PointerKind.touch,
  Vec2 at = Vec2.zero,
  int t = 0,
  double? radius,
}) => PointerInput(
  pointer: pointer,
  phase: phase,
  position: at,
  kind: kind,
  timeMs: t,
  radius: radius,
);

const RouterContext _ink = RouterContext(
  toolId: 'pen',
  penOnlyDrawing: true,
  spaceHeld: false,
  fingerDraws: true,
);

const RouterContext _rest = RouterContext(
  toolId: 'pen',
  penOnlyDrawing: true,
  spaceHeld: false,
  fingerDraws: true,
  restHand: true,
);

const RouterContext _ctx = RouterContext(
  toolId: 'select',
  penOnlyDrawing: true,
  spaceHeld: false,
  fingerDraws: true,
);

void main() {
  group('long press', () {
    test('a resting finger becomes a hold at 500 ms, not at 499', () {
      final r = PointerRouter();
      expect(r.route(_p(PointerPhase.down), _ctx).owner, PointerOwner.tool);
      r.allowHold(1);
      expect(r.holdPending, isTrue);
      expect(r.dueHolds(499), isEmpty);
      expect(r.ownerOf(1), PointerOwner.tool);
      expect(r.dueHolds(501), [1]);
      expect(r.ownerOf(1), PointerOwner.hold);
      expect(r.holdPending, isFalse);
      expect(
        r.route(_p(PointerPhase.up, t: 600), _ctx).owner,
        PointerOwner.hold,
      );
    });

    test('9 px of wobble keeps the hold; 11 px makes it a drag', () {
      final r = PointerRouter();
      r.route(_p(PointerPhase.down), _ctx);
      r.allowHold(1);
      r.route(_p(PointerPhase.move, at: const Vec2(9, 0), t: 100), _ctx);
      expect(r.dueHolds(501), [1]);

      final r2 = PointerRouter();
      r2.route(_p(PointerPhase.down), _ctx);
      r2.allowHold(1);
      r2.route(_p(PointerPhase.move, at: const Vec2(11, 0), t: 100), _ctx);
      expect(r2.dueHolds(501), isEmpty);
      expect(r2.ownerOf(1), PointerOwner.tool);
    });

    test('a mouse press is never armed', () {
      final r = PointerRouter();
      r.route(_p(PointerPhase.down, kind: PointerKind.mouse), _ctx);
      r.allowHold(1);
      expect(r.holdPending, isFalse);
    });
  });

  group('finger taps', () {
    int tap(int fingers, {int upAt = 120, double travel = 0}) {
      final r = PointerRouter();
      for (var i = 1; i <= fingers; i++) {
        r.route(
          _p(PointerPhase.down, pointer: i, at: Vec2(100.0 * i, 0), t: i * 10),
          _ctx,
        );
      }
      for (var i = 1; i <= fingers; i++) {
        r.route(
          _p(
            PointerPhase.move,
            pointer: i,
            at: Vec2(100.0 * i + travel, 0),
            t: 60,
          ),
          _ctx,
        );
      }
      var result = 0;
      for (var i = 1; i <= fingers; i++) {
        result = r
            .route(
              _p(
                PointerPhase.up,
                pointer: i,
                at: Vec2(100.0 * i + travel, 0),
                t: upAt + i,
              ),
              _ctx,
            )
            .fingerTap;
      }
      return result;
    }

    test('two fingers tapped is 2, three is 3', () {
      expect(tap(2), 2);
      expect(tap(3), 3);
    });

    test('too slow, or a finger that travelled, is not a tap', () {
      expect(tap(2, upAt: 300), 0);
      expect(tap(2, travel: 9), 2);
      expect(tap(2, travel: 11), 0);
    });
  });

  group('palm rejection', () {
    test('a touch while the pen is down is ignored', () {
      final r = PointerRouter();
      r.route(
        _p(PointerPhase.down, pointer: 9, kind: PointerKind.stylus),
        _ctx,
      );
      expect(r.penDown, isTrue);
      expect(
        r.route(_p(PointerPhase.down, t: 50), _ctx).owner,
        PointerOwner.none,
      );
    });

    test('a touch 299 ms after the pen lifted is ignored, 301 ms is not', () {
      final r = PointerRouter();
      r
        ..route(
          _p(PointerPhase.down, pointer: 9, kind: PointerKind.stylus),
          _ctx,
        )
        ..route(
          _p(PointerPhase.up, pointer: 9, kind: PointerKind.stylus, t: 1000),
          _ctx,
        );
      expect(
        r.route(_p(PointerPhase.down, t: 1299), _ctx).owner,
        PointerOwner.none,
      );
      r.route(_p(PointerPhase.up, t: 1300), _ctx);
      expect(
        r.route(_p(PointerPhase.down, pointer: 2, t: 1301), _ctx).owner,
        PointerOwner.tool,
      );
    });

    test('two fingers right after the pen lifted still pinch', () {
      final r = PointerRouter();
      r
        ..route(
          _p(PointerPhase.down, pointer: 9, kind: PointerKind.stylus),
          _ctx,
        )
        ..route(
          _p(PointerPhase.up, pointer: 9, kind: PointerKind.stylus, t: 1000),
          _ctx,
        );
      expect(
        r.route(_p(PointerPhase.down, t: 1100), _ctx).owner,
        PointerOwner.none,
      );
      final second = r.route(
        _p(PointerPhase.down, pointer: 2, at: const Vec2(100, 0), t: 1120),
        _ctx,
      );
      expect(second.owner, PointerOwner.pinch);
      expect(r.ownerOf(1), PointerOwner.pinch);
    });

    test('without any pen a second finger pinches at once', () {
      final r = PointerRouter();
      r.route(_p(PointerPhase.down), _ctx);
      final second = r.route(
        _p(PointerPhase.down, pointer: 2, at: const Vec2(100, 0), t: 20),
        _ctx,
      );
      expect(second.owner, PointerOwner.pinch);
      expect(second.cancelPointers, [1]);
    });
  });

  group('resting second finger', () {
    test('rests while the first holds; moving it 11 px makes a pinch', () {
      final r = PointerRouter();
      r.route(_p(PointerPhase.down), _ctx);
      r.allowHold(1);
      r.dueHolds(600);
      expect(
        r
            .route(
              _p(PointerPhase.down, pointer: 2, at: const Vec2(200, 0), t: 650),
              _ctx,
            )
            .owner,
        PointerOwner.assist,
      );
      final move = r.route(
        _p(PointerPhase.move, pointer: 2, at: const Vec2(211, 0), t: 700),
        _ctx,
      );
      expect(move.owner, PointerOwner.pinch);
      expect(move.cancelPointers, [1]);
    });

    test('rests during a precise tool drag (assistable)', () {
      final r = PointerRouter();
      r.route(_p(PointerPhase.down), _ctx);
      const precise = RouterContext(
        toolId: 'select',
        penOnlyDrawing: true,
        spaceHeld: false,
        assistable: true,
      );
      expect(
        r.route(_p(PointerPhase.down, pointer: 2, t: 30), precise).owner,
        PointerOwner.assist,
      );
    });
  });

  group('the hand beside a stylus the screen takes for a finger', () {
    PointerRoute down(
      PointerRouter r,
      int p,
      int t, {
      double? radius,
      RouterContext ctx = _ink,
    }) => r.route(
      _p(
        PointerPhase.down,
        pointer: p,
        at: Vec2(100.0 * p, 0),
        t: t,
        radius: radius,
      ),
      ctx,
    );
    PointerRoute move(
      PointerRouter r,
      int p,
      double dx,
      int t, {
      double? radius,
      RouterContext ctx = _ink,
    }) => r.route(
      _p(
        PointerPhase.move,
        pointer: p,
        at: Vec2(100.0 * p + dx, 0),
        t: t,
        radius: radius,
      ),
      ctx,
    );
    PointerRoute up(
      PointerRouter r,
      int p,
      double dx,
      int t, {
      RouterContext ctx = _ink,
    }) => r.route(
      _p(PointerPhase.up, pointer: p, at: Vec2(100.0 * p + dx, 0), t: t),
      ctx,
    );

    test('during a stroke: ignored, and the next stroke writes beside it', () {
      final r = PointerRouter();
      down(r, 1, 0);
      move(r, 1, 30, 60);
      final palm = down(r, 2, 80);
      expect(palm.owner, PointerOwner.none);
      expect(palm.cancelPointers, isEmpty);
      expect(move(r, 2, 40, 100).owner, PointerOwner.none);
      expect(move(r, 1, 60, 120).owner, PointerOwner.tool);
      expect(up(r, 1, 60, 140).owner, PointerOwner.tool);
      expect(down(r, 3, 300).owner, PointerOwner.tool);
      expect(down(r, 4, 310).owner, PointerOwner.pinch, reason: 'not the palm');
    });

    test('before the stroke: the pen writes and the hand leaves nothing', () {
      final r = PointerRouter();
      expect(down(r, 1, 0).owner, PointerOwner.tool);
      expect(down(r, 2, 400).owner, PointerOwner.waiting);
      expect(move(r, 1, 6, 420).owner, PointerOwner.tool);
      expect(move(r, 2, 9, 430).owner, PointerOwner.waiting);
      final wrote = move(r, 2, 12, 440);
      expect(wrote.owner, PointerOwner.tool);
      expect(wrote.begins, isTrue);
      expect(wrote.cancelPointers, [1]);
      expect(move(r, 1, 30, 450).owner, PointerOwner.none);
      expect(up(r, 2, 20, 460).owner, PointerOwner.tool);
      expect(down(r, 3, 600).owner, PointerOwner.tool);
    });

    test('a hand made of several contacts, then the pen', () {
      final r = PointerRouter();
      down(r, 1, 0);
      expect(down(r, 2, 40).owner, PointerOwner.pinch);
      expect(down(r, 3, 400).owner, PointerOwner.waiting);
      expect(move(r, 3, 15, 450).begins, isTrue);
      expect(r.ownerOf(1), PointerOwner.none);
      expect(r.ownerOf(2), PointerOwner.none);
      expect(r.pinching, isFalse);
    });

    test('a dot beside the hand is written when the pen lifts', () {
      final r = PointerRouter();
      down(r, 1, 0);
      down(r, 2, 400);
      final dot = up(r, 2, 0, 480);
      expect(dot.owner, PointerOwner.tool);
      expect(dot.begins, isTrue);
      expect(dot.cancelPointers, [1]);
    });

    test('after the stroke: a hand that lifts later leaves no dot', () {
      final r = PointerRouter();
      down(r, 1, 0);
      final lift = up(r, 1, 0, 700);
      expect(lift.owner, PointerOwner.none);
      expect(lift.cancelPointers, [1]);
      down(r, 1, 800);
      expect(up(r, 1, 0, 900).owner, PointerOwner.tool);
    });

    test('the pen first, short, and then the hand: the pen keeps it', () {
      final r = PointerRouter();
      down(r, 1, 0);
      expect(down(r, 2, 200).owner, PointerOwner.waiting);
      expect(move(r, 1, 14, 260).owner, PointerOwner.tool);
      expect(r.ownerOf(2), PointerOwner.none);
    });

    test('a wide contact is a palm, unless every contact is wide', () {
      final r = PointerRouter();
      expect(down(r, 1, 0, radius: 60).owner, PointerOwner.tool);
      up(r, 1, 0, 50);
      expect(down(r, 1, 100, radius: 10).owner, PointerOwner.tool);
      up(r, 1, 0, 150);
      expect(down(r, 1, 1000, radius: 60).owner, PointerOwner.none);
      up(r, 1, 0, 1100);
      down(r, 1, 2000, radius: 12);
      final grew = move(r, 1, 3, 2020, radius: 50);
      expect(grew.owner, PointerOwner.none);
      expect(grew.cancelPointers, [1]);
    });

    test('a hand is seen during a stroke when it is wide, or nothing says '
        'how wide', () {
      bool seen(double? pen, double? hand, {double? grows}) {
        final r = PointerRouter();
        down(r, 1, 0, radius: pen);
        move(r, 1, 30, 60, radius: pen);
        down(r, 2, 80, radius: hand);
        if (grows != null) move(r, 2, 4, 100, radius: grows);
        expect(r.takeHandSeen(), isFalse, reason: 'the stroke goes on');
        up(r, 1, 60, 140);
        final out = r.takeHandSeen();
        expect(r.takeHandSeen(), isFalse);
        return out;
      }

      expect(seen(10, 60), isTrue);
      expect(seen(10, 12), isFalse, reason: 'another finger');
      expect(seen(10, 12, grows: 60), isTrue);
      expect(seen(null, null), isTrue);
    });

    test('two fingers together still pinch and tap', () {
      final r = PointerRouter();
      down(r, 1, 0);
      final second = down(r, 2, 140);
      expect(second.owner, PointerOwner.pinch);
      expect(second.cancelPointers, [1]);
      up(r, 1, 0, 200);
      expect(up(r, 2, 0, 220).fingerTap, 2);
    });

    test('three fingers tap even when the third is late', () {
      final r = PointerRouter();
      down(r, 1, 0);
      down(r, 2, 60);
      expect(down(r, 3, 170).owner, PointerOwner.pinch);
      up(r, 1, 0, 200);
      up(r, 2, 0, 210);
      expect(up(r, 3, 0, 220).fingerTap, 3);
    });

    test('with the select tool nothing changes', () {
      final r = PointerRouter();
      down(r, 1, 0, ctx: _ctx);
      move(r, 1, 30, 60, ctx: _ctx);
      final second = down(r, 2, 400, ctx: _ctx);
      expect(second.owner, PointerOwner.pinch);
      expect(second.cancelPointers, [1]);
    });

    test('"rest your hand": two touches never pinch', () {
      final r = PointerRouter();
      down(r, 1, 0, ctx: _rest);
      expect(down(r, 2, 20, ctx: _rest).owner, PointerOwner.waiting);
      expect(down(r, 3, 30, ctx: _rest).owner, PointerOwner.waiting);
      final wrote = move(r, 3, 12, 60, ctx: _rest);
      expect(wrote.begins, isTrue);
      expect(wrote.cancelPointers, [1]);
      expect(r.ownerOf(2), PointerOwner.none);
      final other = PointerRouter();
      down(other, 1, 0, ctx: _ctx);
      expect(down(other, 2, 20, ctx: _ctx).owner, PointerOwner.pinch);
    });
  });
}
