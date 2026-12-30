import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_ui/src/context/bar_fit.dart';
import 'package:board_ui/src/context/bar_place.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

const _area = Size(390, 600);
const _bar = Size(300, 52);

Rect _place(
  Rect anchor, {
  List<Rect> nodes = const [],
  List<Rect> chrome = const [],
  Offset? finger,
  Size area = _area,
  Size bar = _bar,
}) =>
    placeBar(
      area: area,
      bar: bar,
      anchor: anchor,
      nodes: nodes,
      chrome: chrome,
      finger: finger,
    ) &
    bar;

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  group('the place', () {
    const anchor = Rect.fromLTWH(150, 250, 90, 60);

    test('over the selection, centred on it, when nothing is there', () {
      final r = _place(anchor);
      expect(r.bottom, anchor.top - barGap);
      expect(r.center.dx, anchor.center.dx);
    });

    test('under it when a shape is above', () {
      const above = Rect.fromLTWH(150, 150, 90, 60);
      final r = _place(anchor, nodes: [above]);
      expect(r.top, anchor.bottom + barGap);
      expect(r.overlaps(above), isFalse);
    });

    test('slides sideways before it goes far', () {
      const small = Size(120, 40);
      final nodes = [
        const Rect.fromLTWH(200, 190, 60, 50),
        const Rect.fromLTWH(200, 320, 60, 50),
      ];
      final r = _place(anchor, nodes: nodes, bar: small);
      expect(r.bottom, anchor.top - barGap);
      expect(r.right, lessThanOrEqualTo(200 - barClearance));
    });

    test('shapes above and below: the nearest free height', () {
      final nodes = [
        const Rect.fromLTWH(150, 160, 90, 60),
        const Rect.fromLTWH(150, 340, 90, 60),
      ];
      final r = _place(anchor, nodes: nodes);
      for (final n in nodes) {
        expect(r.overlaps(n), isFalse);
      }
      expect(r.overlaps(anchor), isFalse);
      expect(r.bottom, closeTo(160 - barClearance, 8));
    });

    test('never on the chrome of the corner nor under the finger', () {
      const corner = Rect.fromLTWH(330, 540, 60, 60);
      final r = _place(const Rect.fromLTWH(0, 20, 390, 480), chrome: [corner]);
      expect(r.overlaps(corner), isFalse);
      final over = _place(anchor).center;
      expect(_place(anchor, finger: over).contains(over), isFalse);
    });

    test('a selection that fills the view: on its empty floor', () {
      final inside = [
        for (var i = 0; i < 3; i++) Rect.fromLTWH(40, 100.0 + 150 * i, 300, 60),
      ];
      final r = _place(const Rect.fromLTWH(-50, -50, 500, 700), nodes: inside);
      for (final n in inside) {
        expect(r.overlaps(n), isFalse);
      }
    });

    test('a page with no room: where it covers least', () {
      final full = [
        for (var y = 0; y < 12; y++)
          Rect.fromLTWH(0, 50.0 * y, 390, y == 7 ? 14 : 48),
      ];
      final r = _place(anchor, nodes: full);
      expect(r.top, inInclusiveRange(350, 400));
    });

    test('always inside the area', () {
      final random = math.Random(4);
      for (var i = 0; i < 400; i++) {
        final nodes = [
          for (var n = 0; n < random.nextInt(30); n++)
            Rect.fromLTWH(
              random.nextDouble() * 400 - 20,
              random.nextDouble() * 620 - 20,
              20 + random.nextDouble() * 120,
              20 + random.nextDouble() * 80,
            ),
        ];
        final r = _place(
          Rect.fromLTWH(
            random.nextDouble() * 500 - 60,
            random.nextDouble() * 700 - 60,
            10 + random.nextDouble() * 200,
            10 + random.nextDouble() * 200,
          ),
          nodes: nodes,
        );
        expect(r.left, greaterThanOrEqualTo(barMargin));
        expect(r.top, greaterThanOrEqualTo(barMargin));
        expect(r.right, lessThanOrEqualTo(_area.width - barMargin));
        expect(r.bottom, lessThanOrEqualTo(_area.height - barMargin));
      }
    });

    test('quick on a page full of strokes', () {
      final random = math.Random(1);
      final nodes = [
        for (var i = 0; i < 4000; i++)
          Rect.fromLTWH(
            random.nextDouble() * 1000,
            random.nextDouble() * 1100,
            12,
            14,
          ),
      ];
      final watch = Stopwatch()..start();
      for (var i = 0; i < 10; i++) {
        _place(anchor, nodes: nodes, area: const Size(1024, 1200));
      }
      // ignore: avoid_print
      print('BAR ${watch.elapsedMilliseconds / 10} ms with 4000 strokes');
      expect(watch.elapsedMilliseconds / 10, lessThan(60));
    });
  });

  group('what it covers', () {
    test(
      'shapes and labels count; the ground under the selection does not',
      () {
        final c = makeController()..viewportSize = const Vec2(800, 800);
        final ground = c.insertShape(
          'basic.rect',
          center: const Vec2(400, 400),
          w: 600,
          h: 600,
        );
        final on = c.insertShape('basic.rect', center: const Vec2(400, 400));
        final beside = c.insertShape(
          'basic.rect',
          center: const Vec2(400, 200),
        );
        c.select([on]);
        final rects = barObstacles(c);
        expect(rects, hasLength(2));
        final b = c.scene.boundsOf(beside);
        expect(rects.any((r) => (r.top - b.top).abs() < 1), isTrue);
        expect(c.document.node(ground), isNotNull);
      },
    );
  });

  group('what fits', () {
    List<BarItem> items() => [
      for (final (i, rank) in [4, 3, 2, 0].indexed)
        BarItem(
          child: const SizedBox(),
          width: 44,
          group: 0,
          rank: rank,
          command: touchEditIds[i],
        ),
      for (final (i, rank) in [1, 5].indexed)
        BarItem(
          child: SizedBox(key: ValueKey(i)),
          width: 44,
          group: 1,
          rank: rank,
        ),
    ];

    test('everything when there is room', () {
      final f = fitBar(items(), width: 400, more: 44);
      expect(f.shown, hasLength(6));
      expect(f.hidden, isEmpty);
    });

    test('delete and the first format control stay longest', () {
      final f = fitBar(items(), width: 44 * 3 + 2 * 9 + 1, more: 44);
      expect(f.shown.map((i) => i.command), ['edit.delete', null]);
      expect(f.hidden.map((i) => i.command), [
        'edit.cut',
        'edit.copy',
        'edit.duplicate',
        null,
      ]);
    });

    test('nothing but "more" when there is no room at all', () {
      expect(fitBar(items(), width: 60, more: 44).shown, isEmpty);
    });
  });

  group('in the workspace of a phone', () {
    for (final width in [320.0, 360.0, 390.0]) {
      testWidgets('whole controls and the rest in More at $width', (
        tester,
      ) async {
        setSurface(tester, Size(width, 640));
        final c = makeController();
        await tester.pumpWidget(
          host(
            LibraryManagerScope(
              open: (_) {},
              missing: MissingLibraries(
                nameOf: (_) async => 'AWS',
                add: (_, _) {},
                locked: true,
              ),
              child: BoardWorkspace(
                controller: c,
                initialDensity: BoardDensity.touch,
                canvasBuilder: (context, hooks) => const FakeCanvas(),
              ),
            ),
          ),
        );
        c.select([c.insertShape('aws.lambda', center: const Vec2(150, 300))]);
        await tester.pump();
        await tester.pump();
        final bar = tester.getRect(find.byType(ContextualBar));
        final buttons = find.descendant(
          of: find.byType(ContextualBar),
          matching: find.byType(ChromeButton),
        );
        for (final e in buttons.evaluate()) {
          final r = tester.getRect(find.byElementPredicate((x) => x == e));
          expect(bar.left <= r.left && r.right <= bar.right, isTrue);
          expect(r.width, greaterThanOrEqualTo(43.9));
        }
        expect(_key('cmd:edit.delete'), findsOneWidget);
        expect(tester.takeException(), isNull);

        expect(_key('cmd:edit.cut'), findsNothing);
        await tester.tap(_key('bar:more'));
        await tester.pumpAndSettle();
        final cut = find.descendant(
          of: find.byType(MoreSheet),
          matching: _key('cmd:edit.cut'),
        );
        expect(cut, findsOneWidget);
        await tester.tap(cut);
        await tester.pumpAndSettle();
        expect(find.byType(MoreSheet), findsNothing);
        expect(c.document.allNodes.whereType<ShapeNode>(), isEmpty);
      });
    }

    testWidgets('it covers neither the zoom level nor a neighbour', (
      tester,
    ) async {
      setSurface(tester, const Size(320, 640));
      final c = makeController();
      await tester.pumpWidget(
        host(
          BoardWorkspace(
            controller: c,
            initialDensity: BoardDensity.touch,
            canvasBuilder: (context, hooks) => const FakeCanvas(),
          ),
        ),
      );
      await tester.pump();
      final low = c.insertShape('basic.rect', center: const Vec2(150, 470));
      final up = c.insertShape('basic.rect', center: const Vec2(150, 370));
      c.select([low]);
      await tester.pump();
      await tester.pump();
      final bar = tester.getRect(find.byType(ContextualBar));
      expect(bar.overlaps(tester.getRect(find.byType(ZoomPill))), isFalse);
      final n = c.scene.boundsOf(up);
      expect(
        bar.overlaps(Rect.fromLTRB(n.left, n.top, n.right, n.bottom)),
        isFalse,
      );
    });
  });
}
